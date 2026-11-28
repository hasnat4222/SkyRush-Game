import 'dart:math';
import '../models/game_difficulty.dart';
import 'player.dart';
import 'obstacle.dart';
import 'coin.dart';
import 'power_up.dart';
import 'feather_particle.dart';

class SkyRushGame {
  final Random _rng = Random();

  late Player player;
  final List<Obstacle> obstacles = [];
  final List<Coin> coins = [];
  final List<PowerUp> powerUps = [];
  final List<FeatherParticle> featherParticles = [];
  final GameDifficulty difficulty;
  final bool phoenixEnabled;

  double screenWidth;
  double screenHeight;

  int score = 0;
  int coinsThisRun = 0;
  int powerUpsCollected = 0;
  double elapsedSeconds = 0;
  bool isGameOver = false;
  int collisionEvents = 0;

  static const double gravity = 900; // px/s^2
  static const double flapStrength = 320; // px/s
  static const double maxFallSpeed = 620; // px/s

  double _obstacleSpeed = 170;
  double _spawnInterval = 1.7;
  double _gapHeight = 230;
  double get obstacleSpeed => _obstacleSpeed;
  double get obstacleSpawnInterval => _spawnInterval;
  double get obstacleGapHeight => _gapHeight;
  static const double _minGapHeight = 150;
  static const double _maxObstacleSpeed = 320;
  static const double _minSpawnInterval = 1.05;

  double _distanceUntilNextObstacle = 0;
  double _coinSpawnTimer = 0;
  double _powerUpSpawnTimer = 1.5;
  double _featherSpawnTimer = 0;

  double shieldTimer = 0;
  double speedBoostTimer = 0;
  double coinMagnetTimer = 0;
  double _collisionGraceTimer = 0;
  double? _lastGapCenterY;

  SkyRushGame({
    required this.screenWidth,
    required this.screenHeight,
    this.difficulty = GameDifficulty.easy,
    this.phoenixEnabled = false,
  }) {
    player = Player(x: screenWidth * 0.28, y: screenHeight / 2);
    _scaleDifficulty();
  }

  void resize(double width, double height) {
    screenWidth = width;
    screenHeight = height;
    player.x = width * 0.28;
  }

  void flap() {
    if (isGameOver) return;
    player.flap(flapStrength);
  }

  void revive() {
    isGameOver = false;
    player.y = screenHeight / 2;
    player.velocity = 0;
    player.rotation = 0;
    player.shieldActive = true;
    player.speedBoostActive = false;
    player.coinMagnetActive = false;
    shieldTimer = 2;
    speedBoostTimer = 0;
    coinMagnetTimer = 0;
    _collisionGraceTimer = 1.5;
    obstacles.removeWhere(
      (obstacle) =>
          obstacle.x < player.x + Player.radius &&
          obstacle.x + Obstacle.width > player.x - Player.radius,
    );
  }

  void update(double dt) {
    if (isGameOver) return;
    elapsedSeconds += dt;
    _collisionGraceTimer = (_collisionGraceTimer - dt).clamp(0, 1).toDouble();

    final effectiveSpeed =
        _obstacleSpeed * (player.speedBoostActive ? 0.6 : 1.0);

    player.update(dt, gravity, maxFallSpeed);

    if (player.y - Player.radius <= 0) {
      player.y = Player.radius;
      _handleCollision(reboundVelocity: 280);
    } else if (player.y + Player.radius >= screenHeight) {
      player.y = screenHeight - Player.radius;
      _handleCollision(reboundVelocity: -280);
    }

    _updateObstacles(dt, effectiveSpeed);
    _updateCoins(dt, effectiveSpeed);
    _updatePowerUps(dt, effectiveSpeed);
    _updateFeathers(dt);
    _updateTimers(dt);
    _scaleDifficulty();
  }

  void _updateObstacles(double dt, double speed) {
    _distanceUntilNextObstacle -= speed * dt;
    if (_distanceUntilNextObstacle <= 0) {
      _spawnObstacle();
      _distanceUntilNextObstacle += _obstacleSpeed * _spawnInterval;
    }

    for (final o in obstacles) {
      o.update(dt, speed);

      if (!o.scored && o.x + Obstacle.width < player.x - Player.radius) {
        o.scored = true;
        score++;
      }

      final horizontallyOverlapping = player.x + Player.radius > o.x &&
          player.x - Player.radius < o.x + Obstacle.width;
      if (horizontallyOverlapping) {
        final withinGap = player.y - Player.radius > o.gapTop &&
            player.y + Player.radius < o.gapBottom;
        if (!withinGap) {
          _handleCollision();
          if (isGameOver) break;
        }
      }
    }

    obstacles.removeWhere((o) => o.isOffScreen);
  }

  //random gap
  void _spawnObstacle() {
    final margin = min(70.0, screenHeight * 0.1).toDouble();
    final availableHeight = max(0.0, screenHeight - margin * 2).toDouble();
    final gapHeight = min(_gapHeight, availableHeight).toDouble();
    final minCenter = margin + gapHeight / 2;
    final maxCenter = screenHeight - margin - gapHeight / 2;
    final previousCenter = _lastGapCenterY ?? screenHeight / 2;
    final maxCenterShift = min(92.0, gapHeight * 0.5).toDouble();
    final reachableMin = max(
      minCenter,
      previousCenter - maxCenterShift,
    ).toDouble();
    final reachableMax = min(
      maxCenter,
      previousCenter + maxCenterShift,
    ).toDouble();
    final gapCenterY = reachableMax <= reachableMin
        ? (reachableMin + reachableMax) / 2
        : reachableMin + _rng.nextDouble() * (reachableMax - reachableMin);
    _lastGapCenterY = gapCenterY;
    obstacles.add(
      Obstacle(
        x: screenWidth + Obstacle.width,
        gapCenterY: gapCenterY,
        gapHeight: gapHeight,
      ),
    );
  }

  void _updateCoins(double dt, double speed) {
    _coinSpawnTimer -= dt;
    if (_coinSpawnTimer <= 0) {
      _spawnCoin();
      _coinSpawnTimer = 1.1 + _rng.nextDouble() * 1.2;
    }

    for (final c in coins) {
      if (c.collected) continue;
      final previousX = c.x;
      final previousY = c.y - c.bobOffset;
      c.update(dt, speed);

      var visualY = c.y - c.bobOffset;
      var dx = player.x - c.x;
      var dy = player.y - visualY;
      const magnetRadius = 220.0;
      if (player.coinMagnetActive &&
          dx * dx + dy * dy <= magnetRadius * magnetRadius) {
        final pull = (1 - exp(-22 * dt)).clamp(0.0, 1.0).toDouble();
        c.x += dx * pull;
        visualY += dy * pull;
        c.y = visualY + c.bobOffset;
      }

      final adjustedDx = c.x - player.x;
      final adjustedDy = visualY - player.y;
      const collectionRadius = Coin.radius + Player.radius * 0.72;
      final collectedAtCurrentPosition =
          adjustedDx * adjustedDx + adjustedDy * adjustedDy <=
              collectionRadius * collectionRadius;
      final segmentX = c.x - previousX;
      final segmentY = visualY - previousY;
      final segmentLengthSquared = segmentX * segmentX + segmentY * segmentY;
      final closestT = segmentLengthSquared == 0
          ? 0.0
          : ((player.x - previousX) * segmentX +
                  (player.y - previousY) * segmentY) /
              segmentLengthSquared;
      final t = closestT.clamp(0.0, 1.0).toDouble();
      final closestX = previousX + segmentX * t;
      final closestY = previousY + segmentY * t;
      final sweptIntoPlayer = (closestX - player.x) * (closestX - player.x) +
              (closestY - player.y) * (closestY - player.y) <=
          collectionRadius * collectionRadius;
      if (collectedAtCurrentPosition || sweptIntoPlayer) {
        c.collected = true;
        coinsThisRun++;
      }
    }

    coins.removeWhere((c) => c.isOffScreen || c.collected);
  }

  void _spawnCoin() {
    final y = 60 + _rng.nextDouble() * (screenHeight - 120);
    coins.add(Coin(x: screenWidth + Coin.radius, y: y));
  }

  void _updatePowerUps(double dt, double speed) {
    _powerUpSpawnTimer -= dt;
    if (_powerUpSpawnTimer <= 0) {
      _spawnPowerUp();
      _powerUpSpawnTimer = 9 + _rng.nextDouble() * 6;
    }

    for (final p in powerUps) {
      if (p.collected) continue;
      p.update(dt, speed);

      final dx = p.x - player.x;
      final dy = p.y - player.y;
      const collectionRadius = PowerUp.radius + Player.radius * 0.72;
      if (dx * dx + dy * dy < collectionRadius * collectionRadius) {
        p.collected = true;
        powerUpsCollected++;
        if (p.type == PowerUpType.shield) {
          player.shieldActive = true;
          shieldTimer = 6;
        } else if (p.type == PowerUpType.speedBoost) {
          player.speedBoostActive = true;
          speedBoostTimer = 5;
        } else {
          player.coinMagnetActive = true;
          coinMagnetTimer = 7;
        }
      }
    }

    powerUps.removeWhere((p) => p.isOffScreen || p.collected);
  }

  void _spawnPowerUp() {
    final y = 80 + _rng.nextDouble() * (screenHeight - 160);
    final type = PowerUpType.values[_rng.nextInt(PowerUpType.values.length)];
    powerUps.add(PowerUp(x: screenWidth + PowerUp.radius, y: y, type: type));
  }

  void _updateTimers(double dt) {
    if (player.shieldActive) {
      shieldTimer -= dt;
      if (shieldTimer <= 0) player.shieldActive = false;
    }
    if (player.speedBoostActive) {
      speedBoostTimer -= dt;
      if (speedBoostTimer <= 0) player.speedBoostActive = false;
    }
    if (player.coinMagnetActive) {
      coinMagnetTimer -= dt;
      if (coinMagnetTimer <= 0) player.coinMagnetActive = false;
    }
  }

  void _scaleDifficulty() {
    final level = score ~/ 10;
    switch (difficulty) {
      case GameDifficulty.easy:
        _obstacleSpeed = (170 + level * 14)
            .toDouble()
            .clamp(170, _maxObstacleSpeed)
            .toDouble();
        _gapHeight =
            (230 - level * 8).toDouble().clamp(_minGapHeight, 230).toDouble();
        _spawnInterval = (1.7 - level * 0.05)
            .toDouble()
            .clamp(_minSpawnInterval, 1.7)
            .toDouble();
        break;
      case GameDifficulty.medium:
        _obstacleSpeed =
            (190 + level * 15).toDouble().clamp(190, 340).toDouble();
        _gapHeight = (208 - level * 7).toDouble().clamp(143, 208).toDouble();
        _spawnInterval =
            (1.55 - level * 0.045).toDouble().clamp(0.9, 1.55).toDouble();
        break;
      case GameDifficulty.hard:
        _obstacleSpeed =
            (220 + level * 18).toDouble().clamp(220, 400).toDouble();
        _gapHeight = (185 - level * 7).toDouble().clamp(125, 185).toDouble();
        _spawnInterval =
            (1.36 - level * 0.045).toDouble().clamp(0.75, 1.36).toDouble();
        break;
    }
  }

  void _updateFeathers(double dt) {
    for (final particle in featherParticles) {
      particle.update(dt);
    }
    featherParticles.removeWhere((particle) => particle.isFinished);
    if (!phoenixEnabled) return;

    _featherSpawnTimer -= dt;
    if (_featherSpawnTimer <= 0 && featherParticles.length < 12) {
      featherParticles.add(
        FeatherParticle(
          x: player.x - Player.radius * 0.65,
          y: player.y + (_rng.nextDouble() - 0.5) * Player.radius,
          velocityX: -35 - _rng.nextDouble() * 28,
          velocityY: -18 + _rng.nextDouble() * 36,
          lifetime: 0.55 + _rng.nextDouble() * 0.25,
          size: 2 + _rng.nextDouble() * 2.2,
        ),
      );
      _featherSpawnTimer = 0.13;
    }
  }

  void _handleCollision({double? reboundVelocity}) {
    if (_collisionGraceTimer > 0) return;
    collisionEvents++;
    if (player.shieldActive) {
      player.shieldActive = false;
      shieldTimer = 0;
      _collisionGraceTimer = 0.8;
      if (reboundVelocity != null) player.velocity = reboundVelocity;
      return;
    }
    isGameOver = true;
  }
}
