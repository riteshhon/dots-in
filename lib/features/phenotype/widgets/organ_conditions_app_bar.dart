import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/organ_metrics_dropdown_sheet.dart';
import '../phenotype_home_screen.dart';

/// Persistent top bar shared by organ condition overview screens.
class OrganConditionsAppBar extends StatelessWidget {
  const OrganConditionsAppBar({super.key, required this.organName});

  final String organName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen,
        vertical: 8,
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
            'Phenotype',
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
            onPressed: () => OrganMetricsDropdownSheet.show(
              context,
              selectedOrgan: organName,
            ),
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

/// Centered screen title under the organ conditions app bar.
class OrganConditionsScreenTitle extends StatelessWidget {
  const OrganConditionsScreenTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: AppFonts.display,
          color: Colors.white,
          fontSize: 17.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
