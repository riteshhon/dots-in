import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hologram_body_view.dart';
import '../data/phenotype_models.dart';

class HealthConditionsOverview extends StatelessWidget {
  const HealthConditionsOverview({
    super.key,
    required this.data,
  });

  final BodyOverviewData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          data.title.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        HologramBodyView(
          highlights: data.highlights,
          onHighlightTap: (h) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  h.action != null
                      ? '${h.label} — ${h.action}'
                      : h.label,
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ],
    );
  }
}
