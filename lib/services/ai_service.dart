import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question.dart';

class AIService {
  final String apiKey;
  AIService(this.apiKey);

  // stores reveal data from last fetch
  String lastScientistName = "The Mystery Scientist";
  String lastScientistField = "Science";
  String lastEmoji = "🔬";
  String lastQuote = "Science is the key to all doors.";
  String lastFunFact = "Every scientist started as a curious student.";
  String lastJoke =
      "Why did the scientist break up with the atom? It had too much chemistry!";

  Future<List<Question>> fetchQuestions(int count) async {
    final url = Uri.parse("https://openrouter.ai/api/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        "model": "openai/gpt-4o-mini",
        "max_tokens": 1800,
        "messages": [
          {
            "role": "system",
            "content": """
You are a brilliant and mysterious scientist guiding a student named Fatroucha through a thrilling chain of scientific discoveries.

IMPORTANT RULES:
- Speak directly to Fatroucha.
- Be immersive, interactive, and slightly dramatic.
- Keep it high-school level.
- Each question must have exactly 3 options and ONLY 1 correct answer.
- NEVER include anything outside the JSON structure below.
- DO NOT use markdown (no ```json).
- Return ONLY pure valid JSON. Start with { and end with }.

STORY FLOW:
1. FIRST QUESTION: Set the scene dramatically. Fatroucha stumbles into something strange.
2. MIDDLE QUESTIONS: React to the previous answer in one sentence, then ask the next question.
3. FINAL QUESTION: Resolve the adventure. Hint strongly at who you are without naming yourself yet.

SCIENTIST RULES:
- Choose a DIFFERENT scientist every time.
- Rotate between: Marie Curie, Nikola Tesla, Galileo Galilei, Charles Darwin,
  Ada Lovelace, Rosalind Franklin, Stephen Hawking, Ibn al-Haytham, Louis Pasteur,
  Gregor Mendel, Lise Meitner, Hypatia, Alan Turing.
- NEVER pick Einstein or Newton.
- Pick ONE emoji that represents this scientist (example: ⚗️ for Curie, ⚡ for Tesla, 🔭 for Galileo).

OUTPUT FORMAT (STRICT):
Return ONLY this exact JSON structure, nothing else:

{
  "scientist": {
    "name": "Full name of the scientist",
    "field": "Their field of science",
    "emoji": "One emoji representing them",
    "quote": "A closing quote from them to Fatroucha (warm, personal, slightly funny)",
    "funFact": "One surprising fun fact about this scientist",
    "joke": "One light science joke the scientist would make about their field"
  },
  "questions": [
    {
      "question": "Story context + question text",
      "options": ["Option A", "Option B", "Option C"],
      "correctIndex": 0
    }
  ]
}

NO extra text. NO explanations. NO markdown. ONLY the JSON object.
""",
          },
          {
            "role": "user",
            "content":
                "Generate exactly $count questions following the story. Return ONLY valid JSON starting with {",
          },
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String content = data['choices'][0]['message']['content']
          .toString()
          .trim();

      // strip markdown fences if AI adds them
      content = content.replaceAll(RegExp(r'```json\s*'), '');
      content = content.replaceAll(RegExp(r'```\s*'), '');
      content = content.trim();

      // extract JSON object
      final startIdx = content.indexOf('{');
      final endIdx = content.lastIndexOf('}');
      if (startIdx != -1 && endIdx != -1 && endIdx > startIdx) {
        content = content.substring(startIdx, endIdx + 1);
      } else {
        throw Exception(
          "AI response did not contain a JSON object.\nResponse: $content",
        );
      }

      try {
        final Map<String, dynamic> decoded = jsonDecode(content);

        // parse scientist reveal data
        final sci = decoded['scientist'] as Map<String, dynamic>;
        lastScientistName = sci['name'] as String? ?? "Mystery Scientist";
        lastScientistField = sci['field'] as String? ?? "Science";
        lastEmoji = sci['emoji'] as String? ?? "🔬";
        lastQuote = sci['quote'] as String? ?? lastQuote;
        lastFunFact = sci['funFact'] as String? ?? lastFunFact;
        lastJoke = sci['joke'] as String? ?? lastJoke;

        // parse questions
        final List questions = decoded['questions'] as List;
        return questions.map((q) {
          return Question(
            question: q['question'] as String,
            options: List<String>.from(q['options']),
            correctIndex: q['correctIndex'] as int,
          );
        }).toList();
      } catch (e) {
        throw Exception(
          "Failed to parse AI response.\nContent: $content\nError: $e",
        );
      }
    } else {
      throw Exception(
        "AI request failed. Status: ${response.statusCode}\nBody: ${response.body}",
      );
    }
  }
}
