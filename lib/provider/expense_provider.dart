import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../network/dio_client.dart';
import '../models/expense_summary_dto.dart';  // ← add this
class ExpenseProvider extends ChangeNotifier {
  final DioClient _client;
  List<dynamic> _expenses = [];
  dynamic _summary;
  bool _isLoading = false;

  ExpenseProvider(this._client);

  List<dynamic> get expenses => _expenses;
  dynamic get summary => _summary;
  bool get isLoading => _isLoading;

  // GET: /api/expenses
  Future<void> fetchExpenses() async {
    _isLoading = true;
    try {
      final response = await _client.dio.get('/api/expenses');
      _expenses = response.data;
      notifyListeners();
    } finally {
      _isLoading = false;
    }
  }

  // GET: /api/expenses/summary
// GET: /api/expenses/summary
Future<void> fetchSummary() async {
  try {
    final response = await _client.dio.get('/api/expenses/summary');
    _summary = ExpenseSummaryDTO.fromJson(response.data);  // ← parse it!
    notifyListeners();
  } on DioException catch (e) {
    debugPrint('Summary error: ${e.response?.data}');
  }
}

  // POST: /api/expenses
  Future<void> addExpense(Map<String, dynamic> expenseData) async {
    try {
      await _client.dio.post('/api/expenses', data: expenseData);
      await fetchExpenses(); // Refresh list automatically
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? 'Failed to save expense');
    }
  }

  // PUT: /api/expenses/{id}
  Future<void> updateExpense(int id, Map<String, dynamic> updatedData) async {
    try {
      await _client.dio.put('/api/expenses/$id', data: updatedData);
      await fetchExpenses();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? 'Failed to update expense');
    }
  }

  // DELETE: /api/expenses/{id}
  Future<void> deleteExpense(int id) async {
    try {
      await _client.dio.delete('/api/expenses/$id');
      await fetchExpenses();
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? 'Failed to delete expense');
    }
  }
}