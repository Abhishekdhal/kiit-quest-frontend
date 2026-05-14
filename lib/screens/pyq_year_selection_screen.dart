import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/screens/pdf_viewer_screen.dart' hide primaryPurple;
import 'package:kiit_quest/services/download_service.dart';
import 'package:kiit_quest/services/api_service.dart';

class PyqYearSelectionScreen extends StatefulWidget {
  final Subject subject;
  final String initialType;

  const PyqYearSelectionScreen({
    super.key, 
    required this.subject,
    this.initialType = 'Endsem',
  });

  @override
  State<PyqYearSelectionScreen> createState() => _PyqYearSelectionScreenState();
}

class _PyqYearSelectionScreenState extends State<PyqYearSelectionScreen> {
  bool _isFetchingUrl = false;
  late String _selectedType;
  Map<String, double> _downloadProgress = {};
  Set<String> _downloadedYears = {};

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    
    final provider = Provider.of<SubjectProvider>(context, listen: false);
    
    // Clear previous years safely after build
    Future.microtask(() {
      if (mounted) {
        provider.clearYears();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchYears(widget.subject.id, type: _selectedType).then((_) {
        if (mounted) _checkDownloadedFiles();
      });
    });
  }

  Future<void> _checkDownloadedFiles() async {
    final provider = Provider.of<SubjectProvider>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);
    
    Set<String> newlyDownloaded = {};
    
    for (var year in provider.years) {
      final cacheKey = 'file_url_${widget.subject.id}_${year}_$_selectedType';
      final cachedUrl = await apiService.getCache(cacheKey);
      
      if (cachedUrl != null) {
        final title = '${widget.subject.name} - $year ($_selectedType)';
        final path = await DownloadService.getLocalPath(title, cachedUrl as String);
        if (path != null) {
          newlyDownloaded.add(year);
        }
      }
    }
    
    if (mounted) {
      setState(() {
        _downloadedYears = newlyDownloaded;
      });
    }
  }

  void _onTypeChanged(SubjectProvider provider, String type) {
    if (_selectedType == type) return;
    setState(() {
      _selectedType = type;
      _downloadedYears.clear();
      _downloadProgress.clear();
    });
    provider.fetchYears(widget.subject.id, type: type).then((_) {
      if (mounted) _checkDownloadedFiles();
    });
  }

  Future<void> _downloadYear(SubjectProvider provider, String year) async {
    setState(() => _downloadProgress[year] = 0.001);

    try {
      final url = await provider.fetchFileUrlDirect(widget.subject.id, year, _selectedType);
      if (url == null) throw "URL not found";

      final title = '${widget.subject.name} - $year ($_selectedType)';
      final apiService = Provider.of<ApiService>(context, listen: false);
      final proxyUrl = apiService.getProxiedPdfUrl(url);

      final path = await DownloadService.downloadFile(
        url: proxyUrl,
        title: title,
        originalUrl: url,
        onProgress: (progress) {
          setState(() => _downloadProgress[year] = progress);
        },
      );

      if (path != null) {
        setState(() {
          _downloadedYears.add(year);
          _downloadProgress.remove(year);
        });
        _showSnackBar("$year paper downloaded successfully!");
      } else {
        throw "Download failed";
      }
    } catch (e) {
      setState(() => _downloadProgress.remove(year));
      _showError("Failed to download $year paper.");
    }
  }

  Future<void> _openPdf(SubjectProvider provider, String year) async {
    setState(() => _isFetchingUrl = true);

    try {
      await provider.fetchFileUrl(widget.subject.id, year, _selectedType);

      if (!mounted) return;

      if (provider.fileUrl.isNotEmpty) {
        // Use .then to re-check download status when returning from PdfViewerScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PdfViewerScreen(
              title: '${widget.subject.name} - $year ($_selectedType)',
              fileUrl: provider.fileUrl,
            ),
          ),
        ).then((_) => _checkDownloadedFiles());
      } else {
        _showError(
          provider.errorMessage.isNotEmpty
              ? provider.errorMessage
              : '$_selectedType paper for $year not found.',
        );
      }
    } catch (e) {
      _showError('Failed to load paper. Please try again.');
    } finally {
      if (mounted) setState(() => _isFetchingUrl = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: backgroundWhite,
          appBar: AppBar(
            title: Text(
              widget.subject.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: primaryPurple,
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          body: Column(
            children: [
              _buildFilterSection(),
              const Divider(height: 1),

              Expanded(
                child: Consumer<SubjectProvider>(
                  builder: (context, provider, child) {
                    if (provider.yearState == SubjectState.loading) {
                      return const Center(
                        child: CircularProgressIndicator(color: primaryPurple),
                      );
                    }

                    if (provider.yearState == SubjectState.error) {
                      return _buildErrorView(provider);
                    }

                    if (provider.years.isEmpty) {
                      return Center(
                        child: Text(
                          'No $_selectedType papers available for this subject.',
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: provider.years.length,
                      itemBuilder: (context, index) {
                        final String year = provider.years[index];
                        return _buildYearCard(provider, year);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (_isFetchingUrl) _buildLoadingOverlay(),
      ],
    );
  }

  Widget _buildFilterSection() {
    final provider = Provider.of<SubjectProvider>(context, listen: false);
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Exam Type",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: ['Endsem', 'Midsem'].map((type) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(type),
                  selected: _selectedType == type,
                  selectedColor: primaryPurple.withAlpha(20),
                  checkmarkColor: primaryPurple,
                  labelStyle: TextStyle(
                    color: _selectedType == type ? primaryPurple : Colors.black,
                    fontWeight: _selectedType == type
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  onSelected: (bool selected) {
                    if (selected) {
                      _onTypeChanged(provider, type);
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildYearCard(SubjectProvider provider, String year) {
    final bool isDownloading = _downloadProgress.containsKey(year);
    final bool isDownloaded = _downloadedYears.contains(year);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: primaryPurple,
          child: Icon(Icons.picture_as_pdf, color: Colors.white, size: 20),
        ),
        title: Text(
          'Examination Paper $year',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Tap to view $_selectedType question paper'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDownloading)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  value: _downloadProgress[year] == 0.001 ? null : _downloadProgress[year],
                  strokeWidth: 2,
                  color: primaryPurple,
                ),
              )
            else if (isDownloaded)
              const Icon(Icons.check_circle, color: Colors.green, size: 24)
            else
              IconButton(
                icon: const Icon(Icons.download_for_offline_rounded, color: primaryPurple),
                onPressed: () => _downloadYear(provider, year),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
        onTap: _isFetchingUrl || isDownloading ? null : () => _openPdf(provider, year),
      ),
    );
  }

  Widget _buildErrorView(SubjectProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(provider.errorMessage),
          TextButton(
            onPressed: () =>
                provider.fetchYears(widget.subject.id, type: _selectedType),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black45,
      child: const Center(
        child: Card(
          elevation: 8,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: primaryPurple),
                SizedBox(height: 16),
                const Text(
                  "Retrieving Paper...",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
