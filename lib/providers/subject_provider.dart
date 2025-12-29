import 'package:flutter/material.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/services/api_service.dart';

enum SubjectState {
  idle,
  loading,
  success,
  error,
}

class SubjectProvider extends ChangeNotifier {
  final ApiService apiService;

  SubjectProvider({required this.apiService});

  
  List<Subject> _subjects = [];
  List<Subject> get subjects => _subjects;

  List<String> _years = [];
  List<String> get years => _years;

  
  List<Subject> _studyMaterialSubjects = [];
  List<Subject> get studyMaterialSubjects => _studyMaterialSubjects;

  List<StudyMaterial> _studyMaterials = [];
  List<StudyMaterial> get studyMaterials => _studyMaterials;

  String _fileUrl = '';
  String get fileUrl => _fileUrl;

  SubjectState _state = SubjectState.idle;
  SubjectState get state => _state;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  String _cleanSemester(String semester) {
    String cleaned = semester.replaceAll(RegExp(r'[^0-9]'), '');
    return cleaned.isEmpty ? semester : cleaned;
  }

  
  Future<void> fetchSubjects({
    required String school,
    required String branch,
    required String semester,
  }) async {
    _state = SubjectState.loading;
    _errorMessage = '';
    _subjects = [];
    notifyListeners();

    try {
      _subjects = await apiService.fetchSubjects(
        school: school.trim(),
        branch: branch.trim(),
        semester: _cleanSemester(semester), 
      );
      _state = SubjectState.success;
    } catch (e) {
      _state = SubjectState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  
  Future<void> fetchYears(String subjectId, {String? type}) async {
    _state = SubjectState.loading;
    _errorMessage = '';
    _years = []; 
    notifyListeners();

    try {
      _years = await apiService.fetchYears(
        subjectId: subjectId,
        type: type,
      );
      _state = SubjectState.success;
    } catch (e) {
      _state = SubjectState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  
  Future<void> fetchFileUrl(String subjectId, String year, String type) async {
    _errorMessage = '';
    _fileUrl = ''; 
    
    try {
      _fileUrl = await apiService.fetchFileUrl(
        subjectId: subjectId, 
        year: year, 
        type: type,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  
  
  Future<void> fetchStudyMaterialSubjects({
    required String school,
    required String branch,
    required String semester,
  }) async {
    _state = SubjectState.loading;
    _errorMessage = '';
    _studyMaterialSubjects = [];
    notifyListeners();

    try {
      _studyMaterialSubjects = await apiService.fetchStudyMaterialSubjects(
        school: school.trim(),
        branch: branch.trim(),
        semester: _cleanSemester(semester),
      );
      _state = SubjectState.success;
    } catch (e) {
      _state = SubjectState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  
  
  Future<void> fetchStudyFiles(String subjectId) async {
    _state = SubjectState.loading;
    _errorMessage = '';
    _studyMaterials = [];
    notifyListeners();

    try {
      _studyMaterials = await apiService.fetchStudyFiles(subjectId);
      _state = SubjectState.success;
    } catch (e) {
      _state = SubjectState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }
}



























































































    







































































































    
































































































    












