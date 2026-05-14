import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/constants.dart';
import 'pyq_year_selection_screen.dart';

class UserProfilePyqSelector extends StatefulWidget {
  const UserProfilePyqSelector({super.key});

  @override
  State<UserProfilePyqSelector> createState() => _UserProfilePyqSelectorState();
}

class _UserProfilePyqSelectorState extends State<UserProfilePyqSelector> {
  String _selectedType = 'Endsem';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSubjects();
    });
  }

  Future<void> _loadSubjects() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user != null) {
      String digitOnlySemester = user.semester.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );

      if (digitOnlySemester.isEmpty) {
        digitOnlySemester = user.semester;
      }

      await Provider.of<SubjectProvider>(context, listen: false).fetchSubjects(
        school: user.school.trim(),
        branch: user.branch.trim(),
        semester: digitOnlySemester,
        type: _selectedType,
      );
    }
  }

  void _onTypeChanged(String type) {
    if (_selectedType == type) return;
    setState(() {
      _selectedType = type;
    });
    _loadSubjects();
  }

  void _handleSubjectTap(Subject subject) {
    Provider.of<SubjectProvider>(context, listen: false).fetchYears(subject.id, type: _selectedType);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PyqYearSelectionScreen(subject: subject, initialType: _selectedType),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite,
      appBar: AppBar(
        title: const Text(
          'Select Subject',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final user = userProvider.user;

          if (userProvider.state == UserState.loading && user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (user == null) {
            return _buildEmptyState(
              icon: Icons.person_off_rounded,
              message: "Please complete your profile to view subjects.",
            );
          }

          return RefreshIndicator(
            onRefresh: _loadSubjects,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildInfoCard(user),
                  _buildTypeToggle(),
                  const SizedBox(height: 8),
                  _buildSectionHeader(),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Consumer<SubjectProvider>(
                      builder: (context, subjectProvider, child) {
                        if (subjectProvider.subjectState == SubjectState.loading) {
                          return _buildShimmerEffect();
                        }

                        if (subjectProvider.subjectState == SubjectState.error) {
                          return _buildEmptyState(
                            icon: Icons.error_outline_rounded,
                            message: subjectProvider.errorMessage,
                            iconColor: Colors.red,
                          );
                        }

                        if (subjectProvider.subjects.isEmpty) {
                          return _buildEmptyState(
                            icon: Icons.search_off_rounded,
                            message:
                                "No subjects found for $_selectedType.\n(School, Branch, or Semester mismatch)",
                          );
                        }

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: subjectProvider.subjects.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 1.0,
                              ),
                          itemBuilder: (context, index) {
                            final subject = subjectProvider.subjects[index];
                            return _buildSubjectCard(
                              title: subject.name,
                              onTap: () => _handleSubjectTap(subject),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTypeToggle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Exam Type",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryPurple),
          ),
          const SizedBox(height: 12),
          Row(
            children: ['Endsem', 'Midsem'].map((type) {
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: ChoiceChip(
                  label: Text(type),
                  selected: _selectedType == type,
                  selectedColor: primaryPurple.withAlpha(40),
                  checkmarkColor: primaryPurple,
                  labelStyle: TextStyle(
                    color: _selectedType == type ? primaryPurple : Colors.black87,
                    fontWeight: _selectedType == type ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (bool selected) {
                    if (selected) _onTypeChanged(type);
                  },
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(User user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color.fromARGB(255, 93, 0, 255).withAlpha(80),
            primaryPurple,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Academic Profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.business_rounded, 'School', user.school),
          _buildInfoRow(Icons.code_rounded, 'Branch', user.branch),
          _buildInfoRow(
            Icons.calendar_today_rounded,
            'Semester',
            user.semester,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard({
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_rounded, color: primaryPurple, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        'Available Subjects',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildShimmerEffect() {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    Color? iconColor,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: iconColor ?? Colors.grey),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
