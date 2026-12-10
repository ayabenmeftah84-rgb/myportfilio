import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mode d'affichage global (systeme par defaut, bascule manuelle clair/sombre).
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

Future<void> loadTheme() async {
  final v = await SharedPreferencesAsync().getString('theme');
  if (v == 'dark') themeMode.value = ThemeMode.dark;
  if (v == 'light') themeMode.value = ThemeMode.light;
}

Future<void> toggleTheme(BuildContext context) async {
  final dark = Theme.of(context).brightness == Brightness.dark;
  themeMode.value = dark ? ThemeMode.light : ThemeMode.dark;
  await SharedPreferencesAsync().setString('theme', dark ? 'light' : 'dark');
}
