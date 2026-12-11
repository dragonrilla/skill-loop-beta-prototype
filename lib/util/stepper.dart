import 'package:material_ui/material_ui.dart';

class VerticalStepProgress extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final double width;
  final double height;
  final Color activeColor;
  final Color trackColor;

  const VerticalStepProgress({
    super.key,
    required this.currentStep,
    this.totalSteps = 3,
    this.width = 12,
    this.height = 240,
    this.activeColor = const Color(0xFF6750A4),
    this.trackColor = const Color(0xFFE8DEF8), 
  });

  @override
  Widget build(BuildContext context) {
    final double progressFraction =
        ((currentStep + 1) / totalSteps).clamp(0.0, 1.0);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.topCenter,
      child: AnimatedFractionallySizedBox(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        heightFactor: progressFraction,
        widthFactor: 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: activeColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
