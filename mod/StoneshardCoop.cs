using ModShardLauncher;
using ModShardLauncher.Mods;
using UndertaleModLib.Models;

namespace StoneshardCoop
{
    public class StoneshardCoop : Mod
    {
        public override string Author => "Bohdan";
        public override string Name => "StoneshardCoop";
        public override string Description => "Co-op test, stage 4: shared world, enemies fight both players.";
        public override string Version => "0.31.0.0";
        public override string TargetVersion => "0.9.4.25";

        public override void PatchMod()
        {
            UndertaleGameObject net = Msl.AddObject("o_coop_net", "", "", true, true, true, CollisionShapeFlags.Circle);
            UndertaleGameObject ghost = Msl.AddObject("o_coop_ghost", "", "", true, true, true, CollisionShapeFlags.Circle);
            UndertaleGameObject friend = Msl.AddObject("o_coop_friend", "s_npc_merc01", "o_unit", true, false, true, CollisionShapeFlags.Circle);
            UndertaleGameObject box = Msl.AddObject("o_coop_box", "", "", false, true, true, CollisionShapeFlags.Circle);
            UndertaleGameObject van = Msl.AddObject("o_coop_van", "", "", false, true, true, CollisionShapeFlags.Circle);
            UndertaleGameObject hud = Msl.AddObject("o_coop_hud", "", "", true, true, true, CollisionShapeFlags.Circle);
            UndertaleGameObject act = Msl.AddObject("o_coop_act", "", "", true, true, true, CollisionShapeFlags.Circle);
            Msl.AddObject("o_coop_fx", "s_empty", "", true, false, true, CollisionShapeFlags.Circle);
            Msl.AddNewEvent(friend, ModFiles.GetCode("coop_friend_create.gml"), EventType.Create, 0);
            Msl.AddNewEvent(friend, ModFiles.GetCode("coop_friend_draw.gml"), EventType.Draw, 0);
            Msl.AddNewEvent(box, ModFiles.GetCode("coop_box_create.gml"), EventType.Create, 0);
            Msl.AddNewEvent(box, ModFiles.GetCode("coop_box_step.gml"), EventType.Other, 10);
            Msl.AddNewEvent(box, ModFiles.GetCode("coop_box_read.gml"), EventType.Other, 11);
            Msl.AddNewEvent(van, ModFiles.GetCode("coop_van_create.gml"), EventType.Create, 0);
            Msl.AddNewEvent(van, ModFiles.GetCode("coop_van_step.gml"), EventType.Other, 10);
            Msl.AddNewEvent(van, ModFiles.GetCode("coop_van_send.gml"), EventType.Other, 11);
            Msl.AddNewEvent(van, ModFiles.GetCode("coop_van_apply.gml"), EventType.Other, 12);
            Msl.AddNewEvent(van, ModFiles.GetCode("coop_van_backup.gml"), EventType.Other, 13);
            Msl.AddNewEvent(van, ModFiles.GetCode("coop_van_menu.gml"), EventType.Other, 14);
            Msl.AddNewEvent(hud, ModFiles.GetCode("coop_hud_create.gml"), EventType.Create, 0);
            Msl.AddNewEvent(hud, ModFiles.GetCode("coop_hud_chat.gml"), EventType.Step, 1);
            Msl.AddNewEvent(hud, ModFiles.GetCode("coop_hud_gray.gml"), EventType.Step, 2);
            Msl.AddNewEvent(hud, ModFiles.GetCode("coop_hud_log.gml"), EventType.Other, 10);
            Msl.AddNewEvent(hud, ModFiles.GetCode("coop_hud_reset.gml"), EventType.Other, 11);
            Msl.AddNewEvent(hud, ModFiles.GetCode("coop_hud_draw.gml"), EventType.Draw, 0);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_create.gml"), EventType.Create, 0);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_begin.gml"), EventType.Step, 1);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_end.gml"), EventType.Step, 2);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_step.gml"), EventType.Other, 10);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_broke.gml"), EventType.Other, 11);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_event.gml"), EventType.Other, 12);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_todo.gml"), EventType.Other, 13);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_hurt.gml"), EventType.Other, 14);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_fxsend.gml"), EventType.Other, 15);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_fxread.gml"), EventType.Other, 16);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_fxask.gml"), EventType.Other, 17);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_log.gml"), EventType.Other, 18);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_doors.gml"), EventType.Other, 19);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_wild.gml"), EventType.Other, 20);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_books.gml"), EventType.Other, 21);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_vissend.gml"), EventType.Other, 22);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_visread.gml"), EventType.Other, 23);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_visstep.gml"), EventType.Other, 24);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_share.gml"), EventType.Other, 25);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_floor.gml"), EventType.Other, 5);
            Msl.AddNewEvent(act, ModFiles.GetCode("coop_act_draw.gml"), EventType.Draw, 0);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_create.gml"), EventType.Create, 0);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_step.gml"), EventType.Step, 0);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_steam.gml"), EventType.Other, 69);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_lan.gml"), EventType.Other, 68);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read.gml"), EventType.Other, 10);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_write.gml"), EventType.Other, 11);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_turns.gml"), EventType.Other, 12);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_block.gml"), EventType.Other, 13);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_send.gml"), EventType.Other, 14);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_host_mobs.gml"), EventType.Other, 15);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_guest_mobs.gml"), EventType.Other, 16);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_mobs.gml"), EventType.Other, 17);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_damage.gml"), EventType.Other, 18);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_loot.gml"), EventType.Other, 19);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_loot_index.gml"), EventType.Other, 20);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_loot_request.gml"), EventType.Other, 21);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_loot_item.gml"), EventType.Other, 22);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_loot_upload.gml"), EventType.Other, 23);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_loot_make.gml"), EventType.Other, 24);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_world_apply.gml"), EventType.Other, 25);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_friend.gml"), EventType.Alarm, 0);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_world.gml"), EventType.Alarm, 1);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_stats.gml"), EventType.Alarm, 2);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_world.gml"), EventType.Alarm, 3);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_world_request.gml"), EventType.Alarm, 4);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_world_build.gml"), EventType.Alarm, 5);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_look.gml"), EventType.Alarm, 6);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_look.gml"), EventType.Alarm, 7);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_events.gml"), EventType.Alarm, 8);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_read_mirror.gml"), EventType.Alarm, 9);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_fx.gml"), EventType.Alarm, 10);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_mirror.gml"), EventType.Alarm, 11);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_begin.gml"), EventType.Step, 1);
            Msl.AddNewEvent(ghost, ModFiles.GetCode("coop_draw.gml"), EventType.Draw, 0);
            Msl.AddNewEvent(net, ModFiles.GetCode("coop_gui.gml"), EventType.Draw, 64);
            Msl.SetStringGMLInFile(ModFiles.GetCode("coop_boot.gml"), "gml_Object_o_steamController_Create_0");
            Msl.LoadGML("gml_GlobalScript_scr_get_XP")
                .MatchFrom("var _xp =")
                .InsertAbove("if (event_type == 1 && instance_exists(o_coop_net))\n{\n    if (o_coop_net.coop_same)\n        argument0 *= 0.5;\n}")
                .Save();
            Msl.LoadGML("gml_GlobalScript_scr_quest_get")
                .MatchFrom("function scr_quest_get(\n{")
                .InsertBelow("    if (variable_global_exists(\"coop_guest\"))\n    {\n        if (global.coop_guest && instance_exists(o_dialogue))\n            return global.coop_blank_quest;\n    }")
                .Save();
            string[] hostOnly = { "quest_start", "quest_set_progress", "quest_set_complete", "quest_set_failed", "quest_set_field", "quest_set_timestamp", "quest_discard", "contract_add", "contract_finish", "globaltile_situations_generate_economic", "caravanUpgradeOpen", "caravanAppearanceSet", "caravanFollowerAdd", "caravanFollowerLoyaltyAdd", "caravanEventActivate", "move_to_settlement" };
            foreach (string name in hostOnly)
            {
                Msl.LoadGML("gml_GlobalScript_scr_" + name)
                    .MatchFrom("function scr_" + name + "(\n{")
                    .InsertBelow("    if (variable_global_exists(\"coop_guest\"))\n    {\n        if (global.coop_guest)\n            return 0;\n    }")
                    .Save();
            }
            Msl.LoadGML("gml_GlobalScript_instance_destroy_enemy_not_execute")
                .MatchFrom("function instance_destroy_enemy_not_execute(\n{")
                .InsertBelow("    if (variable_global_exists(\"coop_guest\"))\n    {\n        with (o_coop_net)\n        {\n            if (coop_leader && coop_state >= 2)\n                ds_map_set(h_left, string(real(other.id)), 1);\n        }\n    }")
                .Save();
            Msl.LoadGML("gml_GlobalScript_scr_npc_transition_to_enemy")
                .MatchFrom("function scr_npc_transition_to_enemy(\n{")
                .InsertBelow("    if (variable_global_exists(\"coop_guest\"))\n    {\n        if (global.coop_guest && instance_exists(o_coop_net))\n        {\n            if (o_coop_net.coop_same && !o_coop_net.coop_leader)\n            {\n                var _cwide = 1;\n                if (!is_undefined(argument0))\n                    _cwide = real(argument0);\n                if (instance_exists(o_dialogue))\n                    ds_list_add(o_coop_net.ev_q, \"20|\" + object_get_name(object_index) + \"|\" + string(xx) + \"|\" + string(yy) + \"|\" + string(_cwide) + \"|0|\");\n                return 0;\n            }\n        }\n    }")
                .Save();
            Msl.LoadGML("gml_Object_o_dialogue_start_trigger_Step_0")
                .MatchFrom("if (instance_exists(o_dialogue)")
                .InsertAbove("if (variable_global_exists(\"coop_guest\"))\n{\n    if (global.coop_guest)\n        exit;\n}")
                .Save();
            Msl.LoadGML("gml_GlobalScript_scr_states_duration_dec")
                .MatchFrom("function scr_states_duration_dec(\n{")
                .InsertBelow("    if (variable_global_exists(\"coop_hold\"))\n    {\n        if (global.coop_hold)\n        {\n            var _ct = argument[0];\n            if (instance_exists(_ct))\n            {\n                if (ds_map_exists(o_coop_net.m_rev, string(real(_ct.id))))\n                    return 0;\n            }\n        }\n    }")
                .Save();
            Msl.LoadGML("gml_GlobalScript_scr_actionsLogUpdate")
                .MatchFrom("function scr_actionsLogUpdate(\n{")
                .InsertBelow("    if (variable_global_exists(\"coop_mute\"))\n    {\n        if (global.coop_mute)\n            return 0;\n        with (o_coop_hud)\n        {\n            lg_in = argument0;\n            event_user(0);\n        }\n    }")
                .Save();
            Msl.LoadGML("gml_Object_c_broken_Destroy_0")
                .MatchFrom("event_inherited()")
                .InsertAbove("with (o_coop_act)\n{\n    br_obj = other.object_index;\n    br_x = other.x;\n    br_y = other.y;\n    br_echo = variable_instance_exists(other.id, \"coop_b\");\n    event_user(1);\n}")
                .Save();
            Msl.LoadGML("gml_Object_o_interactive_grave_abstract_Other_12")
                .MatchFrom("scr_locationRoomEntityInitDataSet(")
                .InsertAbove("with (o_coop_act)\n{\n    br_obj = other.object_index;\n    br_x = other.x;\n    br_y = other.y;\n    br_echo = variable_instance_exists(other.id, \"coop_b\");\n    br_code = \"25\";\n    event_user(1);\n}")
                .Save();
            Msl.LoadGML("gml_GlobalScript_scr_consum_food_change")
                .MatchFrom("function scr_consum_food_change(\n{")
                .InsertBelow("    if (variable_global_exists(\"coop_guest\"))\n    {\n        if (global.coop_guest && instance_exists(o_coop_net) && ds_exists(data, 1))\n        {\n            var _cnow = scr_timeGetTimestamp();\n            var _cat = ds_map_find_value(data, \"Timestamp\");\n            if (is_undefined(_cat))\n                _cat = _cnow - 60;\n            var _cgone = _cnow - _cat;\n            if (o_coop_net.food_skip > 0 || _cgone < -1440)\n            {\n                ds_map_replace(data, \"Timestamp\", _cnow);\n                return false;\n            }\n            if (_cgone < 1)\n                return false;\n        }\n    }")
                .Save();
            Msl.LoadGML("gml_Object_o_wormhole_mark_Alarm_3")
                .MatchFrom("var _is_damage = ")
                .InsertAbove("if (tile_instance == -4)\n{\n    var _rock = -4;\n    with (o_coop_fx)\n    {\n        if (kind == 1 && floor(x / 26) == floor(_x / 26) && floor(y / 26) == floor(_y / 26))\n            _rock = id;\n    }\n    if (_rock != -4)\n        tile_instance = _rock;\n}")
                .Save();
            Msl.LoadGML("gml_Object_o_trap_Other_17")
                .MatchFrom("instance_is(targ")
                .InsertAbove("if (variable_global_exists(\"coop_traps\"))\n{\n    if (global.coop_traps && instance_exists(targ))\n    {\n        if (!is_player(targ))\n            exit;\n    }\n}")
                .Save();
            Msl.LoadGML("gml_GlobalScript_scr_saveDataMapInit")
                .MatchFrom("scr_gameDataMapInit()")
                .InsertAbove("with (o_coop_net)\n{\n    event_user(15);\n}")
                .Save();
        }
    }
}
