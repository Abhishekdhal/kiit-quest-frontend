import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/providers/user_provider.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/screens/study_material_page.dart';
import 'package:kiit_quest/constants.dart';

class StudyMaterialSubjectSelector extends StatefulWidget {
  const StudyMaterialSubjectSelector({super.key});

  @override
  State<StudyMaterialSubjectSelector> createState() =>
      _StudyMaterialSubjectSelectorState();
}

class _StudyMaterialSubjectSelectorState
    extends State<StudyMaterialSubjectSelector> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(context, listen: false).user;

      if (user != null) {
        Provider.of<SubjectProvider>(
          context,
          listen: false,
        ).fetchStudyMaterialSubjects(
          school: user.school,
          branch: user.branch,
          semester: user.semester,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite,
      appBar: AppBar(
        title: const Text(
          "Select Subject",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, provider, child) {
          if (provider.studyMaterialState == SubjectState.loading) {
            return const Center(
              child: CircularProgressIndicator(color: primaryPurple),
            );
          }

          if (provider.studyMaterialState == SubjectState.error) {
            return Center(child: Text(provider.errorMessage));
          }

          final subjects = provider.studyMaterialSubjects;

          if (subjects.isEmpty) {
            return const Center(
              child: Text("No subjects available for study materials."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: subjects.length,
            itemBuilder: (context, i) => Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: primaryPurple,
                  child: Icon(Icons.book, color: Colors.white),
                ),
                title: Text(
                  subjects[i].name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudyMaterialPage(subject: subjects[i]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
