import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'services/pomodoro_alert_service.dart';
import 'services/task_reminder_service.dart';
import 'providers/task_provider.dart';
import 'providers/subject_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/finance_provider.dart';
import 'providers/note_provider.dart';
import 'screens/main_screen.dart';
import 'utils/app_theme.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize offline local storage
  final storageService = StorageService();
  await storageService.init();

  // Initialize Pomodoro audio and local notification service
  await PomodoroAlertService.instance.init();

  // Initialize task deadline reminders
  await TaskReminderService.instance.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(storageService),
        ),
        ChangeNotifierProvider<SubjectProvider>(
          create: (_) => SubjectProvider(storageService),
        ),
        ChangeNotifierProvider<TaskProvider>(
          create: (_) => TaskProvider(storageService),
        ),
        ChangeNotifierProvider<FinanceProvider>(
          create: (_) => FinanceProvider(storageService),
        ),
        ChangeNotifierProvider<NoteProvider>(
          create: (_) => NoteProvider(storageService),
        ),
      ],
      child: const TaskApp(),
    ),
  );
}

class TaskApp extends StatelessWidget {
  const TaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final overlayStyle =
        AppTheme.systemOverlayStyle(settingsProvider.isDarkMode);
    SystemChrome.setSystemUIOverlayStyle(overlayStyle);

    return MaterialApp(
      title: 'TaskApp',
      navigatorKey: TaskReminderService.navigatorKey,
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settingsProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const MainScreen(),
    );
  }
}
