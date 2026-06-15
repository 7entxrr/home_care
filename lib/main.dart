import 'package:flutter/material.dart';
import 'package:home_care/home.dart';
import 'package:home_care/login.dart';
import 'package:home_care/services/session_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Home Care',
      theme: ThemeData(brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const StartupGate(),
    );
  }
}

class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  Widget? _screen;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final profile = await SessionService().loadProfile();
    if (!mounted) return;

    setState(() {
      _screen = profile != null
          ? Home(profile: profile)
          : const Login();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _screen ??
        const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
  }
}
