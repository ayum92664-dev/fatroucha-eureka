import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';

class ScoreLineWidget extends StatelessWidget {
  final double lineWidth;
  final double lineHeight;

  const ScoreLineWidget({
    super.key,
    this.lineWidth = 300,
    this.lineHeight = 10,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);

    // Max score
    const maxScore = 30;

    // Calculate position
    double position =
        (provider.totalScore / maxScore) * lineWidth; // pixels along line
    if (position > lineWidth) position = lineWidth;

    return Column(
      children: [
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Line
            Container(
              width: lineWidth,
              height: lineHeight,
              color: Colors.grey[300],
            ),

            // Fatroucha
            Positioned(
              left: position - 16, // half width of image for centering
              child: Image.asset(
                'assets/images/fatroucha.png',
                width: 32,
                height: 32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Level: ${provider.level}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
      ],
    );
  }
}
