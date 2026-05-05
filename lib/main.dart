import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/reminder.dart';
import 'pages/home_page.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Permission.notification.request();

  Hive.registerAdapter(ReminderAdapter());
  await Hive.openBox<Reminder>('reminders2');

  // یک باکس جدا فقط برای تنظیمات تم
  await Hive.openBox('settings');

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Box settingsBox;
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    settingsBox = Hive.box('settings');
    isDarkMode = settingsBox.get('dark_mode', defaultValue: false);
  }

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
      settingsBox.put('dark_mode', isDarkMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFFF1E6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE26A2C),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFE26A2C),
          secondary: Color(0xFFF7A072),
        ),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF8C42),
          secondary: Color(0xFFFFBD73),
        ),
      ),

      home: HomePage(isDarkMode: isDarkMode, onToggleTheme: toggleTheme),
    );
  }
}
