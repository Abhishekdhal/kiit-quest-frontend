import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform, File;
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:kiit_quest/services/api_service.dart';
import 'package:kiit_quest/services/download_service.dart';
import 'package:url_launcher/url_launcher.dart';

const Color primaryPurple = Color(0xFF5e35b1);
const Color bookBackground = Color(0xFFFFF9E6);
const Color pageEdge = Color(0xFFE8D7B5);

class PdfViewerScreen extends StatefulWidget {
  final String title;
  final String fileUrl;

  const PdfViewerScreen({
    super.key,
    required this.title,
    required this.fileUrl,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen>
    with SingleTickerProviderStateMixin {
  final PdfViewerController _pdfController = PdfViewerController();
  int _currentPage = 1;
  int _totalPages = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final ValueNotifier<double> _downloadProgressNotifier = ValueNotifier(0);
  bool _isDownloading = false;
  String? _localPath;
  bool _isLocalFile = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _checkLocalFile();
  }

  Future<void> _checkLocalFile() async {
    final path = await DownloadService.getLocalPath(widget.title, widget.fileUrl);
    if (path != null) {
      if (mounted) {
        setState(() {
          _localPath = path;
          _isLocalFile = true;
        });
      }
    }
  }

  Future<void> _downloadFile() async {
    if (kIsWeb) {
      _launchURL(_convertDriveUrlToProxyUrl(widget.fileUrl));
      return;
    }

    setState(() {
      _isDownloading = true;
    });
    _downloadProgressNotifier.value = 0;

    final proxyUrl = _convertDriveUrlToProxyUrl(widget.fileUrl);
    final path = await DownloadService.downloadFile(
      url: proxyUrl,
      title: widget.title,
      originalUrl: widget.fileUrl,
      onProgress: (progress) {
        _downloadProgressNotifier.value = progress;
      },
    );

    if (mounted) {
      setState(() {
        _isDownloading = false;
        if (path != null) {
          _localPath = path;
          _isLocalFile = true;
        }
      });
      if (path == null) {
        _showSnackBar("Download failed. Please check your internet.");
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _downloadProgressNotifier.dispose();
    super.dispose();
  }

  String _convertDriveUrlToProxyUrl(String driveUrl) {
    final Uri uri = Uri.parse(
      '${ApiService.API_BASE_URL}/pdf',
    ).replace(queryParameters: {'url': driveUrl});
    return uri.toString();
  }

  Future<void> _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String processedUrl = _convertDriveUrlToProxyUrl(widget.fileUrl);
    final bool useSyncfusion = !kIsWeb;

    return Scaffold(
      backgroundColor: const Color(0xFF2C2416),
      appBar: AppBar(
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.menu_book_rounded, size: 20, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: primaryPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!_isLocalFile)
            ValueListenableBuilder<double>(
              valueListenable: _downloadProgressNotifier,
              builder: (context, progress, child) {
                return IconButton(
                  icon: _isDownloading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.download_for_offline_rounded),
                  onPressed: _isDownloading ? null : _downloadFile,
                  tooltip: "Offline Access",
                );
              },
            )
          else
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.save_alt_rounded, color: Colors.amber),
                  onPressed: () async {
                    if (_localPath != null) {
                      _showSnackBar("Saving to storage...");
                      final fileName = DownloadService.getFileName(widget.title, widget.fileUrl);
                      final publicPath = await DownloadService.exportToPublicStorage(_localPath!, fileName);
                      if (publicPath != null) {
                        _showSnackBar("Saved to Downloads folder!");
                      } else {
                        _showSnackBar("Failed to save to storage.");
                      }
                    }
                  },
                  tooltip: "Save to Phone Storage",
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.offline_pin_rounded, color: Colors.greenAccent),
                ),
              ],
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xFF2C2416), const Color(0xFF1A1410)],
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),

              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(50),
                        blurRadius: 20,
                        spreadRadius: 5,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            color: bookBackground,
                          ),
                          child: kIsWeb
                              ? Center(
                                  child: ElevatedButton(
                                    onPressed: () => _launchURL(processedUrl),
                                    child: const Text('Open PDF in New Tab'),
                                  ),
                                )
                              : _isLocalFile && _localPath != null
                                  ? SfPdfViewer.file(
                                      File(_localPath!),
                                      controller: _pdfController,
                                      pageLayoutMode: PdfPageLayoutMode.continuous,
                                      enableDoubleTapZooming: true,
                                      onDocumentLoaded: (details) {
                                        setState(() {
                                          _totalPages = details.document.pages.count;
                                        });
                                      },
                                      onDocumentLoadFailed: (details) {
                                        _showSnackBar("Error loading PDF: ${details.description}");
                                      },
                                      onPageChanged: (details) {
                                        setState(() {
                                          _currentPage = details.newPageNumber;
                                        });
                                      },
                                    )
                                  : Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.auto_stories_rounded,
                                            size: 80,
                                            color: primaryPurple.withAlpha(60),
                                          ),
                                          const SizedBox(height: 32),
                                          const Text(
                                            "Downloading for better experience...",
                                            style: TextStyle(color: Colors.white70, fontSize: 16),
                                          ),
                                          const SizedBox(height: 24),
                                          SizedBox(
                                            width: 200,
                                            child: ValueListenableBuilder<double>(
                                              valueListenable: _downloadProgressNotifier,
                                              builder: (context, progress, child) {
                                                return Column(
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: LinearProgressIndicator(
                                                        value: progress > 0 ? progress : null,
                                                        backgroundColor: Colors.white10,
                                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                                                        minHeight: 8,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Text(
                                                      "${(progress * 100).toInt()}%",
                                                      style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                          const SizedBox(height: 32),
                                          if (!_isDownloading)
                                            ElevatedButton.icon(
                                              onPressed: _downloadFile,
                                              icon: const Icon(Icons.chrome_reader_mode_rounded),
                                              label: const Text("OPEN PDF"),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.amber,
                                                foregroundColor: Colors.black,
                                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                        ),
                        ),

                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 3,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.black.withAlpha(30),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 3,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerRight,
                                end: Alignment.centerLeft,
                                colors: [
                                  Colors.black.withAlpha(20),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3D3026),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(30),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chevron_left_rounded,
                      color: _currentPage > 1
                          ? Colors.amber[300]
                          : Colors.grey[600],
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: primaryPurple.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: primaryPurple.withAlpha(30),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bookmark_rounded,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _totalPages > 0
                                ? 'Page $_currentPage of $_totalPages'
                                : 'Scroll to read',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: _totalPages > 0 && _currentPage < _totalPages
                          ? Colors.amber[300]
                          : Colors.grey[600],
                      size: 28,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      color: bookBackground,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.book_outlined, color: Colors.brown[400], size: 80),
                const SizedBox(height: 24),
                Text(
                  'Unable to Open Book',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown[800],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'The book could not be loaded.\nPlease check your connection and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.brown[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PdfViewerScreen(
                          title: widget.title,
                          fileUrl: widget.fileUrl,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text(
                    'Try Again',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
