import 'package:flutter/material.dart';

import '../../features/phenotype/data/phenotype_models.dart';

/// Condition tag matching the Phenotype hologram callout reference design.
class ConditionCallout extends StatelessWidget {
  const ConditionCallout({
    super.key,
    required this.highlight,
    this.onTap,
  });

  final BodyHighlight highlight;
  final VoidCallback? onTap;

  static const Color _redColor = Color(0xFFFF3B3B);
  static const Color _greenColor = Color(0xFF6BFF00);

  @override
  Widget build(BuildContext context) {
    final isInfo = highlight.isInfo;
    final borderColor = isInfo ? _greenColor : _redColor;

    final borderRadius = isInfo ? 14.0 : 18.0;
    final maxW = isInfo
        ? 170.0
        : (highlight.id == 'lungs' ? 140.0 : 135.0);

    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: maxW,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isInfo ? 14 : 14,
            vertical: isInfo ? 10 : 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xF2080B08),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: borderColor.withValues(alpha: 0.50),
                blurRadius: 14,
                spreadRadius: 0,
              ),
            ],
          ),
          child: isInfo
              ? _infoContent(context, borderColor)
              : _warningContent(context),
        ),
      ),
    );
  }

  Widget _warningContent(BuildContext context) {
    return Text(
      highlight.label,
      maxLines: 2,
      softWrap: true,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11.5,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _infoContent(BuildContext context, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          highlight.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            height: 1.3,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.1,
          ),
        ),
        if (highlight.action != null) ...[
          const SizedBox(height: 7),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                highlight.action!,
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                Icons.arrow_forward,
                size: 11,
                color: color,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
