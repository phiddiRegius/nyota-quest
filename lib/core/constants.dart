/// App-wide constants.
/// ─────────────────────────────────────────────
/// IMPORTANT: Replace placeholder values with real credentials before running.
/// Never commit real keys to version control — use --dart-define or .env.
class AppConstants {
  AppConstants._();

  // ── Dev Mode ─────────────────────────────────
  // Set to true to bypass auth and use mock data (no Supabase needed).
  static bool devMode = true;

  // ── Supabase ──────────────────────────────────
  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR_ANON_KEY';

  // ── Mapbox ────────────────────────────────────
  // Pass via: flutter run --dart-define=MAPBOX_TOKEN=pk.eyJ1...
  // Or set in .env (loaded at build time)
  static const String mapboxAccessToken =
      String.fromEnvironment('MAPBOX_TOKEN', defaultValue: '');
  static const String mapboxStyleUrl =
      String.fromEnvironment('MAPBOX_STYLE', defaultValue: 'mapbox://styles/phiddipus/cm70lhuov001q01rf36e6108b');

  // ── Map defaults (isometric game camera) ──────
  // Shanghai — People's Square area
  static const double defaultLat = 31.233944;
  static const double defaultLng = 121.467814;
  static const double defaultZoom = 17.5;
  static const double defaultPitch = 35.0; // 2.5D isometric feel
  static const double defaultBearing = 0.0;
  static const double minZoom = 15.0;
  static const double maxZoom = 19.0;

  // ── City config ────────────────────────────────
  // Display names for zone intro
  static const Map<String, String> cityNameZh = {
    'shanghai': '上海',
    'chongqing': '重庆',
    'live': '探索',
  };
  static const Map<String, String> cityNameEn = {
    'shanghai': 'SHANGHAI',
    'chongqing': 'CHONGQING',
    'live': 'YOUR WORLD',
  };
  static const Map<String, String> cityTagline = {
    'shanghai': 'Where the future meets the past',
    'chongqing': 'City of mountains and mist',
    'live': 'Adventure begins at your feet',
  };

  // ── City bounds ───────────────────────────────
  // Shanghai
  static const List<double> shanghaiBoundsNE = [121.70, 31.40];
  static const List<double> shanghaiBoundsSW = [121.35, 31.10];
  // Chongqing
  static const double chongqingLat = 29.5562;
  static const double chongqingLng = 106.5774;
  static const List<double> chongqingBoundsNE = [106.67, 29.67];
  static const List<double> chongqingBoundsSW = [106.40, 29.49];

  // ── Geofencing ────────────────────────────────
  static const int defaultGeofenceRadiusMeters = 100;
  static const int eventGeofenceRadiusMeters = 200;

  // ── Proximity thresholds (meters) ─────────────
  static const double proximityImmediate = 50;
  static const double proximityClose = 150;
  static const double proximityVisible = 500;

  // ── Explorer Archetypes ───────────────────────
  // Derived from dominant category of visited places.
  static const Map<String, String> explorerArchetypes = {
    'culture': 'History Seeker',
    'nature': 'Nature Soul',
    'food': 'Flavor Chaser',
    'scenic': 'View Hunter',
    'nightlife': 'Night Explorer',
    'transport': 'Urban Drifter',
  };

  static const Map<String, String> archetypeDescriptions = {
    'History Seeker': 'Drawn to stories carved in stone',
    'Nature Soul': 'Finding peace in green spaces',
    'Flavor Chaser': 'Tasting the soul of every city',
    'View Hunter': 'Seeking perspective from heights',
    'Night Explorer': 'The city reveals itself after dark',
    'Urban Drifter': 'Every route tells a story',
  };

  // ── Place categories ──────────────────────────
  static const List<String> placeCategories = [
    'culture', 'scenic', 'nature', 'food', 'nightlife', 'transport',
  ];

  // ── Progression ───────────────────────────────
  static const List<String> rankNames = [
    'Wanderer',
    'Scout',
    'Pathfinder',
    'Vanguard',
    'Luminary',
  ];

  static const int tiersPerRank = 10;

  // XP thresholds per tier within each rank (index = rank)
  // Each list has 10 values: XP needed for tiers 1-10 of that rank
  static const List<List<int>> xpPerTier = [
    // Wanderer: 100-250 per tier
    [100, 120, 140, 160, 175, 190, 200, 220, 235, 250],
    // Scout: 300-600 per tier
    [300, 330, 360, 400, 430, 470, 510, 550, 580, 600],
    // Pathfinder: 700-1200 per tier
    [700, 750, 810, 870, 940, 1000, 1060, 1120, 1170, 1200],
    // Vanguard: 1500-3000 per tier
    [1500, 1650, 1800, 2000, 2200, 2400, 2550, 2700, 2850, 3000],
    // Luminary: 3500-6000 per tier
    [3500, 3800, 4100, 4400, 4700, 5000, 5300, 5550, 5800, 6000],
  ];

  // ── Currency ──────────────────────────────────
  static const String softCurrencyName = 'Stardust';
  static const String premiumCurrencyName = 'Nova Coins';

  // ── Item rarities ─────────────────────────────
  static const List<String> rarities = [
    'common',
    'uncommon',
    'rare',
    'epic',
    'legendary',
    'event',
  ];
}
