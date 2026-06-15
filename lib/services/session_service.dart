import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/truecaller_profile.dart';

class SessionService {
  static const _loggedInKey = 'is_logged_in';
  static const _profileKey = 'user_profile';

  Future<void> saveSession(TruecallerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, true);
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<TruecallerProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_loggedInKey) != true) return null;

    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      return TruecallerProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final profile = await loadProfile();
    return profile != null;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
    await prefs.remove(_profileKey);
  }
}
