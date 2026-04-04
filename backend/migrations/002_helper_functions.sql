-- ============================================================
-- NYOTA Quest — Helper RPC Functions
-- Run after 001_initial_schema.sql
-- ============================================================

-- ──────────────────────────────────────────────
-- Check if a point is within a location's geofence
-- ──────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.check_within_geofence(
  quest_location_id UUID,
  check_lat FLOAT,
  check_lng FLOAT
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.locations
    WHERE id = quest_location_id
      AND ST_DWithin(
        geom,
        ST_SetSRID(ST_MakePoint(check_lng, check_lat), 4326)::geography,
        radius_meters
      )
  );
$$;

-- ──────────────────────────────────────────────
-- Award XP + Stardust to a user (atomic update)
-- Handles tier/rank promotion automatically.
-- ──────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.award_quest_rewards(
  p_user_id UUID,
  p_xp INT,
  p_stardust INT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user RECORD;
  v_new_xp INT;
  v_xp_needed INT;
  -- XP per tier matrix: [rank_index][tier-1]
  -- Wanderer, Pathfinder, Wayfinder, Stargazer, Luminary
  v_xp_matrix INT[][] := ARRAY[
    ARRAY[100,120,150,180,220,260,300,350,420,500],
    ARRAY[200,240,300,360,440,520,600,700,840,1000],
    ARRAY[350,420,525,630,770,910,1050,1225,1470,1750],
    ARRAY[500,600,750,900,1100,1300,1500,1750,2100,2500],
    ARRAY[750,900,1125,1350,1650,1950,2250,2625,3150,3750]
  ];
BEGIN
  -- Get current user state
  SELECT * INTO v_user FROM public.users WHERE id = p_user_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'User not found';
  END IF;

  -- Add rewards
  v_new_xp := v_user.xp + p_xp;

  -- Check for tier/rank promotion
  v_xp_needed := v_xp_matrix[v_user.rank_index + 1][v_user.tier];

  -- Promote through tiers
  WHILE v_new_xp >= v_xp_needed LOOP
    v_new_xp := v_new_xp - v_xp_needed;

    IF v_user.tier >= 10 THEN
      -- Rank up
      IF v_user.rank_index < 4 THEN
        v_user.rank_index := v_user.rank_index + 1;
        v_user.tier := 1;
      ELSE
        -- Max rank — award prestige star
        v_user.prestige_stars := v_user.prestige_stars + 1;
        v_user.tier := 1;
        v_new_xp := 0;
      END IF;
    ELSE
      v_user.tier := v_user.tier + 1;
    END IF;

    -- Get new XP threshold
    v_xp_needed := v_xp_matrix[v_user.rank_index + 1][v_user.tier];
  END LOOP;

  -- Update user
  UPDATE public.users
  SET
    xp = v_new_xp,
    stardust = stardust + p_stardust,
    rank_index = v_user.rank_index,
    tier = v_user.tier,
    prestige_stars = v_user.prestige_stars
  WHERE id = p_user_id;
END;
$$;
