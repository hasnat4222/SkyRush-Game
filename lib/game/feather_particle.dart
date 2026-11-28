import 'dart:math' as math;

class FeatherParticle {
  double x;
  double y;
  double velocityX;
  double velocityY;
  double age = 0;
  final double lifetime;
  final double size;

  FeatherParticle({
    required this.x,
    required this.y,
    required this.velocityX,
    required this.velocityY,
    required this.lifetime,
    required this.size,
  });

  void update(double dt) {
    age += dt;
    x += velocityX * dt;
    y += velocityY * dt;
    velocityY += 28 * dt;
    velocityX *= math.exp(-0.25 * dt);
  }

  bool get isFinished => age >= lifetime;
  double get opacity => (1 - age / lifetime).clamp(0.0, 1.0).toDouble();
}
