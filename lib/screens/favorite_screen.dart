import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final SupabaseService supabaseService = SupabaseService();
  List<Map<String, dynamic>> favorites = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadFavorites(); // 🔥 refresh when opening screen
  }

  Future<void> _loadFavorites() async {
    setState(() => isLoading = true);
    final data = await supabaseService.getFavorites();
    setState(() {
      favorites = data;
      isLoading = false;
    });
  }

  Future<void> _removeFavorite(String question) async {
    await supabaseService.removeFavorite(question);

    await _loadFavorites(); // 🔥 reload after delete

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Removed from favorites 💔")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Brain Gems 💎")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
          ? const Center(child: Text("No favorites yet 😢"))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final q = favorites[index];
                final options = List<String>.from(q['options']);
                final correctIndex = q['correctIndex'] as int;

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                q['question'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.favorite,
                                color: Colors.red,
                              ),
                              onPressed: () => _removeFavorite(q['question']),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(options.length, (i) {
                          final isCorrect = i == correctIndex;
                          return Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: isCorrect ? Colors.green : Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(options[i])),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
