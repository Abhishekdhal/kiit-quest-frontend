import 'package:flutter/material.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/services/api_service.dart';

enum SubjectState { idle, loading, success, error }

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

  // Separate states for better UI stability
  SubjectState _subjectState = SubjectState.idle;
  SubjectState get subjectState => _subjectState;

  SubjectState _yearState = SubjectState.idle;
  SubjectState get yearState => _yearState;

  SubjectState _studyMaterialState = SubjectState.idle;
  SubjectState get studyMaterialState => _studyMaterialState;

  // For backward compatibility (legacy screens)
  SubjectState get state => _yearState == SubjectState.loading || _subjectState == SubjectState.loading || _studyMaterialState == SubjectState.loading 
      ? SubjectState.loading : SubjectState.idle;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  String _cleanSemester(String semester) {
    String cleaned = semester.replaceAll(RegExp(r'[^0-9]'), '');
    return cleaned.isEmpty ? semester : cleaned;
  }

  void clearYears() {
    _years = [];
    _fileUrl = '';
    _yearState = SubjectState.loading;
    notifyListeners();
  }

  void clearStudyMaterials() {
    _studyMaterials = [];
    _studyMaterialState = SubjectState.loading;
    notifyListeners();
  }

  void clearAll() {
    _subjects = [];
    _years = [];
    _studyMaterialSubjects = [];
    _studyMaterials = [];
    _fileUrl = '';
    _subjectState = SubjectState.idle;
    _yearState = SubjectState.idle;
    _studyMaterialState = SubjectState.idle;
    _errorMessage = '';
    notifyListeners();
  }

  Future<void> fetchSubjects({
    required String school,
    required String branch,
    required String semester,
    String? type,
  }) async {
    _subjectState = SubjectState.loading;
    _errorMessage = '';
    _subjects = [];
    notifyListeners();

    final cacheKey = 'subjects_${school}_${branch}_${semester}_$type';

    try {
      _subjects = await apiService.fetchSubjects(
        school: school.trim(),
        branch: branch.trim(),
        semester: _cleanSemester(semester),
        type: type,
      );
      await apiService.storeCache(cacheKey, _subjects.map((e) => e.toJson()).toList());
      _subjectState = SubjectState.success;
    } catch (e) {
      final cachedData = await apiService.getCache(cacheKey);
      if (cachedData != null && cachedData is List) {
        _subjects = cachedData.map((json) => Subject.fromJson(Map<String, dynamic>.from(json))).toList();
        _subjectState = SubjectState.success;
      } else {
        _subjectState = SubjectState.error;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    }
    notifyListeners();
  }

  Future<void> fetchYears(String subjectId, {String? type}) async {
    _yearState = SubjectState.loading;
    _errorMessage = '';
    _years = [];
    notifyListeners();

    final cacheKey = 'years_${subjectId}_$type';

    try {
      _years = await apiService.fetchYears(subjectId: subjectId, type: type);
      await apiService.storeCache(cacheKey, _years);
      _yearState = SubjectState.success;
    } catch (e) {
      final cachedData = await apiService.getCache(cacheKey);
      if (cachedData != null && cachedData is List) {
        _years = List<String>.from(cachedData);
        _yearState = SubjectState.success;
      } else {
        _yearState = SubjectState.error;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    }
    notifyListeners();
  }

  Future<void> fetchFileUrl(String subjectId, String year, String type) async {
    _errorMessage = '';
    _fileUrl = '';
    notifyListeners();

    final cacheKey = 'file_url_${subjectId}_${year}_$type';

    try {
      _fileUrl = await apiService.fetchFileUrl(
        subjectId: subjectId,
        year: year,
        type: type,
      );
      await apiService.storeCache(cacheKey, _fileUrl);
    } catch (e) {
      final cachedUrl = await apiService.getCache(cacheKey);
      if (cachedUrl != null && cachedUrl is String) {
        _fileUrl = cachedUrl;
      } else {
        _errorMessage = "Kindly download this paper first for offline access.";
      }
    }
    notifyListeners();
  }

  Future<String?> fetchFileUrlDirect(String subjectId, String year, String type) async {
    final cacheKey = 'file_url_${subjectId}_${year}_$type';
    try {
      final url = await apiService.fetchFileUrl(subjectId: subjectId, year: year, type: type);
      await apiService.storeCache(cacheKey, url);
      return url;
    } catch (e) {
      final cachedUrl = await apiService.getCache(cacheKey);
      return cachedUrl is String ? cachedUrl : null;
    }
  }

  Future<void> fetchStudyMaterialSubjects({
    required String school,
    required String branch,
    required String semester,
  }) async {
    _studyMaterialState = SubjectState.loading;
    _errorMessage = '';
    _studyMaterialSubjects = [];
    notifyListeners();

    final cacheKey = 'study_subjects_${school}_${branch}_$semester';

    try {
      _studyMaterialSubjects = await apiService.fetchStudyMaterialSubjects(
        school: school.trim(),
        branch: branch.trim(),
        semester: _cleanSemester(semester),
      );
      await apiService.storeCache(cacheKey, _studyMaterialSubjects.map((e) => e.toJson()).toList());
      _studyMaterialState = SubjectState.success;
    } catch (e) {
      final cachedData = await apiService.getCache(cacheKey);
      if (cachedData != null && cachedData is List) {
        _studyMaterialSubjects = cachedData.map((json) => Subject.fromJson(Map<String, dynamic>.from(json))).toList();
        _studyMaterialState = SubjectState.success;
      } else {
        _studyMaterialState = SubjectState.error;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    }
    notifyListeners();
  }

  Future<void> fetchStudyFiles(String subjectId) async {
    _studyMaterialState = SubjectState.loading;
    _errorMessage = '';
    _studyMaterials = [];
    notifyListeners();

    final cacheKey = 'study_files_$subjectId';

    try {
      _studyMaterials = await apiService.fetchStudyFiles(subjectId);
      await apiService.storeCache(cacheKey, _studyMaterials.map((e) => e.toJson()).toList());
      _studyMaterialState = SubjectState.success;
    } catch (e) {
      final cachedData = await apiService.getCache(cacheKey);
      if (cachedData != null && cachedData is List) {
        _studyMaterials = cachedData.map((json) => StudyMaterial.fromJson(Map<String, dynamic>.from(json))).toList();
        _studyMaterialState = SubjectState.success;
      } else {
        _studyMaterialState = SubjectState.error;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    }
    notifyListeners();
  }
}
