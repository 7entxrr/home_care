import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user_message.dart';

class MessageApiService {
  Future<UserMessage> saveMessage({
    required String userId,
    required String content,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/messages'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'content': content}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to save message (${response.statusCode}): ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return UserMessage.fromJson(json['message'] as Map<String, dynamic>);
  }

  Future<List<UserMessage>> fetchMessages(String userId) async {
    final response = await http.get(
      Uri.parse('$apiBaseUrl/messages?user_id=$userId'),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load messages (${response.statusCode}): ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (json['messages'] as List<dynamic>?) ?? [];
    return list
        .map((e) => UserMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
