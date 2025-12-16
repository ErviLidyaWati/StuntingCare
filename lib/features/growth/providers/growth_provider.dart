import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../models/growth_entry_model.dart';

class GrowthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<GrowthEntryModel> _entries = [];
  GrowthEntryModel? _selectedEntry;
  Map<String, dynamic>? _chartData;
  bool _isLoading = false;
  String? _error;

  List<GrowthEntryModel> get entries => _entries;
  GrowthEntryModel? get selectedEntry => _selectedEntry;
  Map<String, dynamic>? get chartData => _chartData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchHistory(String childId) async {
    _setLoading(true);
    try {
      print('Fetching growth history for child: $childId'); // Debug log

      final response = await _apiClient.get(ApiEndpoints.growthHistory(childId));

      print('Growth history response: ${response.data}'); // Debug log

      if (response.data['success']) {
        _entries = (response.data['data'] as List)
            .map((json) => GrowthEntryModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      print('Error fetching growth history: $e'); // Debug log
      _setError('Gagal memuat riwayat pertumbuhan');
      _setLoading(false);
    }
  }

  Future<void> fetchChartData(String childId) async {
    try {
      final response = await _apiClient.get(ApiEndpoints.growthChart(childId));

      if (response.data['success']) {
        _chartData = response.data['data'];
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching chart data: $e'); // Debug log
      _setError('Gagal memuat data grafik');
    }
  }

  Future<bool> addEntry(Map<String, dynamic> entryData) async {
    _setLoading(true);
    try {
      print('Sending growth entry data: $entryData'); // Debug log

      final response = await _apiClient.post(
        ApiEndpoints.growth,
        data: entryData,
      );

      print('Growth entry response: ${response.data}'); // Debug log

      if (response.data['success']) {
        final newEntry = GrowthEntryModel.fromJson(response.data['data']);
        _entries.insert(0, newEntry);
        _selectedEntry = newEntry;
        _setLoading(false);
        return true;
      } else {
        _setError(response.data['message'] ?? 'Gagal menambahkan data pertumbuhan');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('Error adding growth entry: $e'); // Debug log

      String errorMessage = 'Gagal menambahkan data pertumbuhan';
      if (e.toString().contains('SocketException')) {
        errorMessage = 'Tidak dapat terhubung ke server';
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Koneksi timeout';
      } else if (e.toString().contains('FormatException')) {
        errorMessage = 'Format data tidak valid';
      }

      _setError(errorMessage);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateEntry(String entryId, Map<String, dynamic> entryData) async {
    _setLoading(true);
    try {
      final response = await _apiClient.put(
        ApiEndpoints.growthDetail(entryId),
        data: entryData,
      );

      if (response.data['success']) {
        final updatedEntry = GrowthEntryModel.fromJson(response.data['data']);
        final index = _entries.indexWhere((e) => e.id == entryId);
        if (index != -1) {
          _entries[index] = updatedEntry;
        }
        _setLoading(false);
        return true;
      }

      _setLoading(false);
      return false;
    } catch (e) {
      print('Error updating growth entry: $e'); // Debug log
      _setError('Gagal memperbarui data pertumbuhan');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteEntry(String entryId) async {
    _setLoading(true);
    try {
      final response = await _apiClient.delete(ApiEndpoints.growthDetail(entryId));

      if (response.data['success']) {
        _entries.removeWhere((e) => e.id == entryId);
        _setLoading(false);
        return true;
      }

      _setLoading(false);
      return false;
    } catch (e) {
      print('Error deleting growth entry: $e'); // Debug log
      _setError('Gagal menghapus data pertumbuhan');
      _setLoading(false);
      return false;
    }
  }

  void selectEntry(GrowthEntryModel entry) {
    _selectedEntry = entry;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null; // Clear error when starting new operation
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }
}