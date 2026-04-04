// Supabase Edge Function: validate-completion
// Validates quest completion via GPS geofencing and awards rewards.
// Deploy: supabase functions deploy validate-completion

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      {
        global: {
          headers: { Authorization: req.headers.get("Authorization")! },
        },
      }
    );

    // Get authenticated user
    const {
      data: { user },
    } = await supabase.auth.getUser();
    if (!user) {
      return new Response(JSON.stringify({ success: false, message: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { quest_id, user_lat, user_lng } = await req.json();

    if (!quest_id || user_lat == null || user_lng == null) {
      return new Response(
        JSON.stringify({ success: false, message: "Missing quest_id, user_lat, or user_lng" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // ── 1. Fetch quest + location ──
    const { data: quest, error: questError } = await supabase
      .from("quests")
      .select("*, locations(*)")
      .eq("id", quest_id)
      .single();

    if (questError || !quest) {
      return new Response(
        JSON.stringify({ success: false, message: "Quest not found" }),
        { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // ── 2. Check if already completed ──
    const { data: existing } = await supabase
      .from("quest_completions")
      .select("id")
      .eq("user_id", user.id)
      .eq("quest_id", quest_id)
      .maybeSingle();

    if (existing) {
      return new Response(
        JSON.stringify({ success: false, message: "Quest already completed" }),
        { status: 409, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // ── 3. Geofence validation via PostGIS ──
    const { data: withinRange } = await supabase.rpc("check_within_geofence", {
      quest_location_id: quest.location_id,
      check_lat: user_lat,
      check_lng: user_lng,
    });

    if (!withinRange) {
      return new Response(
        JSON.stringify({
          success: false,
          message: "You are not close enough to this location",
        }),
        { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // ── 4. Record completion ──
    const { error: completionError } = await supabase
      .from("quest_completions")
      .insert({
        user_id: user.id,
        quest_id: quest_id,
        lat: user_lat,
        lng: user_lng,
      });

    if (completionError) {
      throw completionError;
    }

    // ── 5. Award XP + Stardust ──
    const { error: updateError } = await supabase.rpc("award_quest_rewards", {
      p_user_id: user.id,
      p_xp: quest.xp_reward,
      p_stardust: quest.stardust_reward,
    });

    if (updateError) {
      throw updateError;
    }

    // ── 6. Roll for item drops ──
    const { data: rewards } = await supabase
      .from("quest_rewards")
      .select("item_id, drop_chance")
      .eq("quest_id", quest_id);

    const droppedItems: string[] = [];
    if (rewards) {
      for (const reward of rewards) {
        if (Math.random() <= reward.drop_chance) {
          const { error: invError } = await supabase
            .from("inventory")
            .upsert(
              { user_id: user.id, item_id: reward.item_id },
              { onConflict: "user_id,item_id" }
            );
          if (!invError) {
            droppedItems.push(reward.item_id);
          }
        }
      }
    }

    // ── 7. Check for first explorer ──
    const location = quest.locations;
    if (location && !location.first_explorer_id) {
      await supabase
        .from("locations")
        .update({ first_explorer_id: user.id })
        .eq("id", quest.location_id);
    }

    return new Response(
      JSON.stringify({
        success: true,
        xp_earned: quest.xp_reward,
        stardust_earned: quest.stardust_reward,
        items_dropped: droppedItems,
        first_explorer: !location?.first_explorer_id,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ success: false, message: error.message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
