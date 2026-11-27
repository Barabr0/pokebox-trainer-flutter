import 'package:flutter/material.dart';
import 'package:new_task/services/api_service.dart';
import 'package:new_task/store/store.dart';

import 'package:new_task/screens/auth_screen.dart';
import 'package:new_task/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await api.loadToken();
  runApp(const PokeboxApp());
}

class PokeboxApp extends StatefulWidget {
  const PokeboxApp({super.key});

  @override
  State<PokeboxApp> createState() => _PokeboxAppState();
}

class _PokeboxAppState extends State<PokeboxApp> {
  final _navigator = GlobalKey<NavigatorState>();
  bool _loggedIn = api.hasToken;

  @override
  void initState() {
    super.initState();
    api.onUnauthorized = _showLogin;
  }

  void _showLogin() {
    _navigator.currentState?.popUntil((route) => route.isFirst);
    store.clear();
    setState(() => _loggedIn = false);
  }

  // Catatan: logout di Laravel menghapus semua token akun (termasuk Postman)
  Future<void> _logout() async {
    try {
      await api.logout();
    } catch (_) {
      // Token lokal tetap dihapus walau server tidak terjangkau
    }
    if (mounted) _showLogin();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokebox Trainer',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigator,
      theme: ThemeData(
          useMaterial3: true, colorSchemeSeed: const Color(0xFF2A9D8F)),
      home: _loggedIn
          ? HomeScreen(onLogout: _logout)
          : AuthScreen(onLoggedIn: () => setState(() => _loggedIn = true)),
    );
  }
}
