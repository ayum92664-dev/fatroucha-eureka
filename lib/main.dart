import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'providers/quiz_provider.dart';
import 'screens/home_screen.dart';
import 'services/ai_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  print("✅ Loaded .env file");

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl == null || supabaseAnonKey == null) {
    print("❌ Supabase keys missing!");
    runApp(
      const ErrorApp(message: "Supabase keys missing. Check your .env file."),
    );
    return;
  }

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  print("✅ Supabase initialized");

  final apiKey = dotenv.env['API_KEY'];
  if (apiKey == null) {
    print("❌ AI API_KEY missing!");
    runApp(
      const ErrorApp(message: "AI API key missing. Check your .env file."),
    );
    return;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        // ✅ FIXED: removed provider.loadTotalScore() call here —
        // HomeScreen.initState() handles it, calling it twice caused a race condition
        return QuizProvider(aiService: AIService(apiKey));
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Fatroucha's Eureka",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class ErrorApp extends StatelessWidget {
  final String message;
  const ErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Error",
      home: Scaffold(
        appBar: AppBar(title: const Text("Configuration Error")),
        body: Center(
          child: Text(
            message,
            style: const TextStyle(fontSize: 18, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
