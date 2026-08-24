import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import 'hologram_body_catalog.dart';
import 'phenotype_models.dart';

/// Loads Phenotype home seed data from bundled JSON.
class PhenotypeRepository {
  const PhenotypeRepository();

  Future<PhenotypeHomeData> loadHome() async {
    final catalog = await HologramBodyCatalog.load();
    final raw = await rootBundle.loadString(AppAssets.phenotypeHomeJson);
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return PhenotypeHomeData.fromJson(map, bodyCatalog: catalog);
  }
}
