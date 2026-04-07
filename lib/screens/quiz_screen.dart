import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../services/supabase_service.dart';
import '../services/ai_service.dart';
import 'reveal_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  final SupabaseService supabaseService = SupabaseService();
  bool isFav = false;
  int stars = 0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkIfFavorite());
  }

  Future<void> _checkIfFavorite() async {
    final provider = Provider.of<QuizProvider>(context, listen: false);
    if (provider.questions.isEmpty || provider.isFinished) return;
    final alreadyFav = await supabaseService.isFavorite(
      provider.currentQuestion.question,
    );
    if (mounted) setState(() => isFav = alreadyFav);
  }

  Future<void> _toggleFavorite() async {
    final provider = Provider.of<QuizProvider>(context, listen: false);
    if (provider.questions.isEmpty || provider.isFinished) return;
    final question = provider.currentQuestion;
    final nowFav = await supabaseService.toggleFavorite(
      question: question.question,
      options: question.options,
      correctIndex: question.correctIndex,
    );
    if (mounted) setState(() => isFav = nowFav);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowFav ? "Saved to Brain Gems ❤️" : "Removed from favorites 💔",
        ),
      ),
    );
  }

  void _answerQuestion(int selectedIndex) {
    final provider = Provider.of<QuizProvider>(context, listen: false);
    final bool correct = provider.currentQuestion.correctIndex == selectedIndex;

    if (correct) {
      _controller.forward(from: 0).then((_) {
        if (mounted)
          setState(() {
            if (stars < 5) stars += 1;
          });
      });
    }

    provider.answer(selectedIndex);

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted && !provider.isFinished) _checkIfFavorite();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);

    // ✅ CHANGED: navigate to RevealScreen instead of ResultScreen
    if (provider.isFinished) {
      final aiService = Provider.of<QuizProvider>(
        context,
        listen: false,
      ).aiService;

      return RevealScreen(
        scientistName: aiService.lastScientistName,
        scientistField: aiService.lastScientistField,
        emoji: aiService.lastEmoji,
        quote: aiService.lastQuote,
        funFact: aiService.lastFunFact,
        joke: aiService.lastJoke,
      );
    }

    final question = provider.currentQuestion;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fatroucha's Eureka"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: Text(
                "Score: ${provider.score}",
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ScaleTransition(
                          scale: index == stars
                              ? Tween<double>(begin: 0.0, end: 1.0).animate(
                                  CurvedAnimation(
                                    parent: _controller,
                                    curve: Curves.easeOutBack,
                                  ),
                                )
                              : const AlwaysStoppedAnimation(1.0),
                          child: Image.asset(
                            index < stars
                                ? 'assets/images/star.png'
                                : 'assets/images/star_empty.png',
                            width: 32,
                            height: 32,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    question.question,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.grey,
                    ),
                    onPressed: _toggleFavorite,
                  ),
                  const SizedBox(height: 20),
                  ...List.generate(question.options.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: ElevatedButton(
                        onPressed: () => _answerQuestion(index),
                        child: Text(question.options[index]),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.topCenter,
                child: Image.asset(
                  'assets/images/fatroucha.png',
                  fit: BoxFit.contain,
                  width: 200,
                  height: 400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
