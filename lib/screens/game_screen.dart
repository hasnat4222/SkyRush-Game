import 'dart:async';
import 'dart:math' show max;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../game/sky_rush_game.dart';
import '../game/obstacle.dart';
import '../game/coin.dart';
import '../game/power_up.dart';
import '../game/player.dart';
import '../models/character_model.dart';
import '../models/game_difficulty.dart';
import '../models/sky_theme_model.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../widgets/character_painter.dart';
import '../widgets/game_button.dart';
import '../widgets/score_display.dart';
import '../models/achievement_model.dart';
import 'game_over_screen.dart';

// GAME SCREEN
class GameScreen extends StatefulWidget {
  final GameDifficulty difficulty;

  const GameScreen({super.key, this.difficulty = GameDifficulty.easy});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const int _reviveCost = 50;

  final _storage = StorageService.instance;
  late final CharacterModel _character;

  SkyRushGame? _game;
  late Ticker _ticker;
  Duration _lastTick = Duration.zero;

  bool _paused = false;
  bool _endingHandled = false;
  bool _pausedByLifecycle = false;
  bool _revivedThisRun = false;
  Future<void> _coinSaveQueue = Future<void>.value();

  // Countdown before gameplay
  int _countdown = 3;
  bool get _isCountingDown => _countdown > 0;

  @override
  void initState() {
    super.initState();
    _character = CharacterModel.byId(_storage.selectedCharacterId);
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
    _startCountdown();
  }

  @override
  // APP LIFECYCLE: Pause & resume when app theke ber hoi.
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_pausedByLifecycle && mounted) {
        setState(() {
          _paused = false;
          _pausedByLifecycle = false;
          _lastTick = Duration.zero;
        });
      }
      return;
    }

    if (!_paused && mounted) {
      setState(() {
        _paused = true;
        _pausedByLifecycle = true;
      });
    }
  }

  // COUNTDOWN 3,2,1
  void _startCountdown() async {
    for (int i = 3; i >= 1; i--) {
      if (!mounted) return;
      setState(() => _countdown = i);
      await Future.delayed(const Duration(milliseconds: 600));
    }
    if (!mounted) return;
    setState(() => _countdown = 0);
    _lastTick = Duration.zero;
  }

  void _ensureGameInitialized(Size size) {
    _game ??= SkyRushGame(
      screenWidth: size.width,
      screenHeight: size.height,
      difficulty: widget.difficulty,
      phoenixEnabled: _character.design == CharacterDesign.phoenixDrone,
    );
  }

  // game loop & ticker
  void _onTick(Duration elapsed) {
    final game = _game;
    if (game == null) return;
    if (_paused || _isCountingDown) {
      _lastTick = elapsed;
      return;
    }
    if (game.isGameOver) return;

    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }

    var dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    dt = dt.clamp(0.0, 0.05).toDouble();

    final previousCoins = game.coinsThisRun;
    final previousCollisions = game.collisionEvents;
    final previousPowerUps = game.powerUpsCollected;
    game.update(dt);

    final newCoins = game.coinsThisRun - previousCoins;
    if (newCoins > 0) {
      _coinSaveQueue = _coinSaveQueue.then((_) => _storage.addCoins(newCoins));
      unawaited(AudioService.instance.play('coin'));
    }
    if (game.collisionEvents > previousCollisions) {
      unawaited(AudioService.instance.play('collision'));
    }
    if (game.powerUpsCollected > previousPowerUps) {
      unawaited(AudioService.instance.play('power_up'));
    }

    if (game.isGameOver) {
      _handleGameEnd(game);
      return;
    }

    if (mounted) setState(() {});
  }

  // game over er por
  Future<void> _handleGameEnd(SkyRushGame game) async {
    if (_endingHandled) return;
    _endingHandled = true;
    await _coinSaveQueue;
    if (!mounted) return;

    if (!_revivedThisRun && _storage.coins >= _reviveCost) {
      final shouldRevive = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFF173447),
          title: const Text(
            'One more chance?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Spend 50 coins to revive once in this run. You will return with a short shield.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('End Run'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.favorite),
              label: const Text('Revive · 50'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (shouldRevive == true && _storage.coins >= _reviveCost) {
        final paid = await _storage.spendCoins(_reviveCost);
        if (!mounted) return;
        if (paid) {
          game.revive();
          _revivedThisRun = true;
          _endingHandled = false;
          _lastTick = Duration.zero;
          setState(() {});
          return;
        }
      }
    }

    final isNewHighScore =
        game.score > _storage.bestScoreFor(widget.difficulty);
    await _storage.setBestScoreIfHigher(
      game.score,
      difficulty: widget.difficulty,
    );
    await _storage.setBestSurvivalSecondsIfHigher(game.elapsedSeconds.floor());

    await _storage.markHasPlayedBefore();

    final newlyUnlocked = <AchievementModel>[];
    Future<void> check(String id, bool condition) async {
      if (condition) {
        final wasNew = await _storage.unlockAchievement(id);
        if (wasNew) {
          newlyUnlocked.add(AchievementModel.all.firstWhere((a) => a.id == id));
        }
      }
    }

    await check('first_flight', true);
    await check('rookie', game.score >= 25);
    await check('sky_master', game.score >= 100);
    await check('coin_hunter', _storage.totalCoinsCollected >= 50);
    await check('survivor', game.elapsedSeconds >= 60);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GameOverScreen(
          score: game.score,
          bestScore: _storage.bestScoreFor(widget.difficulty),
          coinsCollected: game.coinsThisRun,
          survivalSeconds: game.elapsedSeconds.floor(),
          difficulty: widget.difficulty,
          isNewHighScore: isNewHighScore,
          newlyUnlockedAchievements: newlyUnlocked,
        ),
      ),
    );
  }

  // puase, restart
  void _togglePause() {
    setState(() => _paused = !_paused);
  }

  void _restart() {
    setState(() {
      _endingHandled = false;
      _revivedThisRun = false;
      _paused = false;
      _countdown = 3;
      final size = _game == null
          ? const Size(360, 640)
          : Size(_game!.screenWidth, _game!.screenHeight);
      _game = SkyRushGame(
        screenWidth: size.width,
        screenHeight: size.height,
        difficulty: widget.difficulty,
        phoenixEnabled: _character.design == CharacterDesign.phoenixDrone,
      );
      _lastTick = Duration.zero;
    });
    _startCountdown();
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  void _onTap() {
    if (_isCountingDown || _paused) return;
    final game = _game;
    if (game == null || game.isGameOver) return;
    game.flap();
  }

  // GAME UI
  @override
  Widget build(BuildContext context) {
    final theme = SkyThemeModel.byId(_storage.selectedSkyThemeId);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          _ensureGameInitialized(size);
          _game!.resize(size.width, size.height);
          final game = _game!;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _onTap,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _GamePainter(
                      game: game,
                      character: _character,
                      theme: theme,
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ScoreDisplay(
                                score: game.score,
                                coins: game.coinsThisRun,
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                _togglePause();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.pause,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (game.player.speedBoostActive ||
                            game.player.shieldActive ||
                            game.player.coinMagnetActive)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  if (game.player.shieldActive)
                                    _statusChip('SHIELD', Colors.cyanAccent),
                                  if (game.player.speedBoostActive)
                                    _statusChip(
                                      'SPEED BOOST',
                                      Colors.yellowAccent,
                                    ),
                                  if (game.player.coinMagnetActive)
                                    _statusChip(
                                      'COIN MAGNET',
                                      Colors.pinkAccent,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        if (game.elapsedSeconds < 4 && game.score == 0)
                          const Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Align(
                              alignment: Alignment.center,
                              child: Text(
                                'TAP ANYWHERE TO FLY',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_isCountingDown) _countdownOverlay(),
                if (_paused) _pauseOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _countdownOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: Text(
            _countdown == 0 ? 'GO!' : '$_countdown',
            style: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pauseOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 28),
              GameButton(
                label: 'Resume',
                icon: Icons.play_arrow,
                colors: const [Color(0xFF43E97B), Color(0xFF38F9D7)],
                onPressed: _togglePause,
              ),
              const SizedBox(height: 14),
              GameButton(
                label: 'Restart',
                icon: Icons.replay,
                onPressed: _restart,
              ),
              const SizedBox(height: 14),
              GameButton(
                label: 'Home',
                icon: Icons.home,
                colors: const [Color(0xFF757F9A), Color(0xFFD7DDE8)],
                onPressed: _goHome,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// drawing

class _GamePainter extends CustomPainter {
  final SkyRushGame game;
  final CharacterModel character;
  final SkyThemeModel theme;

  _GamePainter({
    required this.game,
    required this.character,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackground(canvas, size);

    for (final o in game.obstacles) {
      _paintObstacle(canvas, size, o);
    }
    for (final c in game.coins) {
      _paintCoin(canvas, c);
    }
    for (final p in game.powerUps) {
      _paintPowerUp(canvas, p);
    }
    _paintFeathers(canvas);
    _paintPlayer(canvas);
  }

  void _paintBackground(Canvas canvas, Size size) {
    switch (theme.sceneStyle) {
      case SkySceneStyle.natural:
        _paintNaturalBackground(canvas, size);
        break;
      case SkySceneStyle.neonCity:
        _paintNeonBackground(canvas, size);
        break;
      case SkySceneStyle.classic:
        _paintClassicBackground(canvas, size);
        break;
    }
  }

  void _paintClassicBackground(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [theme.topColor, theme.bottomColor],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRect(rect, paint);

    final cloudPaint = Paint()
      ..color = theme.cloudColor.withValues(alpha: 0.12);
    for (int i = 0; i < 4; i++) {
      final cx =
          (size.width * (i / 4) + (game.elapsedSeconds * 12) % size.width) %
              size.width;
      canvas.drawCircle(Offset(cx, size.height * 0.2 + i * 40), 40, cloudPaint);
      canvas.drawCircle(
        Offset(cx + 30, size.height * 0.2 + i * 40),
        30,
        cloudPaint,
      );
    }
  }

  void _paintNaturalBackground(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          colors: [theme.topColor, theme.bottomColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    final sun = Offset(size.width * 0.73, size.height * 0.17);
    canvas.drawCircle(
      sun,
      31,
      Paint()
        ..color = const Color(0xFFFFF3B0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(sun, 22, Paint()..color = const Color(0xFFFFF4BD));

    final cloudPaint = Paint()
      ..color = theme.cloudColor.withValues(alpha: 0.88);
    for (var i = 0; i < 5; i++) {
      final x =
          (i * size.width / 4 + game.elapsedSeconds * 8) % (size.width + 90) -
              45;
      _drawCloud(
        canvas,
        Offset(x, size.height * (0.17 + (i % 2) * 0.08)),
        0.55 + (i % 3) * 0.12,
        cloudPaint,
      );
    }

    _paintFloatingIsland(
      canvas,
      size,
      (size.width * 0.18 - game.elapsedSeconds * 8) % (size.width + 120) - 50,
      size.height * 0.42,
      1.0,
    );
    _paintFloatingIsland(
      canvas,
      size,
      (size.width * 0.72 - game.elapsedSeconds * 8) % (size.width + 120) - 50,
      size.height * 0.38,
      0.72,
    );

    final mountainPaint = Paint()
      ..color = const Color(0xFF75C7B0).withValues(alpha: 0.56);
    final mountainPath = Path()
      ..moveTo(0, size.height * 0.78)
      ..lineTo(size.width * 0.12, size.height * 0.66)
      ..lineTo(size.width * 0.23, size.height * 0.78)
      ..lineTo(size.width * 0.38, size.height * 0.64)
      ..lineTo(size.width * 0.54, size.height * 0.78)
      ..lineTo(size.width * 0.68, size.height * 0.67)
      ..lineTo(size.width * 0.83, size.height * 0.78)
      ..lineTo(size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mountainPath, mountainPaint);

    final hills = Path()
      ..moveTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.72,
        size.width,
        size.height * 0.83,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF54C982));
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.93, size.width, size.height * 0.07),
      Paint()..color = const Color(0xFF329B54),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.93, size.width, 8),
      Paint()..color = const Color(0xFF9EE564),
    );
    final shrubPaint = Paint()..color = const Color(0xFF278C54);
    for (var i = 0; i < 12; i++) {
      final x = (i * size.width / 11 - game.elapsedSeconds * 18) % size.width;
      final y = size.height * (0.88 + (i % 3) * 0.012);
      canvas.drawCircle(Offset(x, y), 5 + (i % 2) * 2.0, shrubPaint);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawCircle(center, 17 * scale, paint);
    canvas.drawCircle(
      center.translate(18 * scale, -7 * scale),
      22 * scale,
      paint,
    );
    canvas.drawCircle(
      center.translate(39 * scale, 1 * scale),
      16 * scale,
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(20 * scale, 8 * scale),
        width: 58 * scale,
        height: 20 * scale,
      ),
      paint,
    );
  }

  void _paintFloatingIsland(
    Canvas canvas,
    Size size,
    double x,
    double y,
    double scale,
  ) {
    final land = Path()
      ..moveTo(x - 60 * scale, y)
      ..lineTo(x + 58 * scale, y)
      ..lineTo(x + 28 * scale, y + 28 * scale)
      ..lineTo(x + 5 * scale, y + 67 * scale)
      ..lineTo(x - 18 * scale, y + 38 * scale)
      ..close();
    canvas.drawPath(land, Paint()..color = const Color(0xFF946846));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y),
        width: 126 * scale,
        height: 23 * scale,
      ),
      Paint()..color = const Color(0xFF79C85A),
    );
    canvas.drawRect(
      Rect.fromLTWH(x - 55 * scale, y - 3 * scale, 110 * scale, 6 * scale),
      Paint()..color = const Color(0xFFB5E96F),
    );
    for (var i = 0; i < 3; i++) {
      final treeX = x + (i - 1) * 28 * scale;
      canvas.drawRect(
        Rect.fromLTWH(treeX - 2 * scale, y - 24 * scale, 4 * scale, 25 * scale),
        Paint()..color = const Color(0xFF76583A),
      );
      canvas.drawCircle(
        Offset(treeX, y - 28 * scale),
        11 * scale,
        Paint()
          ..color =
              i.isEven ? const Color(0xFF318D53) : const Color(0xFF51A85C),
      );
    }
  }

  void _paintNeonBackground(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          colors: [theme.topColor, theme.bottomColor, const Color(0xFF110A2A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    final sunCenter = Offset(size.width * 0.5, size.height * 0.32);
    final sunRadius = size.width * 0.27;
    final sunPath = Path()
      ..addOval(Rect.fromCircle(center: sunCenter, radius: sunRadius));
    canvas.drawPath(
      sunPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFAC73), Color(0xFFFF4EAA), Color(0xFF8B39C8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius)),
    );
    canvas.save();
    canvas.clipPath(sunPath);
    final stripePaint = Paint()
      ..color = const Color(0xFF32124F).withValues(alpha: 0.72);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          sunCenter.dx - sunRadius,
          sunCenter.dy + i * 16.0,
          sunRadius * 2,
          5 + i * 0.8,
        ),
        stripePaint,
      );
    }
    canvas.restore();

    final horizon = size.height * 0.72;
    final buildingPaint = Paint()..color = const Color(0xFF100B2C);
    for (var i = 0; i < 11; i++) {
      final width = size.width / 13;
      final x = i * size.width / 10.5 - width / 2;
      final height = size.height * (0.12 + ((i * 7) % 5) * 0.035);
      final rect = Rect.fromLTWH(
        x,
        horizon - height,
        width,
        height + size.height * 0.14,
      );
      canvas.drawRect(rect, buildingPaint);
      final edgeColor =
          i.isEven ? const Color(0xFFFC3ED6) : const Color(0xFF25E8FF);
      canvas.drawRect(
        Rect.fromLTWH(x, horizon - height, 2, height),
        Paint()..color = edgeColor.withValues(alpha: 0.72),
      );
      for (var row = 0; row < 4; row++) {
        final wy = horizon - height + 12 + row * 17.0;
        if (wy < horizon - 3) {
          canvas.drawRect(
            Rect.fromLTWH(x + width * 0.25, wy, width * 0.18, 3),
            Paint()..color = edgeColor.withValues(alpha: 0.7),
          );
        }
      }
    }

    final gridPaint = Paint()
      ..color = const Color(0xFF6B56D9).withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        Offset(size.width * 0.5 + i * 9.0, horizon),
        Offset(size.width * 0.5 + i * size.width * 0.12, size.height),
        gridPaint,
      );
    }
    for (var i = 0; i < 7; i++) {
      final t = i / 6;
      final y = horizon + (size.height - horizon) * t * t;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, size.width, 2),
      Paint()
        ..color = const Color(0xFFFF4AE1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }

  void _paintObstacle(Canvas canvas, Size size, Obstacle o) {
    if (theme.sceneStyle == SkySceneStyle.natural) {
      _paintNaturalObstacle(canvas, size, o);
      return;
    }
    if (theme.sceneStyle == SkySceneStyle.neonCity) {
      _paintNeonObstacle(canvas, size, o);
      return;
    }
    final gatePaint = Paint()
      ..shader = LinearGradient(
        colors: [theme.gateStartColor, theme.gateEndColor],
      ).createShader(Rect.fromLTWH(o.x, 0, Obstacle.width, size.height))
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = theme.gateStartColor.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    // Top bar of the energy gate.
    final topRect = RRect.fromLTRBAndCorners(
      o.x,
      0,
      o.x + Obstacle.width,
      o.gapTop,
      bottomLeft: const Radius.circular(10),
      bottomRight: const Radius.circular(10),
    );
    canvas.drawRRect(topRect, glowPaint);
    canvas.drawRRect(topRect, gatePaint);

    // Bottom bar of the energy gate.
    final bottomRect = RRect.fromLTRBAndCorners(
      o.x,
      o.gapBottom,
      o.x + Obstacle.width,
      size.height,
      topLeft: const Radius.circular(10),
      topRight: const Radius.circular(10),
    );
    canvas.drawRRect(bottomRect, glowPaint);
    canvas.drawRRect(bottomRect, gatePaint);
  }

  void _paintNaturalObstacle(Canvas canvas, Size size, Obstacle obstacle) {
    final pipePaint = Paint()
      ..shader = LinearGradient(
        colors: [theme.gateStartColor, theme.gateEndColor],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(obstacle.x, 0, Obstacle.width, size.height));
    final outline = Paint()
      ..color = const Color(0xFF315B2C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final highlight = Paint()
      ..color = const Color(0xFFC5F477).withValues(alpha: 0.88);

    final topBody = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        obstacle.x + 5,
        0,
        obstacle.x + Obstacle.width - 5,
        obstacle.gapTop - 17,
      ),
      const Radius.circular(5),
    );
    final topCap = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        obstacle.x - 4,
        obstacle.gapTop - 21,
        obstacle.x + Obstacle.width + 4,
        obstacle.gapTop,
      ),
      const Radius.circular(5),
    );
    final bottomCap = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        obstacle.x - 4,
        obstacle.gapBottom,
        obstacle.x + Obstacle.width + 4,
        obstacle.gapBottom + 21,
      ),
      const Radius.circular(5),
    );
    final bottomBody = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        obstacle.x + 5,
        obstacle.gapBottom + 17,
        obstacle.x + Obstacle.width - 5,
        size.height,
      ),
      const Radius.circular(5),
    );
    for (final pipe in [topBody, topCap, bottomCap, bottomBody]) {
      canvas.drawRRect(pipe, pipePaint);
      canvas.drawRRect(pipe, outline);
    }
    canvas.drawRect(
      Rect.fromLTWH(
        obstacle.x + 13,
        0,
        7,
        max(0.0, obstacle.gapTop - 22).toDouble(),
      ),
      highlight,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        obstacle.x + 13,
        obstacle.gapBottom + 23,
        7,
        max(0.0, size.height - obstacle.gapBottom - 23).toDouble(),
      ),
      highlight,
    );
  }

  void _paintNeonObstacle(Canvas canvas, Size size, Obstacle obstacle) {
    final glow = Paint()
      ..color = theme.gateStartColor.withValues(alpha: 0.75)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final edge = Paint()
      ..color = theme.gateStartColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final fill = Paint()
      ..color = const Color(0xFF1B123D).withValues(alpha: 0.94);
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(obstacle.x, 0, Obstacle.width, obstacle.gapTop),
      const Radius.circular(7),
    );
    final bottom = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        obstacle.x,
        obstacle.gapBottom,
        Obstacle.width,
        size.height - obstacle.gapBottom,
      ),
      const Radius.circular(7),
    );
    for (final gate in [top, bottom]) {
      canvas.drawRRect(gate, glow);
      canvas.drawRRect(gate, fill);
      canvas.drawRRect(gate, edge);
    }
    final capPaint = Paint()..color = const Color(0xFFFF3BD4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          obstacle.x - 5,
          obstacle.gapTop - 8,
          Obstacle.width + 10,
          8,
        ),
        const Radius.circular(4),
      ),
      capPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          obstacle.x - 5,
          obstacle.gapBottom,
          Obstacle.width + 10,
          8,
        ),
        const Radius.circular(4),
      ),
      capPaint,
    );
  }

  //coin
  void _paintCoin(Canvas canvas, Coin c) {
    final y = c.y - c.bobOffset;
    final paint = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(Offset(c.x, y), Coin.radius, paint);
    final innerPaint = Paint()..color = const Color(0xFFFFA000);
    canvas.drawCircle(Offset(c.x, y), Coin.radius * 0.5, innerPaint);
  }

  void _paintPowerUp(Canvas canvas, PowerUp p) {
    final color = switch (p.type) {
      PowerUpType.shield => Colors.cyanAccent,
      PowerUpType.speedBoost => Colors.yellowAccent,
      PowerUpType.coinMagnet => Colors.pinkAccent,
    };
    final paint = Paint()..color = color.withValues(alpha: 0.9);
    final glow = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(p.x, p.y), PowerUp.radius, glow);
    canvas.drawCircle(Offset(p.x, p.y), PowerUp.radius * 0.7, paint);

    final icon = switch (p.type) {
      PowerUpType.shield => Icons.shield,
      PowerUpType.speedBoost => Icons.bolt,
      PowerUpType.coinMagnet => Icons.attractions,
    };
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: PowerUp.radius,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.black87,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(p.x - textPainter.width / 2, p.y - textPainter.height / 2),
    );
  }

  void _paintPlayer(Canvas canvas) {
    final player = game.player;
    canvas.save();
    canvas.translate(player.x, player.y);

    final painter = CharacterPainter(
      bodyColor: character.bodyColor,
      accentColor: character.accentColor,
      design: character.design,
      rotation: player.rotation,
      shieldActive: player.shieldActive,
      wingPhase: game.elapsedSeconds * 9,
    );
    const rectSize = Size(Player.radius * 2.4, Player.radius * 2.4);
    canvas.translate(-rectSize.width / 2, -rectSize.height / 2);
    painter.paint(canvas, rectSize);

    canvas.restore();
  }

  void _paintFeathers(Canvas canvas) {
    for (final particle in game.featherParticles) {
      final color = Color.lerp(
        const Color(0xFFFFE76A),
        const Color(0xFFFF4F71),
        (particle.age / particle.lifetime).clamp(0.0, 1.0),
      )!;
      final paint = Paint()..color = color.withValues(alpha: particle.opacity);
      canvas.save();
      canvas.translate(particle.x, particle.y);
      canvas.rotate(particle.age * 5);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size * 1.8,
          height: particle.size,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;
}
