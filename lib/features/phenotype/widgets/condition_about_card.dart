import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/painters/dna_helix_painter.dart';
import '../data/phenotype_models.dart';

class ConditionAboutCard extends StatefulWidget {
  const ConditionAboutCard({super.key, required this.data});

  final ConditionData data;

  @override
  State<ConditionAboutCard> createState() => _ConditionAboutCardState();
}

class _ConditionAboutCardState extends State<ConditionAboutCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _helix;

  @override
  void initState() {
    super.initState();
    _helix = AnimationController(vsync: this, duration: AppMotion.ringSpin)
      ..repeat();
  }

  @override
  void dispose() {
    _helix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ScoreCard(
          data: widget.data,
          helix: _helix,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.data.aboutTitle,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.onBackground,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      letterSpacing: 0.4,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.data.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.55,
                      color: AppColors.onSurfaceMuted,
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.data,
    required this.helix,
  });

  final ConditionData data;
  final AnimationController helix;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      height: 148,
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.conditionScoreCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.conditionScoreBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            data.scoreTitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.onBackground,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
          ),
          Text(
            data.scoreSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurfaceDim,
                  fontSize: 7.5,
                  height: 1.3,
                ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: AnimatedBuilder(
              animation: helix,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size(102, 64),
                  painter: DnaHelixPainter(phase: helix.value),
                );
              },
            ),
          ),
          _ScoreProgressBar(percent: data.predictionPercent),
          const SizedBox(height: 6),
          Text(
            '${data.predictionPercent}%',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.onBackground,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  height: 1,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            data.predictionLabel,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 7.5,
                  height: 1.2,
                  color: AppColors.onSurfaceDim,
                ),
          ),
        ],
      ),
    );
  }
}

class _ScoreProgressBar extends StatelessWidget {
  const _ScoreProgressBar({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final fill = percent.clamp(0, 100) / 100.0;

    return Column(
      children: [
        SizedBox(
          height: 4,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2030),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: fill,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.accentPositive,
                        AppColors.accentPositiveDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentPositive.withValues(alpha: 0.45),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '0%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 7,
                    color: AppColors.onSurfaceDim,
                  ),
            ),
            Text(
              '100%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 7,
                    color: AppColors.onSurfaceDim,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}
