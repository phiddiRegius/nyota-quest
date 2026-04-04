import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// NYOTA Quest visual theme.
/// Dark-first design — the map is the canvas, UI elements float on top.
class NyotaTheme {
  NyotaTheme._();

  // ── Brand Colors ────────────────────────────────
  static const Color stardustGold = Color(0xFFFFD54F);
  static const Color novaBlue = Color(0xFF42A5F5);
  static const Color questGreen = Color(0xFF66BB6A);
  static const Color epicPurple = Color(0xFFAB47BC);
  static const Color legendaryGold = Color(0xFFFFAB00);
  static const Color eventHolo = Color(0xFF00E5FF);

  // ── Surface / Glass colors (from Lovable prototype) ──
  static const Color glassDark = Color(0xCC141423); // rgba(20,20,35,0.8)
  static const Color glassLight = Color(0x331A1A2E);
  static const Color surfaceDark = Color(0xFF0F0F23);
  static const Color surfaceCard = Color(0xFF1A1A2E);

  // ── Category colors (ported from Lovable) ──────
  static const Map<String, Color> categoryColors = {
    'culture': Color(0xFFE5A54B),   // HSL ~35° amber/gold
    'nature': Color(0xFF4BC58A),    // HSL ~155° green
    'food': Color(0xFFE5744B),      // HSL ~15° warm red
    'scenic': Color(0xFF4BA8E5),    // HSL ~200° sky blue
    'nightlife': Color(0xFFAB4BE5), // HSL ~280° purple
    'transport': Color(0xFF4BD4E5), // HSL ~190° cyan
  };

  // ── Explorer archetype colors ──────────────────
  static const Map<String, Color> archetypeColors = {
    'History Seeker': Color(0xFFE5A54B),
    'Nature Soul': Color(0xFF4BC58A),
    'Flavor Chaser': Color(0xFFE5744B),
    'View Hunter': Color(0xFF4BA8E5),
    'Night Explorer': Color(0xFFAB4BE5),
    'Urban Drifter': Color(0xFF4BD4E5),
  };

  // Rarity colors (match the GDD)
  static const Map<String, Color> rarityColors = {
    'common': Colors.white70,
    'uncommon': Color(0xFF66BB6A),
    'rare': Color(0xFF42A5F5),
    'epic': Color(0xFFAB47BC),
    'legendary': Color(0xFFFFAB00),
    'mythic': Color(0xFFFF4081),
    'event': Color(0xFF00E5FF),
  };

  // Rank colors
  static const Map<String, Color> rankColors = {
    'Wanderer': Colors.grey,
    'Scout': Color(0xFF66BB6A),
    'Pathfinder': Color(0xFF42A5F5),
    'Vanguard': Color(0xFFAB47BC),
    'Luminary': Color(0xFFFFAB00),
  };

  // ── Collection stat colors (from Journey screen) ──
  static const Color savedColor = Color(0xFFF87171);   // rose-400
  static const Color plannedColor = Color(0xFF38BDF8);  // sky-400
  static const Color visitedColor = Color(0xFF34D399);  // emerald-400

  // ── Dark Theme ──────────────────────────────────
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: stardustGold,
        secondary: novaBlue,
        surface: const Color(0xFF1A1A2E),
        error: Colors.redAccent,
      ),
      scaffoldBackgroundColor: const Color(0xFF0F0F23),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1A1A2E).withOpacity(0.9),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: stardustGold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0F0F23),
        selectedItemColor: stardustGold,
        unselectedItemColor: Colors.white38,
      ),
    );
  }

  // ── Helper methods ──────────────────────────────
  static Color rarityColor(String rarity) {
    return rarityColors[rarity] ?? Colors.white70;
  }

  static Color rankColor(int rankIndex) {
    const rankKeys = ['Wanderer', 'Scout', 'Pathfinder', 'Vanguard', 'Luminary'];
    if (rankIndex >= 0 && rankIndex < rankKeys.length) {
      return rankColors[rankKeys[rankIndex]] ?? Colors.grey;
    }
    return Colors.grey;
  }

  static Color categoryColor(String category) {
    return categoryColors[category] ?? Colors.grey;
  }

  static Color archetypeColor(String archetype) {
    return archetypeColors[archetype] ?? stardustGold;
  }

  // ── Light Theme (fallback) ──────────────────────
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: const Color(0xFF1A1A2E),
        secondary: novaBlue,
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.light().textTheme,
      ),
    );
  }
}
