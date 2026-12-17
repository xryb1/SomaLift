import 'package:flutter/material.dart';

/// Calculates bumper + fractional plate loading per side for Olympic barbells.
class PlateCalculator {
  const PlateCalculator._();

  /// Standard Olympic plate weights in kg (descending).
  static const List<double> standardPlates = [
    25,
    20,
    15,
    10,
    5,
    2.5,
    2,
    1.5,
    1,
    0.5,
  ];

  /// Returns the list of plates needed on ONE side of the bar.
  static List<double> platesPerSide({
    required double targetKg,
    double barKg = 20,
    double stepKg = 1,
  }) {
    final double rounded = (targetKg / stepKg).round() * stepKg;
    double remaining = (rounded - barKg) / 2;
    if (remaining <= 0) return [];

    final List<double> result = [];
    for (final double plate in standardPlates) {
      while (remaining + 1e-6 >= plate) {
        result.add(plate);
        remaining -= plate;
      }
    }
    return result;
  }

  /// Color-coded IWF bumper/fractional plate color.
  static Color plateColor(double kg) {
    if (kg >= 25) return const Color(0xFFDC2626); // Red
    if (kg >= 20) return const Color(0xFF2563EB); // Blue
    if (kg >= 15) return const Color(0xFFEAB308); // Yellow
    if (kg >= 10) return const Color(0xFF16A34A); // Green
    if (kg >= 5) return const Color(0xFFF3F4F6); // White
    return const Color(0xFF9CA3AF); // Fractional
  }
}

/// Interactive dialog for calculating Olympic barbell plate loading.
Future<void> showPlateCalculatorDialog(
  BuildContext context, {
  double initialWeight = 80,
}) async {
  double targetKg = initialWeight;
  double barKg = 20;
  double stepKg = 1;
  final controller = TextEditingController(text: initialWeight.toString());

  await showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          final List<double> plates = PlateCalculator.platesPerSide(
            targetKg: targetKg,
            barKg: barKg,
            stepKg: stepKg,
          );
          final ColorScheme colors = Theme.of(context).colorScheme;
          final TextTheme text = Theme.of(context).textTheme;

          return AlertDialog(
            title: const Text('Plate Calculator'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'TARGET (kg)'),
                  onChanged: (String v) {
                    final double? parsed = double.tryParse(v.trim());
                    if (parsed != null) {
                      setDialogState(() => targetKg = parsed);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('20 kg Bar'),
                      selected: barKg == 20,
                      onSelected: (_) => setDialogState(() => barKg = 20),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('15 kg Bar'),
                      selected: barKg == 15,
                      onSelected: (_) => setDialogState(() => barKg = 15),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('1 kg step'),
                      selected: stepKg == 1,
                      onSelected: (_) => setDialogState(() => stepKg = 1),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('5 kg step'),
                      selected: stepKg == 5,
                      onSelected: (_) => setDialogState(() => stepKg = 5),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Per side:', style: text.bodySmall),
                const SizedBox(height: 6),
                plates.isEmpty
                    ? Text(
                        'Bar only (${barKg.toInt()} kg)',
                        style: text.bodySmall,
                      )
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: plates.map((double p) {
                          final Color c = PlateCalculator.plateColor(p);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: c.withAlpha(45),
                              border: Border.all(color: c),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${p % 1 == 0 ? p.toInt() : p}kg',
                              style: text.bodySmall?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    },
  );
}
