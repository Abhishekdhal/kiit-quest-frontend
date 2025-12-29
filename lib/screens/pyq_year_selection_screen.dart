import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/providers/subject_provider.dart';
import 'package:kiit_quest/constants.dart';
import 'package:kiit_quest/screens/pdf_viewer_screen.dart' hide primaryPurple;

class PyqYearSelectionScreen extends StatefulWidget {
  final Subject subject;

  const PyqYearSelectionScreen({super.key, required this.subject});

  @override
  State<PyqYearSelectionScreen> createState() => _PyqYearSelectionScreenState();
}

class _PyqYearSelectionScreenState extends State<PyqYearSelectionScreen> {
  bool _isFetchingUrl = false;
  
  String _selectedType = 'Endsem'; 

  @override
  void initState() {
    super.initState();
    
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SubjectProvider>(context, listen: false)
          .fetchYears(widget.subject.id, type: _selectedType);
    });
  }

  
  void _onTypeChanged(SubjectProvider provider, String type) {
    if (_selectedType == type) return; 
    
    setState(() => _selectedType = type);
    
    
    provider.fetchYears(widget.subject.id, type: type);
  }

  Future<void> _openPdf(SubjectProvider provider, String year) async {
    setState(() => _isFetchingUrl = true);

    try {
      
      await provider.fetchFileUrl(widget.subject.id, year, _selectedType);

      if (!mounted) return;

      if (provider.fileUrl.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PdfViewerScreen(
              title: '${widget.subject.name} - $year ($_selectedType)',
              fileUrl: provider.fileUrl, 
            ),
          ),
        );
      } else {
        _showError(provider.errorMessage.isNotEmpty
            ? provider.errorMessage
            : '$_selectedType paper for $year not found.');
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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SubjectProvider>(context, listen: false);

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
              _buildFilterSection(provider),
              const Divider(height: 1),
              
              Expanded(
                child: Consumer<SubjectProvider>(
                  builder: (context, provider, child) {
                    if (provider.state == SubjectState.loading) {
                      return const Center(
                        child: CircularProgressIndicator(color: primaryPurple),
                      );
                    }

                    if (provider.state == SubjectState.error) {
                      return _buildErrorView(provider);
                    }

                    if (provider.years.isEmpty) {
                      return Center(
                        child: Text('No $_selectedType papers available for this subject.'),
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

  Widget _buildFilterSection(SubjectProvider provider) {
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
                  selectedColor: primaryPurple.withOpacity(0.2),
                  checkmarkColor: primaryPurple,
                  labelStyle: TextStyle(
                    color: _selectedType == type ? primaryPurple : Colors.black,
                    fontWeight: _selectedType == type ? FontWeight.bold : FontWeight.normal,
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
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: _isFetchingUrl ? null : () => _openPdf(provider, year),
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
            onPressed: () => provider.fetchYears(widget.subject.id, type: _selectedType),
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
                Text(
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

























    

    








































































              








































































































































































































































              

















































































































































