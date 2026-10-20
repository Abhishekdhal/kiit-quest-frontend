import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/screens/quest_mode_page.dart';

class QuestSetupPage extends StatefulWidget {
  const QuestSetupPage({super.key});

  @override
  State<QuestSetupPage> createState() => _QuestSetupPageState();
}

class _QuestSetupPageState extends State<QuestSetupPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  final String _selectedSchool = 'School of Computer Engineering';
  final String _selectedBranch = '(CSE) Computer Science & Engineering';
  String? _selectedSemester;
  Subject? _selectedSubject;

  final List<String> _semesters = List.generate(8, (i) => 'Semester ${i + 1}');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _slideAnimation = Tween<double>(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic)),
    );

    _controller.forward();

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
          _fetchSubjectsForSemester(userSem);
        }
      }
    });
  }

  void _fetchSubjectsForSemester(String semester) {
    Provider.of<SubjectProvider>(context, listen: false).fetchSubjects(
      school: _selectedSchool,
      branch: _selectedBranch,
      semester: semester,
    );
    setState(() {
      _selectedSubject = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToModeSelection() {
    if (_selectedSemester == null || _selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select both Semester and Subject.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestModePage(
          branch: _selectedBranch,
          semester: _selectedSemester!,
          subject: _selectedSubject!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _slideAnimation.value),
                            child: child,
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                              ),
                              child: const Icon(
                                Icons.sports_esports_rounded,
                                size: 64,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Play Quest',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Select your details to start the challenge',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Branch',
                                    style: TextStyle(
                                      color: primaryPurple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFf3e5f5),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFe1bee7), width: 1.5),
                                    ),
                                    child: Text(
                                      _selectedBranch,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Semester',
                                    style: TextStyle(
                                      color: primaryPurple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    value: _selectedSemester,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: const Color(0xFFf3e5f5),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: const BorderSide(color: Color(0xFFe1bee7), width: 1.5),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: const BorderSide(color: primaryPurple, width: 2),
                                      ),
                                    ),
                                    items: _semesters.map((sem) {
                                      return DropdownMenuItem(
                                        value: sem,
                                        child: Text(sem),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedSemester = val;
                                        });
                                        _fetchSubjectsForSemester(val);
                                      }
                                    },
                                    dropdownColor: const Color(0xFFf3e5f5),
                                    icon: const Icon(Icons.keyboard_arrow_down, color: primaryPurple),
                                    hint: const Text('Choose Semester'),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Subject',
                                    style: TextStyle(
                                      color: primaryPurple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Consumer<SubjectProvider>(
                                    builder: (context, provider, child) {
                                      if (provider.subjectState == SubjectState.loading) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          alignment: Alignment.center,
                                          child: const CircularProgressIndicator(color: primaryPurple),
                                        );
                                      }

                                      final subjects = provider.subjects;

                                      return DropdownButtonFormField<Subject>(
                                        value: _selectedSubject != null && subjects.contains(_selectedSubject)
                                            ? _selectedSubject
                                            : null,
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          filled: true,
                                          fillColor: const Color(0xFFf3e5f5),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: const BorderSide(color: Color(0xFFe1bee7), width: 1.5),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: const BorderSide(color: primaryPurple, width: 2),
                                          ),
                                        ),
                                        items: subjects.map((sub) {
                                          return DropdownMenuItem<Subject>(
                                            value: sub,
                                            child: Text(sub.name, overflow: TextOverflow.ellipsis),
                                          );
                                        }).toList(),
                                        onChanged: _selectedSemester == null
                                            ? null
                                            : (val) {
                                                setState(() {
                                                  _selectedSubject = val;
                                                });
                                              },
                                        dropdownColor: const Color(0xFFf3e5f5),
                                        icon: const Icon(Icons.keyboard_arrow_down, color: primaryPurple),
                                        hint: Text(_selectedSemester == null
                                            ? 'Choose semester first'
                                            : 'Select Subject'),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 32),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: ElevatedButton(
                                      onPressed: _navigateToModeSelection,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryPurple,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        elevation: 4,
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Next Step',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Icon(Icons.arrow_forward_rounded, size: 20),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
    );
  }
}
