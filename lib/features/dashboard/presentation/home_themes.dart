import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class HomeTheme {
  const HomeTheme({
    required this.id,
    required this.name,
    required this.scheme,
  });

  final String id;
  final String name;
  final ColorScheme scheme;
}

List<HomeTheme> homeThemes(BuildContext context) {
  return [
    HomeTheme(
      id: 'dark_default',
      name: 'Dark Azul',
      scheme: AppTheme.dark().colorScheme,
    ),
    HomeTheme(
      id: 'dark_teal',
      name: 'Dark Teal',
      scheme: const ColorScheme.dark(
        primary: Color(0xFF2BD9C7),
        secondary: Color(0xFF7AE582),
        tertiary: Color(0xFF8BC6FF),
        surface: Color(0xFF0F1C1F),
        surfaceContainerHighest: Color(0xFF14252A),
        surfaceContainerLow: Color(0xFF101F23),
        onSurface: Color(0xFFE6F6F6),
        onSurfaceVariant: Color(0xFFB7D1D3),
        primaryContainer: Color(0xFF16373A),
        onPrimaryContainer: Color(0xFFE0FFFB),
      ),
    ),
    HomeTheme(
      id: 'dark_purple',
      name: 'Dark Roxo',
      scheme: const ColorScheme.dark(
        primary: Color(0xFF9B7BFF),
        secondary: Color(0xFFFF7AD9),
        tertiary: Color(0xFF6FE3FF),
        surface: Color(0xFF131018),
        surfaceContainerHighest: Color(0xFF1B1724),
        surfaceContainerLow: Color(0xFF15111D),
        onSurface: Color(0xFFF1ECFF),
        onSurfaceVariant: Color(0xFFC8BFE8),
        primaryContainer: Color(0xFF2A2240),
        onPrimaryContainer: Color(0xFFEFE9FF),
      ),
    ),
    HomeTheme(
      id: 'light_sand',
      name: 'Light Areia',
      scheme: const ColorScheme.light(
        primary: Color(0xFFB9803A),
        secondary: Color(0xFF4F9D8D),
        tertiary: Color(0xFF7C5CFF),
        surface: Color(0xFFFFF8F0),
        surfaceContainerHighest: Color(0xFFF7EDE0),
        surfaceContainerLow: Color(0xFFFFF4E6),
        onSurface: Color(0xFF3D2D1A),
        onSurfaceVariant: Color(0xFF6A5641),
        primaryContainer: Color(0xFFFFE0B5),
        onPrimaryContainer: Color(0xFF5A3A11),
      ),
    ),
    HomeTheme(
      id: 'light_mint',
      name: 'Light Mint',
      scheme: const ColorScheme.light(
        primary: Color(0xFF3CBFAE),
        secondary: Color(0xFF5F8BFF),
        tertiary: Color(0xFFFF8A5C),
        surface: Color(0xFFF4FFFB),
        surfaceContainerHighest: Color(0xFFE7F6F1),
        surfaceContainerLow: Color(0xFFEEFAF6),
        onSurface: Color(0xFF1E3A36),
        onSurfaceVariant: Color(0xFF49655F),
        primaryContainer: Color(0xFFB9FFF3),
        onPrimaryContainer: Color(0xFF0E4C44),
      ),
    ),
  ];
}
