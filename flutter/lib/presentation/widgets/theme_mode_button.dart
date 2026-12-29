import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/theme_cubit.dart';

/// Bouton permettant à l'utilisateur de choisir le thème (Système / Clair / Sombre).
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final currentMode = context.watch<ThemeCubit>().state;
    final icon = switch (currentMode) {
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
      ThemeMode.system => Icons.brightness_auto_rounded,
    };

    return PopupMenuButton<ThemeMode>(
      tooltip: 'Changer de thème',
      icon: Icon(icon),
      initialValue: currentMode,
      onSelected: (mode) => context.read<ThemeCubit>().setThemeMode(mode),
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: ThemeMode.system,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.brightness_auto_rounded),
            title: Text('Thème du système'),
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.light,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.light_mode_rounded),
            title: Text('Thème clair'),
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.dark,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.dark_mode_rounded),
            title: Text('Thème sombre'),
          ),
        ),
      ],
    );
  }
}
