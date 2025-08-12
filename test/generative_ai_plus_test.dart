import 'package:test/test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:generative_ai_plus/generative_ai_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Serialization Extensions', () {
    test('Part asMap and fromAsMap', () {
      final part = TextPart('hello');
      final map = part.asMap();
      final newPart = SerializablePart.fromAsMap(map);
      expect(newPart, isA<TextPart>());
      expect((newPart as TextPart).text, 'hello');
    });

    test('Part asJson and fromAsJson', () {
      final part = TextPart('hello');
      final jsonString = part.asJson();
      final newPart = SerializablePart.fromAsJson(jsonString);
      expect(newPart, isA<TextPart>());
      expect((newPart as TextPart).text, 'hello');
    });

    test('Content asMap and fromAsMap', () {
      final content = Content.text('hello');
      final map = content.asMap();
      final newContent = SerializableContentExtension.fromAsMap(map);
      expect(newContent.role, 'user');
      expect(newContent.parts.length, 1);
      expect(newContent.parts.first, isA<TextPart>());
      expect((newContent.parts.first as TextPart).text, 'hello');
    });

    test('Content asJson and fromAsJson', () {
      final content = Content.text('hello');
      final jsonString = content.asJson();
      final newContent = SerializableContentExtension.fromAsJson(jsonString);
      expect(newContent.role, 'user');
      expect(newContent.parts.length, 1);
      expect(newContent.parts.first, isA<TextPart>());
      expect((newContent.parts.first as TextPart).text, 'hello');
    });

    test('ChatSession asMap and fromAsMap', () {
      final model = GenerativeModel(model: 'gemini-pro', apiKey: 'test-api-key');
      final chatSession = model.startChat(history: [Content.text('hello')]);
      final map = chatSession.asMap();
      final newChatSession = SerializableChatSession.fromAsMap(model, map);
      expect(newChatSession.history.length, 1);
      expect(newChatSession.history.first.parts.first, isA<TextPart>());
      expect((newChatSession.history.first.parts.first as TextPart).text, 'hello');
    });

    test('ChatSession asJson and fromAsJson', () {
      final model = GenerativeModel(model: 'gemini-pro', apiKey: 'test-api-key');
      final chatSession = model.startChat(history: [Content.text('hello')]);
      final jsonString = chatSession.asJson();
      final newChatSession = SerializableChatSession.fromAsJson(model, jsonString);
      expect(newChatSession.history.length, 1);
      expect(newChatSession.history.first.parts.first, isA<TextPart>());
      expect((newChatSession.history.first.parts.first as TextPart).text, 'hello');
    });
  });

  group('Chat History Manager', () {
    late GenerativeAiManager manager;
    late GenerativeModel model;

    setUp(() {
      manager = GenerativeAiManager();
      model = GenerativeModel(model: 'gemini-pro', apiKey: 'test-api-key');
      SharedPreferences.setMockInitialValues({});
    });

    test('Save and get chat history', () async {
      final chatSession = model.startChat(history: [Content.text('hello')]);
      await manager.saveChatHistory('chat1', 'My First Chat', chatSession);

      final histories = await manager.getSavedChatHistories(model);
      expect(histories.length, 1);
      expect(histories.containsKey('chat1'), isTrue);

      final retrievedChat = await manager.getChatHistory(model, 'chat1');
      expect(retrievedChat, isNotNull);
      expect(retrievedChat!.session.history.length, 1);
    });

    test('Delete chat history', () async {
      final chatSession = model.startChat(history: [Content.text('hello')]);
      await manager.saveChatHistory('chat1', 'My First Chat', chatSession);

      await manager.deleteChatHistory('chat1');

      final histories = await manager.getSavedChatHistories(model);
      expect(histories.isEmpty, isTrue);
    });

    test('Rename chat history', () async {
      final chatSession = model.startChat(history: [Content.text('hello')]);
      await manager.saveChatHistory('chat1', 'My First Chat', chatSession);

      await manager.renameChatHistory('chat1', 'My Renamed Chat');

      final historyData = await manager.getChatHistory(model, 'chat1');
      expect(historyData, isNotNull);
      expect(historyData!.label, 'My Renamed Chat');
    });
  });
}