import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import 'lungs_conditions_models.dart';

class LungsConditionsRepository {
  const LungsConditionsRepository();

  Future<LungsConditionsData> load() async {
    final raw = await rootBundle.loadString(AppAssets.lungsConditionsJson);
    return LungsConditionsData.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }
}
