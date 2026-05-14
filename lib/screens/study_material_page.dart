import 'package:flutter/material.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/constants.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/screens/pdf_viewer_screen.dart' hide primaryPurple;
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/services/download_service.dart';

class StudyMaterialPage extends StatefulWidget {
  final Subject subject;

  const StudyMaterialPage({super.key, required this.subject});

  @override
  State<StudyMaterialPage> createState() => _StudyMaterialPageState();
}

class _StudyMaterialPageState extends State<StudyMaterialPage> {
  late Future<List<StudyMaterial>> _studyFilesFuture;
  final ApiService _apiService = ApiService();
  Map<String, double> _downloadProgress = {};
  Set<String> _downloadedIds = {};

  @override
  void initState() {
    super.initState();
    
    // Clear previous study materials safely and fetch new ones
    Future.microtask(() {
      if (mounted) {
        final provider = Provider.of<SubjectProvider>(context, listen: false);
        provider.clearStudyMaterials();
        provider.fetchStudyFiles(widget.subject.id).then((_) {
          if (mounted) _checkDownloadedFiles(provider.studyMaterials);
        });
      }
    });
  }

  Future<void> _checkDownloadedFiles(List<StudyMaterial> materials) async {
    Set<String> newlyDownloaded = {};
    for (var material in materials) {
      final proxiedUrl = _apiService.getProxiedPdfUrl(material.fileUrl);
      final path = await DownloadService.getLocalPath(material.title, proxiedUrl);
      if (path != null) {
        newlyDownloaded.add(material.id);
      }
    }
    if (mounted) {
      setState(() {
        _downloadedIds = newlyDownloaded;
      });
    }
  }

  void _openPdf(StudyMaterial material) {
    final String proxiedUrl = _apiService.getProxiedPdfUrl(material.fileUrl);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PdfViewerScreen(title: material.title, fileUrl: proxiedUrl),
      ),
    ).then((_) {
      // Re-check download status when returning
      if (mounted) {
        final provider = Provider.of<SubjectProvider>(context, listen: false);
        _checkDownloadedFiles(provider.studyMaterials);
      }
    });
  }

  Future<void> _downloadMaterial(StudyMaterial material) async {
    setState(() => _downloadProgress[material.id] = 0.001);

    try {
      final String proxiedUrl = _apiService.getProxiedPdfUrl(material.fileUrl);
      final path = await DownloadService.downloadFile(
        url: proxiedUrl,
        title: material.title,
        originalUrl: material.fileUrl,
        onProgress: (progress) {
          setState(() => _downloadProgress[material.id] = progress);
        },
      );

      if (path != null) {
        setState(() {
          _downloadedIds.add(material.id);
          _downloadProgress.remove(material.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${material.title} downloaded!"), behavior: SnackBarBehavior.floating),
        );
      } else {
        throw "Download failed";
      }
    } catch (e) {
      setState(() => _downloadProgress.remove(material.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to download ${material.title}"), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite,
      appBar: AppBar(
        title: Text(
          '${widget.subject.name} Materials',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, provider, child) {
          if (provider.studyMaterialState == SubjectState.loading) {
            return const Center(
              child: CircularProgressIndicator(color: primaryPurple),
            );
          }

          if (provider.studyMaterialState == SubjectState.error) {
            return _buildErrorView(provider.errorMessage);
          }

          final materials = provider.studyMaterials;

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
    final bool isDownloading = _downloadProgress.containsKey(material.id);
    final bool isDownloaded = _downloadedIds.contains(material.id);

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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDownloading)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  value: _downloadProgress[material.id] == 0.001 ? null : _downloadProgress[material.id],
                  strokeWidth: 2,
                  color: primaryPurple,
                ),
              )
            else if (isDownloaded)
              const Icon(Icons.check_circle, color: Colors.green, size: 24)
            else
              IconButton(
                icon: const Icon(Icons.download_for_offline_rounded, color: primaryPurple),
                onPressed: () => _downloadMaterial(material),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
        onTap: isDownloading ? null : () => _openPdf(material),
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
          Text("Please check your internet connection"),
          TextButton(
            onPressed: () {
              Provider.of<SubjectProvider>(context, listen: false)
                  .fetchStudyFiles(widget.subject.id);
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
