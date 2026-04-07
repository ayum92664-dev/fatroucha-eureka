import 'package:flutter/material.dart';

class FatrouchaLine extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double width;
  final double height;

  const FatrouchaLine({
    super.key,
    required this.progress,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    const double fatrouchaSize = 50;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // Line
          Positioned.fill(
            child: Image.asset('assets/images/line.png', fit: BoxFit.fill),
          ),
          // Fatroucha character
          Positioned(
            left: (width - fatrouchaSize) * progress,
            top: (height / 2) - (fatrouchaSize / 2),
            child: Image.asset(
              'assets/images/fatroucha.png',
              width: fatrouchaSize,
              height: fatrouchaSize,
            ),
          ),
        ],
      ),
    );
  }
}
