import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/local_app_store.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(FindItApp(store: LocalAppStore()));
}

class FindItApp extends StatelessWidget {
  const FindItApp({required this.store, super.key});

  final LocalAppStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FindIT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(store: store),
    );
  }
}
