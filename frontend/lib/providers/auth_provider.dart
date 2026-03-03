import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  UserModel? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  /// Initialize: check for existing token on app start
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _storage.read(key: 'auth_token');
      final username = await _storage.read(key: 'username');
      final idStr = await _storage.read(key: 'user_id');
      final saldoStr = await _storage.read(key: 'saldo_uang');

      if (token != null && username != null && idStr != null) {
        // Try to verify token by calling profile endpoint
        final result = await _authService.getProfile(token);
        if (result['success'] == true) {
          final profileData = result['data'] as Map<String, dynamic>;
          _user = UserModel(
            id: profileData['id'],
            username: profileData['username'],
            saldoUang: profileData['saldo_uang'] ?? 10000,
            token: token,
          );
        } else {
          // Token expired or invalid, use cached data
          _user = UserModel(
            id: int.tryParse(idStr) ?? 0,
            username: username,
            saldoUang: int.tryParse(saldoStr ?? '10000') ?? 10000,
            token: token,
          );
        }
      }
    } catch (e) {
      // If offline, try to use cached credentials
      final token = await _storage.read(key: 'auth_token');
      final username = await _storage.read(key: 'username');
      final idStr = await _storage.read(key: 'user_id');
      final saldoStr = await _storage.read(key: 'saldo_uang');

      if (token != null && username != null && idStr != null) {
        _user = UserModel(
          id: int.tryParse(idStr) ?? 0,
          username: username,
          saldoUang: int.tryParse(saldoStr ?? '10000') ?? 10000,
          token: token,
        );
      }
    }

    _isLoading = false;
    _isInitialized = true;
    notifyListeners();
  }

  /// Register a new user
  Future<bool> register(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(username, password);

    if (result['success'] == true) {
      final data = result['data'] as Map<String, dynamic>;
      _user = UserModel.fromJson(data);

      // Save token and user info locally
      await _storage.write(key: 'auth_token', value: data['token']);
      await _storage.write(key: 'username', value: data['username']);
      await _storage.write(key: 'user_id', value: data['id'].toString());
      await _storage.write(
        key: 'saldo_uang',
        value: data['saldo_uang'].toString(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'] ?? 'Registrasi gagal.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login user
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(username, password);

    if (result['success'] == true) {
      final data = result['data'] as Map<String, dynamic>;
      _user = UserModel.fromJson(data);

      // Save token and user info locally
      await _storage.write(key: 'auth_token', value: data['token']);
      await _storage.write(key: 'username', value: data['username']);
      await _storage.write(key: 'user_id', value: data['id'].toString());
      await _storage.write(
        key: 'saldo_uang',
        value: data['saldo_uang'].toString(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'] ?? 'Login gagal.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _storage.deleteAll();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
