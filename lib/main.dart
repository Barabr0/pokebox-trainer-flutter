import 'package:flutter/material.dart';

import 'routes/app_routing.dart';
import 'services/api_service.dart';
import 'services/collection_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  api.onUnauthorized = () {
    collection.clear();
    AppRouting.navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRouting.login, (_) => false);
  };
  runApp(const PokeboxApp());
}

class PokeboxApp extends StatelessWidget {
  const PokeboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trainer Box',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true, colorSchemeSeed: const Color(0xFF2A9D8F)),
      navigatorKey: AppRouting.navigatorKey,
      initialRoute: AppRouting.splash,
      onGenerateRoute: AppRouting.onGenerateRoute,
    );
  }
}
