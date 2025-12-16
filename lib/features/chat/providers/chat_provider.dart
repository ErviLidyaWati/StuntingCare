import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../models/chat_session_model.dart';
import '../models/chat_message_model.dart';

class ChatProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<ChatSessionModel> _sessions = [];
  List<ChatMessageModel> _messages = [];
  ChatSessionModel? _currentSession;
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;

  List<ChatSessionModel> get sessions => _sessions;
  List<ChatMessageModel> get messages => _messages;
  ChatSessionModel? get currentSession => _currentSession;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;

  Future<void> fetchSessions() async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(ApiEndpoints.chatSessions);

      if (response.data['success']) {
        _sessions = (response.data['data'] as List)
            .map((json) => ChatSessionModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<void> fetchMessages(String sessionId) async {
    _setLoading(true);
    try {
      final response = await _apiClient.get(ApiEndpoints.chatMessages(sessionId));

      if (response.data['success']) {
        _messages = (response.data['data'] as List)
            .map((json) => ChatMessageModel.fromJson(json))
            .toList();
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<bool> sendMessage(String message, {String? sessionId}) async {
    _isSending = true;
    notifyListeners();

    try {
      final response = await _apiClient.post(
        ApiEndpoints.sendMessage,
        data: {
          'message': message,
          if (sessionId != null) 'session_id': sessionId,
        },
      );

      if (response.data['success']) {
        final data = response.data['data'];

        // Add user message
        final userMessage = ChatMessageModel.fromJson(data['user_message']);
        _messages.add(userMessage);

        // Add assistant message
        final assistantMessage = ChatMessageModel.fromJson(data['assistant_message']);
        _messages.add(assistantMessage);

        // Update current session
        if (_currentSession == null) {
          final sessionId = data['session_id'];
          final sessionResponse = await _apiClient.get(ApiEndpoints.chatSession(sessionId));
          if (sessionResponse.data['success']) {
            _currentSession = ChatSessionModel.fromJson(sessionResponse.data['data']);
          }
        }

        _isSending = false;
        notifyListeners();
        return true;
      }

      _isSending = false;
      notifyListeners();
      return false;
    } catch (e) {
      _setError(e.toString());
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createSession() async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.chatSessions,
        data: {'title': 'New Conversation'},
      );

      if (response.data['success']) {
        _currentSession = ChatSessionModel.fromJson(response.data['data']);
        _messages = [];
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteSession(String sessionId) async {
    try {
      final response = await _apiClient.delete(ApiEndpoints.chatSession(sessionId));

      if (response.data['success']) {
        _sessions.removeWhere((s) => s.id == sessionId);
        if (_currentSession?.id == sessionId) {
          _currentSession = null;
          _messages = [];
        }
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  void setCurrentSession(ChatSessionModel session) {
    _currentSession = session;
    fetchMessages(session.id);
  }

  void clearCurrentSession() {
    _currentSession = null;
    _messages = [];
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