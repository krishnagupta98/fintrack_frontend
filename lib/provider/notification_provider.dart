import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../network/dio_client.dart';

class NotificationProvider extends ChangeNotifier {
  final DioClient _client;
  bool _isLoading = false;
  List<dynamic> _notifications = [];

  NotificationProvider(this._client);

  bool get isLoading => _isLoading;
  List<dynamic> get notifications => _notifications;

  Future<void> fetchNotifications() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _client.dio.get('/api/v1/notification/history');
      _notifications = response.data;
    } on DioException catch (e) {
      debugPrint("Error fetching notifications: ${e.response?.data ?? e.message}");
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendNotification(String userId, String message) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _client.dio.post(
        '/api/v1/notification/send',
        data: {'userId': userId, 'message': message},
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? 'Failed to process notification');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}