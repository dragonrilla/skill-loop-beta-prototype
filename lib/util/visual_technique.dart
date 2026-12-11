import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class PublishedSuccessDialog extends StatefulWidget {
  final String message;
  final Duration displayDuration;

  const PublishedSuccessDialog({
    super.key,
    this.message = 'You have successfully published a new course!',
    this.displayDuration = const Duration(milliseconds: 2200),
  });

  /// Helper method to show the dialog cleanly from any screen
  static Future<void> show(
    BuildContext context, {
    String message = 'You have successfully published a new course!',
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Published Class',
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 350),

      pageBuilder: (context, animation, secondaryAnimation) {
        return PublishedSuccessDialog(message: message);
      },

      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: child,
        );
      },
    );
  
  }

  @override
  State<PublishedSuccessDialog> createState() => _PublishedSuccessDialogState();
}

class _PublishedSuccessDialogState extends State<PublishedSuccessDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

  // Automatically close overlay after delay
  Future.delayed(widget.displayDuration, () {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Rectangular white box with thin dark plum border matching mockup
            Container(
              width: 300,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.zero, // Sharp corners from mockup
                border: Border.all(
                  color: const Color(0xFF7D446B),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Golden-yellow circle + animated white checkmark
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _CheckBadgePainter(_controller.value),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Confetti burst layer drawn over and around the box via GPU Canvas
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _ConfettiBurstPainter(_controller.value),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws the solid golden-yellow circle (#F7B500) and animated white checkmark
class _CheckBadgePainter extends CustomPainter {
  final double progress;
  _CheckBadgePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final popScale = Curves.elasticOut.transform(
      (progress * 1.4).clamp(0.0, 1.0),
    );

    // Golden yellow circle matching mockup
    final circlePaint = Paint()..color = const Color(0xFFF7B500);
    canvas.drawCircle(center, (size.width / 2) * popScale, circlePaint);

    // Animated white checkmark
    if (progress > 0.2) {
      final checkProgress = ((progress - 0.2) / 0.5).clamp(0.0, 1.0);
      final checkPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path()
        ..moveTo(center.dx - 13, center.dy + 1)
        ..lineTo(center.dx - 3, center.dy + 11)
        ..lineTo(center.dx + 15, center.dy - 10);

      final metric = path.computeMetrics().first;
      final extractPath = metric.extractPath(0, metric.length * checkProgress);
      canvas.drawPath(extractPath, checkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckBadgePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Draws 36 multi-colored confetti rectangles & dots bursting outward and falling
class _ConfettiBurstPainter extends CustomPainter {
  final double progress;
  _ConfettiBurstPainter(this.progress);

  static const List<Color> _palette = [
    Color(0xFFB95E82), // Rose
    Color(0xFFF7B500), // Gold
    Color(0xFF7B4397), // Purple
    Color(0xFF4ECDC4), // Mint/Teal
    Color(0xFFFF6B6B), // Coral
    Color(0xFF5C9EAD), // Sky Blue
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Originates right from the yellow checkmark circle area
    final origin = Offset(size.width / 2, size.height * 0.68);
    final ease = Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - ((progress - 0.65) / 0.35).clamp(0.0, 1.0));

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 36; i++) {
      // Deterministic pseudo-random angle, speed, and spin per particle
      final seed1 = math.sin(i * 12.9898) * 43758.5453;
      final rand1 = seed1 - seed1.floor();
      final seed2 = math.sin(i * 78.233) * 43758.5453;
      final rand2 = seed2 - seed2.floor();

      final angle = (i / 36) * 2 * math.pi + (rand1 - 0.5) * 0.4;
      final maxRadius = 70.0 + rand2 * 130.0;
      final radius = maxRadius * ease;

      // Slight gravity pull downward as confetti spreads
      final gravityDrop = 38.0 * progress * progress;
      final dx = origin.dx + math.cos(angle) * radius;
      final dy = origin.dy + math.sin(angle) * radius + gravityDrop;

      paint.color = _palette[i % _palette.length].withOpacity(opacity);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(progress * (4.0 + rand1 * 6.0));

      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3.5, paint);
      } else {
        canvas.drawRect(
          const Rect.fromLTWH(-4.5, -2.5, 9, 5),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}