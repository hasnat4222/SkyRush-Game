import 'package:flutter/material.dart';
import '../models/sky_theme_model.dart';
import '../services/storage_service.dart';
import '../widgets/game_button.dart';

class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  final _storage = StorageService.instance;
  bool _purchaseInProgress = false;

  Future<void> _select(SkyThemeModel theme) async {
    await _storage.setSelectedSkyTheme(theme.id);
    setState(() {});
  }

  Future<void> _unlock(SkyThemeModel theme) async {
    if (_purchaseInProgress ||
        _storage.unlockedSkyThemeIds.contains(theme.id)) {
      return;
    }
    setState(() => _purchaseInProgress = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Unlock ${theme.name}?'),
          content: Text('Spend ${theme.cost} coins to unlock this theme?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('Unlock · ${theme.cost}'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final purchased = await _storage.purchaseSkyTheme(theme.id, theme.cost);
      if (!mounted) return;
      if (!purchased) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Not Enough Coins! Need ${theme.cost}.')),
        );
        return;
      }
      await _storage.setSelectedSkyTheme(theme.id);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${theme.name} theme unlocked!')));
    } finally {
      if (mounted) setState(() => _purchaseInProgress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = _storage.unlockedSkyThemeIds;
    final selected = _storage.selectedSkyThemeId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sky Themes'),
        backgroundColor: const Color(0xFF2C5364),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on,
                    color: Color(0xFFFFD54F),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_storage.coins}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: SkyThemeModel.all.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final theme = SkyThemeModel.all[index];
            final isUnlocked = unlocked.contains(theme.id);
            final isSelected = selected == theme.id;

            return Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected ? Colors.greenAccent : Colors.transparent,
                  width: 3,
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomPaint(
                        painter: _ThemePreviewPainter(theme),
                        child: Center(
                          child: Icon(
                            Icons.flight,
                            size: 28,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    theme.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (!isUnlocked)
                    Text(
                      theme.cost == 0 ? 'Free' : '${theme.cost} coins',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  const Spacer(),
                  if (isSelected)
                    const Text(
                      'SELECTED',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    IgnorePointer(
                      ignoring: _purchaseInProgress,
                      child: GameButton(
                        label: isUnlocked
                            ? 'Select'
                            : _purchaseInProgress
                                ? 'Please wait'
                                : 'Unlock',
                        width: 130,
                        height: 40,
                        colors: isUnlocked
                            ? const [Color(0xFF43E97B), Color(0xFF38F9D7)]
                            : const [Color(0xFFFF7043), Color(0xFFFFB300)],
                        onPressed: () =>
                            isUnlocked ? _select(theme) : _unlock(theme),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ThemePreviewPainter extends CustomPainter {
  final SkyThemeModel theme;

  const _ThemePreviewPainter(this.theme);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          colors: [theme.topColor, theme.bottomColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bounds),
    );

    switch (theme.sceneStyle) {
      case SkySceneStyle.natural:
        canvas.drawCircle(
          Offset(size.width * 0.76, size.height * 0.22),
          12,
          Paint()..color = const Color(0xFFFFF1B2),
        );
        for (final point in [
          Offset(size.width * 0.2, size.height * 0.25),
          Offset(size.width * 0.46, size.height * 0.15),
        ]) {
          final cloudPaint = Paint()..color = theme.cloudColor;
          canvas.drawCircle(point, 9, cloudPaint);
          canvas.drawCircle(point.translate(10, -3), 12, cloudPaint);
          canvas.drawCircle(point.translate(22, 1), 8, cloudPaint);
        }
        final island = Path()
          ..moveTo(size.width * 0.2, size.height * 0.53)
          ..lineTo(size.width * 0.5, size.height * 0.53)
          ..lineTo(size.width * 0.42, size.height * 0.7)
          ..lineTo(size.width * 0.33, size.height * 0.84)
          ..lineTo(size.width * 0.26, size.height * 0.67)
          ..close();
        canvas.drawPath(island, Paint()..color = const Color(0xFF98714F));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.35, size.height * 0.54),
            width: size.width * 0.34,
            height: 12,
          ),
          Paint()..color = const Color(0xFF78C858),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * 0.91, size.width, size.height * 0.09),
          Paint()..color = const Color(0xFF48B75E),
        );
        _drawPipePair(canvas, size, const Color(0xFF7ED13B), false);
        break;
      case SkySceneStyle.neonCity:
        final sun = Offset(size.width * 0.5, size.height * 0.37);
        canvas.drawCircle(
          sun,
          size.width * 0.25,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFB06E), Color(0xFFFA3FAD)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(
              Rect.fromCircle(center: sun, radius: size.width * 0.25),
            ),
        );
        for (var i = 0; i < 6; i++) {
          final buildingWidth = size.width / 9;
          final x = i * size.width / 5.5;
          final height = size.height * (0.18 + (i % 3) * 0.08);
          canvas.drawRect(
            Rect.fromLTWH(
              x,
              size.height * 0.72 - height,
              buildingWidth,
              height + size.height * 0.28,
            ),
            Paint()..color = const Color(0xFF130D31),
          );
          canvas.drawRect(
            Rect.fromLTWH(x, size.height * 0.72 - height, 2, height),
            Paint()
              ..color =
                  i.isEven ? const Color(0xFF2BEAFF) : const Color(0xFFFF4ADE),
          );
        }
        final gridPaint = Paint()
          ..color = const Color(0xFFAA46E4).withValues(alpha: 0.65)
          ..strokeWidth = 1;
        for (var i = 0; i < 5; i++) {
          canvas.drawLine(
            Offset(size.width * 0.5 + i * 4, size.height * 0.73),
            Offset(size.width * (0.12 + i * 0.2), size.height),
            gridPaint,
          );
        }
        _drawPipePair(canvas, size, const Color(0xFF31F4FF), true);
        break;
      case SkySceneStyle.classic:
        final cloudPaint = Paint()
          ..color = theme.cloudColor.withValues(alpha: 0.72);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.24, size.height * 0.26),
            width: 52,
            height: 19,
          ),
          cloudPaint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.73, size.height * 0.36),
            width: 42,
            height: 16,
          ),
          cloudPaint,
        );
        _drawPipePair(canvas, size, theme.gateStartColor, true);
        break;
    }
  }

  void _drawPipePair(Canvas canvas, Size size, Color color, bool neon) {
    final paint = Paint()..color = color;
    final edge = Paint()
      ..color =
          neon ? Colors.white.withValues(alpha: 0.8) : const Color(0xFF35572D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final x = size.width * 0.78;
    final width = size.width * 0.12;
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, 0, width, size.height * 0.35),
      const Radius.circular(3),
    );
    final bottom = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, size.height * 0.62, width, size.height * 0.38),
      const Radius.circular(3),
    );
    for (final pipe in [top, bottom]) {
      if (neon) {
        canvas.drawRRect(
          pipe,
          Paint()
            ..color = color.withValues(alpha: 0.65)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      }
      canvas.drawRRect(pipe, paint);
      canvas.drawRRect(pipe, edge);
    }
  }

  @override
  bool shouldRepaint(covariant _ThemePreviewPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id;
}
