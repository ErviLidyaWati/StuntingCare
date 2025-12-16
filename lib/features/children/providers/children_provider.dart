import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../models/child_model.dart';

class ChildrenProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<ChildModel> _children = [];
  ChildModel? _selectedChild;
  bool _isLoading = false;
  String? _error;

  List<ChildModel> get children => _children;
  ChildModel? get selectedChild => _selectedChild;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchChildren() async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(ApiEndpoints.children);

      if (response.data['success']) {
        _children = (response.data['data'] as List)
            .map((json) => ChildModel.fromJson(json))
            .toList();

        if (_children.isNotEmpty && _selectedChild == null) {
          _selectedChild = _children.first;
        }
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<bool> addChild(Map<String, dynamic> childData) async {
    _setLoading(true);
    try {
      print('Sending child data: $childData'); // Debug log

      final response = await _apiClient.post(
        ApiEndpoints.children,
        data: childData,
      );

      print('Response: ${response.data}'); // Debug log

      if (response.data['success']) {
        final newChild = ChildModel.fromJson(response.data['data']);
        _children.add(newChild);
        _selectedChild = newChild;
        _setLoading(false);
        return true;
      } else {
        // Handle backend error message
        _setError(response.data['message'] ?? 'Gagal menambahkan data');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('Error adding child: $e'); // Debug log

      // Better error message handling
      String errorMessage = 'Gagal menambahkan data';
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
  Future<bool> updateChild(String childId, Map<String, dynamic> childData) async {
    _setLoading(true);
    try {
      final response = await _apiClient.put(
        ApiEndpoints.childDetail(childId),
        data: childData,
      );

      if (response.data['success']) {
        final updatedChild = ChildModel.fromJson(response.data['data']);
        final index = _children.indexWhere((c) => c.id == childId);
        if (index != -1) {
          _children[index] = updatedChild;
          if (_selectedChild?.id == childId) {
            _selectedChild = updatedChild;
          }
        }
        _setLoading(false);
        return true;
      }

      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteChild(String childId) async {
    _setLoading(true);
    try {
      final response = await _apiClient.delete(ApiEndpoints.childDetail(childId));

      if (response.data['success']) {
        _children.removeWhere((c) => c.id == childId);
        if (_selectedChild?.id == childId) {
          _selectedChild = _children.isNotEmpty ? _children.first : null;
        }
        _setLoading(false);
        return true;
      }

      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  void selectChild(ChildModel child) {
    _selectedChild = child;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }
}