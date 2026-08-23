import 'package:flutter/material.dart';

import 'app/dots_app.dart';

void main() {
  runApp(const DotsApp(home: _HomeScreen()));
}

/// Temporary home to verify theme tokens. Replace with real feature screens.
class _HomeScreen extends StatelessWidget {
  const _HomeScreen();
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Phenotype')),
      body: Text('Heart Conditions Overview', style: textTheme.headlineMedium),
    );
  }
}
