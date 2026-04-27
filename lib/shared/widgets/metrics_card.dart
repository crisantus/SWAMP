import 'package:flutter/material.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';

/// Shared metric box for summary cards
Widget buildMetricBox(BuildContext context, String label, int value, Color color) {
  final textColor = _getDarkerColor(color);
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: color.withOpacity(0.13), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: textColor)),
        ],
      ),
    ),
  );
}

Color _getDarkerColor(Color color) {
  if (color is MaterialColor) {
    return color[700]!;
  }
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - 0.25).clamp(0.0, 1.0)).toColor();
}

/// A card widget for displaying dashboard metrics, smart waste stats, or record summaries.
class MetricsCard extends StatelessWidget {
  final String title;
  final List<Widget> metrics;
  final Color? color;
  final EdgeInsetsGeometry padding;

  const MetricsCard({super.key, required this.title, required this.metrics, this.color, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 16, offset: Offset(0, 10))],
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.textTheme.titleLarge),
            const SizedBox(height: 12),
            ...metrics,
          ],
        ),
      ),
    );
  }
}
