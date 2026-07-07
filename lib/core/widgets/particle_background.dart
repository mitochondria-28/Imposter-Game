import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Full-screen animated gradient with slowly drifting glow particles.
/// Wrap screen content as [child]. Set [animate] false to freeze (accessibility).
class ParticleBackground extends StatefulWidget {
  const ParticleBackground({super.key, required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random(7);
    _particles = List.generate(22, (_) => _Particle(rng));
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 24));
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant ParticleBackground old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_controller.isAnimating) _controller.repeat();
    if (!widget.animate && _controller.isAnimating) _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + sin(t * 2 * pi) * 0.4, -1),
              end: Alignment(1, 1 + cos(t * 2 * pi) * 0.4),
              colors: isDark
                  ? const [Color(0xFF09090B), Color(0xFF13111F), Color(0xFF0B1120)]
                  : const [Color(0xFFF8FAFC), Color(0xFFEEF2FF), Color(0xFFFAF5FF)],
            ),
          ),
          child: CustomPaint(
            painter: _ParticlePainter(_particles, t, isDark),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _Particle {
  _Particle(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        radius = 2 + rng.nextDouble() * 5,
        speed = 0.3 + rng.nextDouble() * 0.7,
        phase = rng.nextDouble() * 2 * pi,
        color = [AppColors.primaryDark, AppColors.accentDark, const Color(0xFFEC4899)][rng.nextInt(3)];

  final double x, y, radius, speed, phase;
  final Color color;
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.particles, this.t, this.isDark);

  final List<_Particle> particles;
  final double t;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dy = (p.y - t * p.speed) % 1.0;
      final dx = p.x + sin(t * 2 * pi + p.phase) * 0.03;
      final paint = Paint()
        ..color = p.color.withOpacity(isDark ? 0.35 : 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(Offset(dx * size.width, dy * size.height), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.t != t;
}
