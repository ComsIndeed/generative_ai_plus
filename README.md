# generative_ai_plus

A Dart package that provides extensions and utilities for the `google_generative_ai` package.

## Features

- Serialize and deserialize `Part`, `Content`, and `ChatSession` objects.
- Persist and retrieve chat histories using `shared_preferences`.

## Getting started

Install the package:

'''dart
dart pub add generative_ai_plus
'''

## Usage

### Serialization and Deserialization

```dart
import 'package:generative_ai_plus/generative_ai_plus.dart';

// Serialize a ChatSession
final chatSession = model.startChat();
final json = chatSession.toJson();

// Deserialize a ChatSession
final newChatSession = SerializableChatSession.fromJson(model, json);
```

### Chat History Management

```dart
import 'package:generative_ai_plus/generative_ai_plus.dart';

// Get the singleton instance
final manager = GenerativeAiManager();

// Save a chat history
await manager.saveChatHistory('chat1', 'My First Chat', chatSession);

// Get all saved chat histories
final histories = await manager.getSavedChatHistories(model);

// Get a specific chat history
final chat = await manager.getChatHistory(model, 'chat1');

// Delete a chat history
await manager.deleteChatHistory('chat1');
```