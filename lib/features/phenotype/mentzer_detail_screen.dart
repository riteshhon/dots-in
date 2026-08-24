import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/painters/rainbow_arc_gauge_painter.dart';
import '../../shared/widgets/organ_metrics_dropdown_sheet.dart';
import 'phenotype_home_screen.dart';

/// Mentzer Detail Screen with 180° rainbow arc gauge, range indicators, and LDL cholesterol info.
class MentzerDetailScreen extends StatefulWidget {
  const MentzerDetailScreen({
    super.key,
    this.value = '36.7',
    this.unit = 'mcg/dL',
    this.status = 'optimal',
    this.rangeTitle = 'Moderate 36.7',
  });

  final String value;
  final String unit;
  final String status;
  final String rangeTitle;

  @override
  State<MentzerDetailScreen> createState() => _MentzerDetailScreenState();
}

class _MentzerDetailScreenState extends State<MentzerDetailScreen> {
  // Track open state for the 3 accordion cards
  final List<bool> _isExpanded = [true, false, false];

  @override
  Widget build(BuildContext context) {
    final numericValue = double.tryParse(widget.value) ?? 36.7;

    return Scaffold(
      backgroundColor: Colors.black,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF281F03), Color(0xFF000000), Color(0xFF151002)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Persistent Top App Bar ────────────────────────────────────
              const _MentzerTopAppBar(),

              // ── Scrollable Screen Content ─────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                    vertical: 12.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Value Readout ─────────────────────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            widget.value,
                            style: const TextStyle(
                              fontFamily: AppFonts.display,
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.unit,
                            style: const TextStyle(
                              fontFamily: AppFonts.body,
                              color: Colors.white70,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.status,
                        style: const TextStyle(
                          fontFamily: AppFonts.body,
                          color: Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Rainbow Arc Gauge Dial ────────────────────────────
                      Center(
                        child: CustomPaint(
                          size: const Size(290, 150),
                          painter: RainbowArcGaugePainter(value: numericValue),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Status Value Pill Badge ───────────────────────────
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF14120B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFFFCC00),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFCC00).withValues(alpha: 0.25),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: AppFonts.display,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Moderate ',
                                  style: TextStyle(color: Color(0xFFFFCC00)),
                                ),
                                TextSpan(
                                  text: widget.value,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── RANGES Section Header ─────────────────────────────
                      const Text(
                        'RANGES',
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── 2-Column Ranges Grid Legend ───────────────────────
                      const _RangesGridLegend(),
                      const SizedBox(height: 24),

                      // ── Impacted Parameters Subtitle ──────────────────────
                      const Text(
                        'Parameters that are generally impacted by LDL Cholesterol:',
                        style: TextStyle(
                          fontFamily: AppFonts.body,
                          color: Colors.white54,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Expandable Accordion Cards ────────────────────────
                      _AccordionCard(
                        title: 'Diet (saturated fat, sugar intake)',
                        subtitle:
                            'Limit saturated fats and sugars to keep arteries clear and cholesterol in check.',
                        isExpanded: _isExpanded[0],
                        onToggle: () => setState(() => _isExpanded[0] = !_isExpanded[0]),
                      ),
                      const SizedBox(height: 10),
                      _AccordionCard(
                        title: 'Physical activity levels',
                        subtitle:
                            'Regular exercise strengthens the heart and improves circulation',
                        isExpanded: _isExpanded[1],
                        onToggle: () => setState(() => _isExpanded[1] = !_isExpanded[1]),
                      ),
                      const SizedBox(height: 10),
                      _AccordionCard(
                        title: 'Body weight and waist circumference',
                        subtitle:
                            'Maintaining a healthy weight reduces strain on the heart and lowers risk factors.',
                        isExpanded: _isExpanded[2],
                        onToggle: () => setState(() => _isExpanded[2] = !_isExpanded[2]),
                      ),
                      const SizedBox(height: 28),

                      // ── ABOUT LDL CHOLESTEROL Section ─────────────────────
                      const Text(
                        'ABOUT LDL CHOLESTEROL',
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'LDL Cholesterol, often referred to as "bad cholesterol," plays a key role in heart health. Elevated LDL levels can lead to the buildup of plaque in arteries, increasing the risk of heart disease and stroke. Key functions and impacts of LDL cholesterol in the body include',
                        style: TextStyle(
                          fontFamily: AppFonts.body,
                          color: Colors.white70,
                          fontSize: 12.5,
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MentzerTopAppBar extends StatelessWidget {
  const _MentzerTopAppBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen,
        vertical: 8.0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const PhenotypeHomeScreen(),
                  ),
                  (route) => false,
                );
              }
            },
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const Text(
            'Mentzer',
            style: TextStyle(
              fontFamily: AppFonts.display,
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => OrganMetricsDropdownSheet.show(context),
            icon: Image.asset(
              'assets/images/appbar_organ_icon.png',
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _RangesGridLegend extends StatelessWidget {
  const _RangesGridLegend();

  static const List<({Color color, String value, String status})> _items = [
    (color: Color(0xFFFF4444), value: '< 4.46 mcg/dL', status: 'VERY LOW'),
    (color: Color(0xFFD4DF00), value: '< 6.46 mcg/dL', status: 'OPTIMAL'),
    (color: Color(0xFFFF7755), value: '< 8.46 mcg/dL', status: 'LOW'),
    (color: Color(0xFF88E000), value: '88.46 -9.2 mcg/dL', status: 'HIGH'),
    (color: Color(0xFFFFCC00), value: '4.46 mcg/dL', status: 'MODERATE'),
    (color: Color(0xFF00E044), value: '<10.46 -22.0 mg/dL', status: 'VERY HIGH'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < 3; i++) ...[
          Row(
            children: [
              Expanded(child: _RangeItem(item: _items[i * 2])),
              const SizedBox(width: 16),
              Expanded(child: _RangeItem(item: _items[i * 2 + 1])),
            ],
          ),
          if (i < 2) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _RangeItem extends StatelessWidget {
  const _RangeItem({required this.item});

  final ({Color color, String value, String status}) item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: item.color,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: item.color.withValues(alpha: 0.4),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.value,
                style: const TextStyle(
                  fontFamily: AppFonts.body,
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.status,
                style: const TextStyle(
                  fontFamily: AppFonts.body,
                  color: Colors.white54,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccordionCard extends StatelessWidget {
  const _AccordionCard({
    required this.title,
    required this.subtitle,
    required this.isExpanded,
    required this.onToggle,
  });

  final String title;
  final String subtitle;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF141310),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.10),
            width: 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC00).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFFFCC00).withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Icon(
                    Icons.verified_outlined,
                    color: Color(0xFFFFCC00),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppFonts.body,
                      color: Colors.white,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.arrow_drop_up_rounded
                      : Icons.arrow_drop_down_rounded,
                  color: Colors.white70,
                  size: 24,
                ),
              ],
            ),
            if (isExpanded) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 48, right: 8),
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: AppFonts.body,
                    color: Colors.white54,
                    fontSize: 11.0,
                    height: 1.40,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
