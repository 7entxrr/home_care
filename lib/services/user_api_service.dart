import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/truecaller_profile.dart';

class UserApiService {
  Future<void> saveLogin(TruecallerProfile profile) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': profile.id,
        'name': profile.fullName,
        'phone_number': profile.phoneNumber,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to save login (${response.statusCode}): ${response.body}',
      );
    }
  }
}
