import 'package:flutter/material.dart';
import '../models/game_difficulty.dart';
import '../services/storage_service.dart';
import '../widgets/game_button.dart';
import 'game_screen.dart';

class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  GameDifficulty _selected = GameDifficulty.easy;

  Color _accent(GameDifficulty difficulty) => switch (difficulty) {
        GameDifficulty.easy => const Color(0xFF55E6A5),
        GameDifficulty.medium => const Color(0xFFFFD166),
        GameDifficulty.hard => const Color(0xFFFF6B7A),
      };

  IconData _icon(GameDifficulty difficulty) => switch (difficulty) {
        GameDifficulty.easy => Icons.air,
        GameDifficulty.medium => Icons.speed,
        GameDifficulty.hard => Icons.local_fire_department,
      };

  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Difficulty'),
        backgroundColor: const Color(0xFF2C5364),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 14),
                child: Text(
                  'Pick a flight mode. Each mode keeps its own high score.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    for (final difficulty in GameDifficulty.values)
                      _difficultyCard(
                        difficulty,
                        storage.bestScoreFor(difficulty),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                child: GameButton(
                  label: 'START ${_selected.label.toUpperCase()}',
                  icon: Icons.play_arrow,
                  width: double.infinity,
                  colors: [_accent(_selected), const Color(0xFF38F9D7)],
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameScreen(difficulty: _selected),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _difficultyCard(GameDifficulty difficulty, int bestScore) {
    final selected = _selected == difficulty;
    final accent = _accent(difficulty);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _selected = difficulty),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: selected ? 0.42 : 0.25),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? accent : Colors.white.withValues(alpha: 0.1),
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(_icon(difficulty), color: accent, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        difficulty.label,
                        style: TextStyle(
                          color: accent,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        difficulty.description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'BEST  $bestScore',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? accent : Colors.white54,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
