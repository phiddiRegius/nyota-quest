-- ============================================================
-- NYOTA Quest — Initial Database Schema
-- Run this in Supabase SQL Editor with PostGIS enabled.
-- ============================================================

-- Enable PostGIS extension (required for geospatial queries)
CREATE EXTENSION IF NOT EXISTS postgis;

-- ──────────────────────────────────────────────
-- USERS
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.users (
  id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username    TEXT UNIQUE,
  xp          INT NOT NULL DEFAULT 0,
  stardust    INT NOT NULL DEFAULT 0,
  nova_coins  INT NOT NULL DEFAULT 0,
  rank_index  INT NOT NULL DEFAULT 0 CHECK (rank_index BETWEEN 0 AND 4),
  tier        INT NOT NULL DEFAULT 1 CHECK (tier BETWEEN 1 AND 10),
  prestige_stars INT NOT NULL DEFAULT 0,
  active_title TEXT,
  avatar_config JSONB DEFAULT '{}'::jsonb,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own profile"
  ON public.users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.users FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON public.users FOR INSERT
  WITH CHECK (auth.uid() = id);

-- ──────────────────────────────────────────────
-- LOCATIONS (quest-able points of interest)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.locations (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name          TEXT NOT NULL,
  name_zh       TEXT,
  description   TEXT NOT NULL DEFAULT '',
  geom          GEOGRAPHY(POINT, 4326) NOT NULL,
  radius_meters FLOAT NOT NULL DEFAULT 100,
  categories    TEXT[] DEFAULT '{}',
  signal_score  FLOAT DEFAULT 0,
  creator_id    UUID REFERENCES public.users(id),
  source        TEXT NOT NULL DEFAULT 'seed',
  first_explorer_id UUID REFERENCES public.users(id),
  metadata      JSONB DEFAULT '{}'::jsonb,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_locations_geom ON public.locations USING GIST (geom);

ALTER TABLE public.locations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Locations are publicly readable"
  ON public.locations FOR SELECT
  USING (true);

-- ──────────────────────────────────────────────
-- QUESTS
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.quests (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  location_id     UUID NOT NULL REFERENCES public.locations(id) ON DELETE CASCADE,
  title           TEXT NOT NULL,
  description     TEXT NOT NULL DEFAULT '',
  quest_type      TEXT NOT NULL DEFAULT 'visit' CHECK (quest_type IN ('visit', 'photo', 'trivia', 'chain')),
  difficulty      INT NOT NULL DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 5),
  xp_reward       INT NOT NULL DEFAULT 10,
  stardust_reward INT NOT NULL DEFAULT 5,
  active          BOOLEAN NOT NULL DEFAULT true,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.quests ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Quests are publicly readable"
  ON public.quests FOR SELECT
  USING (true);

-- ──────────────────────────────────────────────
-- QUEST COMPLETIONS
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.quest_completions (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  quest_id     UUID NOT NULL REFERENCES public.quests(id) ON DELETE CASCADE,
  completed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  lat          FLOAT NOT NULL,
  lng          FLOAT NOT NULL,
  UNIQUE(user_id, quest_id)
);

ALTER TABLE public.quest_completions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own completions"
  ON public.quest_completions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own completions"
  ON public.quest_completions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- ──────────────────────────────────────────────
-- ITEMS (cosmetics, rewards, collectibles)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.items (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT NOT NULL,
  slot       TEXT NOT NULL CHECK (slot IN ('hat', 'outfit', 'companion', 'background', 'frame', 'effect', 'badge')),
  rarity     TEXT NOT NULL DEFAULT 'common' CHECK (rarity IN ('common', 'uncommon', 'rare', 'epic', 'legendary', 'mythic', 'event')),
  event_id   UUID,
  sprite_url TEXT,
  metadata   JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Items are publicly readable"
  ON public.items FOR SELECT
  USING (true);

-- ──────────────────────────────────────────────
-- QUEST REWARDS (link quests to item drops)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.quest_rewards (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quest_id    UUID NOT NULL REFERENCES public.quests(id) ON DELETE CASCADE,
  item_id     UUID NOT NULL REFERENCES public.items(id) ON DELETE CASCADE,
  drop_chance FLOAT NOT NULL DEFAULT 1.0 CHECK (drop_chance BETWEEN 0 AND 1)
);

ALTER TABLE public.quest_rewards ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Quest rewards are publicly readable"
  ON public.quest_rewards FOR SELECT
  USING (true);

-- ──────────────────────────────────────────────
-- INVENTORY (user-owned items)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.inventory (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  item_id     UUID NOT NULL REFERENCES public.items(id) ON DELETE CASCADE,
  equipped    BOOLEAN NOT NULL DEFAULT false,
  obtained_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, item_id)
);

ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own inventory"
  ON public.inventory FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update own inventory"
  ON public.inventory FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own inventory"
  ON public.inventory FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- ──────────────────────────────────────────────
-- EVENTS (seasonal, live, brand partnerships)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.events (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name        TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  event_type  TEXT NOT NULL DEFAULT 'seasonal' CHECK (event_type IN ('seasonal', 'live', 'brand', 'community')),
  starts_at   TIMESTAMPTZ NOT NULL,
  ends_at     TIMESTAMPTZ NOT NULL,
  metadata    JSONB DEFAULT '{}'::jsonb,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Events are publicly readable"
  ON public.events FOR SELECT
  USING (true);

-- Add event FK to items now that events table exists
ALTER TABLE public.items
  ADD CONSTRAINT fk_items_event
  FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE SET NULL;

-- ──────────────────────────────────────────────
-- RPC: Get nearby locations (PostGIS)
-- ──────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.get_nearby_locations(
  user_lat FLOAT,
  user_lng FLOAT,
  radius_km FLOAT DEFAULT 5.0
)
RETURNS SETOF public.locations
LANGUAGE sql
STABLE
AS $$
  SELECT *
  FROM public.locations
  WHERE ST_DWithin(
    geom,
    ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography,
    radius_km * 1000  -- convert km to meters
  )
  ORDER BY geom <-> ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography
  LIMIT 50;
$$;

-- ──────────────────────────────────────────────
-- RPC: Get nearby quests (PostGIS + quest join)
-- ──────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.get_nearby_quests(
  user_lat FLOAT,
  user_lng FLOAT,
  radius_km FLOAT DEFAULT 5.0
)
RETURNS TABLE (
  id UUID,
  location_id UUID,
  title TEXT,
  description TEXT,
  quest_type TEXT,
  difficulty INT,
  xp_reward INT,
  stardust_reward INT,
  active BOOLEAN,
  created_at TIMESTAMPTZ,
  location_name TEXT,
  location_name_zh TEXT,
  distance_m FLOAT
)
LANGUAGE sql
STABLE
AS $$
  SELECT
    q.id, q.location_id, q.title, q.description,
    q.quest_type, q.difficulty, q.xp_reward, q.stardust_reward,
    q.active, q.created_at,
    l.name AS location_name,
    l.name_zh AS location_name_zh,
    ST_Distance(
      l.geom,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography
    ) AS distance_m
  FROM public.quests q
  JOIN public.locations l ON q.location_id = l.id
  WHERE q.active = true
    AND ST_DWithin(
      l.geom,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography,
      radius_km * 1000
    )
  ORDER BY distance_m
  LIMIT 50;
$$;
