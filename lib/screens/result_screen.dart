import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/fatroucha_line.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);

    const int maxScore = 30;
    // ✅ FIXED: use provider.totalScore (the getter), not a local field
    final int totalScore = provider.totalScore;
    final double progress = (totalScore / maxScore).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text("Result")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "This round: ${provider.score} / 5",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "Total Discoveries: $totalScore / $maxScore",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Level: ${provider.level}",
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 30),
            FatrouchaLine(progress: progress, width: 300, height: 100),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // ✅ pop back to HomeScreen cleanly
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text("Back to Home"),
            ),
          ],
        ),
      ),
    );
  }
}
