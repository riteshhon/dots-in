import 'package:flutter/material.dart';

import '../../features/phenotype/data/phenotype_models.dart';
import 'metric_chip.dart';

/// Three-column wrap of [MetricChip]s for strengths / weakness grids.
class MetricGrid extends StatelessWidget {
  const MetricGrid({super.key, required this.tags, required this.tone});

  final List<MetricTag> tags;
  final MetricChipTone tone;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final itemWidth = ((constraints.maxWidth - gap * 2) / 3)
            .floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tag in tags)
              SizedBox(
                width: itemWidth,
                child: MetricChip(value: tag.value, name: tag.name, tone: tone),
              ),
          ],
        );
      },
    );
  }
}
