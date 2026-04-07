import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';

class QuizProvider extends ChangeNotifier {
  final AIService aiService; // ✅ public so QuizScreen can read reveal data
  final SupabaseService supabaseService = SupabaseService();

  QuizProvider({required this.aiService});

  List<Question> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _totalScore = 0;

  List<Question> get questions => _questions;
  int get score => _score;
  int get totalScore => _totalScore;
  bool get isFinished =>
      _questions.isNotEmpty && _currentIndex >= _questions.length;
  Question get currentQuestion => _questions[_currentIndex];

  String get level {
    if (_totalScore >= 30) return "Genius";
    if (_totalScore >= 20) return "Expert";
    if (_totalScore >= 10) return "Intermediate";
    return "Beginner";
  }

  Future<void> loadQuestions(int count) async {
    _questions = [];
    _currentIndex = 0;
    _score = 0;
    notifyListeners();
    try {
      _questions = await aiService.fetchQuestions(count);
      notifyListeners();
    } catch (e) {
      throw Exception("Failed to load AI questions: $e");
    }
  }

  void answer(int selectedIndex) {
    if (_currentIndex >= _questions.length) return;
    if (_questions[_currentIndex].correctIndex == selectedIndex) {
      _score++;
    }
    _currentIndex++;
    if (isFinished) {
      _totalScore += _score;
      supabaseService.saveTotalScore(_totalScore);
    }
    notifyListeners();
  }

  void reset() {
    _questions = [];
    _currentIndex = 0;
    _score = 0;
    notifyListeners();
  }

  Future<void> loadTotalScore() async {
    _totalScore = await supabaseService.getTotalScore();
    notifyListeners();
  }
}
