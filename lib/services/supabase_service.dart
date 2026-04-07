import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> saveFavorite({
    required String question,
    required List<String> options,
    required int correctIndex,
  }) async {
    try {
      final exists = await supabase
          .from('favorites')
          .select('id')
          .eq('question', question)
          .limit(1)
          .maybeSingle();

      if (exists == null) {
        await supabase.from('favorites').insert({
          'question': question,
          'options': jsonEncode(options),
          'correct_index': correctIndex,
        });
      }
    } catch (e) {
      print('Error saving favorite: $e');
    }
  }

  Future<void> removeFavorite(String question) async {
    try {
      await supabase.from('favorites').delete().eq('question', question);
    } catch (e) {
      print('Error removing favorite: $e');
    }
  }

  Future<bool> isFavorite(String question) async {
    try {
      final response = await supabase
          .from('favorites')
          .select('id')
          .eq('question', question)
          .limit(1)
          .maybeSingle();
      return response != null;
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }

  Future<bool> toggleFavorite({
    required String question,
    required List<String> options,
    required int correctIndex,
  }) async {
    final alreadyFav = await isFavorite(question);
    if (alreadyFav) {
      await removeFavorite(question);
      return false;
    } else {
      await saveFavorite(
        question: question,
        options: options,
        correctIndex: correctIndex,
      );
      return true;
    }
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    try {
      // ✅ FIXED: Supabase returns List<dynamic>, not raw List — cast safely
      final response = await supabase.from('favorites').select();
      final List<dynamic> rows = response as List<dynamic>;
      return rows.map((item) {
        final map = item as Map<String, dynamic>;
        return {
          'question': map['question'] as String,
          'options': List<String>.from(
            jsonDecode(map['options'] as String? ?? '[]'),
          ),
          'correctIndex': map['correct_index'] as int,
        };
      }).toList();
    } catch (e) {
      print('Error fetching favorites: $e');
      return [];
    }
  }

  Future<void> saveTotalScore(int totalScore) async {
    try {
      final existing = await supabase
          .from('scores')
          .select('id')
          .limit(1)
          .maybeSingle();

      if (existing != null) {
        await supabase
            .from('scores')
            .update({'total_score': totalScore})
            .eq('id', existing['id'] as String);
      } else {
        await supabase.from('scores').insert({'total_score': totalScore});
      }
    } catch (e) {
      print('Error saving total score: $e');
    }
  }

  Future<int> getTotalScore() async {
    try {
      final response = await supabase
          .from('scores')
          .select('total_score')
          .limit(1)
          .maybeSingle();
      if (response != null && response['total_score'] != null) {
        return response['total_score'] as int;
      }
      return 0;
    } catch (e) {
      print('Error fetching total score: $e');
      return 0;
    }
  }
}
