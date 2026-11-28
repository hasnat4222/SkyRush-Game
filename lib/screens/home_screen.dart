import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/character_model.dart';
import '../models/sky_theme_model.dart';
import '../services/storage_service.dart';
import '../widgets/character_painter.dart';
import '../widgets/game_button.dart';
import 'character_screen.dart';
import 'achievement_screen.dart';
import 'settings_screen.dart';
import 'high_score_screen.dart';
import 'theme_screen.dart';
import 'difficulty_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _storage = StorageService.instance;
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient =
        AnimationController(vsync: this, duration: const Duration(seconds: 28))
          ..repeat();
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Future<void> _refresh() async => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _ambient,
        builder: (context, _) {
          final theme = SkyThemeModel.byId(_storage.selectedSkyThemeId);
          final character = CharacterModel.byId(_storage.selectedCharacterId);
          final topColor =
              theme.id == 'blue_sky' ? const Color(0xFF0F2027) : theme.topColor;
          final bottomColor = theme.id == 'blue_sky'
              ? const Color(0xFF2C5364)
              : theme.bottomColor;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 650),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [topColor, bottomColor],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                    painter: _HomeAtmospherePainter(_ambient.value, theme)),
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.monetization_on,
                                  color: Color(0xFFFFD54F),
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 280),
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                    opacity: animation,
                                    child: ScaleTransition(
                                        scale: animation, child: child),
                                  ),
                                  child: Text(
                                    '${_storage.coins}',
                                    key: ValueKey(_storage.coins),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      AnimatedBuilder(
                        animation: _ambient,
                        builder: (context, _) => Text(
                          'SKYRUSH',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 4,
                            shadows: [
                              Shadow(
                                  color: Colors.white.withValues(
                                      alpha: 0.15 +
                                          math.sin(_ambient.value *
                                                  math.pi *
                                                  2) *
                                              0.10),
                                  blurRadius: 9 +
                                      math.sin(_ambient.value * math.pi * 2) *
                                          3)
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dodge. Fly. Survive.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.8),
                          letterSpacing: 1.2,
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                width: 72,
                                height: 72,
                                child: CustomPaint(
                                    painter: CharacterPainter(
                                        bodyColor: character.bodyColor,
                                        accentColor: character.accentColor,
                                        design: character.design,
                                        wingPhase:
                                            _ambient.value * math.pi * 2))),
                            const SizedBox(width: 14),
                            Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('BEST SCORE',
                                      style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.4)),
                                  Text('${_storage.bestScore}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 23,
                                          fontWeight: FontWeight.w900)),
                                ]),
                          ],
                        ),
                      ),
                      GameButton(
                        label: 'PLAY',
                        icon: Icons.play_arrow,
                        colors: const [Color(0xFF43E97B), Color(0xFF38F9D7)],
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const DifficultyScreen()),
                          );
                          _refresh();
                        },
                      ),
                      const SizedBox(height: 16),
                      GameButton(
                        label: 'Characters',
                        icon: Icons.emoji_people,
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const CharacterScreen()),
                          );
                          _refresh();
                        },
                      ),
                      const SizedBox(height: 16),
                      GameButton(
                        label: 'Achievements',
                        icon: Icons.emoji_events,
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AchievementScreen(),
                            ),
                          );
                          _refresh();
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _menuShortcut(
                            icon: Icons.leaderboard,
                            label: 'High Score',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const HighScoreScreen(),
                              ),
                            ),
                          ),
                          _menuShortcut(
                            icon: Icons.palette,
                            label: 'Sky Themes',
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const ThemeScreen()),
                              );
                              _refresh();
                            },
                          ),
                          _menuShortcut(
                            icon: Icons.settings,
                            label: 'Settings',
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              );
                              _refresh();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _menuShortcut({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            onTap();
          },
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeAtmospherePainter extends CustomPainter {
  final double phase;
  final SkyThemeModel theme;

  const _HomeAtmospherePainter(this.phase, this.theme);

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader = RadialGradient(colors: [
        theme.cloudColor.withValues(alpha: 0.12),
        Colors.transparent
      ]).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.30),
          radius: size.width * 0.75));
    canvas.drawRect(Offset.zero & size, glow);
    for (var i = 0; i < 9; i++) {
      final y = size.height * (0.12 + i * 0.095);
      final drift = ((phase + i * 0.137) % 1.0);
      final x = ((drift * 1.3 - 0.15) * size.width);
      final alpha = 0.10 + (i % 3) * 0.035;
      final cloud = Paint()..color = theme.cloudColor.withValues(alpha: alpha);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, y),
              width: size.width * 0.22,
              height: 9 + i % 3 * 3),
          cloud);
    }
    for (var i = 0; i < 18; i++) {
      final x = size.width * ((i * 0.618) % 1);
      final y =
          size.height * ((i * 0.371 + phase * (i.isEven ? 0.06 : -0.04)) % 1);
      canvas.drawCircle(
          Offset(x, y),
          1.1 + (i % 3) * 0.35,
          Paint()
            ..color =
                theme.cloudColor.withValues(alpha: 0.16 + (i % 2) * 0.08));
    }
  }

  @override
  bool shouldRepaint(covariant _HomeAtmospherePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.theme.id != theme.id;
}
