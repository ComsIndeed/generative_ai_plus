
import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'serialization_extensions.dart';

class GenerativeAiManager {
  static final GenerativeAiManager _instance = GenerativeAiManager._internal();
  factory GenerativeAiManager() => _instance;
  GenerativeAiManager._internal();

  static const String _chatHistoriesKey = 'chat_histories';

  Future<void> saveChatHistory(String id, String? label, ChatSession chatSession) async {
    final prefs = await SharedPreferences.getInstance();
    final histories = await _getSavedHistories();
    histories[id] = {
      'label': label,
      'history': chatSession.asMap(),
    };
    await prefs.setString(_chatHistoriesKey, jsonEncode(histories));
  }

  Future<Map<String, dynamic>> _getSavedHistories() async {
    final prefs = await SharedPreferences.getInstance();
    final historiesJson = prefs.getString(_chatHistoriesKey);
    if (historiesJson != null) {
      return jsonDecode(historiesJson);
    }
    return {};
  }

  Future<Map<String, ({ChatSession session, String? label})>> getSavedChatHistories(GenerativeModel model) async {
    final histories = await _getSavedHistories();
    return histories.map((id, data) {
      return MapEntry(
        id,
        (session: SerializableChatSession.fromAsMap(model, data['history']), label: data['label'] as String?),
      );
    });
  }

  Future<({ChatSession session, String? label})?> getChatHistory(GenerativeModel model, String id) async {
    final histories = await _getSavedHistories();
    final historyData = histories[id];
    if (historyData != null) {
      return (session: SerializableChatSession.fromAsMap(model, historyData['history']), label: historyData['label'] as String?);
    }
    return null;
  }

  Future<void> deleteChatHistory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final histories = await _getSavedHistories();
    histories.remove(id);
    await prefs.setString(_chatHistoriesKey, jsonEncode(histories));
  }

  Future<void> renameChatHistory(String id, String newLabel) async {
    final prefs = await SharedPreferences.getInstance();
    final histories = await _getSavedHistories();
    if (histories.containsKey(id)) {
      histories[id]['label'] = newLabel;
      await prefs.setString(_chatHistoriesKey, jsonEncode(histories));
    }
  }
}
