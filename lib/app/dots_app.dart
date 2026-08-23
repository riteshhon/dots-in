import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class DotsApp extends StatelessWidget {
  const DotsApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'dots_in',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: home,
    );
  }
}
