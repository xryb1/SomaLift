import 'package:flutter/material.dart';

import '../../data/local_storage_service.dart';
import '../exercises/body_anatomy_widget.dart';
import '../exercises/muscle_map.dart';
import 'recovery_checkin_model.dart';

/// Displays and logs daily somatic recovery check-ins.
class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  final LocalStorageService _storage = const LocalStorageService();
  List<RecoveryCheckIn> _checkIns = [];

  @override
  void initState() {
    super.initState();
    _loadCheckIns();
  }

  Future<void> _loadCheckIns() async {
    final List<RecoveryCheckIn> loaded = await _storage.loadCheckIns();
    setState(() {
      _checkIns = loaded;
    });
  }

  Future<void> _openCheckInDialog() async {
    int energy = 3;
    int soreness = 3;
    final Set<String> soreMuscles = {};

    final RecoveryCheckIn? created = await showDialog<RecoveryCheckIn>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Daily Check-In'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ENERGY LEVEL'),
                    _ratingRow(
                      value: energy,
                      onChanged: (int v) => setDialogState(() => energy = v),
                    ),
                    const SizedBox(height: 16),
                    const Text('SORENESS LEVEL'),
                    _ratingRow(
                      value: soreness,
                      onChanged: (int v) => setDialogState(() => soreness = v),
                    ),
                    const SizedBox(height: 16),
                    const Text('SORE MUSCLES (TAP TO MARK)'),
                    const SizedBox(height: 8),
                    BodyAnatomyWidget(
                      primaryMuscles: soreMuscles,
                      onTap: (String muscleId) {
                        setDialogState(() {
                          if (!soreMuscles.add(muscleId)) {
                            soreMuscles.remove(muscleId);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      RecoveryCheckIn(
                        date: DateTime.now(),
                        energyLevel: energy,
                        sorenessLevel: soreness,
                        soreMuscles: soreMuscles.toList(),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created != null) {
      final List<RecoveryCheckIn> updated = [created, ..._checkIns];
      await _storage.saveCheckIns(updated);
      setState(() {
        _checkIns = updated;
      });
    }
  }

  Widget _ratingRow({
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Row(
      children: List<Widget>.generate(5, (int i) {
        final int level = i + 1;
        final bool selected = level <= value;
        return GestureDetector(
          onTap: () => onChanged(level),
          child: Container(
            margin: const EdgeInsets.only(right: 8, top: 8),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: selected ? colors.primary : colors.surface,
              border: Border.all(
                color: selected ? colors.primary : colors.outline,
              ),
            ),
            child: Center(
              child: Text(
                '$level',
                style: TextStyle(
                  color: selected ? colors.onPrimary : colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _deleteCheckIn(int index) async {
    final List<RecoveryCheckIn> updated = List<RecoveryCheckIn>.from(_checkIns)
      ..removeAt(index);
    await _storage.saveCheckIns(updated);
    setState(() {
      _checkIns = updated;
    });
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recovery', style: text.headlineMedium),
              ElevatedButton(
                onPressed: _openCheckInDialog,
                child: const Text('+ Check In'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_checkIns.length >= 2) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.outline),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Readiness Trend (Energy vs Soreness)',
                    style: text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _ReadinessTrendPainter(
                        checkIns: _checkIns.take(10).toList().reversed.toList(),
                        energyColor: colors.primary,
                        sorenessColor: colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: _checkIns.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No check-ins yet',
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Log daily energy and soreness to track recovery.',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _checkIns.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final RecoveryCheckIn checkIn = _checkIns[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border.all(color: colors.outline),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _formatDate(checkIn.date),
                                  style: text.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  'E ${checkIn.energyLevel}/5',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'S ${checkIn.sorenessLevel}/5',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colors.error,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                GestureDetector(
                                  onTap: () => _deleteCheckIn(index),
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: colors.error,
                                  ),
                                ),
                              ],
                            ),
                            if (checkIn.soreMuscles.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Sore: ${checkIn.soreMuscles.map(MuscleMap.label).join(', ')}',
                                style: text.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReadinessTrendPainter extends CustomPainter {
  const _ReadinessTrendPainter({
    required this.checkIns,
    required this.energyColor,
    required this.sorenessColor,
  });

  final List<RecoveryCheckIn> checkIns;
  final Color energyColor;
  final Color sorenessColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (checkIns.length < 2) return;
    _drawLine(canvas, size, energyColor, (c) => c.energyLevel);
    _drawLine(canvas, size, sorenessColor, (c) => c.sorenessLevel);
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    Color color,
    int Function(RecoveryCheckIn) selector,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (int i = 0; i < checkIns.length; i++) {
      final double x = (i / (checkIns.length - 1)) * size.width;
      final double y =
          size.height - ((selector(checkIns[i]) - 1) / 4) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ReadinessTrendPainter oldDelegate) =>
      oldDelegate.checkIns != checkIns;
}
