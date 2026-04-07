import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import 'result_screen.dart';

class RevealScreen extends StatefulWidget {
  final String scientistName;
  final String scientistField;
  final String quote;
  final String funFact;
  final String joke;
  final String emoji;

  const RevealScreen({
    super.key,
    required this.scientistName,
    required this.scientistField,
    required this.quote,
    required this.funFact,
    required this.joke,
    required this.emoji,
  });

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen>
    with TickerProviderStateMixin {
  late AnimationController _avatarController;
  late AnimationController _cardsController;
  late Animation<double> _avatarAnim;
  late Animation<double> _cardsAnim;

  @override
  void initState() {
    super.initState();

    _avatarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _avatarAnim = CurvedAnimation(
      parent: _avatarController,
      curve: Curves.easeOutBack,
    );
    _cardsAnim = CurvedAnimation(
      parent: _cardsController,
      curve: Curves.easeOut,
    );

    // stagger: avatar first, then cards
    _avatarController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _cardsController.forward();
    });
  }

  @override
  void dispose() {
    _avatarController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFF5F4F0),
        elevation: 0,
        title: const Text(
          "The mystery is solved!",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1a1a1a),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // ── Scientist avatar with pop animation ──
            ScaleTransition(
              scale: _avatarAnim,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFAEEDA),
                  border: Border.all(color: const Color(0xFFBA7517), width: 3),
                ),
                child: Center(
                  child: Text(
                    widget.emoji,
                    style: const TextStyle(fontSize: 50),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Name ──
            FadeTransition(
              opacity: _avatarAnim,
              child: Text(
                widget.scientistName,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1a1a1a),
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 4),

            // ── Field ──
            FadeTransition(
              opacity: _avatarAnim,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEDFE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.scientistField,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF3C3489),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Quote card ──
            FadeTransition(
              opacity: _cardsAnim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.15),
                  end: Offset.zero,
                ).animate(_cardsAnim),
                child: _QuoteCard(quote: widget.quote),
              ),
            ),

            const SizedBox(height: 12),

            // ── Fun fact card ──
            FadeTransition(
              opacity: _cardsAnim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.2),
                  end: Offset.zero,
                ).animate(_cardsAnim),
                child: _InfoCard(
                  label: "Fun fact",
                  text: widget.funFact,
                  bgColor: const Color(0xFFFAEEDA),
                  borderColor: const Color(0xFFFAC775),
                  labelColor: const Color(0xFFBA7517),
                  textColor: const Color(0xFF633806),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Joke card ──
            FadeTransition(
              opacity: _cardsAnim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(_cardsAnim),
                child: _InfoCard(
                  label: "The scientist's joke",
                  text: widget.joke,
                  bgColor: const Color(0xFFE1F5EE),
                  borderColor: const Color(0xFF9FE1CB),
                  labelColor: const Color(0xFF1D9E75),
                  textColor: const Color(0xFF085041),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── See results button ──
            FadeTransition(
              opacity: _cardsAnim,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const ResultScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3C3489),
                    foregroundColor: const Color(0xFFEEEDFE),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "See Your Results →",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Quote card widget ──
class _QuoteCard extends StatelessWidget {
  final String quote;
  const _QuoteCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x1F000000)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "\u201C",
            style: TextStyle(
              fontSize: 48,
              color: Color(0xFFCECBF6),
              height: 0.8,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            quote,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF1a1a1a),
              fontStyle: FontStyle.italic,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reusable info card ──
class _InfoCard extends StatelessWidget {
  final String label;
  final String text;
  final Color bgColor;
  final Color borderColor;
  final Color labelColor;
  final Color textColor;

  const _InfoCard({
    required this.label,
    required this.text,
    required this.bgColor,
    required this.borderColor,
    required this.labelColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: labelColor,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(fontSize: 13, color: textColor, height: 1.55),
          ),
        ],
      ),
    );
  }
}
