import 'dart:math';
import 'package:flutter/material.dart';
import '../models/character_model.dart';

class CharacterPainter extends CustomPainter {
  final Color bodyColor;
  final Color accentColor;
  final CharacterDesign design;
  final double rotation;
  final bool shieldActive;
  final double wingPhase;

  CharacterPainter({
    required this.bodyColor,
    required this.accentColor,
    this.design = CharacterDesign.flyer,
    this.rotation = 0,
    this.shieldActive = false,
    this.wingPhase = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final r = min(size.width, size.height) / 2;

    if (shieldActive) {
      final shieldPaint = Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(Offset.zero, r * 1.25, shieldPaint);
    }

    switch (design) {
      case CharacterDesign.flyer:
        _paintFlyer(canvas, r, wingPhase);
        break;
      case CharacterDesign.rocket:
        _paintRocket(canvas, r, wingPhase);
        break;
      case CharacterDesign.starship:
        canvas.translate(0, sin(wingPhase) * r * 0.08);
        canvas.rotate(sin(wingPhase * 0.5) * 0.08);
        _paintStarship(canvas, r);
        break;
      case CharacterDesign.dragon:
        _paintDragon(canvas, r, wingPhase);
        break;
      case CharacterDesign.phoenixDrone:
        canvas.translate(0, sin(wingPhase * 0.75) * r * 0.05);
        _paintPhoenixDrone(canvas, r, wingPhase);
        break;
    }

    canvas.restore();
  }

  void _paintFlyer(Canvas canvas, double r, double phase) {
    final wingLift = sin(phase) * 0.38;
    final tail = Path()
      ..moveTo(-r * 0.53, -r * 0.04)
      ..quadraticBezierTo(-r * 1.12, -r * 0.38, -r * 1.08, -r * 0.70)
      ..quadraticBezierTo(-r * 0.58, -r * 0.55, -r * 0.30, -r * 0.28)
      ..quadraticBezierTo(-r * 0.86, r * 0.10, -r * 1.00, r * 0.46)
      ..quadraticBezierTo(-r * 0.55, r * 0.38, -r * 0.22, r * 0.24)
      ..close();
    canvas.drawPath(
      tail,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFD166), Color(0xFFFF9F43)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    canvas.save();
    canvas.translate(-r * 0.17, -r * 0.12);
    canvas.rotate(-0.18 - wingLift);
    final farWing = Path()
      ..moveTo(-r * 0.12, r * 0.10)
      ..cubicTo(
          -r * 0.82, -r * 0.10, -r * 1.14, -r * 0.82, -r * 0.64, -r * 1.02)
      ..cubicTo(-r * 0.12, -r * 1.18, r * 0.25, -r * 0.48, r * 0.38, -r * 0.12)
      ..quadraticBezierTo(r * 0.10, r * 0.22, -r * 0.12, r * 0.10)
      ..close();
    canvas.drawPath(
      farWing,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF73E5E8), Color(0xFF2DA9D1), Color(0xFF2876B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.restore();

    final body = Path()
      ..moveTo(-r * 0.82, -r * 0.05)
      ..cubicTo(-r * 0.72, -r * 0.66, r * 0.04, -r * 0.78, r * 0.55, -r * 0.43)
      ..quadraticBezierTo(r * 0.82, -r * 0.23, r * 1.03, 0)
      ..quadraticBezierTo(r * 0.77, r * 0.20, r * 0.48, r * 0.45)
      ..cubicTo(r * 0.02, r * 0.77, -r * 0.65, r * 0.51, -r * 0.82, -r * 0.05)
      ..close();
    canvas.drawShadow(body, const Color(0xFF174C75), r * 0.17, false);
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF83F0E4), Color(0xFF39C7DF), Color(0xFF2996D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    final belly = Path()
      ..moveTo(-r * 0.27, r * 0.35)
      ..quadraticBezierTo(r * 0.10, r * 0.10, r * 0.53, r * 0.14)
      ..quadraticBezierTo(r * 0.28, r * 0.56, -r * 0.12, r * 0.49)
      ..quadraticBezierTo(-r * 0.32, r * 0.47, -r * 0.27, r * 0.35)
      ..close();
    canvas.drawPath(
      belly,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF0C8), Color(0xFFFFCC79)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.55)),
    );

    final beak = Path()
      ..moveTo(r * 0.74, -r * 0.13)
      ..quadraticBezierTo(r * 1.02, -r * 0.13, r * 1.19, 0)
      ..quadraticBezierTo(r * 0.98, r * 0.16, r * 0.72, r * 0.12)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFFFA43A));
    canvas.drawPath(
      beak,
      Paint()
        ..color = const Color(0xFFFFD16E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.055
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r * 0.43, -r * 0.22),
        width: r * 0.38,
        height: r * 0.46,
      ),
      Paint()..color = const Color(0xFF123B5E),
    );
    canvas.drawCircle(
        Offset(r * 0.49, -r * 0.30), r * 0.075, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(r * 0.29, r * 0.03), r * 0.07,
        Paint()..color = const Color(0xFFFF9C9B).withValues(alpha: 0.82));

    canvas.save();
    canvas.translate(-r * 0.16, r * 0.06);
    canvas.rotate(0.10 + wingLift * 0.65);
    final nearWing = Path()
      ..moveTo(-r * 0.15, r * 0.04)
      ..cubicTo(-r * 0.66, r * 0.20, -r * 0.75, r * 0.77, -r * 0.34, r * 0.83)
      ..cubicTo(r * 0.06, r * 0.89, r * 0.22, r * 0.43, r * 0.17, r * 0.20)
      ..quadraticBezierTo(r * 0.02, r * 0.34, -r * 0.15, r * 0.04)
      ..close();
    canvas.drawPath(
      nearWing,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB3FFF0), Color(0xFF50D7D8), Color(0xFF2997C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawPath(
      nearWing,
      Paint()
        ..color = const Color(0xFFD8FFF4).withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.04,
    );
    canvas.restore();
  }

  void _paintRocket(Canvas canvas, double r, double phase) {
    final flicker = 0.86 + (sin(phase * 2.2) + 1) * 0.12;
    final flame = Path()
      ..moveTo(-r * 0.62, -r * 0.15)
      ..quadraticBezierTo(
          -r * 1.28 * flicker, -r * 0.42, -r * 1.15 * flicker, 0)
      ..quadraticBezierTo(-r * 1.25 * flicker, r * 0.42, -r * 0.62, r * 0.15)
      ..close();
    canvas.drawPath(flame, Paint()..color = const Color(0xFFFF633D));
    final innerFlame = Path()
      ..moveTo(-r * 0.60, -r * 0.08)
      ..quadraticBezierTo(-r * 0.97 * flicker, 0, -r * 0.60, r * 0.08)
      ..close();
    canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFFE27A));

    final fins = Path()
      ..moveTo(-r * 0.36, -r * 0.28)
      ..quadraticBezierTo(-r * 0.80, -r * 0.84, -r * 0.92, -r * 0.72)
      ..quadraticBezierTo(-r * 0.86, -r * 0.24, -r * 0.60, -r * 0.10)
      ..close()
      ..moveTo(-r * 0.36, r * 0.28)
      ..quadraticBezierTo(-r * 0.80, r * 0.84, -r * 0.92, r * 0.72)
      ..quadraticBezierTo(-r * 0.86, r * 0.24, -r * 0.60, r * 0.10)
      ..close();
    canvas.drawPath(fins, Paint()..color = const Color(0xFFFF8958));

    final body = Path()
      ..moveTo(-r * 0.72, -r * 0.35)
      ..quadraticBezierTo(-r * 0.34, -r * 0.47, r * 0.46, -r * 0.34)
      ..quadraticBezierTo(r * 0.87, -r * 0.20, r * 1.02, 0)
      ..quadraticBezierTo(r * 0.80, r * 0.27, r * 0.45, r * 0.36)
      ..quadraticBezierTo(-r * 0.32, r * 0.48, -r * 0.72, r * 0.32)
      ..quadraticBezierTo(-r * 0.94, 0, -r * 0.72, -r * 0.35)
      ..close();
    canvas.drawShadow(body, const Color(0xFF713C28), r * 0.14, false);
    canvas.drawPath(
        body,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFF0A6), Color(0xFFFFC94D), Color(0xFFE98237)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(r * 0.47, -r * 0.15),
            width: r * 0.32,
            height: r * 0.38),
        Paint()..color = const Color(0xFF563A45));
    canvas.drawCircle(
        Offset(r * 0.52, -r * 0.22), r * 0.065, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(r * 0.24, r * 0.18), r * 0.07,
        Paint()..color = const Color(0xFFFF8D7B));
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(-r * 0.14, 0), width: r * 0.46, height: r * 0.18),
        Paint()..color = Colors.white.withValues(alpha: 0.52));
    for (var i = 0; i < 2; i++) {
      final t = phase * 1.8 + i * pi;
      canvas.drawCircle(
          Offset(-r * (0.94 + (sin(t) + 1) * 0.12), cos(t) * r * 0.16),
          r * 0.045,
          Paint()..color = const Color(0xFFFFE27A).withValues(alpha: 0.8));
    }
  }

  void _paintStarship(Canvas canvas, double r) {
    final orbitPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.09;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 1.95, height: r * 0.82),
      orbitPaint,
    );

    final star = _roundedStarPath(r);
    canvas.drawShadow(star, const Color(0xFF512B76), r * 0.16, false);
    canvas.drawPath(
        star,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFE5B5FF), Color(0xFFAA71E9), Color(0xFF65DDE7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)));
    canvas.drawPath(
        star,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.52)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.045);
    for (final eyeX in [-r * 0.20, r * 0.20]) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(eyeX, -r * 0.03),
              width: r * 0.19,
              height: r * 0.29),
          Paint()..color = const Color(0xFF35234D));
      canvas.drawCircle(Offset(eyeX + r * 0.025, -r * 0.09), r * 0.04,
          Paint()..color = Colors.white);
    }
    canvas.drawArc(
        Rect.fromCenter(center: Offset.zero, width: r * 0.32, height: r * 0.22),
        0.15,
        pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFF744477)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.045
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(Offset(-r * 0.46, r * 0.09), r * 0.08,
        Paint()..color = const Color(0xFFFFB0D2).withValues(alpha: 0.72));
    canvas.drawCircle(Offset(r * 0.46, r * 0.09), r * 0.08,
        Paint()..color = const Color(0xFFFFB0D2).withValues(alpha: 0.72));
    for (var i = 0; i < 3; i++) {
      final angle = wingPhase * 0.7 + i * (pi * 2 / 3);
      final sparkle = Offset(cos(angle) * r * 1.06, sin(angle) * r * 1.06);
      canvas.drawCircle(sparkle, r * (0.035 + (i % 2) * 0.015),
          Paint()..color = const Color(0xFFB8FFFF).withValues(alpha: 0.75));
    }
  }

  void _paintDragon(Canvas canvas, double r, double phase) {
    final wingAngle = sin(phase) * 0.22;
    final accentPaint = Paint()..color = const Color(0xFFFF9B45);
    final wings = Path()
      ..moveTo(-r * 0.24, -r * 0.12)
      ..cubicTo(-r * 0.63, -r * 0.57 - wingAngle * r, -r * 0.98,
          -r * 0.60 - wingAngle * r, -r * 0.91, -r * 0.13)
      ..quadraticBezierTo(-r * 0.61, -r * 0.08, -r * 0.24, -r * 0.12)
      ..close()
      ..moveTo(-r * 0.24, r * 0.10)
      ..cubicTo(-r * 0.63, r * 0.55 + wingAngle * r, -r * 0.98,
          r * 0.58 + wingAngle * r, -r * 0.91, r * 0.12)
      ..quadraticBezierTo(-r * 0.61, r * 0.08, -r * 0.24, r * 0.10)
      ..close();
    canvas.drawPath(wings, accentPaint);

    final tailFlame = Path()
      ..moveTo(-r * 0.57, 0)
      ..quadraticBezierTo(-r * 1.12, -r * 0.36, -r * 0.92, -r * 0.68)
      ..quadraticBezierTo(-r * 0.45, -r * 0.50, -r * 0.28, -r * 0.26)
      ..quadraticBezierTo(-r * 0.75, 0, -r * 0.28, r * 0.26)
      ..quadraticBezierTo(-r * 0.45, r * 0.50, -r * 0.92, r * 0.68)
      ..quadraticBezierTo(-r * 1.12, r * 0.36, -r * 0.57, 0)
      ..close();
    canvas.drawPath(tailFlame, accentPaint);

    final body = Path()
      ..moveTo(-r * 0.68, -r * 0.10)
      ..cubicTo(-r * 0.54, -r * 0.65, r * 0.20, -r * 0.64, r * 0.62, -r * 0.30)
      ..quadraticBezierTo(r * 0.91, -r * 0.12, r * 1.02, 0)
      ..quadraticBezierTo(r * 0.78, r * 0.30, r * 0.40, r * 0.44)
      ..cubicTo(-r * 0.07, r * 0.66, -r * 0.62, r * 0.44, -r * 0.68, -r * 0.10)
      ..close();
    canvas.drawShadow(body, const Color(0xFF572A3B), r * 0.14, false);
    canvas.drawPath(
        body,
        Paint()
          ..shader = const LinearGradient(colors: [
            Color(0xFFFFB35B),
            Color(0xFFF05B45),
            Color(0xFFC93348)
          ], begin: Alignment.topCenter, end: Alignment.bottomCenter)
              .createShader(Rect.fromCircle(center: Offset.zero, radius: r)));

    final horns = Path()
      ..moveTo(r * 0.12, -r * 0.34)
      ..lineTo(r * 0.34, -r * 0.78)
      ..lineTo(r * 0.46, -r * 0.25)
      ..close()
      ..moveTo(r * 0.4, -r * 0.25)
      ..lineTo(r * 0.7, -r * 0.58)
      ..lineTo(r * 0.67, -r * 0.08)
      ..close();
    canvas.drawPath(horns, accentPaint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(r * 0.48, -r * 0.16),
            width: r * 0.28,
            height: r * 0.34),
        Paint()..color = const Color(0xFF54273D));
    canvas.drawCircle(
        Offset(r * 0.52, -r * 0.23), r * 0.06, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(r * 0.25, r * 0.12), r * 0.07,
        Paint()..color = const Color(0xFFFFB0A1));
    final belly = Path()
      ..moveTo(-r * 0.18, r * 0.28)
      ..quadraticBezierTo(r * 0.2, r * 0.08, r * 0.56, r * 0.13)
      ..quadraticBezierTo(r * 0.28, r * 0.48, -r * 0.10, r * 0.43)
      ..close();
    canvas.drawPath(belly, Paint()..color = const Color(0xFFFFD270));
    for (var i = 0; i < 2; i++) {
      final t = phase * 1.5 + i * pi;
      canvas.drawCircle(
          Offset(-r * 0.92 - (sin(t) + 1) * r * 0.07, cos(t) * r * 0.24),
          r * 0.035,
          Paint()..color = const Color(0xFFFFD56B).withValues(alpha: 0.8));
    }
  }

  void _paintPhoenixDrone(Canvas canvas, double r, double phase) {
    _paintPhoenixWing(canvas, r, phase, false);
    _paintPhoenixWing(canvas, r, phase, true);

    final tail = Path()
      ..moveTo(-r * 0.48, r * 0.08)
      ..quadraticBezierTo(-r * 1.18, r * 0.34, -r * 0.98, r * 0.88)
      ..quadraticBezierTo(-r * 0.72, r * 0.64, -r * 0.30, r * 0.48)
      ..quadraticBezierTo(-r * 0.70, r * 0.43, -r * 0.48, r * 0.08)
      ..close();
    canvas.drawPath(
      tail,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFFF3D5A), Color(0xFF8B164A)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    final body = Path()
      ..moveTo(-r * 0.70, -r * 0.18)
      ..quadraticBezierTo(-r * 0.36, -r * 0.66, r * 0.24, -r * 0.48)
      ..quadraticBezierTo(r * 0.62, -r * 0.36, r * 0.76, -r * 0.10)
      ..lineTo(r * 1.02, 0)
      ..lineTo(r * 0.75, r * 0.14)
      ..quadraticBezierTo(r * 0.38, r * 0.58, -r * 0.24, r * 0.46)
      ..quadraticBezierTo(-r * 0.66, r * 0.34, -r * 0.70, -r * 0.18)
      ..close();
    canvas.drawShadow(body, const Color(0xFF160822), r * 0.12, false);
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB63D55), Color(0xFF39163E), Color(0xFF170E2E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.8,
            height: r * 1.2,
          ),
        ),
    );

    final chest = Path()
      ..moveTo(-r * 0.22, -r * 0.25)
      ..quadraticBezierTo(r * 0.22, -r * 0.12, r * 0.36, r * 0.12)
      ..quadraticBezierTo(r * 0.05, r * 0.44, -r * 0.28, r * 0.25)
      ..close();
    canvas.drawPath(
      chest,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFEE58), Color(0xFFFF5A36), Color(0xFFCE2858)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.5)),
    );

    canvas.drawCircle(
      Offset(r * 0.45, -r * 0.30),
      r * 0.31,
      Paint()..color = const Color(0xFF612040),
    );
    canvas.drawCircle(
      Offset(r * 0.52, -r * 0.31),
      r * 0.105,
      Paint()
        ..color = const Color(0xFFFF814A)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
    );
    canvas.drawCircle(
      Offset(r * 0.52, -r * 0.31),
      r * 0.065,
      Paint()..color = const Color(0xFFFFF3A0),
    );
    final beak = Path()
      ..moveTo(r * 0.73, -r * 0.12)
      ..lineTo(r * 1.12, 0)
      ..lineTo(r * 0.72, r * 0.08)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFFFA63D));
    canvas.drawCircle(
      Offset(-r * 0.28, -r * 0.04),
      r * 0.16,
      Paint()
        ..color = const Color(0xFFB3F7FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07,
    );
  }

  void _paintPhoenixWing(Canvas canvas, double r, double phase, bool lower) {
    canvas.save();
    canvas.translate(-r * 0.16, lower ? r * 0.08 : -r * 0.08);
    if (lower) canvas.scale(1, -1);
    canvas.rotate(-0.14 + sin(phase) * 0.34);

    final wing = Path()
      ..moveTo(-r * 0.06, 0)
      ..quadraticBezierTo(-r * 0.25, -r * 0.36, -r * 0.34, -r * 0.96)
      ..lineTo(-r * 0.02, -r * 0.69)
      ..lineTo(r * 0.08, -r * 1.22)
      ..lineTo(r * 0.26, -r * 0.73)
      ..lineTo(r * 0.57, -r * 1.08)
      ..lineTo(r * 0.48, -r * 0.56)
      ..quadraticBezierTo(r * 0.33, -r * 0.13, -r * 0.06, 0)
      ..close();
    canvas.drawPath(
      wing,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF176), Color(0xFFFF7043), Color(0xFFCF246C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(-r * 0.4, -r * 1.25, r, r * 1.3)),
    );
    final featherPaint = Paint()
      ..color = const Color(0xFFFFD86A).withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.045
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final offset = i * r * 0.17;
      final feather = Path()
        ..moveTo(-r * 0.06 + offset, -r * 0.12)
        ..quadraticBezierTo(
          -r * 0.1 + offset,
          -r * 0.46,
          -r * 0.12 + offset,
          -r * (0.86 + (2 - i) * 0.08),
        );
      canvas.drawPath(feather, featherPaint);
    }
    canvas.restore();
  }

  Path _roundedStarPath(double r) {
    final points = <Offset>[];
    for (var i = 0; i < 10; i++) {
      final angle = -pi / 2 + i * pi / 5;
      final radius = i.isEven ? r * 0.94 : r * 0.48;
      points.add(Offset(cos(angle) * radius, sin(angle) * radius));
    }
    final path = Path()
      ..moveTo(
          (points[9].dx + points[0].dx) / 2, (points[9].dy + points[0].dy) / 2);
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final next = points[(i + 1) % points.length];
      path.quadraticBezierTo(point.dx, point.dy, (point.dx + next.dx) / 2,
          (point.dy + next.dy) / 2);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant CharacterPainter oldDelegate) {
    return oldDelegate.bodyColor != bodyColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.design != design ||
        oldDelegate.rotation != rotation ||
        oldDelegate.shieldActive != shieldActive ||
        oldDelegate.wingPhase != wingPhase;
  }
}
