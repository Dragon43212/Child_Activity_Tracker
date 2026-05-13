import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  runApp(const ChildActivityTrackerApp());
}

class ChildActivityTrackerApp extends StatelessWidget {
  const ChildActivityTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Child Activity Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.white,
      ),
      // 🔥 Додаємо локалізацію
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('uk'), // 🇺🇦 Українська
        Locale('en'), // 🇬🇧 Англійська (опціонально)
      ],
      locale: const Locale('uk'), // Встановлюємо українську як основну
      home: const HomeScreen(),
    );
  }
}
