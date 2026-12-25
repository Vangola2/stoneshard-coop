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
