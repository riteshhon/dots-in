import 'package:flutter/material.dart';

import 'app/dots_app.dart';
import 'features/phenotype/phenotype_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DotsApp(home: PhenotypeHomeScreen()));
}
