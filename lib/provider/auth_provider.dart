import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/user.dart';
import '../network/dio_client.dart';
import '../network/exceptions.dart';

class AuthProvider extends ChangeNotifier {
  final DioClient _client;
  bool _isLoading = false;
  String? _authenticatedUsername;

  AuthProvider(this._client) {
    _checkInitialSession();
  }

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _authenticatedUsername != null;
  String? get username => _authenticatedUsername;

  Future<void> _checkInitialSession() async {
    _authenticatedUsername = await _client.storageService.getUsername();
    notifyListeners();
  }

  Future<void> register(String username, String password) async {
    _setLoading(true);
    try {
      final user = User(username: username, password: password);
      await _client.dio.post('/api/auth/register', data: user.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login(String username, String password) async {
    _setLoading(true);
    try {
      final response = await _client.dio.post('/api/auth/login', data: {
        'username': username,
        'password': password,
      });

      print('RESPONSE DATA: ${response.data}');
      print('RESPONSE KEYS: ${response.data.keys}');

      final accessToken = response.data['accessToken'];
      print('ACCESS TOKEN: $accessToken');

      await _client.storageService.saveTokens(accessToken, '', username);
      _authenticatedUsername = username;
      notifyListeners();
    } on DioException catch (e) {
      throw _handleError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      final token = await _client.storageService.getAccessToken();
      if (token != null) {
        await _client.dio.post(
          '/api/auth/logout',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
      }
    } catch (_) {
    } finally {
      await _client.storageService.clearSession();
      _authenticatedUsername = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  dynamic _handleError(DioException e) {
    if (e.error is RateLimitException) return e.error;
    if (e.response != null) {
      return AuthException(e.response?.data?.toString() ?? 'Authentication error encountered.');
    }
    return Exception('Network failure connection timed out.');
  }
}