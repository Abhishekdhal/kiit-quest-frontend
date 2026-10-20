import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/screens/quest_lobby_page.dart';

class BattleRoomPage extends StatefulWidget {
  const BattleRoomPage({super.key});

  @override
  State<BattleRoomPage> createState() => _BattleRoomPageState();
}

class _BattleRoomPageState extends State<BattleRoomPage> {
  int _activeTabIndex = 0; // 0 = Create Room, 1 = Join Room

  final String _selectedSchool = 'School of Computer Engineering';
  final String _selectedBranch = '(CSE) Computer Science & Engineering';
  String _selectedSemester = 'Semester 5';
  Subject? _selectedSubject;

  final List<String> _semesters = List.generate(8, (i) => 'Semester ${i + 1}');

  String _selectedTopic = 'Whole Subject';
  int _selectedTimeLimit = 10; // minutes
  int _selectedQuestionCount = 10;

  final List<int> _timeOptions = [5, 10, 15, 20];
  final List<int> _questionOptions = [5, 10, 15, 20];

  // Join Room
  final TextEditingController _roomCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      if (user != null) {
        String userSem = user.semester;
        if (!userSem.startsWith('Semester')) {
          userSem = 'Semester $userSem';
        }
        if (_semesters.contains(userSem)) {
          setState(() {
            _selectedSemester = userSem;
          });
        }
      }
      _fetchSubjects();
    });
  }

  void _fetchSubjects() {
    Provider.of<SubjectProvider>(context, listen: false).fetchSubjects(
      school: _selectedSchool,
      branch: _selectedBranch,
      semester: _selectedSemester,
    );
  }

  @override
  void dispose() {
    _roomCodeController.dispose();
    super.dispose();
  }

  void _createRoom() {
    Subject? subjectToUse = _selectedSubject;
    final provSubjects = Provider.of<SubjectProvider>(context, listen: false).subjects;
    if (subjectToUse == null && provSubjects.isNotEmpty) {
      subjectToUse = provSubjects.first;
    }
    subjectToUse ??= const Subject(id: 'cs30003', name: 'Computer Networks');

    // Generate random 6-digit code
    final code = (100000 + Random().nextInt(900000)).toString();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestLobbyPage(
          branch: _selectedBranch,
          semester: _selectedSemester,
          subject: subjectToUse!,
          roomCode: code,
          isHost: true,
        ),
      ),
    );
  }

  void _joinRoom() {
    final code = _roomCodeController.text.trim();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid 6-digit room code.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    // Default subject if not picked
    final sub = _selectedSubject ?? const Subject(id: 'cs30003', name: 'Computer Networks');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestLobbyPage(
          branch: _selectedBranch,
          semester: _selectedSemester,
          subject: sub,
          roomCode: code,
          isHost: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a237e),
              Color(0xFF283593),
              Color(0xFFF8F9FE),
            ],
            stops: [0.0, 0.28, 0.6],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Multiplayer Quiz Room',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Create a room and challenge your friends!',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Segmented Tab Switcher (Create Room | Join Room)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _activeTabIndex = 0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _activeTabIndex == 0 ? const Color(0xFF43a047) : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text(
                                'Create Room',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _activeTabIndex = 1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _activeTabIndex == 1 ? const Color(0xFFe91e63) : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text(
                                'Join Room',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content based on tab
              Expanded(
                child: _activeTabIndex == 0 ? _buildCreateRoomTab() : _buildJoinRoomTab(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 1: CREATE ROOM (Mockup Screen 8)
  // -------------------------------------------------------------
  Widget _buildCreateRoomTab() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Semester selector
                const Text(
                  'Select Semester',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSemester,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                      items: _semesters.map((sem) {
                        return DropdownMenuItem<String>(
                          value: sem,
                          child: Text(sem),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedSemester = val;
                            _selectedSubject = null;
                          });
                          _fetchSubjects();
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Select Subject
                const Text(
                  'Select Subject',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                ),
                const SizedBox(height: 8),
                Consumer<SubjectProvider>(
                  builder: (context, provider, _) {
                    List<Subject> rawSubjects = provider.subjects;
                    if (rawSubjects.isEmpty) {
                      rawSubjects = const [
                        Subject(id: 'cs30003', name: 'Computer Networks'),
                        Subject(id: 'cs30001', name: 'Design & Analysis of Algorithms'),
                        Subject(id: 'cs31001', name: 'Software Engineering'),
                        Subject(id: 'cs30013', name: 'Data Mining & Data Warehousing'),
                      ];
                    }

                    // Deduplicate subjects by ID to prevent duplicate dropdown items
                    final Map<String, Subject> uniqueMap = {};
                    for (final s in rawSubjects) {
                      uniqueMap[s.id] = s;
                    }
                    final List<Subject> subjects = uniqueMap.values.toList();

                    // Safely find the selected subject instance that exists in items list
                    Subject? currentSubject;
                    if (_selectedSubject != null && subjects.any((s) => s.id == _selectedSubject!.id)) {
                      currentSubject = subjects.firstWhere((s) => s.id == _selectedSubject!.id);
                    } else if (subjects.isNotEmpty) {
                      currentSubject = subjects.first;
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Subject>(
                          value: currentSubject,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                          items: subjects.map((subj) {
                            return DropdownMenuItem<Subject>(
                              value: subj,
                              child: Text(subj.name, overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSubject = val);
                          },
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),

                // Choose Topic
                const Text(
                  'Choose Topic',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedTopic,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                      items: ['Whole Subject', 'Routing Algorithms', 'Transport Layer', 'Network Security'].map((t) {
                        return DropdownMenuItem<String>(
                          value: t,
                          child: Text(t),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedTopic = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Time Limit & Number of Questions in 2 columns
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Time Limit',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                value: _selectedTimeLimit,
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                                items: _timeOptions.map((t) {
                                  return DropdownMenuItem<int>(
                                    value: t,
                                    child: Text('$t min'),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedTimeLimit = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Questions',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                value: _selectedQuestionCount,
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
                                items: _questionOptions.map((q) {
                                  return DropdownMenuItem<int>(
                                    value: q,
                                    child: Text('$q Qs'),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedQuestionCount = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Room Settings Summary Card (Mockup Screen 8 preview)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF43a047).withValues(alpha: 0.3), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune_rounded, color: Color(0xFF43a047), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Room Settings',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1a237e),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildSettingRow('Subject', _selectedSubject?.name ?? 'Not selected'),
                      const SizedBox(height: 6),
                      _buildSettingRow('Topic', _selectedTopic),
                      const SizedBox(height: 6),
                      _buildSettingRow('Time', '$_selectedTimeLimit minutes'),
                      const SizedBox(height: 6),
                      _buildSettingRow('Questions', '$_selectedQuestionCount questions'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // Create Room CTA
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
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _createRoom,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43a047),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_box_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Create Room',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600),
          ),
        ),
        const Text(': ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1a237e)),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // TAB 2: JOIN ROOM
  // -------------------------------------------------------------
  Widget _buildJoinRoomTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFe91e63).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.group_add_rounded, color: Color(0xFFe91e63), size: 36),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Join Multiplayer Room',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a237e),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enter the 6-digit code shared by the host to battle live:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _roomCodeController,
                  maxLength: 6,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 10,
                    color: Color(0xFF1a237e),
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: const Color(0xFFf3e5f5),
                    hintText: '••••••',
                    hintStyle: const TextStyle(letterSpacing: 10, color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFe1bee7), width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFe91e63), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _joinRoom,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFe91e63),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Join Battle',
                      style: TextStyle(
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
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
