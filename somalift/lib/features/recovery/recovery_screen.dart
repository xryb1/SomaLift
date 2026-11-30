import 'package:flutter/material.dart';

import '../../data/local_storage_service.dart';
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

    final RecoveryCheckIn? created = await showDialog<RecoveryCheckIn>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Daily Check-In'),
              content: Column(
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
                ],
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
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final RecoveryCheckIn checkIn = _checkIns[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border.all(color: colors.outline),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDate(checkIn.date),
                              style: text.bodySmall,
                            ),
                            Row(
                              children: [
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
                              ],
                            ),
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
