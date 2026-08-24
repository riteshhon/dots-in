import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/segmented_pill.dart';

class PhenotypeHeader extends StatelessWidget {
  const PhenotypeHeader({
    super.key,
    required this.title,
    required this.tabs,
    required this.activeTab,
    required this.onTabSelected,
    this.onBack,
    this.onProfile,
  });

  final String title;
  final List<String> tabs;
  final String activeTab;
  final ValueChanged<String> onTabSelected;
  final VoidCallback? onBack;
  final VoidCallback? onProfile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.appBarTitle,
                ),
              ),
              IconButton(
                onPressed: onProfile,
                icon: const Icon(Icons.personal_injury_outlined, size: 22),
                color: AppColors.onBackground,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: SegmentedPill(
            options: tabs,
            selected: activeTab,
            onSelected: onTabSelected,
          ),
        ),
      ],
    );
  }
}
