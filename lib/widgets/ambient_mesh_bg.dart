import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/maca_theme.dart';

class AmbientMeshBg extends StatefulWidget {
  final Widget child;
  final Color accentPrimary;
  final Color accentSecondary;

  const AmbientMeshBg({
    super.key,
    required this.child,
    this.accentPrimary = MacaColors.twilightViolet,
    this.accentSecondary = MacaColors.crimsonCoral,
  });

  @override
  State<AmbientMeshBg> createState() => _AmbientMeshBgState();
}

class _AmbientMeshBgState extends State<AmbientMeshBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: MacaColors.obsidian),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              size: Size.infinite,
              painter: _MeshPainter(
                progress: _controller.value,
                primary: widget.accentPrimary,
                secondary: widget.accentSecondary,
              ),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _MeshPainter extends CustomPainter {
  final double progress;
  final Color primary;
  final Color secondary;

  _MeshPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    // Base deep indigo radial
    final basePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.35),
        radius: 1.1,
        colors: [
          MacaColors.midnightIndigo.withValues(alpha: 0.95),
          MacaColors.obsidian,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), basePaint);

    // Slow drifting warm-cool tension orbs
    void drawOrb(Offset center, double radius, Color color, double alpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(
        size.width * (0.82 + 0.08 * math.sin(t)),
        size.height * (0.16 + 0.05 * math.cos(t)),
      ),
      size.width * 0.65,
      primary,
      0.24,
    );

    drawOrb(
      Offset(
        size.width * (0.18 + 0.07 * math.cos(t * 0.8)),
        size.height * (0.78 + 0.06 * math.sin(t * 0.8)),
      ),
      size.width * 0.62,
      secondary,
      0.18,
    );

    drawOrb(
      Offset(
        size.width * (0.5 + 0.1 * math.sin(t * 0.5)),
        size.height * (0.48 + 0.05 * math.cos(t * 0.5)),
      ),
      size.width * 0.45,
      MacaColors.amberGold,
      0.06,
    );
  }

  @override
  bool shouldRepaint(covariant _MeshPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
