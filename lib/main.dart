import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell_screen.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FonctionPubliqueApp());
}

class FonctionPubliqueApp extends StatelessWidget {
  const FonctionPubliqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShellScreen(),
    );
  }
}