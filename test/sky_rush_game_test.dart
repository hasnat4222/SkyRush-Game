import 'package:flutter_test/flutter_test.dart';
import 'package:skyrush/game/coin.dart';
import 'package:skyrush/game/sky_rush_game.dart';
import 'package:skyrush/models/game_difficulty.dart';

void main() {
  test('difficulty presets keep Easy values and increase the challenge', () {
    final easy = SkyRushGame(screenWidth: 400, screenHeight: 800);
    final medium = SkyRushGame(
      screenWidth: 400,
      screenHeight: 800,
      difficulty: GameDifficulty.medium,
    );
    final hard = SkyRushGame(
      screenWidth: 400,
      screenHeight: 800,
      difficulty: GameDifficulty.hard,
    );

    expect(easy.obstacleSpeed, 170);
    expect(easy.obstacleGapHeight, 230);
    expect(easy.obstacleSpawnInterval, 1.7);
    expect(medium.obstacleSpeed, greaterThan(easy.obstacleSpeed));
    expect(medium.obstacleGapHeight, lessThan(easy.obstacleGapHeight));
    expect(hard.obstacleSpeed, greaterThan(medium.obstacleSpeed));
    expect(hard.obstacleGapHeight, lessThan(medium.obstacleGapHeight));
    expect(hard.obstacleSpawnInterval, lessThan(medium.obstacleSpawnInterval));
  });

  test('magnet collects a nearby coin moving toward the player only once', () {
    final game = SkyRushGame(screenWidth: 500, screenHeight: 1200);
    game.player.y = 250;
    game.player.coinMagnetActive = true;
    game.coinMagnetTimer = 8;
    game.coins.add(Coin(x: game.player.x + 190, y: game.player.y));

    for (var i = 0; i < 12 && game.coinsThisRun == 0; i++) {
      game.update(0.05);
    }

    expect(game.coinsThisRun, 1);
    for (var i = 0; i < 5; i++) {
      game.update(0.05);
    }
    expect(game.coinsThisRun, 1);
  });

  test('magnet also attracts a coin that has passed behind the player', () {
    final game = SkyRushGame(screenWidth: 500, screenHeight: 1200);
    game.player.x = 300;
    game.player.y = 250;
    game.player.coinMagnetActive = true;
    game.coinMagnetTimer = 8;
    game.coins.add(Coin(x: 200, y: game.player.y));

    for (var i = 0; i < 12 && game.coinsThisRun == 0; i++) {
      game.update(0.05);
    }

    expect(game.coinsThisRun, 1);
  });

  test('Phoenix feather effects stay within the small particle limit', () {
    final game = SkyRushGame(
      screenWidth: 500,
      screenHeight: 1200,
      phoenixEnabled: true,
    );

    for (var i = 0; i < 10; i++) {
      game.flap();
      game.update(0.05);
    }

    expect(game.featherParticles, isNotEmpty);
    expect(game.featherParticles.length, lessThanOrEqualTo(12));
  });
}
