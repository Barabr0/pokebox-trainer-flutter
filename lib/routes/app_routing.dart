import 'package:flutter/material.dart';

import '../models/model.dart';
import '../screens/explore_detail_screen.dart';
import '../screens/home_screen.dart';
import '../screens/item_form_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';

class AppRouting {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String exploreDetail = '/explore-detail';
  static const String itemForm = '/item-form';

  static final navigatorKey = GlobalKey<NavigatorState>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      register => const RegisterScreen(),
      main => const HomeScreen(),
      // Di web, refresh halaman menghilangkan argumen
      exploreDetail => args is Pokemon
          ? ExploreDetailScreen(pokemon: args)
          : const SplashScreen(),
      itemForm => args is ItemFormArgs
          ? ItemFormScreen(args: args)
          : const SplashScreen(),
      _ => const SplashScreen(),
    };
    return MaterialPageRoute<dynamic>(
        settings: settings, builder: (_) => page);
  }
}