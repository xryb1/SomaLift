import 'package:flutter/material.dart';
import 'package:flutter_body_atlas/flutter_body_atlas.dart';

/// Interactive front & back human body muscle atlas using [BodyAtlasView].
/// Highlights [primaryMuscles] and [secondaryMuscles] (using `MuscleMap` IDs)
/// and calls [onTap] with the matching `MuscleMap` ID when a muscle is tapped.
class BodyAnatomyWidget extends StatelessWidget {
  const BodyAnatomyWidget({
    super.key,
    this.primaryMuscles = const {},
    this.secondaryMuscles = const {},
    this.onTap,
  });

  final Set<String> primaryMuscles;
  final Set<String> secondaryMuscles;
  final ValueChanged<String>? onTap;

  /// Maps a `MuscleCatalog` muscle ID to our `MuscleMap` group ID.
  static String? _toGroupId(String atlasId) {
    final String id = atlasId.toLowerCase();
    if (id.contains('rectus_femoris') ||
        id.contains('vastus_') ||
        id.contains('quadriceps') ||
        id.contains('sartorius')) {
      return 'quads';
    }
    if (id.contains('biceps_femoris') ||
        id.contains('semitendinosus') ||
        id.contains('semimembranosus')) {
      return 'hamstrings';
    }
    if (id.contains('gluteus')) return 'glutes';
    if (id.contains('gastrocnemius') ||
        id.contains('soleus') ||
        id.contains('tibialis')) {
      return 'calves';
    }
    if (id.contains('erector_spinae')) return 'lower_back';
    if (id.contains('latissimus') ||
        id.contains('rhomboid') ||
        id.contains('teres_')) {
      return 'upper_back';
    }
    if (id.contains('trapezius')) return 'traps';
    if (id.contains('deltoid')) return 'shoulders';
    if (id.contains('pectoralis')) return 'chest';
    if (id.contains('rectus_abdominis') || id.contains('external_oblique')) {
      return 'core';
    }
    if (id.contains('biceps_brachii') || id.contains('brachialis')) {
      return 'biceps';
    }
    if (id.contains('triceps_brachii')) return 'triceps';
    if (id.contains('brachioradialis') ||
        id.contains('flexor_') ||
        id.contains('extensor_')) {
      return 'forearms';
    }
    return null;
  }

  Map<MuscleInfo, Color> _buildColorMapping(ColorScheme colors) {
    final Map<MuscleInfo, Color> mapping = {};
    for (final MuscleInfo muscle in MuscleCatalog.all) {
      final String? group = _toGroupId(muscle.id);
      if (group == null) continue;
      if (primaryMuscles.contains(group)) {
        mapping[muscle] = colors.primary;
      } else if (secondaryMuscles.contains(group)) {
        mapping[muscle] = colors.primary.withAlpha(90);
      }
    }
    return mapping;
  }

  Widget _atlasView(
    AtlasAsset asset,
    String label,
    Map<MuscleInfo, Color> colorMapping,
    TextTheme text,
  ) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 190,
            child: BodyAtlasView<MuscleInfo>(
              view: asset,
              resolver: const MuscleResolver(),
              colorMapping: colorMapping,
              onTapElement: (MuscleInfo muscle) {
                if (onTap == null) return;
                final String? group = _toGroupId(muscle.id);
                if (group != null) {
                  onTap!(group);
                }
              },
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: text.bodySmall),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Map<MuscleInfo, Color> colorMapping = _buildColorMapping(colors);

    return Row(
      children: [
        _atlasView(AtlasAsset.musclesFront, 'Front', colorMapping, text),
        const SizedBox(width: 8),
        _atlasView(AtlasAsset.musclesBack, 'Back', colorMapping, text),
      ],
    );
  }
}
