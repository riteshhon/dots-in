import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_typography.dart';
import '../../features/phenotype/heart_conditions_overview_screen.dart';
import '../../features/phenotype/lungs_conditions_overview_screen.dart';

/// Compact Top-Right Organ Metrics Dropdown Card matching reference UI design.
class OrganMetricsDropdownSheet extends StatelessWidget {
  const OrganMetricsDropdownSheet({
    super.key,
    this.selectedOrgan = 'Lungs',
    this.onOrganSelected,
  });

  final String selectedOrgan;
  final ValueChanged<String>? onOrganSelected;

  static const List<({String name, IconData icon, String? asset})> _organs = [
    (name: 'Heart', icon: Icons.favorite_rounded, asset: AppAssets.heartOrgan),
    (name: 'Lungs', icon: Icons.air_rounded, asset: AppAssets.lungsOrgan),
    (name: 'kidneys', icon: Icons.grain_rounded, asset: AppAssets.kidneysOrgan),
    (
      name: 'Brain',
      icon: Icons.psychology_rounded,
      asset: AppAssets.brainOrgan,
    ),
    (
      name: 'Bones',
      icon: Icons.medical_services_outlined,
      asset: AppAssets.bonesOrgan,
    ),
    (
      name: 'Stomach',
      icon: Icons.restaurant_rounded,
      asset: AppAssets.stomachOrgan,
    ),
    (
      name: 'Intestine',
      icon: Icons.waves_rounded,
      asset: AppAssets.intestineOrgan,
    ),
  ];

  static void show(
    BuildContext context, {
    String selectedOrgan = '',
    ValueChanged<String>? onOrganSelected,
  }) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'OrganMetricsDropdown',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 42, right: 10),
              child: SizedBox(
                width: 178,
                child: Material(
                  color: Colors.transparent,
                  child: OrganMetricsDropdownSheet(
                    selectedOrgan: selectedOrgan,
                    onOrganSelected: onOrganSelected,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim1, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic),
            ),
            alignment: Alignment.topRight,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFB242726),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(22),
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
          topRight: Radius.circular(6),
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black87,
            blurRadius: 25,
            spreadRadius: 4,
            offset: Offset(-4, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Row ("Organ Metrics" + Close Toggle) ───────────────
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Organ Metrics',
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_drop_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Organ List Items ─────────────────────────────────────────
            for (final organ in _organs) ...[
              _OrganListTile(
                name: organ.name,
                icon: organ.icon,
                asset: organ.asset,
                isSelected:
                    selectedOrgan.toLowerCase() == organ.name.toLowerCase(),
                onTap: () {
                  onOrganSelected?.call(organ.name);
                  Navigator.of(context).pop();
                  if (selectedOrgan.toLowerCase() != organ.name.toLowerCase()) {
                    final Widget target = organ.name.toLowerCase() == 'heart'
                        ? const HeartConditionsOverviewScreen()
                        : LungsConditionsOverviewScreen(organName: organ.name);

                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder<void>(
                        transitionDuration: const Duration(milliseconds: 200),
                        reverseTransitionDuration: const Duration(
                          milliseconds: 150,
                        ),
                        pageBuilder: (context, anim1, anim2) => target,
                        transitionsBuilder: (context, anim1, anim2, child) =>
                            FadeTransition(opacity: anim1, child: child),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 3),
            ],
            const SizedBox(height: 12),

            // ── Bottom Category Action Buttons ───────────────────────────
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                children: [
                  _CategoryButton(
                    title: 'Blood Metrics',
                    onTap: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Blood Metrics selected'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _CategoryButton(
                    title: 'Hormone',
                    onTap: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Hormone selected'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrganListTile extends StatelessWidget {
  const _OrganListTile({
    required this.name,
    required this.icon,
    this.asset,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final String? asset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: isSelected
            ? const EdgeInsets.only(right: 0)
            : const EdgeInsets.only(right: 12),
        padding: EdgeInsets.fromLTRB(isSelected ? 10 : 8, 7, 10, 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF000000) : Colors.transparent,
          borderRadius: isSelected
              ? const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  bottomLeft: Radius.circular(24),
                  topRight: Radius.circular(0),
                  bottomRight: Radius.circular(0),
                )
              : BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            // Organ Thumbnail Container with Transparent Background when selected
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? Colors.transparent
                    : Colors.white.withValues(alpha: 0.05),
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: asset != null
                      ? Image.asset(
                          asset!,
                          width: 26,
                          height: 26,
                          fit: BoxFit.contain,
                        )
                      : Icon(
                          icon,
                          size: 16,
                          color: isSelected ? Colors.white : Colors.white60,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: TextStyle(
                fontFamily: AppFonts.body,
                color: Colors.white,
                fontSize: 13.8,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1D1C),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            color: Colors.white,
            fontSize: 13.0,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
