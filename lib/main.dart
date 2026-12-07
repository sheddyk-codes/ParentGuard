import 'package:flutter/material.dart';

import 'screens/launcher_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const ParentGuardApp());

class ParentGuardApp extends StatelessWidget {
  const ParentGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParentGuard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const LauncherScreen(),
    );
  }
}
