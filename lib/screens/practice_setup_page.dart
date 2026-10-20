import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/screens/practice_game_page.dart';

class PracticeSetupPage extends StatefulWidget {
  const PracticeSetupPage({super.key});

  @override
  State<PracticeSetupPage> createState() => _PracticeSetupPageState();
}

class _PracticeSetupPageState extends State<PracticeSetupPage> {
  int _currentStep = 1; // 1 = Subject selection, 2 = Session configuration

  final String _selectedSchool = 'School of Computer Engineering';
  final String _selectedBranch = '(CSE) Computer Science & Engineering';
  String _selectedSemester = 'Semester 5';
  Subject? _selectedSubject;

  // Step 1 Search & Filters
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All'; // All, Core, Elective, Humanities
  final List<String> _categories = ['All', 'Core', 'Elective', 'Humanities'];

  final List<String> _semesters = List.generate(8, (i) => 'Semester ${i + 1}');

  // Step 2 Configuration
  String _selectedTopicMode = 'Whole Subject'; // 'Whole Subject', 'Specific Topic'
  int _selectedTimeLimitMinutes = 10; // 0 = No Timer, 5, 10, 20, 30
  int _selectedNumberOfQuestions = 10; // 5, 10, 15, 20

  final List<int> _timeLimitOptions = [0, 5, 10, 20, 30];
  final List<int> _questionCountOptions = [5, 10, 15, 20];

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
    _searchController.dispose();
    super.dispose();
  }

  void _startPracticeSession() {
    if (_selectedSubject == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PracticeGamePage(
          subject: _selectedSubject!,
          semester: _selectedSemester,
          branch: _selectedBranch,
          timeLimitMinutes: _selectedTimeLimitMinutes,
          numberOfQuestions: _selectedNumberOfQuestions,
          topicScope: _selectedTopicMode,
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
              // Top Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () {
                        if (_currentStep == 2) {
                          setState(() => _currentStep = 1);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentStep == 1 ? 'Start Practice' : 'Practice Settings',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          _currentStep == 1 ? 'Customize your session' : 'Set your preferences',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Step $_currentStep of 2',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Main Body Steps
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _currentStep == 1 ? _buildStep1SubjectSelection() : _buildStep2SessionSettings(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // STEP 1: SUBJECT & TOPIC SELECTION (Mockup Screen 2)
  // -------------------------------------------------------------
  Widget _buildStep1SubjectSelection() {
    return Column(
      children: [
        // Semester Selector & Search
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, color: primaryPurple, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSemester,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryPurple),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a237e),
                      ),
                      items: _semesters.map((sem) {
                        return DropdownMenuItem<String>(
                          value: sem,
                          child: Text(sem),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null && val != _selectedSemester) {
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
              ],
            ),
          ),
        ),

        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search subjects...',
                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),

        // Category Filter Chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final cat = _categories[idx];
                final isSelected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: const Color(0xFF43a047),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF1a237e),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  elevation: isSelected ? 2 : 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onSelected: (val) {
                    if (val) setState(() => _selectedCategory = cat);
                  },
                );
              },
            ),
          ),
        ),

        // Subject list
        Expanded(
          child: Consumer<SubjectProvider>(
            builder: (context, provider, _) {
              if (provider.subjectState == SubjectState.loading) {
                return const Center(child: CircularProgressIndicator(color: primaryPurple));
              }

              List<Subject> subjects = provider.subjects;
              if (subjects.isEmpty) {
                // Fallback subjects if API returns empty
                subjects = [
                  const Subject(id: 'cs30001', name: 'Design & Analysis of Algorithms'),
                  const Subject(id: 'cs30003', name: 'Computer Networks'),
                  const Subject(id: 'cs30013', name: 'Data Mining & Data Warehousing'),
                  const Subject(id: 'cs31001', name: 'Software Engineering'),
                  const Subject(id: 'hs30101', name: 'Engineering Economics'),
                  const Subject(id: 'cs30005', name: 'Operating Systems'),
                ];
              }

              // Filter by search query
              final query = _searchController.text.trim().toLowerCase();
              final filtered = subjects.where((s) => s.name.toLowerCase().contains(query)).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    'No subjects found matching "$query"',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final subj = filtered[index];
                  final isSelected = _selectedSubject?.id == subj.id || _selectedSubject?.name == subj.name;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedSubject = subj;
                          });
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF43a047) : Colors.transparent,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? const Color(0xFF43a047).withValues(alpha: 0.15)
                                    : Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF43a047).withValues(alpha: 0.12)
                                      : primaryPurple.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  color: isSelected ? const Color(0xFF43a047) : primaryPurple,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      subj.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? const Color(0xFF2e7d32) : const Color(0xFF1a237e),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '4 Units • 16 Practice Topics',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? const Color(0xFF43a047) : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF43a047) : Colors.grey.withValues(alpha: 0.4),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Bottom Next button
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
              onPressed: _selectedSubject != null
                  ? () => setState(() => _currentStep = 2)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43a047),
                disabledBackgroundColor: Colors.grey.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text(
                'Next  →',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // STEP 2: SESSION CONFIGURATION / SETTINGS (Mockup Screen 3)
  // -------------------------------------------------------------
  Widget _buildStep2SessionSettings() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subject Card Banner with [Change]
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1976d2).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.menu_book_rounded, color: Color(0xFF1976d2), size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedSubject?.name ?? 'Subject',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1a237e),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selectedSemester,
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _currentStep = 1),
                        style: TextButton.styleFrom(
                          foregroundColor: primaryPurple,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        child: const Text('Change', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Choose Topic Section
                const Text(
                  'Choose Topic',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a237e),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTopicOption(
                        title: 'Whole Subject',
                        subtitle: 'All syllabus topics',
                        isSelected: _selectedTopicMode == 'Whole Subject',
                        onTap: () => setState(() => _selectedTopicMode = 'Whole Subject'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTopicOption(
                        title: 'Specific Units',
                        subtitle: 'Selected key modules',
                        isSelected: _selectedTopicMode == 'Specific Units',
                        onTap: () => setState(() => _selectedTopicMode = 'Specific Units'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Time Limit Section
                const Text(
                  'Time Limit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a237e),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _timeLimitOptions.map((mins) {
                    final isSelected = _selectedTimeLimitMinutes == mins;
                    final label = mins == 0 ? 'No Timer (Practice freely)' : '$mins min';
                    return ChoiceChip(
                      avatar: mins == 0
                          ? const Icon(Icons.flash_off_rounded, size: 16)
                          : const Icon(Icons.timer_outlined, size: 16),
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: const Color(0xFF43a047),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF1a237e),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      onSelected: (val) {
                        if (val) setState(() => _selectedTimeLimitMinutes = mins);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Number of Questions Section
                const Text(
                  'Number of Questions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a237e),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: _questionCountOptions.map((count) {
                    final isSelected = _selectedNumberOfQuestions == count;
                    return ChoiceChip(
                      label: Text('$count Qs'),
                      selected: isSelected,
                      selectedColor: const Color(0xFF5e35b1),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF1a237e),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      onSelected: (val) {
                        if (val) setState(() => _selectedNumberOfQuestions = count);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),

        // Start Practice Button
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
              onPressed: _startPracticeSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43a047),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Start Practice  →',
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

  Widget _buildTopicOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF43a047) : Colors.grey.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFF43a047).withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                color: isSelected ? const Color(0xFF43a047) : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? const Color(0xFF2e7d32) : const Color(0xFF1a237e),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
