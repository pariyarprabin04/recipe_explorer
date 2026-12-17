import 'package:flutter/material.dart';

import 'config/app_info.dart';
import 'screens/loading.dart';
import 'screens/main_shell.dart';
import 'services/favorites_storage.dart';
import 'services/settings_storage.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLoading = true;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    bool isDark = false;
    try {
      isDark = await SettingsStorage.loadDarkMode();
    } on Exception catch (error) {
      debugPrint('Unable to load theme settings: $error');
    }

    if (!mounted) return;
    setState(() => _isDarkMode = isDark);

    try {
      await FavoritesStorage.instance.load();
    } on Exception catch (error) {
      debugPrint('Unable to load favorite recipes: $error');
    }
  }

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    SettingsStorage.saveDarkMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _isLoading
          ? Loading(onFinished: () => setState(() => _isLoading = false))
          : MainShell(isDarkMode: _isDarkMode, onToggleTheme: _toggleTheme),
    );
  }
}
