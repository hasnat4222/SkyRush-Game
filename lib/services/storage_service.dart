import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_difficulty.dart';

class StorageService {
  StorageService._internal();
  static final StorageService instance = StorageService._internal();

  static const _kBestScore = 'best_score';
  static const _kBestScorePrefix = 'best_score_';
  static const _kCoins = 'coins';
  static const _kSelectedCharacter = 'selected_character';
  static const _kUnlockedCharacters = 'unlocked_characters';
  static const _kUnlockedAchievements = 'unlocked_achievements';
  static const _kTotalCoinsCollected = 'total_coins_collected';
  static const _kBestSurvivalSeconds = 'best_survival_seconds';
  static const _kHasPlayedBefore = 'has_played_before';
  static const _kSelectedSkyTheme = 'selected_sky_theme';
  static const _kUnlockedSkyThemes = 'unlocked_sky_themes';
  static const _kSoundEnabled = 'sound_enabled';

  SharedPreferences? _prefs;
  Future<void> _coinWriteQueue = Future<void>.value();

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final themes = _prefs!.getStringList(_kUnlockedSkyThemes) ?? <String>[];
    if (!themes.contains('blue_sky')) themes.add('blue_sky');
    if (!themes.contains('natural')) themes.add('natural');
    await _prefs!.setStringList(_kUnlockedSkyThemes, themes);
  }

  SharedPreferences get _p {
    final p = _prefs;
    if (p == null) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return p;
  }

  // Score
  int get bestScore => bestScoreFor(GameDifficulty.easy);
  int bestScoreFor(GameDifficulty difficulty) {
    return _p.getInt('$_kBestScorePrefix${difficulty.key}') ??
        (difficulty == GameDifficulty.easy ? _p.getInt(_kBestScore) ?? 0 : 0);
  }

  Future<void> setBestScoreIfHigher(
    int score, {
    GameDifficulty difficulty = GameDifficulty.easy,
  }) async {
    if (score > bestScoreFor(difficulty)) {
      await _p.setInt('$_kBestScorePrefix${difficulty.key}', score);
      if (difficulty == GameDifficulty.easy) {
        await _p.setInt(_kBestScore, score);
      }
    }
  }

  //  Coins
  int get coins => _p.getInt(_kCoins) ?? 0;
  Future<void> addCoins(int amount) async {
    if (amount <= 0) return;
    final operation = _coinWriteQueue.then((_) async {
      await _p.setInt(_kCoins, coins + amount);
      await _p.setInt(_kTotalCoinsCollected, totalCoinsCollected + amount);
    });
    _coinWriteQueue = operation.catchError((Object _) {});
    await operation;
  }

  Future<bool> spendCoins(int amount) async {
    if (amount < 0) return false;
    var spent = false;
    final operation = _coinWriteQueue.then((_) async {
      if (coins < amount) return;
      await _p.setInt(_kCoins, coins - amount);
      spent = true;
    });
    _coinWriteQueue = operation.catchError((Object _) {});
    await operation;
    return spent;
  }

  Future<bool> purchaseCharacter(String id, int cost) =>
      _purchase(id, cost, _kUnlockedCharacters, unlockedCharacterIds);

  Future<bool> purchaseSkyTheme(String id, int cost) =>
      _purchase(id, cost, _kUnlockedSkyThemes, unlockedSkyThemeIds);

  Future<bool> _purchase(
    String id,
    int cost,
    String key,
    List<String> unlocked,
  ) async {
    var purchased = false;
    final operation = _coinWriteQueue.then((_) async {
      final currentUnlocked = _p.getStringList(key) ?? unlocked;
      if (currentUnlocked.contains(id)) {
        purchased = true;
        return;
      }
      if (cost < 0 || coins < cost) return;
      final nextUnlocked = [...currentUnlocked, id];
      await _p.setInt(_kCoins, coins - cost);
      await _p.setStringList(key, nextUnlocked);
      purchased = true;
    });
    _coinWriteQueue = operation.catchError((Object _) {});
    await operation;
    return purchased;
  }

  int get totalCoinsCollected => _p.getInt(_kTotalCoinsCollected) ?? 0;

  // Characters
  String get selectedCharacterId => _p.getString(_kSelectedCharacter) ?? 'sky';

  Future<void> setSelectedCharacter(String id) async {
    await _p.setString(_kSelectedCharacter, id);
  }

  List<String> get unlockedCharacterIds =>
      _p.getStringList(_kUnlockedCharacters) ?? ['sky'];

  Future<void> unlockCharacter(String id) async {
    final list = unlockedCharacterIds;
    if (!list.contains(id)) {
      list.add(id);
      await _p.setStringList(_kUnlockedCharacters, list);
    }
  }

  String get selectedSkyThemeId =>
      _p.getString(_kSelectedSkyTheme) ?? 'blue_sky';

  Future<void> setSelectedSkyTheme(String id) async {
    await _p.setString(_kSelectedSkyTheme, id);
  }

  List<String> get unlockedSkyThemeIds {
    final ids = _p.getStringList(_kUnlockedSkyThemes) ?? ['blue_sky'];
    if (!ids.contains('natural')) ids.add('natural');
    return ids;
  }

  Future<void> unlockSkyTheme(String id) async {
    final list = unlockedSkyThemeIds;
    if (!list.contains(id)) {
      list.add(id);
      await _p.setStringList(_kUnlockedSkyThemes, list);
    }
  }

  bool get soundEnabled => _p.getBool(_kSoundEnabled) ?? true;

  Future<void> setSoundEnabled(bool enabled) async {
    await _p.setBool(_kSoundEnabled, enabled);
  }

  // Achievements
  List<String> get unlockedAchievementIds =>
      _p.getStringList(_kUnlockedAchievements) ?? [];

  Future<bool> unlockAchievement(String id) async {
    final list = unlockedAchievementIds;
    if (list.contains(id)) return false;
    list.add(id);
    await _p.setStringList(_kUnlockedAchievements, list);
    return true;
  }

  int get bestSurvivalSeconds => _p.getInt(_kBestSurvivalSeconds) ?? 0;
  Future<void> setBestSurvivalSecondsIfHigher(int seconds) async {
    if (seconds > bestSurvivalSeconds) {
      await _p.setInt(_kBestSurvivalSeconds, seconds);
    }
  }

  bool get hasPlayedBefore => _p.getBool(_kHasPlayedBefore) ?? false;
  Future<void> markHasPlayedBefore() async {
    await _p.setBool(_kHasPlayedBefore, true);
  }

  // Settings
  ///Reset Progress
  Future<void> resetAll() async {
    await _p.clear();
  }
}
