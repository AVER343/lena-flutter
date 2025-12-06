import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fpdart/fpdart.dart';
import 'package:flutter_lena/core/utils/logger.dart';

class OllamaService {
  final String baseUrl;
  final http.Client _client;

  OllamaService({
    this.baseUrl = 'http://localhost:11434/api',
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// Generate a response from the LLM.
  ///
  /// [model] defaults to 'llama3'.
  Future<Either<Exception, String>> generateResponse({
    required String prompt,
    String model = 'llama3',
  }) async {
    try {
      final url = Uri.parse('$baseUrl/generate');
      final body = jsonEncode({
        'model': model,
        'prompt': prompt,
        'stream': false, // For simplicity in Phase 1, we disable streaming
      });

      AppLogger.debug('Calling Ollama API: $url. Model: $model');

      final response = await _client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final responseText = data['response'] as String;
        return Right(responseText);
      } else {
        AppLogger.error(
          'Ollama API Error: ${response.statusCode} - ${response.body}',
        );
        return Left(Exception('Ollama API Error: ${response.statusCode}'));
      }
    } catch (e, stack) {
      AppLogger.error('Failed to connect to Ollama', e, stack);
      return Left(Exception('Failed to connect to Ollama: $e'));
    }
  }
}
