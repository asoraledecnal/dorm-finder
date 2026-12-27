import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Colours of the evening scenes. They are the same in light and dark mode.
abstract final class Evening {
  static const night = Color(0xFF241A3A);
  static const dusk = Color(0xFF5B2F4F);
  static const glow = Color(0xFFF0A05A);
  static const far = Color(0xFF4A2A45);
  static const ground = Color(0xFF1F1730);
  static const lamp = Color(0xFFFFD27A);
}

enum Scene { city, mountains, campus, sea }

/// A town at dusk with lit windows. Drawn by the app, so it works offline and
/// has no photo licence. It is decoration, not a picture of the real place.
class CityLights extends StatelessWidget {
  const CityLights({
    super.key,
    required this.height,
    this.scene = Scene.city,
    this.seed = 7,
    this.showHome = false,
  });

  final double height;
  final Scene scene;
  final int seed;

  /// Draws a small house with its lights on, in front.
  final bool showHome;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ClipRect(
          child: CustomPaint(painter: _Painter(scene, seed, showHome)),
        ),
      ),
    ),
  );
}

class _Painter extends CustomPainter {
  const _Painter(this.scene, this.seed, this.showHome);

  final Scene scene;
  final int seed;
  final bool showHome;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(seed);
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Evening.dusk, Color(0xFFB4583F), Evening.glow],
          stops: [0, 0.6, 1],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(
      Offset(w * 0.82, h * 0.24),
      h * 0.11,
      Paint()..color = const Color(0xFFFFE9C2),
    );

    switch (scene) {
      case Scene.city:
        _buildings(canvas, size, random, 0.35, 0.8, Evening.far, 0.25);
        _buildings(canvas, size, random, 0.18, 0.6, Evening.ground, 0.45);
      case Scene.mountains:
        _hill(canvas, size, Evening.far, 0.35, 0.3);
        _hill(canvas, size, const Color(0xFF33203D), 0.55, 2.2);
        _houses(canvas, size, random);
        _trees(canvas, size, random, pine: true);
      case Scene.campus:
        _hill(canvas, size, Evening.far, 0.45, 1);
        _buildings(canvas, size, random, 0.15, 0.3, Evening.ground, 0.5);
        _trees(canvas, size, random, pine: false);
      case Scene.sea:
        _buildings(canvas, size, random, 0.3, 0.65, Evening.far, 0.4);
        _sea(canvas, size, random);
    }
    if (showHome) _home(canvas, Offset(w * 0.12, h), h * 0.5);
  }

  void _buildings(
    Canvas canvas,
    Size size,
    Random random,
    double low,
    double high,
    Color color,
    double lit,
  ) {
    final wall = Paint()..color = color;
    final lamp = Paint()..color = Evening.lamp;
    final dim = Paint()..color = Evening.lamp.withValues(alpha: 0.18);
    for (var x = -6.0; x < size.width;) {
      final width = 18 + random.nextInt(20).toDouble();
      final height = size.height * (low + random.nextDouble() * (high - low));
      final top = size.height - height;
      canvas.drawRect(Rect.fromLTWH(x, top, width, height + 1), wall);
      if (random.nextInt(4) == 0) {
        canvas.drawRect(Rect.fromLTWH(x + width / 2, top - 8, 1.5, 8), wall);
      }
      for (var y = top + 5; y < size.height - 4; y += 7) {
        for (var wx = x + 4; wx < x + width - 5; wx += 6) {
          canvas.drawRect(
            Rect.fromLTWH(wx, y, 3, 3.5),
            random.nextDouble() < lit ? lamp : dim,
          );
        }
      }
      x += width + random.nextInt(4);
    }
  }

  void _hill(Canvas canvas, Size size, Color color, double top, double phase) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 4; x += 4) {
      final t = x / size.width * 2 * pi;
      final y = top + 0.12 * sin(t + phase) + 0.05 * sin(2.7 * t + phase);
      path.lineTo(x, size.height * y);
    }
    path
      ..lineTo(size.width + 4, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _houses(Canvas canvas, Size size, Random random) {
    for (var i = 0; i < size.width / 9; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          random.nextDouble() * size.width,
          size.height * (0.68 + random.nextDouble() * 0.26),
          3,
          3,
        ),
        Paint()..color = Evening.lamp,
      );
    }
  }

  void _trees(Canvas canvas, Size size, Random random, {required bool pine}) {
    final paint = Paint()..color = const Color(0xFF17101F);
    for (var x = 4.0; x < size.width; x += 14 + random.nextInt(26)) {
      final height = size.height * (0.2 + random.nextDouble() * 0.2);
      final top = size.height - height;
      if (pine) {
        canvas.drawPath(
          Path()
            ..moveTo(x, top)
            ..lineTo(x + height * 0.3, size.height)
            ..lineTo(x - height * 0.3, size.height)
            ..close(),
          paint,
        );
      } else {
        canvas
          ..drawRect(Rect.fromLTWH(x - 1, top, 2, height), paint)
          ..drawCircle(Offset(x, top + height * 0.3), height * 0.42, paint);
      }
    }
  }

  void _sea(Canvas canvas, Size size, Random random) {
    final top = size.height * 0.78;
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, size.height),
      Paint()..color = const Color(0xFF2A2346),
    );
    for (var i = 0; i < size.width / 7; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          random.nextDouble() * size.width,
          top + 2 + random.nextDouble() * (size.height - top - 4),
          5 + random.nextDouble() * 9,
          1.2,
        ),
        Paint()..color = Evening.lamp.withValues(alpha: 0.55),
      );
    }
  }

  void _home(Canvas canvas, Offset base, double size) {
    final wall = Rect.fromLTWH(
      base.dx,
      base.dy - size * 0.6,
      size,
      size * 0.6 + 1,
    );
    final lamp = Paint()..color = Evening.lamp;
    canvas
      ..drawCircle(
        wall.center,
        size,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Evening.lamp.withValues(alpha: 0.45),
              Evening.lamp.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: wall.center, radius: size)),
      )
      ..drawRect(wall, Paint()..color = const Color(0xFFA8482C))
      ..drawPath(
        Path()
          ..moveTo(wall.left - size * 0.12, wall.top)
          ..lineTo(wall.center.dx, wall.top - size * 0.42)
          ..lineTo(wall.right + size * 0.12, wall.top)
          ..close(),
        Paint()..color = const Color(0xFF6B2A1A),
      );
    for (final x in [0.14, 0.62]) {
      canvas.drawRect(
        Rect.fromLTWH(
          wall.left + size * x,
          wall.top + size * 0.14,
          size * 0.24,
          size * 0.2,
        ),
        lamp,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(
        wall.left + size * 0.42,
        wall.top + size * 0.28,
        size * 0.16,
        size * 0.33,
      ),
      Paint()..color = const Color(0xFF3A0B00),
    );
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.scene != scene || old.seed != seed || old.showHome != showHome;
}
