import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/organ_metrics_dropdown_sheet.dart';
import '../../../shared/widgets/segmented_pill.dart';

class PhenotypeHeader extends StatelessWidget {
  const PhenotypeHeader({
    super.key,
    required this.title,
    required this.tabs,
    required this.activeTab,
    required this.onTabSelected,
    this.onProfile,
  });

  final String title;
  final List<String> tabs;
  final String activeTab;
  final ValueChanged<String> onTabSelected;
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
                onPressed: () {
                  if (onProfile != null) {
                    onProfile!();
                  } else {
                    OrganMetricsDropdownSheet.show(context);
                  }
                },
                icon: Image.asset(
                  'assets/images/appbar_organ_icon.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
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
