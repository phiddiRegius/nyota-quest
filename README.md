# NYOTA Quest

Location-based gamified travel app with AI-curated destinations, digital cosmetics, and a quest system built on real-world exploration.

## Tech Stack

- **Frontend:** Flutter/Dart with Riverpod (state management) + GoRouter (navigation)
- **Backend:** Supabase (PostgreSQL + PostGIS + Auth + Edge Functions + Storage)
- **Maps:** Mapbox GL (pending integration)
- **AI Layer:** Python microservices (Contradiction Engine — separate repo)

## Prerequisites

- Flutter SDK >= 3.19.0
- Dart SDK >= 3.3.0
- Supabase CLI (`npm install -g supabase`)
- A Supabase project (free tier works)
- A Mapbox account (free tier — 25k map loads/month)

## Setup

### 1. Clone and install dependencies

```bash
cd nyota-quest
flutter pub get
```

### 2. Create Supabase project

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Enable the **PostGIS** extension: Dashboard → Database → Extensions → search "postgis" → Enable
3. Run the migration files in order via the SQL Editor:
   - `backend/migrations/001_initial_schema.sql`
   - `backend/migrations/002_helper_functions.sql`
4. Seed test data: `backend/seed.sql`

### 3. Configure environment

Update `lib/core/constants.dart` with your credentials:

```dart
static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
static const String mapboxAccessToken = 'YOUR_MAPBOX_TOKEN';
```

> For production, use `--dart-define` flags or `.env` files instead of hardcoding.

### 4. Deploy Edge Functions

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase functions deploy validate-completion
```

### 5. Get Mapbox token

1. Create account at [mapbox.com](https://www.mapbox.com)
2. Copy your default public access token
3. For Android: add token to `android/app/src/main/res/values/strings.xml`
4. For iOS: add token to `ios/Runner/Info.plist`

### 6. Run

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── core/                        # Constants, Supabase client, utilities
├── app/                         # Router, theme, shell navigation
├── shared/
│   ├── models/                  # Data models (AppUser, Quest, Item, etc.)
│   └── providers/               # Riverpod providers (auth, user, quests, inventory, location)
└── features/
    ├── auth/                    # Login / signup
    ├── map/                     # Mapbox map + nearby locations
    ├── quests/                  # Quest list + detail
    ├── inventory/               # Item collection + equip
    └── profile/                 # User stats + rank display

backend/
├── migrations/                  # Supabase SQL migrations
├── functions/                   # Edge Functions (Deno/TypeScript)
└── seed.sql                     # Test data for Shanghai
```

## Development Timeline

- **Week 1 (Apr 3-9):** Project scaffold, auth, map, quest display
- **Week 2 (Apr 10-16):** Quest completion, rewards, inventory
- **Week 3 (Apr 17-23):** Polish, companions, progression
- **Week 4 (Apr 24-30):** WAIC demo build, submission

## License

Proprietary — NYOTA Intelligence Ltd.
