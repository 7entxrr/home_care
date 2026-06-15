import 'dart:async';

import 'package:flutter/material.dart';
import 'package:truecaller_sdk/truecaller_sdk.dart';
import 'package:uuid/uuid.dart';

import 'home.dart';
import 'services/session_service.dart';
import 'services/truecaller_auth_service.dart';
import 'services/user_api_service.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  StreamSubscription<TcSdkCallback>? _subscription;
  final _authService = TruecallerAuthService();
  final _userApiService = UserApiService();
  final _sessionService = SessionService();

  // Stored across the OAuth flow so we can validate the response and later
  // exchange the authorization code for an access token on the backend.
  String? _oAuthState;
  String? _codeVerifier;

  bool _loading = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    // Verify only users that have the Truecaller app installed.
    TcSdk.initializeSDK(sdkOption: TcSdkOptions.OPTION_VERIFY_ONLY_TC_USERS);
    _subscription = TcSdk.streamCallbackData.listen(_handleCallback);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _handleCallback(TcSdkCallback callback) {
    if (!mounted) return;
    switch (callback.result) {
      case TcSdkCallbackResult.success:
        final data = callback.tcOAuthData!;
        final stateMatches = data.state == _oAuthState;
        if (!stateMatches) {
          setState(() {
            _loading = false;
            _statusMessage = 'State mismatch — possible forgery, aborting.';
          });
          break;
        }
        if (_codeVerifier == null) {
          setState(() {
            _loading = false;
            _statusMessage = 'Login session expired. Please try again.';
          });
          break;
        }
        _fetchProfileAndOpenHome(data);
        break;
      case TcSdkCallbackResult.failure:
        setState(() {
          _loading = false;
          _statusMessage =
              'Login failed (${callback.error!.code}): ${callback.error!.message}';
        });
        break;
      default:
        setState(() {
          _loading = false;
          _statusMessage = 'Login could not be completed.';
        });
    }
  }

  Future<void> _fetchProfileAndOpenHome(TcOAuthData data) async {
    try {
      final profile = await _authService.fetchProfile(
        authorizationCode: data.authorizationCode,
        codeVerifier: _codeVerifier!,
      );

      // Persist name, id and phone number to the backend (PostgreSQL).
      String? saveError;
      try {
        await _userApiService.saveLogin(profile);
      } catch (error) {
        saveError = 'Logged in, but saving to server failed: $error';
      }

      // Keep user logged in on this device.
      await _sessionService.saveSession(profile);

      if (!mounted) return;
      setState(() {
        _loading = false;
        _statusMessage = saveError;
      });
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => Home(profile: profile),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _statusMessage = 'Could not load profile: $error';
      });
    }
  }

  Future<void> _loginWithTruecaller() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });

    final isUsable = await TcSdk.isOAuthFlowUsable;
    if (!isUsable) {
      setState(() {
        _loading = false;
        _statusMessage =
            'Truecaller is not available on this device. Please install/sign in to the Truecaller app.';
      });
      return;
    }

    _oAuthState = const Uuid().v4();
    TcSdk.setOAuthState(_oAuthState!);
    TcSdk.setOAuthScopes(['profile', 'phone', 'openid']);

    final codeVerifier = await TcSdk.generateRandomCodeVerifier;
    final codeChallenge = await TcSdk.generateCodeChallenge(codeVerifier!);
    if (codeChallenge == null) {
      setState(() {
        _loading = false;
        _statusMessage = 'This device does not support Truecaller login.';
      });
      return;
    }

    _codeVerifier = codeVerifier;
    TcSdk.setCodeChallenge(codeChallenge);
    TcSdk.getAuthorizationCode;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDark ? Icons.dark_mode : Icons.light_mode,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isDark ? 'Dark mode' : 'Light mode',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Welcome back',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Continue using your Truecaller account',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),
              FilledButton.icon(
                onPressed: _loading ? null : _loginWithTruecaller,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0086FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.verified_user),
                label: Text(
                  _loading ? 'Fetching your details…' : 'Continue with Truecaller',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 20),
                Text(
                  _statusMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
