import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/supabase_client.dart';
import '../models/quest.dart';
import '../models/quest_location.dart';

// ── Dev quest templates — matched to dev-generated POI ids ──
// Each dev-loc-XXX gets 1-2 quests with varied types and difficulty.

const _devQuestTemplates = <String, List<Map<String, dynamic>>>{
  'dev-loc-000': [
    {
      'id': 'dq-001', 'title': 'Tea Ceremony',
      'description': 'Spend a quiet moment and observe the tea ritual.',
      'quest_type': 'visit', 'difficulty': 1, 'xp_reward': 40, 'stardust_reward': 20,
    },
    {
      'id': 'dq-002', 'title': 'Flavor Profile',
      'description': 'Identify the three tea varieties on the menu.',
      'quest_type': 'trivia', 'difficulty': 2, 'xp_reward': 60, 'stardust_reward': 30,
    },
  ],
  'dev-loc-001': [
    {
      'id': 'dq-003', 'title': 'Street Feast',
      'description': 'Try three different stalls at the night market.',
      'quest_type': 'visit', 'difficulty': 1, 'xp_reward': 50, 'stardust_reward': 25,
    },
  ],
  'dev-loc-002': [
    {
      'id': 'dq-004', 'title': 'Garden Meditation',
      'description': 'Find the oldest tree in the hidden garden.',
      'quest_type': 'visit', 'difficulty': 1, 'xp_reward': 35, 'stardust_reward': 18,
    },
    {
      'id': 'dq-005', 'title': 'Botanist\'s Eye',
      'description': 'How many plant species can you identify?',
      'quest_type': 'trivia', 'difficulty': 3, 'xp_reward': 80, 'stardust_reward': 40,
    },
  ],
  'dev-loc-003': [
    {
      'id': 'dq-006', 'title': 'Golden Hour',
      'description': 'Reach the rooftop before sunset.',
      'quest_type': 'visit', 'difficulty': 2, 'xp_reward': 70, 'stardust_reward': 35,
    },
  ],
  'dev-loc-004': [
    {
      'id': 'dq-007', 'title': 'Urban Canvas',
      'description': 'Find the mural that tells a story of migration.',
      'quest_type': 'visit', 'difficulty': 2, 'xp_reward': 55, 'stardust_reward': 28,
    },
  ],
  'dev-loc-005': [
    {
      'id': 'dq-008', 'title': 'Bridge Crossing',
      'description': 'Stand at the center of the bridge at dusk.',
      'quest_type': 'visit', 'difficulty': 1, 'xp_reward': 30, 'stardust_reward': 15,
    },
    {
      'id': 'dq-009', 'title': 'History Lesson',
      'description': 'When was the bridge originally built?',
      'quest_type': 'trivia', 'difficulty': 2, 'xp_reward': 65, 'stardust_reward': 32,
    },
  ],
  'dev-loc-006': [
    {
      'id': 'dq-010', 'title': 'Late Night Set',
      'description': 'Stay for one full song from the live performer.',
      'quest_type': 'visit', 'difficulty': 1, 'xp_reward': 45, 'stardust_reward': 22,
    },
  ],
  'dev-loc-007': [
    {
      'id': 'dq-011', 'title': 'Forest Bathing',
      'description': 'Walk the full bamboo trail without stopping.',
      'quest_type': 'visit', 'difficulty': 1, 'xp_reward': 40, 'stardust_reward': 20,
    },
    {
      'id': 'dq-012', 'title': 'Sound Map',
      'description': 'How many distinct sounds can you hear on the trail?',
      'quest_type': 'trivia', 'difficulty': 2, 'xp_reward': 55, 'stardust_reward': 28,
    },
  ],
};

List<Quest> _allDevQuests() {
  final quests = <Quest>[];
  for (final entry in _devQuestTemplates.entries) {
    for (final q in entry.value) {
      quests.add(Quest.fromJson({
        ...q,
        'location_id': entry.key,
        'active': true,
        'created_at': '2026-04-05T00:00:00Z',
      }));
    }
  }
  return quests;
}

/// All active quests for a given location.
final questsByLocationProvider =
    FutureProvider.family<List<Quest>, String>((ref, locationId) async {
  if (AppConstants.devMode) {
    return _allDevQuests().where((q) => q.locationId == locationId).toList();
  }

  final response = await SupabaseClientHelper.table('quests')
      .select('*, locations(*)')
      .eq('location_id', locationId)
      .eq('active', true)
      .order('difficulty');

  final data = response as List<dynamic>;
  return data.map((json) => Quest.fromJson(json as Map<String, dynamic>)).toList();
});

/// Quests near the user (joins quests with nearby locations).
final nearbyQuestsProvider =
    FutureProvider.family<List<Quest>, ({double lat, double lng})>(
  (ref, coords) async {
    if (AppConstants.devMode) return _allDevQuests();

    final response = await SupabaseClientHelper.client.rpc(
      'get_nearby_quests',
      params: {
        'user_lat': coords.lat,
        'user_lng': coords.lng,
        'radius_km': 5.0,
      },
    );

    final data = response as List<dynamic>;
    return data
        .map((json) => Quest.fromJson(json as Map<String, dynamic>))
        .toList();
  },
);

/// Single quest by ID.
final questDetailProvider =
    FutureProvider.family<Quest?, String>((ref, questId) async {
  if (AppConstants.devMode) {
    return _allDevQuests().where((q) => q.id == questId).firstOrNull;
  }

  final response = await SupabaseClientHelper.table('quests')
      .select('*, locations(*)')
      .eq('id', questId)
      .maybeSingle();

  if (response == null) return null;
  return Quest.fromJson(response);
});

/// Complete a quest — calls the Edge Function for server-side validation.
/// In dev mode, returns a mock success response.
Future<Map<String, dynamic>> completeQuest({
  required String questId,
  required double userLat,
  required double userLng,
}) async {
  if (AppConstants.devMode) {
    final quest = _allDevQuests().where((q) => q.id == questId).firstOrNull;
    return {
      'success': true,
      'xp_earned': quest?.xpReward ?? 50,
      'stardust_earned': quest?.stardustReward ?? 25,
      'items_dropped': [],
      'first_explorer': false,
    };
  }

  final response = await SupabaseClientHelper.functions.invoke(
    'validate-completion',
    body: {
      'quest_id': questId,
      'user_lat': userLat,
      'user_lng': userLng,
    },
  );

  return response.data as Map<String, dynamic>;
}
