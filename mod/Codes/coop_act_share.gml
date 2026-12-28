var _net = o_coop_net.id;
var _same = (_net.coop_same && instance_exists(o_player));
var _spot = 0;
if (_same && instance_exists(o_coop_friend) && instance_exists(o_coop_ghost))
{
    _spot = _net.ghost_lamp;
}
if (instance_exists(li_inst) && li_kind != _spot)
{
    with (li_inst)
    {
        instance_destroy();
    }
    li_inst = -4;
}
li_kind = _spot;
if (_spot > 0)
{
    var _gx = o_coop_ghost.x + _net.ghost_lampx;
    var _gy = o_coop_ghost.y + _net.ghost_lampy;
    if (!instance_exists(li_inst))
    {
        var _what = o_torch_light;
        var _wide = 9;
        if (_spot == 2)
        {
            _what = o_lantern_light;
        }
        if (_spot == 3)
        {
            _what = o_candlefire_light;
            _wide = 5;
        }
        li_inst = scr_light_constructor(_gx, _gy, -10050, _what);
        if (instance_exists(li_inst))
        {
            li_inst.light_radius = _wide;
            _net.coop_dbg = "friend's light is on";
        }
    }
    if (instance_exists(li_inst))
    {
        li_inst.owner = o_coop_friend.id;
        li_inst.light_parent_instance = o_coop_friend.id;
        li_inst.x = _gx;
        li_inst.y = _gy;
    }
}
if (_same && !_net.coop_leader)
{
    with (o_sign_of_darkness_summoning)
    {
        if (duration != -4)
        {
            duration = -4;
            coop_seal = 1;
        }
    }
    with (o_enemy_birth)
    {
        if (isSummoning && !instance_is(owner, o_unit))
        {
            instance_destroy();
        }
    }
}
else
{
    with (o_sign_of_darkness_summoning)
    {
        if (variable_instance_exists(id, "coop_seal"))
        {
            if (coop_seal)
            {
                coop_seal = 0;
                duration = 6;
            }
        }
    }
}
if (!instance_exists(o_player) || !instance_exists(o_controller))
{
    as_t = current_time;
    as_due = 0;
}
else if ((_net.coop_state >= 2 || global.coop_guest) && is_real(global.playerGridX) && global.playerGridX != -4)
{
    var _linked = (_net.coop_state >= 2 && current_time - _net.coop_last_seen < 5000 && _net.ghost_max > 0);
    if (as_due == 0)
    {
        var _since = current_time - as_t;
        var _every = 180000;
        if (_linked && !_net.coop_leader)
        {
            _every = 240000;
        }
        if (_since > _every || (f_age == 300 && _since > 90000 && (!_linked || _net.coop_leader)))
        {
            as_due = current_time;
        }
    }
    if (as_due > 0 && f_age > 200)
    {
        var _calm = (o_player.HP > 0 && !dn_on && !lost_lock && o_player.in_battle <= 0 && !_net.coop_joint && dg_bad == 0 && dg_wipe == "");
        if (instance_exists(o_dialogue) || instance_exists(o_sleepController) || instance_exists(o_smoothRoomChanger) || instance_exists(o_globalmap) || instance_exists(o_loading))
        {
            _calm = 0;
        }
        if (instance_exists(o_container) || instance_exists(o_trade_inventory) || instance_exists(o_reward_container) || instance_exists(o_wormhole_mark) || scr_is_cutscene())
        {
            _calm = 0;
        }
        if (global.inv_select || global.skill_activate)
        {
            _calm = 0;
        }
        if (_calm)
        {
            var _free = 0;
            with (o_player)
            {
                _free = is_allow_actions();
            }
            if (_free)
            {
                with (o_player)
                {
                    scr_stop_player();
                }
                scr_smoothSaveAuto();
                if (instance_exists(o_smoothRoomChanger))
                {
                    as_due = 0;
                    as_t = current_time;
                    as_n += 1;
                    lg_text = "autosave " + string(as_n);
                    event_user(8);
                    if (_linked && _net.coop_leader)
                    {
                        ds_list_add(_net.ev_q, "24|0|0|0|0|0|");
                    }
                }
            }
        }
    }
}
if (global.coop_guest && !_net.coop_leader && instance_exists(o_player) && f_age > 40 && (f_age mod 30) == 0 && !instance_exists(o_smoothRoomChanger))
{
    var _shop = instance_exists(o_trade_inventory);
    var _healed = "";
    with (o_NPC)
    {
        if (id_name != "" && !is_simple && village_xy[0] != 0)
        {
            var _all = scr_globaltile_get("npc_data", village_xy[0], village_xy[1]);
            var _goods = ds_list_size(selling_loot_category) + ds_list_size(selling_loot_object);
            if (is_real(_all) && _goods > 0)
            {
                if (_all >= 0)
                {
                    var _rec = ds_map_find_value(_all, id_name);
                    if (is_undefined(_rec))
                    {
                        _rec = ds_map_create();
                        var _stamp = scr_timeGetTimestamp();
                        ds_map_add(_rec, "name_index", name_index);
                        ds_map_add(_rec, "sprite_name", sprite_get_name(idle_spr));
                        ds_map_add_list(_rec, "trade_list", ds_list_create());
                        ds_map_add_list(_rec, "singular_stock", ds_list_create());
                        ds_map_add(_rec, "current_floor", myfloor);
                        ds_map_add(_rec, "next_floor", myfloor);
                        ds_map_add(_rec, "transfer_delay", 7);
                        ds_map_add(_rec, "current_time", 0);
                        ds_map_add(_rec, "current_day", currentDay);
                        ds_map_add(_rec, "is_quest", 0);
                        ds_map_add(_rec, "bonus_selling_price", 0);
                        ds_map_add(_rec, "bonus_buying_price", 0);
                        ds_map_add(_rec, "state", state);
                        ds_map_add(_rec, "is_restock", !_shop);
                        ds_map_add(_rec, "restock_timestamp", _stamp);
                        ds_map_add(_rec, "gold_restock_timestamp", _stamp);
                        ds_map_add_map(_all, id_name, _rec);
                        _healed += id_name + " (no record) ";
                    }
                    else if (!_shop)
                    {
                        var _stock = ds_map_find_value(_rec, "trade_list");
                        var _due = ds_map_find_value(_rec, "is_restock");
                        if (is_undefined(_due))
                        {
                            _due = 0;
                        }
                        if (is_undefined(_stock))
                        {
                            ds_map_add_list(_rec, "trade_list", ds_list_create());
                            ds_map_set(_rec, "is_restock", 1);
                            _healed += id_name + " (no list) ";
                        }
                        else if (!_due && ds_list_size(_stock) == 0)
                        {
                            ds_map_set(_rec, "is_restock", 1);
                            _healed += id_name + " (empty) ";
                        }
                    }
                }
            }
        }
    }
    if (_healed != "")
    {
        lg_text = "traders repaired: " + _healed;
        event_user(8);
    }
}
dg_tick -= 1;
if (dg_tick <= 0)
{
    dg_tick = 12;
    dg_seed = 0;
    if (instance_exists(o_player) && instance_exists(o_controller) && instance_exists(o_dungeon_controller) && !instance_exists(o_smoothRoomChanger))
    {
        if (is_real(global.floor_counter) && is_real(global.playerGridX))
        {
            if (global.floor_counter > 0 && global.playerGridX != -4 && variable_instance_exists(o_dungeon_controller.id, "floorSeed"))
            {
                dg_seed = o_dungeon_controller.floorSeed;
            }
        }
    }
    if (dg_seed == 0)
    {
        dg_told = "";
        dg_bad = 0;
    }
    else if (global.coop_guest && !_net.coop_leader && _net.coop_state >= 2 && current_time - _net.coop_last_seen < 3000)
    {
        var _me = string(global.playerGridX) + "|" + string(global.playerGridY) + "|" + string(global.floor_counter) + "|" + string(dg_seed) + "|0|";
        if (dg_told != _me)
        {
            dg_told = _me;
            dg_bad = 0;
            ds_list_add(_net.ev_q, "23|" + _me);
        }
        var _theirs = _net.ghost_seed;
        if (_net.coop_same && _theirs != 0 && _theirs != dg_seed && _net.ghost_floor == global.floor_counter)
        {
            var _got = 0;
            var _str = scr_globaltile_dungeon_get("DungeonSeed");
            var _gmap = scr_globaltile_dungeon_get("saveGraphMap");
            if (is_string(_str) && is_real(_gmap))
            {
                var _part = "";
                var _rest = _str + "<";
                for (var _s = 0; _s < global.floor_counter; _s++)
                {
                    var _cut = string_pos("<", _rest);
                    _part = string_copy(_rest, 1, _cut - 1);
                    _rest = string_delete(_rest, 1, _cut);
                }
                if (_part == string(_theirs) && _gmap >= 0 && ds_exists(_gmap, 1))
                {
                    var _fl = ds_map_find_value(_gmap, "Floor" + string(global.floor_counter));
                    if (!is_undefined(_fl))
                    {
                        _got = (ds_map_size(_fl) > 0);
                    }
                }
            }
            dg_bad += 1;
            _net.coop_dbg = "my floor differs from the host's, waiting for his plan " + string(dg_bad);
            if (_got && dg_bad >= 4 && o_player.HP > 0 && !dn_on && !instance_exists(o_dialogue) && !instance_exists(o_sleepController) && current_time - dg_last > 15000)
            {
                dg_last = current_time;
                dg_bad = 0;
                lg_text = "floor rebuilt: my seed " + string(dg_seed) + ", host seed " + string(_theirs);
                event_user(8);
                var _say = "The floor did not match the host's one, rebuilding it";
                if (global.language == 1)
                {
                    _say = "Этаж не совпал с этажом хоста, перестраиваю";
                }
                scr_actionsLogUpdate(_say);
                dg_wipe = scr_locationGenerateTag() + "|" + scr_locationRoomGenerateTag();
                jn_fix = 1;
                with (o_player)
                {
                    scr_stop_player();
                }
                scr_atr_set_simple("localX", floor(_net.ghost_tx / 26) * 26 + 13);
                scr_atr_set_simple("localY", floor(_net.ghost_ty / 26) * 26 + 13);
                scr_smoothRoomChange(room, [4], -1, 1);
                global.position_tag = "NA";
            }
        }
        else
        {
            dg_bad = 0;
        }
    }
}
if (rm_uid != _net.ghost_uid)
{
    rm_uid = _net.ghost_uid;
    ds_map_clear(rm_known);
    rm_pos = 0;
}
var _world = (_net.coop_state >= 2 && current_time - _net.coop_last_seen < 3000 && _net.ghost_max > 0 && instance_exists(o_player) && instance_exists(o_controller) && !instance_exists(o_smoothRoomChanger));
if (_world)
{
    if (_net.coop_leader)
    {
        _world = !_net.ghost_own;
    }
    else
    {
        _world = global.coop_guest;
    }
}
mp_live = _world;
if (!_world)
{
    exit;
}
if (!is_real(global.playerGridX) || global.playerGridX == -4 || !variable_global_exists("globalmapFogGrid"))
{
    exit;
}
if (!ds_exists(global.globalmapFogGrid, 5) || instance_exists(o_globalmap))
{
    exit;
}
var _w = global.worldWidth;
var _h = global.worldHeight;
for (var _i = 0; _i < 100; _i++)
{
    if (rm_pos >= _w * _h)
    {
        rm_pos = 0;
    }
    var _x = rm_pos mod _w;
    var _y = rm_pos div _w;
    rm_pos += 1;
    var _tag = string(_x) + "_" + string(_y);
    var _rk = string(scr_globaltile_get("RumorKey", _x, _y, "N/A"));
    if (_rk != "N/A")
    {
        var _old = "";
        if (ds_map_exists(rm_known, _tag))
        {
            _old = ds_map_find_value(rm_known, _tag);
        }
        if (_old != _rk && ds_list_size(_net.ev_q) < 80)
        {
            ds_map_set(rm_known, _tag, _rk);
            var _rt = string(scr_globaltile_get("RumorTitleKey", _x, _y, "N/A")) + ";" + string(scr_globaltile_get("RumorDescriptionKey", _x, _y, "N/A"));
            var _rm = string(scr_globaltile_get("RumorMarkKey", _x, _y, "N/A"));
            ds_list_add(_net.ev_q, "21|" + string(_x) + "|" + string(_y) + "|" + _rk + "|" + _rt + "|" + _rm + "|");
        }
    }
    else
    {
        if (ds_map_exists(rm_known, _tag))
        {
            ds_map_delete(rm_known, _tag);
        }
    }
}
var _steps = 0;
while (_steps < 3 && ds_list_size(mp_in) > 0)
{
    _steps += 1;
    var _p = ds_list_find_value(mp_in, 0);
    ds_list_delete(mp_in, 0);
    if (_p[0] == "21")
    {
        var _tx = real(_p[1]);
        var _ty = real(_p[2]);
        var _key = _p[3];
        ds_map_set(rm_known, string(_tx) + "_" + string(_ty), _key);
        var _mine = string(scr_globaltile_get("RumorKey", _tx, _ty, "N/A"));
        var _take = (_mine == "N/A" || (_mine == "PointOfInterest" && _key != "PointOfInterest"));
        if (_take && _key == "PointOfInterest")
        {
            if (scr_globalmapFogGet(_tx, _ty) != 0)
            {
                _take = 0;
            }
        }
        if (_take)
        {
            var _cut = string_pos(";", _p[4]);
            scr_globalmapRumorSet(_tx, _ty, _key, string_copy(_p[4], 1, _cut - 1), string_delete(_p[4], 1, _cut), _p[5]);
            if (_key != "PointOfInterest")
            {
                rm_got += 1;
                rm_got_t = current_time;
            }
        }
    }
    else if (_p[1] == "f" || _p[1] == "p")
    {
        var _row = real(_p[2]);
        var _hex = _p[3];
        for (var _c = 0; _c < string_length(_hex); _c++)
        {
            var _v = string_pos(string_char_at(_hex, _c + 1), "0123456789ABCDEF") - 1;
            for (var _b = 0; _b < 4; _b++)
            {
                if ((_v div power(2, _b)) mod 2 == 1)
                {
                    var _mx = _c * 4 + _b;
                    if (_p[1] == "f")
                    {
                        if (scr_globalmapFogGet(_mx, _row) == 0)
                        {
                            scr_globalmapFogUpdate(_mx, _row, 0);
                            mp_new += 1;
                        }
                    }
                    else
                    {
                        if (scr_globalmapPaperGet(_mx, _row) == 0)
                        {
                            array_push(mp_arr, _mx, _row);
                        }
                    }
                }
            }
        }
    }
    else if (_p[1] == "m")
    {
        var _um = global.globalmapUserMarksList;
        var _cut2 = string_pos(";", _p[2]);
        var _ms = string_copy(_p[2], 1, _cut2 - 1);
        var _mi = real(string_delete(_p[2], 1, _cut2));
        var _ux = real(_p[3]);
        var _uy = real(_p[4]);
        var _dup = 0;
        for (var _q = 0; _q < ds_list_size(_um); _q += 4)
        {
            if (point_distance(ds_list_find_value(_um, _q + 2), ds_list_find_value(_um, _q + 3), _ux, _uy) < 14)
            {
                _dup = 1;
            }
        }
        if (!_dup && sprite_exists(asset_get_index(_ms)))
        {
            ds_list_add(_um, _ms, _mi, _ux, _uy);
            mp_marks += 1;
        }
    }
    else if (_p[1] == "e")
    {
        var _sheets = array_length(mp_arr) div 2;
        if (_sheets > 0)
        {
            scr_globalmapPaperUpdateArray(mp_arr, 0);
        }
        mp_arr = array_create(0);
        var _say = " copies the friend's map: " + string(mp_new) + " new cells, " + string(mp_marks) + " marks";
        if (global.language == 1)
        {
            _say = " переносит к себе карту напарника: новых клеток " + string(mp_new) + ", меток " + string(mp_marks);
        }
        scr_actionsLogUpdate("~lg~" + scr_id_get_name(o_player.id) + "~/~" + _say);
        _net.coop_dbg = "map received: " + string(mp_new) + " cells, " + string(_sheets) + " sheets, " + string(mp_marks) + " marks";
        mp_new = 0;
        mp_marks = 0;
    }
}
if (rm_got > 0 && current_time - rm_got_t > 2500)
{
    var _tell = " learns rumors from the friend: " + string(rm_got);
    if (global.language == 1)
    {
        _tell = " узнаёт от напарника новые слухи: " + string(rm_got);
    }
    scr_actionsLogUpdate("~lg~" + scr_id_get_name(o_player.id) + "~/~" + _tell);
    rm_got = 0;
}
if (mp_send)
{
    mp_send = 0;
    var _hx = "0123456789ABCDEF";
    for (var _g = 0; _g < 2; _g++)
    {
        var _grid = global.globalmapFogGrid;
        var _let = "f";
        if (_g == 1)
        {
            _grid = global.globalmapPaperGrid;
            _let = "p";
        }
        for (var _r = 0; _r < _h; _r++)
        {
            var _line = "";
            var _any = 0;
            for (var _s = 0; _s < _w; _s += 4)
            {
                var _bits = 0;
                for (var _d = 0; _d < 4; _d++)
                {
                    if (_s + _d < _w)
                    {
                        if (ds_grid_get(_grid, _s + _d, _r) > 0)
                        {
                            _bits += power(2, _d);
                        }
                    }
                }
                if (_bits > 0)
                {
                    _any = 1;
                }
                _line += string_char_at(_hx, _bits + 1);
            }
            if (_any)
            {
                ds_list_add(_net.ev_q, "22|" + _let + "|" + string(_r) + "|" + _line + "|0|0|");
            }
        }
    }
    var _ul = global.globalmapUserMarksList;
    for (var _z = 0; _z < min(160, ds_list_size(_ul)); _z += 4)
    {
        ds_list_add(_net.ev_q, "22|m|" + ds_list_find_value(_ul, _z) + ";" + string(floor(ds_list_find_value(_ul, _z + 1))) + "|" + string(round(ds_list_find_value(_ul, _z + 2))) + "|" + string(round(ds_list_find_value(_ul, _z + 3))) + "|0|");
    }
    ds_list_add(_net.ev_q, "22|e|0|0|0|0|");
    _net.ev_wait = 0;
}
