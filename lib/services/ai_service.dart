import 'dart:convert';

import 'package:http/http.dart' as http;

/// Sends the conversation to OpenRouter and reads the assistant's reply.
class AiService {
  AiService({
    http.Client? client,
  }) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _openRouterUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  /// Sends a question with optional context and validates the response.
  Future<String> sendMessage(
    String message, {
    List<Map<String, String>>? context,
  }) async {
    const apiKey = String.fromEnvironment('OPENROUTER_API_KEY');
    if (apiKey.isEmpty) {
      throw const AiException(
        'Add OPENROUTER_API_KEY using --dart-define, or configure your provider.',
      );
    }

    final messages = <Map<String, String>>[
      const {
        'role': 'system',
        'content':
            'You are a helpful, encouraging AI student assistant. Explain concepts clearly, give examples, and keep answers concise.'
      },
      ...?context,
      {'role': 'user', 'content': message},
    ];

    final response = await _client.post(
      Uri.parse(_openRouterUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'http://localhost',
        'X-Title': 'AI Student Assistant',
      },
      body: jsonEncode({
        'model': const String.fromEnvironment(
          'AI_MODEL',
          defaultValue: 'openrouter/free',
        ),
        'messages': messages,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode != 200) {
      throw AiException(
        'AI request failed (${response.statusCode}). ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw const AiException('The AI returned no response.');
    }

    final content =
        (choices.first['message'] as Map<String, dynamic>)['content'];
    final text = content?.toString().trim();
    if (text == null || text.isEmpty) {
      throw const AiException('The AI returned an empty response.');
    }
    return text;
  }
}

/// Describes an AI request failure that can be shown to the student.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}
