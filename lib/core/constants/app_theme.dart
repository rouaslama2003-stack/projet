import 'package:flutter/material.dart';
class AppTheme {
  static final light=ThemeData(
    useMaterial3:true,
    colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF17365D),primary:const Color(0xFF17365D),secondary:const Color(0xFFFF9800)),
    appBarTheme:const AppBarTheme(backgroundColor:Color(0xFF17365D),foregroundColor:Colors.white,centerTitle:true),
    inputDecorationTheme:const InputDecorationTheme(border:OutlineInputBorder()),
  );
}
