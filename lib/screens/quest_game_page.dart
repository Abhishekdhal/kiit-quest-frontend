import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/screens/quest_results_page.dart';
import 'package:kiit_quest/screens/battle_results_page.dart';

class QuestQuestion {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;

  QuestQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  factory QuestQuestion.fromJson(Map<String, dynamic> json) {
    return QuestQuestion(
      question: (json['question'] ?? '').toString(),
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: (json['correctAnswer'] ?? '').toString(),
      explanation: (json['explanation'] ?? '').toString(),
    );
  }
}

class QuestGamePage extends StatefulWidget {
  final String branch;
  final String semester;
  final Subject subject;
  final bool isMultiplayer;
  final String? roomCode;

  const QuestGamePage({
    super.key,
    required this.branch,
    required this.semester,
    required this.subject,
    required this.isMultiplayer,
    this.roomCode,
  });

  @override
  State<QuestGamePage> createState() => _QuestGamePageState();
}

class _QuestGamePageState extends State<QuestGamePage> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  List<QuestQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  String? _selectedOption;
  bool _isAnswered = false;

  // Timer variables
  Timer? _timer;
  int _timeLeft = 20; // 20 seconds per question
  final int _maxTime = 20;

  // Scoring
  int _score = 0;
  int _correctCount = 0;
  DateTime? _quizStartTime;
  final List<String?> _userAnswers = [];

  // Multiplayer Leaderboard Simulation
  Map<String, int> _playerScores = {};
  Timer? _leaderboardTimer;

  @override
  void initState() {
    super.initState();
    _quizStartTime = DateTime.now();
    _loadQuestions();

    if (widget.isMultiplayer) {
      _playerScores = {
        'Abhishek (Host)': 0,
        'Aarav': 0,
        'Ishita': 0,
        'You': 0,
      };
      _startLeaderboardSimulation();
    }
  }

  Future<void> _loadQuestions() async {
    try {
      // Try to fetch questions from backend API (once backend is set up)
      final response = await http.get(
        Uri.parse('${ApiService.API_BASE_URL}/quest/generate')
            .replace(queryParameters: {
          'branch': widget.branch,
          'semester': widget.semester,
          'subject': widget.subject.name,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _questions = data.map((json) => QuestQuestion.fromJson(json)).toList();
          _isLoading = false;
        });
        _startTimer();
        return;
      }
    } catch (_) {
      // API call failed/not set up yet; proceed to high-quality fallback questions
    }

    // High quality fallback questions based on subject
    _questions = _getMockQuestions(widget.subject.name);
    setState(() {
      _isLoading = false;
    });
    _startTimer();
  }

  List<QuestQuestion> _getMockQuestions(String subjectName) {
    // Generate mock questions dynamically based on subject names
    final lowerName = subjectName.toLowerCase();
    if (lowerName.contains('data structure') || lowerName.contains('dsa') || lowerName.contains('algorithm')) {
      return [
        QuestQuestion(
          question: 'Which data structure works on the LIFO principle?',
          options: ['Queue', 'Stack', 'Linked List', 'Binary Tree'],
          correctAnswer: 'Stack',
          explanation: 'Stack works on Last-In-First-Out (LIFO) principle, where insertion and deletion occur at the same end.',
        ),
        QuestQuestion(
          question: 'What is the worst-case time complexity of Quick Sort?',
          options: ['O(N log N)', 'O(N^2)', 'O(N)', 'O(log N)'],
          correctAnswer: 'O(N^2)',
          explanation: 'Worst case for Quick Sort occurs when the pivot elements chosen are repeatedly the smallest or largest, resulting in O(N^2) complexity.',
        ),
        QuestQuestion(
          question: 'Which of the following is a non-linear data structure?',
          options: ['Stack', 'Queue', 'Array', 'Graph'],
          correctAnswer: 'Graph',
          explanation: 'Graphs and Trees are non-linear data structures because elements are not arranged sequentially.',
        ),
        QuestQuestion(
          question: 'What is the time complexity of searching in a balanced Binary Search Tree (BST)?',
          options: ['O(1)', 'O(N)', 'O(log N)', 'O(N log N)'],
          correctAnswer: 'O(log N)',
          explanation: 'A balanced BST (like AVL or Red-Black Tree) divides the search space in half with each step, yielding O(log N) search complexity.',
        ),
        QuestQuestion(
          question: 'Which traversal technique visits nodes level by level?',
          options: ['Pre-order', 'In-order', 'Post-order', 'Breadth-First Search (BFS)'],
          correctAnswer: 'Breadth-First Search (BFS)',
          explanation: 'BFS traversal uses a Queue to visit nodes level-by-level starting from the root node.',
        ),
      ];
    }

    if (lowerName.contains('object') || lowerName.contains('oop') || lowerName.contains('java') || lowerName.contains('c++')) {
      return [
        QuestQuestion(
          question: 'Which OOP concept refers to wrapping data and code together into a single unit?',
          options: ['Inheritance', 'Polymorphism', 'Encapsulation', 'Abstraction'],
          correctAnswer: 'Encapsulation',
          explanation: 'Encapsulation is the mechanism of binding code and the data it manipulates together, keeping both safe from outside interference.',
        ),
        QuestQuestion(
          question: 'Which keyword is used to inherit a class in Java?',
          options: ['implements', 'extends', 'inherits', 'super'],
          correctAnswer: 'extends',
          explanation: 'The "extends" keyword in Java is used to inherit properties and methods of a parent class.',
        ),
        QuestQuestion(
          question: 'What is runtime polymorphism achieved by?',
          options: ['Method Overloading', 'Method Overriding', 'Operator Overloading', 'Constructor Overloading'],
          correctAnswer: 'Method Overriding',
          explanation: 'Runtime polymorphism (or dynamic method dispatch) is achieved through method overriding in inherited classes.',
        ),
        QuestQuestion(
          question: 'Which type of class cannot be instantiated directly?',
          options: ['Static Class', 'Final Class', 'Abstract Class', 'Concrete Class'],
          correctAnswer: 'Abstract Class',
          explanation: 'An abstract class cannot be instantiated directly; it must be extended by a concrete class that implements its abstract methods.',
        ),
      ];
    }

    // Default general CSE questions
    return [
      QuestQuestion(
        question: 'Which protocol is used to fetch web pages over the internet?',
        options: ['FTP', 'SMTP', 'HTTP', 'SSH'],
        correctAnswer: 'HTTP',
        explanation: 'HTTP (Hypertext Transfer Protocol) is the foundation of data communication for the World Wide Web.',
      ),
      QuestQuestion(
        question: 'What does CPU stand for?',
        options: ['Central Process Unit', 'Computer Protocol Unit', 'Central Processing Unit', 'Core Processing Utility'],
        correctAnswer: 'Central Processing Unit',
        explanation: 'CPU stands for Central Processing Unit. It performs basic arithmetic, logical, control and input/output operations.',
      ),
      QuestQuestion(
        question: 'Which of the following is an operating system kernel?',
        options: ['Linux', 'Windows', 'Android', 'macOS'],
        correctAnswer: 'Linux',
        explanation: 'Linux is a free and open-source operating system kernel, whereas Windows, Android, and macOS are full operating systems.',
      ),
      QuestQuestion(
        question: 'What is the binary representation of decimal number 10?',
        options: ['1001', '1010', '1100', '1110'],
        correctAnswer: '1010',
        explanation: 'In binary, 10 is represented as 1010 (8x1 + 4x0 + 2x1 + 1x0 = 10).',
      ),
    ];
  }

  void _startTimer() {
    _timeLeft = _maxTime;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer?.cancel();
        _onTimeOut();
      }
    });
  }

  void _startLeaderboardSimulation() {
    _leaderboardTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      setState(() {
        _playerScores['Abhishek (Host)'] = (_playerScores['Abhishek (Host)'] ?? 0) + (10 + (20 * (DateTime.now().millisecond % 5))).toInt();
        _playerScores['Aarav'] = (_playerScores['Aarav'] ?? 0) + (15 + (15 * (DateTime.now().millisecond % 4))).toInt();
        _playerScores['Ishita'] = (_playerScores['Ishita'] ?? 0) + (20 + (10 * (DateTime.now().millisecond % 3))).toInt();
      });
    });
  }

  void _onTimeOut() {
    _submitAnswer(null);
  }

  void _submitAnswer(String? selected) {
    if (_isAnswered) return;
    _timer?.cancel();

    final currentQuestion = _questions[_currentQuestionIndex];
    final isCorrect = selected == currentQuestion.correctAnswer;

    _userAnswers.add(selected);

    setState(() {
      _selectedOption = selected;
      _isAnswered = true;
      if (isCorrect) {
        _correctCount++;
        // Award points based on speed
        _score += 100 + (_timeLeft * 10);
        if (widget.isMultiplayer) {
          _playerScores['You'] = _score;
        }
      }
    });

    // Auto navigate to next question after 4 seconds to allow reading explanation
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      _goToNextQuestion();
    });
  }

  void _goToNextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOption = null;
        _isAnswered = false;
      });
      _startTimer();
    } else {
      _timer?.cancel();
      _leaderboardTimer?.cancel();

      final duration = DateTime.now().difference(_quizStartTime!);
      if (widget.isMultiplayer) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BattleResultsPage(
              subject: widget.subject,
              roomCode: widget.roomCode ?? '123456',
              userScore: _correctCount,
              totalQuestions: _questions.length,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuestResultsPage(
              branch: widget.branch,
              semester: widget.semester,
              subject: widget.subject,
              questions: _questions,
              userAnswers: _userAnswers,
              score: _score,
              correctCount: _correctCount,
              duration: duration,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _leaderboardTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF1a237e),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
              const SizedBox(height: 20),
              Text(
                'Generating Quest Questions...',
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _questions.length;
    final timerColor = _timeLeft > 10
        ? Colors.green
        : _timeLeft > 5
            ? Colors.orange
            : Colors.red;

    return Scaffold(
      backgroundColor: backgroundWhite,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a237e),
              Color(0xFF3949ab),
              backgroundWhite,
            ],
            stops: [0.0, 0.4, 0.8],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Progress and Timer Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () {
                        // Confirm Exit dialog
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Quit Quest?'),
                            content: const Text('Are you sure you want to quit? Your current score progress will be lost.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                              TextButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Pop dialog
                                    Navigator.pop(context); // Pop game page
                                  },
                                  child: const Text('Quit', style: TextStyle(color: Colors.red))),
                            ],
                          ),
                        );
                      },
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${_currentQuestionIndex + 1}/${_questions.length}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Main Quiz Board
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Styled Timer display
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: timerColor.withOpacity(0.4),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 64,
                                height: 64,
                                child: CircularProgressIndicator(
                                  value: _timeLeft / _maxTime,
                                  strokeWidth: 5,
                                  color: timerColor,
                                  backgroundColor: Colors.grey[200],
                                ),
                              ),
                              Text(
                                '$_timeLeft',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: timerColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Question Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Text(
                          currentQuestion.question,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1a237e),
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Options list
                      ...currentQuestion.options.map((option) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildOptionButton(option, currentQuestion.correctAnswer),
                        );
                      }),

                      // Explanation Card
                      if (_isAnswered)
                        FadeTransition(
                          opacity: const AlwaysStoppedAnimation(1.0),
                          child: Container(
                            margin: const EdgeInsets.only(top: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.purple[50],
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.purple[100]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.lightbulb_outline, color: primaryPurple),
                                    SizedBox(width: 8),
                                    Text(
                                      'Explanation',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryPurple, fontSize: 16),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  currentQuestion.explanation,
                                  style: const TextStyle(color: Colors.black87, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Multiplayer live leader board at bottom
              if (widget.isMultiplayer) _buildLeaderboardWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(String option, String correctAnswer) {
    Color buttonColor = Colors.white;
    Color textColor = Colors.black87;
    IconData? endIcon;

    if (_isAnswered) {
      if (option == correctAnswer) {
        buttonColor = Colors.green[50]!;
        textColor = Colors.green[800]!;
        endIcon = Icons.check_circle_rounded;
      } else if (option == _selectedOption) {
        buttonColor = Colors.red[50]!;
        textColor = Colors.red[800]!;
        endIcon = Icons.cancel_rounded;
      } else {
        buttonColor = Colors.white.withOpacity(0.5);
        textColor = Colors.black38;
      }
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: buttonColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isAnswered ? null : () => _submitAnswer(option),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
                if (endIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(endIcon, color: endIcon == Icons.check_circle_rounded ? Colors.green : Colors.red),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardWidget() {
    // Sort players by score
    final sortedPlayers = _playerScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Leaderboard',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a237e), fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: sortedPlayers.map((entry) {
              final isMe = entry.key == 'You';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isMe ? const Color(0xFFf3e5f5) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isMe ? const Color(0xFFe1bee7) : Colors.transparent),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.key == 'You' ? 'You' : entry.key.split(' ')[0],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                        color: isMe ? primaryPurple : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${entry.value}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isMe ? primaryPurple : Colors.black54,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
