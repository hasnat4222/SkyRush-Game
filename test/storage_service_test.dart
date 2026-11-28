import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skyrush/models/game_difficulty.dart';
import 'package:skyrush/services/storage_service.dart';

void main() {
  test('scores, coins, and unlock purchases persist independently', () async {
    SharedPreferences.setMockInitialValues({
      'best_score': 42,
      'coins': 199,
      'unlocked_characters': ['sky', 'bolt'],
      'unlocked_sky_themes': ['blue_sky', 'aurora'],
    });
    final storage = StorageService.instance;
    await storage.init();

    expect(storage.bestScoreFor(GameDifficulty.easy), 42);
    expect(storage.bestScoreFor(GameDifficulty.medium), 0);
    expect(storage.unlockedCharacterIds, containsAll(['sky', 'bolt']));
    expect(
      storage.unlockedSkyThemeIds,
      containsAll(['blue_sky', 'aurora', 'natural']),
    );

    await storage.setBestScoreIfHigher(30, difficulty: GameDifficulty.easy);
    await storage.setBestScoreIfHigher(18, difficulty: GameDifficulty.medium);
    await storage.setBestScoreIfHigher(9, difficulty: GameDifficulty.hard);
    expect(storage.bestScoreFor(GameDifficulty.easy), 42);
    expect(storage.bestScoreFor(GameDifficulty.medium), 18);
    expect(storage.bestScoreFor(GameDifficulty.hard), 9);

    expect(await storage.purchaseCharacter('phoenix_drone', 200), isFalse);
    expect(storage.coins, 199);
    await storage.addCoins(1);
    expect(await storage.purchaseCharacter('phoenix_drone', 200), isTrue);
    expect(storage.coins, 0);
    expect(storage.unlockedCharacterIds, contains('phoenix_drone'));
    expect(await storage.purchaseCharacter('phoenix_drone', 200), isTrue);
    expect(storage.coins, 0);

    expect(await storage.purchaseSkyTheme('neon_city', 150), isFalse);
    expect(storage.coins, 0);
    await storage.addCoins(150);
    expect(await storage.purchaseSkyTheme('neon_city', 150), isTrue);
    expect(storage.coins, 0);
    expect(storage.unlockedSkyThemeIds, contains('neon_city'));
    expect(await storage.spendCoins(1), isFalse);
    expect(storage.coins, 0);
  });
}
