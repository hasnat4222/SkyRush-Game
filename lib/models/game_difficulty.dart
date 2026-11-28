enum GameDifficulty {
  easy('easy', 'Easy', 'Relaxed gaps and the original game pace.'),
  medium('medium', 'Medium', 'Tighter gaps and a quicker obstacle rhythm.'),
  hard('hard', 'Hard', 'Fast gates and narrow gaps for experienced flyers.');

  final String key;
  final String label;
  final String description;

  const GameDifficulty(this.key, this.label, this.description);

  static GameDifficulty fromKey(String key) => GameDifficulty.values.firstWhere(
        (difficulty) => difficulty.key == key,
        orElse: () => GameDifficulty.easy,
      );
}
