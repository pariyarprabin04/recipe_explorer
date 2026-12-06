import 'package:flutter/material.dart';

import '../config/app_info.dart';
import '../theme/app_theme.dart';

/// Personalization: shows the student's name, student ID and photo.
/// Edit the values in lib/config/app_info.dart.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.page),
        children: [
          // Profile card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 64,
                    backgroundColor: theme.colorScheme.primary.withValues(
                      alpha: 0.15,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo_receipe.png',
                        width: 128,
                        height: 128,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppInfo.studentName,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Student ID: ${AppInfo.studentId}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppInfo.course,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          // App information
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.restaurant_menu_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(AppInfo.appName),
                  subtitle: const Text(AppInfo.tagline),
                ),
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('Version'),
                  subtitle: const Text(AppInfo.version),
                ),
                ListTile(
                  leading: Icon(
                    Icons.cloud_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('Recipe data'),
                  subtitle: const Text('TheMealDB (themealdb.com)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
