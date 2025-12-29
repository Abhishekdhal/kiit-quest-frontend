import 'package:flutter/material.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/screens/pdf_viewer_screen.dart' hide primaryPurple;
import 'package:kiit_quest/services/api_service.dart';

class StudyMaterialPage extends StatefulWidget {
  final Subject subject;

  const StudyMaterialPage({super.key, required this.subject});

  @override
  State<StudyMaterialPage> createState() => _StudyMaterialPageState();
}

class _StudyMaterialPageState extends State<StudyMaterialPage> {
  late Future<List<StudyMaterial>> _studyFilesFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    
    _studyFilesFuture = _apiService.fetchStudyFiles(widget.subject.id);
  }

  void _openPdf(StudyMaterial material) {
    
    final String proxiedUrl = _apiService.getProxiedPdfUrl(material.fileUrl);

    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerScreen(
          title: material.title,
          fileUrl: proxiedUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite,
      appBar: AppBar(
        title: Text(
          '${widget.subject.name} Materials',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: FutureBuilder<List<StudyMaterial>>(
        future: _studyFilesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryPurple),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorView(snapshot.error.toString());
          }

          final materials = snapshot.data ?? [];

          if (materials.isEmpty) {
            return const Center(
              child: Text('No study materials available for this subject.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: materials.length,
            itemBuilder: (context, index) {
              final material = materials[index];
              return _buildMaterialCard(material);
            },
          );
        },
      ),
    );
  }

  Widget _buildMaterialCard(StudyMaterial material) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(material.category),
          child: const Icon(Icons.description, color: Colors.white, size: 20),
        ),
        title: Text(
          material.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Category: ${material.category}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _openPdf(material),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Notes':
        return Colors.blue;
      case 'Lab Manual':
        return Colors.green;
      case 'Assignment':
        return Colors.orange;
      default:
        return primaryPurple;
    }
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text("Failed to load: $error"),
          TextButton(
            onPressed: () {
              setState(() {
                _studyFilesFuture = _apiService.fetchStudyFiles(widget.subject.id);
              });
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}