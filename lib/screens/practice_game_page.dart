import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/screens/practice_results_page.dart';

class PracticeQuestion {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String difficulty;

  PracticeQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.difficulty = 'Medium',
  });

  factory PracticeQuestion.fromJson(Map<String, dynamic> json) {
    return PracticeQuestion(
      question: (json['question'] ?? '').toString(),
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: (json['correctAnswer'] ?? '').toString(),
      explanation: (json['explanation'] ?? 'This is the verified correct answer based on university syllabus.').toString(),
      difficulty: (json['difficulty'] ?? 'Medium').toString(),
    );
  }
}

class PracticeGamePage extends StatefulWidget {
  final Subject subject;
  final String semester;
  final String branch;
  final int timeLimitMinutes; // 0 means no timer
  final int numberOfQuestions;
  final String topicScope;

  const PracticeGamePage({
    super.key,
    required this.subject,
    required this.semester,
    required this.branch,
    required this.timeLimitMinutes,
    required this.numberOfQuestions,
    required this.topicScope,
  });

  @override
  State<PracticeGamePage> createState() => _PracticeGamePageState();
}

class _PracticeGamePageState extends State<PracticeGamePage> {
  bool _isLoading = true;
  List<PracticeQuestion> _questions = [];
  int _currentIndex = 0;

  // Answers & user selections
  final Map<int, String?> _selectedAnswers = {};
  final Set<int> _bookmarkedQuestions = {};

  // Timing
  Timer? _timer;
  int _secondsLeft = 0;
  int _secondsElapsed = 0;
  DateTime? _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (widget.timeLimitMinutes > 0) {
      _secondsLeft = widget.timeLimitMinutes * 60;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsElapsed++;
        if (widget.timeLimitMinutes > 0) {
          if (_secondsLeft > 0) {
            _secondsLeft--;
          } else {
            _timer?.cancel();
            _finishSession();
          }
        }
      });
    });
  }

  Future<void> _loadQuestions() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.API_BASE_URL}/quest/generate').replace(
          queryParameters: {
            'branch': widget.branch,
            'semester': widget.semester,
            'subject': widget.subject.name,
            'limit': widget.numberOfQuestions.toString(),
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          setState(() {
            _questions = data.map((j) => PracticeQuestion.fromJson(j)).toList();
            if (_questions.length > widget.numberOfQuestions) {
              _questions = _questions.sublist(0, widget.numberOfQuestions);
            }
            _isLoading = false;
          });
          _startTimer();
          return;
        }
      }
    } catch (_) {
      // Use high quality fallback questions
    }

    _questions = _getMockQuestions(widget.subject.name);
    if (_questions.length > widget.numberOfQuestions) {
      _questions = _questions.sublist(0, widget.numberOfQuestions);
    }
    setState(() {
      _isLoading = false;
    });
    _startTimer();
  }

  List<PracticeQuestion> _getMockQuestions(String subjectName) {
    return [
      PracticeQuestion(
        question: 'Which of the following routing algorithms is used in OSPF (Open Shortest Path First)?',
        options: ['Distance Vector', 'Link State', 'Path Vector', 'Flooding'],
        correctAnswer: 'Link State',
        explanation: 'OSPF (Open Shortest Path First) is a link-state routing algorithm. It builds a complete topological map of the network and uses Dijkstra\'s algorithm to compute optimal routes.',
        difficulty: 'Medium',
      ),
      PracticeQuestion(
        question: 'What is the primary function of the Transport Layer in the OSI reference model?',
        options: [
          'Route packets across subnet boundaries',
          'Process-to-process end-to-end communication and reliability',
          'Physical synchronization of digital bits',
          'Data compression and encryption only',
        ],
        correctAnswer: 'Process-to-process end-to-end communication and reliability',
        explanation: 'The Transport Layer provides transparent and reliable transfer of data between host processes with flow control, segmentation, and error checking.',
        difficulty: 'Easy',
      ),
      PracticeQuestion(
        question: 'In TCP congestion control, what happens immediately after a triple duplicate ACK is received?',
        options: [
          'Slow Start resets cwnd to 1 MSS',
          'Fast Retransmit & Fast Recovery are triggered',
          'The entire connection is terminated with RST',
          'Window size is doubled unconditionally',
        ],
        correctAnswer: 'Fast Retransmit & Fast Recovery are triggered',
        explanation: 'Three duplicate ACKs indicate packet loss without complete timeout. TCP invokes Fast Retransmit to resend the missing segment and enters Fast Recovery.',
        difficulty: 'Hard',
      ),
      PracticeQuestion(
        question: 'Which data structure is primarily used for implementing Breadth-First Search (BFS)?',
        options: ['Stack', 'Queue', 'Priority Queue', 'Binary Search Tree'],
        correctAnswer: 'Queue',
        explanation: 'BFS explores vertices level by level, utilizing a FIFO (First-In, First-Out) Queue data structure.',
        difficulty: 'Easy',
      ),
      PracticeQuestion(
        question: 'What is the worst-case time complexity of QuickSort?',
        options: ['O(n)', 'O(n log n)', 'O(n²)', 'O(log n)'],
        correctAnswer: 'O(n²)',
        explanation: 'QuickSort has a worst-case time complexity of O(n²) when the chosen pivot is consistently the smallest or largest element.',
        difficulty: 'Medium',
      ),
      PracticeQuestion(
        question: 'What does CPU stand for?',
        options: ['Central Process Unit', 'Computer Protocol Unit', 'Central Processing Unit', 'Core Processing Utility'],
        correctAnswer: 'Central Processing Unit',
        explanation: 'CPU stands for Central Processing Unit, the primary component that executes instructions of a computer program.',
        difficulty: 'Easy',
      ),
      PracticeQuestion(
        question: 'Which scheduling algorithm is non-preemptive?',
        options: ['Round Robin', 'Shortest Job First (non-preemptive mode)', 'SRTF', 'Priority Preemptive'],
        correctAnswer: 'Shortest Job First (non-preemptive mode)',
        explanation: 'Standard SJF allows a process to run to completion once allocated the CPU without being preempted.',
        difficulty: 'Medium',
      ),
      PracticeQuestion(
        question: 'What is the binary representation of decimal number 10?',
        options: ['1001', '1010', '1100', '1110'],
        correctAnswer: '1010',
        explanation: 'In 4-bit binary, 10 is 8(1) + 4(0) + 2(1) + 1(0) = 1010.',
        difficulty: 'Easy',
      ),
    ];
  }

  void _selectOption(String option) {
    if (_selectedAnswers.containsKey(_currentIndex)) return; // Already answered
    setState(() {
      _selectedAnswers[_currentIndex] = option;
    });
  }

  void _finishSession() {
    _timer?.cancel();
    int correct = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i].correctAnswer) {
        correct++;
      }
    }
    int incorrect = _selectedAnswers.length - correct;
    final duration = DateTime.now().difference(_startTime ?? DateTime.now());
    final int xp = correct * 10;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PracticeResultsPage(
          subject: widget.subject,
          totalQuestions: _questions.length,
          correctCount: correct,
          incorrectCount: incorrect,
          duration: duration,
          xpEarned: xp,
        ),
      ),
    );
  }

  String _formatTime() {
    if (widget.timeLimitMinutes > 0) {
      final m = _secondsLeft ~/ 60;
      final s = _secondsLeft % 60;
      return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    } else {
      final m = _secondsElapsed ~/ 60;
      final s = _secondsElapsed % 60;
      return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1a237e), Color(0xFF3949ab)],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Preparing Practice Session...',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Practice Session')),
        body: const Center(child: Text('No questions available.')),
      );
    }

    final currentQuestion = _questions[_currentIndex];
    final selectedAnswer = _selectedAnswers[_currentIndex];
    final isAnswered = selectedAnswer != null;
    final isBookmarked = _bookmarkedQuestions.contains(_currentIndex);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1a237e), size: 20),
                    onPressed: () => _confirmExit(),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a237e),
                    ),
                  ),
                  const Spacer(),
                  // Timer pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.timeLimitMinutes > 0 && _secondsLeft <= 60
                          ? const Color(0xFFffebee)
                          : const Color(0xFFede7f6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.timeLimitMinutes > 0 && _secondsLeft <= 60
                            ? const Color(0xFFef5350)
                            : const Color(0xFF5e35b1),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: widget.timeLimitMinutes > 0 && _secondsLeft <= 60
                              ? const Color(0xFFd32f2f)
                              : const Color(0xFF5e35b1),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: widget.timeLimitMinutes > 0 && _secondsLeft <= 60
                                ? const Color(0xFFd32f2f)
                                : const Color(0xFF5e35b1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Bookmark toggle
                  IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isBookmarked ? const Color(0xFF5e35b1) : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        if (isBookmarked) {
                          _bookmarkedQuestions.remove(_currentIndex);
                        } else {
                          _bookmarkedQuestions.add(_currentIndex);
                        }
                      });
                    },
                  ),
                ],
              ),
            ),

            // Progress Line
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5e35b1)),
                ),
              ),
            ),

            // Question & Options Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tags row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5e35b1).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            currentQuestion.difficulty,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5e35b1),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.subject.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Question Text Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        currentQuestion.question,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a237e),
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Options list
                    ...List.generate(currentQuestion.options.length, (optIndex) {
                      final optionText = currentQuestion.options[optIndex];
                      final letter = String.fromCharCode(65 + optIndex); // A, B, C, D

                      Color borderColor = Colors.grey.withValues(alpha: 0.25);
                      Color bgColor = Colors.white;
                      Color textColor = const Color(0xFF1a237e);
                      IconData? statusIcon;
                      Color iconColor = Colors.transparent;

                      if (isAnswered) {
                        if (optionText == currentQuestion.correctAnswer) {
                          // Correct option
                          borderColor = const Color(0xFF43a047);
                          bgColor = const Color(0xFFe8f5e9);
                          textColor = const Color(0xFF2e7d32);
                          statusIcon = Icons.check_circle_rounded;
                          iconColor = const Color(0xFF43a047);
                        } else if (optionText == selectedAnswer) {
                          // Wrong option chosen
                          borderColor = const Color(0xFFe53935);
                          bgColor = const Color(0xFFffebee);
                          textColor = const Color(0xFFc62828);
                          statusIcon = Icons.cancel_rounded;
                          iconColor = const Color(0xFFe53935);
                        }
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: isAnswered ? null : () => _selectOption(optionText),
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor, width: isAnswered && (optionText == currentQuestion.correctAnswer || optionText == selectedAnswer) ? 2 : 1),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isAnswered && optionText == currentQuestion.correctAnswer
                                          ? const Color(0xFF43a047)
                                          : (isAnswered && optionText == selectedAnswer
                                              ? const Color(0xFFe53935)
                                              : const Color(0xFFf0f0f5)),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        letter,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isAnswered && (optionText == currentQuestion.correctAnswer || optionText == selectedAnswer)
                                              ? Colors.white
                                              : const Color(0xFF5e35b1),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      optionText,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                  if (statusIcon != null) ...[
                                    const SizedBox(width: 8),
                                    Icon(statusIcon, color: iconColor, size: 22),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    // Explanation Card (matching Screen 4 in mockup!)
                    if (isAnswered) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFfff8e1),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.amber.withValues(alpha: 0.5), width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 22),
                                SizedBox(width: 8),
                                Text(
                                  'Explanation',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFe65100),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentQuestion.explanation,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.brown[900],
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Navigation Controls
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentIndex > 0)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _currentIndex--;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFF5e35b1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Previous',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5e35b1),
                          ),
                        ),
                      ),
                    ),
                  if (_currentIndex > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentIndex < _questions.length - 1) {
                          setState(() {
                            _currentIndex++;
                          });
                        } else {
                          _finishSession();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF43a047),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentIndex < _questions.length - 1 ? 'Next Question  →' : 'Finish Practice  ✓',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Exit Practice?'),
        content: const Text('Your current progress in this session will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFe53935),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Exit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
