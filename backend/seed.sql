-- ============================================================
-- NYOTA Quest — Seed Data (Shanghai Test Locations)
-- Run after all migrations. These are real Shanghai landmarks.
-- ============================================================

-- ── Shanghai Landmarks ──
INSERT INTO public.locations (name, name_zh, description, geom, radius_meters, categories, signal_score, source) VALUES
  ('The Bund', '外滩', 'Iconic waterfront promenade along the Huangpu River with stunning views of Pudong skyline.', ST_SetSRID(ST_MakePoint(121.4905, 31.2400), 4326)::geography, 200, ARRAY['landmark', 'waterfront'], 0.95, 'seed'),
  ('Yu Garden', '豫园', 'Classical Chinese garden dating to the Ming Dynasty, filled with pavilions, ponds, and rockeries.', ST_SetSRID(ST_MakePoint(121.4924, 31.2275), 4326)::geography, 150, ARRAY['garden', 'historical'], 0.92, 'seed'),
  ('Oriental Pearl Tower', '东方明珠塔', 'Futuristic TV tower with observation decks offering panoramic views of Shanghai.', ST_SetSRID(ST_MakePoint(121.4956, 31.2397), 4326)::geography, 120, ARRAY['landmark', 'tower'], 0.90, 'seed'),
  ('Jing''an Temple', '静安寺', 'Ancient Buddhist temple dating to 247 AD, now surrounded by modern skyscrapers.', ST_SetSRID(ST_MakePoint(121.4456, 31.2237), 4326)::geography, 100, ARRAY['temple', 'historical'], 0.85, 'seed'),
  ('Shanghai Museum', '上海博物馆', 'World-class museum on People''s Square with extensive collections of Chinese art and artifacts.', ST_SetSRID(ST_MakePoint(121.4737, 31.2290), 4326)::geography, 120, ARRAY['museum', 'cultural'], 0.88, 'seed'),
  ('Tianzifang', '田子坊', 'Vibrant arts and crafts enclave in narrow alleyways of the French Concession.', ST_SetSRID(ST_MakePoint(121.4680, 31.2103), 4326)::geography, 150, ARRAY['arts', 'shopping', 'cultural'], 0.82, 'seed'),
  ('Nanjing Road', '南京路步行街', 'China''s premier shopping street stretching from the Bund to People''s Square.', ST_SetSRID(ST_MakePoint(121.4786, 31.2353), 4326)::geography, 300, ARRAY['shopping', 'landmark'], 0.80, 'seed'),
  ('Longhua Temple', '龙华寺', 'Shanghai''s oldest and largest temple complex with a seven-story pagoda.', ST_SetSRID(ST_MakePoint(121.4503, 31.1773), 4326)::geography, 150, ARRAY['temple', 'historical'], 0.78, 'seed'),
  ('Shanghai Tower', '上海中心大厦', 'Tallest building in China and second-tallest in the world at 632 meters.', ST_SetSRID(ST_MakePoint(121.5016, 31.2355), 4326)::geography, 100, ARRAY['landmark', 'tower', 'modern'], 0.93, 'seed'),
  ('Zhujiajiao Water Town', '朱家角', 'Ancient canal town with 400-year-old bridges and traditional architecture.', ST_SetSRID(ST_MakePoint(121.0594, 31.1097), 4326)::geography, 500, ARRAY['historical', 'waterfront', 'cultural'], 0.87, 'seed'),
  ('NYU Shanghai', '上海纽约大学', 'Joint venture university in Pudong — the beta testing ground for NYOTA Quest.', ST_SetSRID(ST_MakePoint(121.5328, 31.2313), 4326)::geography, 200, ARRAY['university', 'campus'], 0.75, 'seed'),
  ('Century Park', '世纪公园', 'Pudong''s largest park with lakes, forests, and open lawns.', ST_SetSRID(ST_MakePoint(121.5446, 31.2155), 4326)::geography, 300, ARRAY['park', 'nature'], 0.70, 'seed'),
  ('M50 Art District', 'M50创意园', 'Contemporary art galleries and studios in a converted industrial complex along Suzhou Creek.', ST_SetSRID(ST_MakePoint(121.4499, 31.2454), 4326)::geography, 150, ARRAY['arts', 'cultural'], 0.76, 'seed'),
  ('Xintiandi', '新天地', 'Upscale entertainment district blending restored shikumen houses with modern architecture.', ST_SetSRID(ST_MakePoint(121.4738, 31.2192), 4326)::geography, 150, ARRAY['shopping', 'cultural', 'dining'], 0.83, 'seed'),
  ('Lingang New City', '临港新城', 'Futuristic planned city zone in southeast Shanghai — home to NYOTA HQ.', ST_SetSRID(ST_MakePoint(121.9300, 30.9130), 4326)::geography, 500, ARRAY['modern', 'tech'], 0.72, 'seed');

-- ── Sample Quests ──
INSERT INTO public.quests (location_id, title, description, quest_type, difficulty, xp_reward, stardust_reward) VALUES
  ((SELECT id FROM public.locations WHERE name = 'The Bund'), 'Skyline Snapshot', 'Capture the Pudong skyline from the Bund promenade.', 'photo', 1, 50, 25),
  ((SELECT id FROM public.locations WHERE name = 'The Bund'), 'River Walk', 'Walk the full length of the Bund waterfront.', 'visit', 2, 80, 40),
  ((SELECT id FROM public.locations WHERE name = 'Yu Garden'), 'Garden Secrets', 'Find and photograph the Nine-Turn Bridge.', 'photo', 2, 70, 35),
  ((SELECT id FROM public.locations WHERE name = 'Yu Garden'), 'Ming Dynasty Quiz', 'Test your knowledge of Yu Garden history.', 'trivia', 3, 100, 50),
  ((SELECT id FROM public.locations WHERE name = 'Oriental Pearl Tower'), 'Tower Ascent', 'Visit the observation deck of the Pearl Tower.', 'visit', 1, 40, 20),
  ((SELECT id FROM public.locations WHERE name = 'Jing''an Temple'), 'Temple Tranquility', 'Visit the ancient temple grounds during golden hour.', 'visit', 2, 60, 30),
  ((SELECT id FROM public.locations WHERE name = 'Shanghai Museum'), 'Cultural Scholar', 'Complete the museum scavenger hunt.', 'chain', 3, 120, 60),
  ((SELECT id FROM public.locations WHERE name = 'Tianzifang'), 'Alley Explorer', 'Navigate the winding lanes and discover 3 hidden art studios.', 'chain', 2, 90, 45),
  ((SELECT id FROM public.locations WHERE name = 'Nanjing Road'), 'Neon Nights', 'Visit Nanjing Road after dark when the neon signs light up.', 'visit', 1, 35, 15),
  ((SELECT id FROM public.locations WHERE name = 'Shanghai Tower'), 'Cloud Walker', 'Reach the 118th floor observation deck.', 'visit', 3, 150, 75),
  ((SELECT id FROM public.locations WHERE name = 'Zhujiajiao Water Town'), 'Bridge Collector', 'Photograph all five historic bridges in the water town.', 'photo', 4, 200, 100),
  ((SELECT id FROM public.locations WHERE name = 'NYU Shanghai'), 'Campus Discovery', 'Explore the NYU Shanghai campus and find the hidden mural.', 'visit', 1, 30, 15),
  ((SELECT id FROM public.locations WHERE name = 'Century Park'), 'Nature Trail', 'Complete the full park loop trail.', 'visit', 2, 60, 30),
  ((SELECT id FROM public.locations WHERE name = 'M50 Art District'), 'Street Art Hunt', 'Photograph 5 different street art pieces in the M50 district.', 'photo', 3, 110, 55),
  ((SELECT id FROM public.locations WHERE name = 'Xintiandi'), 'Shikumen Stories', 'Learn about the historical shikumen architecture.', 'trivia', 2, 70, 35),
  ((SELECT id FROM public.locations WHERE name = 'Lingang New City'), 'NYOTA Origins', 'Visit the future home of NYOTA headquarters.', 'visit', 1, 50, 25);

-- ── Sample Items ──
INSERT INTO public.items (name, slot, rarity, sprite_url) VALUES
  ('Explorer Hat', 'hat', 'common', null),
  ('Wanderer''s Cloak', 'outfit', 'common', null),
  ('Shanghai Skyline Frame', 'frame', 'uncommon', null),
  ('Golden Lantern Effect', 'effect', 'rare', null),
  ('Jade Dragon Badge', 'badge', 'epic', null),
  ('Pearl Tower Background', 'background', 'uncommon', null),
  ('Star Dust Trail', 'effect', 'rare', null),
  ('Night Market Hat', 'hat', 'uncommon', null),
  ('Celestial Robe', 'outfit', 'epic', null),
  ('First Explorer Badge', 'badge', 'legendary', null);

-- ── Link some items as quest rewards ──
INSERT INTO public.quest_rewards (quest_id, item_id, drop_chance) VALUES
  ((SELECT id FROM public.quests WHERE title = 'Skyline Snapshot'), (SELECT id FROM public.items WHERE name = 'Shanghai Skyline Frame'), 0.5),
  ((SELECT id FROM public.quests WHERE title = 'Tower Ascent'), (SELECT id FROM public.items WHERE name = 'Pearl Tower Background'), 0.4),
  ((SELECT id FROM public.quests WHERE title = 'Garden Secrets'), (SELECT id FROM public.items WHERE name = 'Golden Lantern Effect'), 0.3),
  ((SELECT id FROM public.quests WHERE title = 'Cloud Walker'), (SELECT id FROM public.items WHERE name = 'Celestial Robe'), 0.15),
  ((SELECT id FROM public.quests WHERE title = 'Bridge Collector'), (SELECT id FROM public.items WHERE name = 'Jade Dragon Badge'), 0.2),
  ((SELECT id FROM public.quests WHERE title = 'Neon Nights'), (SELECT id FROM public.items WHERE name = 'Night Market Hat'), 0.6),
  ((SELECT id FROM public.quests WHERE title = 'Alley Explorer'), (SELECT id FROM public.items WHERE name = 'Star Dust Trail'), 0.25);
