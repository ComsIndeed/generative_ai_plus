import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

extension SerializablePart on Part {
  Map<String, dynamic> asMap() {
    if (this is TextPart) {
      return {'type': 'text', 'text': (this as TextPart).text};
    } else if (this is InlineDataPart) {
      return {
        'type': 'inlineData',
        'mimeType': (this as InlineDataPart).mimeType,
        'data': base64Encode((this as InlineDataPart).bytes),
      };
    } else if (this is FunctionCall) {
      return {
        'type': 'functionCall',
        'name': (this as FunctionCall).name,
        'args': (this as FunctionCall).args,
      };
    } else if (this is FunctionResponse) {
      return {
        'type': 'functionResponse',
        'name': (this as FunctionResponse).name,
        'response': (this as FunctionResponse).response,
      };
    } else if (this is FileData) {
      return {
        'type': 'fileData',
        'mimeType': (this as FileData).mimeType,
        'fileUri': (this as FileData).fileUri,
      };
    } else if (this is ExecutableCode) {
      return {
        'type': 'executableCode',
        'language': (this as ExecutableCode).language.toString(),
        'code': (this as ExecutableCode).code,
      };
    } else if (this is CodeExecutionResult) {
      return {
        'type': 'codeExecutionResult',
        'outcome': (this as CodeExecutionResult).outcome.toString(),
        'output': (this as CodeExecutionResult).output,
      };
    }
    throw Exception('Unknown part type');
  }

  static Part fromAsMap(Map<String, dynamic> map) {
    switch (map['type']) {
      case 'text':
        return TextPart(map['text']);
      case 'inlineData':
        return InlineDataPart(map['mimeType'], base64Decode(map['data']));
      case 'functionCall':
        return FunctionCall(map['name'], map['args']);
      case 'functionResponse':
        return FunctionResponse(map['name'], map['response']);
      case 'fileData':
        return FileData(map['mimeType'], map['fileUri']);
      case 'executableCode':
        return ExecutableCode(Language.values.firstWhere((e) => e.toString() == map['language']), map['code']);
      case 'codeExecutionResult':
        return CodeExecutionResult(Outcome.values.firstWhere((e) => e.toString() == map['outcome']), map['output']);
      default:
        if (map.containsKey('text')) {
          return TextPart(map['text']);
        }
        throw Exception('Unknown part type');
    }
  }

  String asJson() => jsonEncode(asMap());
  static Part fromAsJson(String json) => fromAsMap(jsonDecode(json));
}

extension SerializableContentExtension on Content {
  Map<String, dynamic> asMap() {
    return {
      'role': role,
      'parts': parts.map((p) => p.asMap()).toList(),
    };
  }

  static Content fromAsMap(Map<String, dynamic> map) {
    return Content(
      map['role'],
      (map['parts'] as List<dynamic>)
          .map((p) => SerializablePart.fromAsMap(p as Map<String, dynamic>))
          .toList(),
    );
  }

  String asJson() => jsonEncode(asMap());
  static Content fromAsJson(String json) => fromAsMap(jsonDecode(json));
}

extension SerializableChatSession on ChatSession {
  Map<String, dynamic> asMap() {
    return {
      'history': history.map((c) => c.asMap()).toList(),
    };
  }

  static ChatSession fromAsMap(GenerativeModel model, Map<String, dynamic> map) {
    final history = (map['history'] as List<dynamic>)
        .map((c) => SerializableContentExtension.fromAsMap(c as Map<String, dynamic>))
        .toList();
    return model.startChat(history: history);
  }

  String asJson() => jsonEncode(asMap());
  static ChatSession fromAsJson(GenerativeModel model, String json) =>
      fromAsMap(model, jsonDecode(json));
}