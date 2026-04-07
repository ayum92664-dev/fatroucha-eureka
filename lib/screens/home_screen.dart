import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import 'quiz_screen.dart';
import 'favorite_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoadingScore = true;

  @override
  void initState() {
    super.initState();
    // ✅ FIXED: only load here, not also in main.dart — pick one place
    // (main.dart call removed; see main.dart below)
    final provider = Provider.of<QuizProvider>(context, listen: false);
    provider.loadTotalScore().then((_) {
      if (mounted) setState(() => _isLoadingScore = false);
    });
  }

  Future<void> _startQuiz() async {
    final provider = Provider.of<QuizProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await provider.loadQuestions(5);
      if (!mounted) return;
      Navigator.pop(context); // close spinner
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const QuizScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // close spinner on error
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading questions: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Fatroucha's Eureka")),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isLoadingScore)
              const CircularProgressIndicator()
            else ...[
              Text(
                "Total Discoveries: ${provider.totalScore}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Level: ${provider.level}",
                style: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 20),
            ],
            ElevatedButton(
              onPressed: _startQuiz,
              child: const Text("Start Adventure"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoriteScreen()),
              ),
              child: const Text("Brain Gems ❤️"),
            ),
          ],
        ),
      ),
    );
  }
}
