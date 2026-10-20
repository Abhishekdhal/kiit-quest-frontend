import 'package:flutter/material.dart';
import 'package:kiit_quest/models.dart';
import 'package:kiit_quest/services/api_service.dart';

enum UserState { initial, loading, success, error }

class UserProvider with ChangeNotifier {
  final ApiService _apiService;
  UserState _state = UserState.initial;
  User? _user;
  String _errorMessage = '';

  UserProvider({required ApiService apiService}) : _apiService = apiService {
    _loadCachedUser();
  }

  Future<void> _loadCachedUser() async {
    final cachedData = await _apiService.getCachedUserProfile();
    if (cachedData != null) {
      _user = User.fromJson(cachedData);
      _state = UserState.success;
      notifyListeners();
    }
  }

  UserState get state => _state;
  User? get user => _user;
  String get errorMessage => _errorMessage;

  bool get isAdmin => _user?.role == 'admin';
  Future<void> loginUser(String email, String password) async {
    _state = UserState.loading;
    notifyListeners();
    try {
      final userData = await _apiService.loginUser(email, password);

      _user = User.fromJson(userData);
      await _apiService.storeUserProfile(userData);
      if (_user!.role != null) {
        await _apiService.storeRole(_user!.role!);
      }
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = UserState.error;
      notifyListeners();
    }
  }

  Future<void> loginWithGoogle(String idToken) async {
    _state = UserState.loading;
    notifyListeners();
    try {
      final userData = await _apiService.loginWithGoogle(idToken);
      _user = User.fromJson(userData);
      await _apiService.storeUserProfile(userData);
      if (_user!.role != null) {
        await _apiService.storeRole(_user!.role!);
      }
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = UserState.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> registerWithGoogle({
    required String name,
    required String email,
    required String idToken,
  }) async {
    _state = UserState.loading;
    notifyListeners();
    try {
      final userData = await _apiService.registerWithGoogle(
        name: name,
        email: email,
        idToken: idToken,
      );
      _user = User.fromJson(userData);
      await _apiService.storeUserProfile(userData);
      if (_user!.role != null) {
        await _apiService.storeRole(_user!.role!);
      }
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = UserState.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> requestPasswordReset(String email) async {
    _state = UserState.loading;
    notifyListeners();

    try {
      await _apiService.requestPasswordResetOTP(email);
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      _state = UserState.error;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    _state = UserState.loading;
    notifyListeners();

    try {
      await _apiService.resetPasswordWithOTP(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      _state = UserState.error;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchUser() async {
    _state = UserState.loading;
    notifyListeners();
    try {
      final userData = await _apiService.fetchUserProfile();
      final storedRole = await _apiService.getRole();
      if (storedRole != null) {
        userData['role'] = storedRole;
      }
      _user = User.fromJson(userData);
      await _apiService.storeUserProfile(userData);
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      if (_user != null) {
        _state = UserState.success;
      } else {
        _state = UserState.error;
        _errorMessage = e.toString();
      }
      notifyListeners();
    }
  }

  Future<void> updateUser({
    required String name,
    required String school,
    required String branch,
    required String semester,
  }) async {
    if (_user == null) return;

    final currentUser = _user!;
    _state = UserState.loading;
    notifyListeners();

    try {
      final updatedUser = User(
        id: currentUser.id,
        name: name,
        email: currentUser.email,
        school: school,
        branch: branch,
        semester: semester,
        phone: currentUser.phone,
        role: currentUser.role,
      );

      await _apiService.updateUserProfile(updatedUser);
      await _apiService.storeUserProfile(updatedUser.toJson());

      _user = updatedUser;
      _state = UserState.success;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = UserState.error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteUserAccount() async {
    _state = UserState.loading;
    notifyListeners();

    try {
      await _apiService.deleteUserProfile();
      await _apiService.deleteToken();
      await _apiService.deleteRole();

      _user = null;
      _state = UserState.initial;
      _errorMessage = '';

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = UserState.error;
      notifyListeners();
      rethrow;
    }
  }

  void logout() {
    _apiService.deleteToken();
    _apiService.deleteRole();
    _user = null;
    _state = UserState.initial;
    _errorMessage = '';
    notifyListeners();
  }
}
