import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/truecaller_profile.dart';

// Must match com.truecaller.android.sdk.ClientId in AndroidManifest.xml.
const truecallerClientId = 'byn9zy2tvtaki_kbkabyqpvho5i_g9myxchrhvhkuau';

class TruecallerAuthService {
  static const _tokenUrl = 'https://oauth-account-noneu.truecaller.com/v1/token';
  static const _userInfoUrl =
      'https://oauth-account-noneu.truecaller.com/v1/userinfo';

  Future<TruecallerProfile> fetchProfile({
    required String authorizationCode,
    required String codeVerifier,
  }) async {
    final accessToken = await _fetchAccessToken(
      authorizationCode: authorizationCode,
      codeVerifier: codeVerifier,
    );
    return _fetchUserInfo(accessToken);
  }

  Future<String> _fetchAccessToken({
    required String authorizationCode,
    required String codeVerifier,
  }) async {
    final response = await http.post(
      Uri.parse(_tokenUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'grant_type': 'authorization_code',
        'client_id': truecallerClientId,
        'code': authorizationCode,
        'code_verifier': codeVerifier,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Could not get access token (${response.statusCode}): ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final accessToken = json['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Access token missing in Truecaller response.');
    }
    return accessToken;
  }

  Future<TruecallerProfile> _fetchUserInfo(String accessToken) async {
    final response = await http.get(
      Uri.parse(_userInfoUrl),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Could not get user profile (${response.statusCode}): ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return TruecallerProfile.fromJson(json);
  }
}
