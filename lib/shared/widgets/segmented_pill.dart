import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Pill segmented control.
///
/// Set [accentSelected] for the Dopamine / Serotonin neuro-metrics variant
/// (green active pill, dark inactive pill).
/// Set [fullWidth] to stretch the control to fill available horizontal space.
class SegmentedPill extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.accentSelected = false,
    this.fullWidth = false,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final bool accentSelected;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: Container(
        padding: const EdgeInsets.all(4),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: accentSelected ? AppColors.segmentAccentTrack : AppColors.segmentTrack,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: accentSelected ? AppColors.segmentAccentBorder : AppColors.outline,
            width: accentSelected ? 1 : 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          children: options.map((option) {
            final segment = _Segment(
              label: option,
              selected: option == selected,
              accentSelected: accentSelected,
              onTap: () => onSelected(option),
            );
            return (accentSelected || fullWidth) ? Expanded(child: segment) : segment;
          }).toList(),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.accentSelected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool accentSelected;
  final VoidCallback onTap;

  Color _textColor() {
    if (!accentSelected) {
      return selected ? AppColors.onBackground : AppColors.onSurfaceDim;
    }
    return selected ? AppColors.segmentAccentActiveText : AppColors.segmentAccentInactiveText;
  }

  Color _backgroundColor() {
    if (accentSelected) {
      return selected ? AppColors.segmentAccentActive : AppColors.segmentAccentInactive;
    }
    return selected ? AppColors.segmentActive : Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: Curves.easeOutCubic,
        alignment: Alignment.center,
        constraints: BoxConstraints(
          minWidth: accentSelected ? 0 : 136,
          minHeight: accentSelected ? 0 : 34,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: accentSelected ? 16 : 28,
          vertical: accentSelected ? 8 : 7,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: _backgroundColor(),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontFamily: accentSelected ? AppFonts.body : AppFonts.display,
                color: _textColor(),
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                letterSpacing: accentSelected ? 0.1 : 0.35,
                fontSize: accentSelected ? 13 : 10.8,
                height: 1,
              ),
        ),
      ),
    );
  }
}
