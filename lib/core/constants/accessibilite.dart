import 'package:flutter/material.dart';

import 'app_theme.dart';

final modeDaltonien = ValueNotifier<bool>(false);

ThemeData themeActuel(bool daltonien) {
  if (!daltonien) return AppTheme.light;
  const bleu = Color(0xFF0072B2);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: bleu),
    appBarTheme: const AppBarTheme(
      backgroundColor: bleu,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
  );
}
