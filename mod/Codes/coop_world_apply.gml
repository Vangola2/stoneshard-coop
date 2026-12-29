w_joined = 0;
if (w_ready < 1 && w_old >= 0)
{
    if (w_in >= 0)
    {
        buffer_delete(w_in);
    }
    w_in = w_old;
    w_old = -1;
    w_ready = 1;
    ds_map_clear(w_in_map);
}
if (w_ready < 1 || coop_leader || coop_state < 2 || !global.is_load_game || global.playerGridX == -4)
{
    exit;
}
if (!instance_exists(o_coop_van))
{
    instance_create_depth(0, 0, 0, o_coop_van);
}
with (o_coop_van)
{
    bk_open = 0;
    bk_note = "";
    event_user(3);
}
if (!o_coop_van.bk_ok)
{
    coop_dbg = "Could not back up your save, so the host world was NOT loaded";
    exit;
}
var _raw = buffer_decompress(w_in);
if (_raw < 0)
{
    exit;
}
buffer_seek(_raw, 0, 0);
var _game = ds_map_find_value(global.saveDataMap, "gameDataMap");
ds_map_set(_game, "coopWorld", 1);
var _go = 1;
while (_go)
{
    var _kind = buffer_read(_raw, 1);
    if (_kind != 1 && _kind != 2 && _kind != 3 && _kind != 4)
    {
        _go = 0;
    }
    else
    {
        var _key = buffer_read(_raw, 11);
        if (_kind == 2)
        {
            ds_map_set(_game, _key, buffer_read(_raw, 9));
        }
        else
        {
            var _map = json_decode(buffer_read(_raw, 11));
            if (_map >= 0 && _kind == 4)
            {
                if (ds_map_is_list(_map, "l"))
                {
                    if (ds_map_exists(global.saveDataMap, _key))
                    {
                        ds_map_delete(global.saveDataMap, _key);
                    }
                    ds_map_add_list(global.saveDataMap, _key, ds_map_find_value(_map, "l"));
                }
            }
            if (_map >= 0 && _kind != 4)
            {
                var _dest = global.saveDataMap;
                if (_kind == 3)
                {
                    _dest = _game;
                }
                if (_kind == 1 && _key == "globalmapDataMap")
                {
                    var _mine = ds_map_find_value(_dest, _key);
                    if (ds_map_find_value(_map, "fogString") == "N/A" && !is_undefined(_mine))
                    {
                        ds_map_set(_map, "fogString", ds_map_find_value(_mine, "fogString"));
                        ds_map_set(_map, "paperString", ds_map_find_value(_mine, "paperString"));
                    }
                }
                if (ds_map_exists(_dest, _key))
                {
                    ds_map_delete(_dest, _key);
                }
                ds_map_add_map(_dest, _key, _map);
            }
        }
    }
}
buffer_delete(_raw);
var _char = ds_map_find_value(global.saveDataMap, "characterDataMap");
if (!is_undefined(_char) && ds_map_exists(_game, "coopSpot5"))
{
    var _sr = ds_map_find_value(_game, "coopSpot0");
    var _sgx = ds_map_find_value(_game, "coopSpot1");
    var _sgy = ds_map_find_value(_game, "coopSpot2");
    var _sx = ds_map_find_value(_game, "coopSpot3");
    var _sy = ds_map_find_value(_game, "coopSpot4");
    var _sf = ds_map_find_value(_game, "coopSpot5");
    if (ghost_room == _sr && ghost_gx == _sgx && ghost_gy == _sgy && ghost_floor == _sf && current_time - coop_last_seen < 5000)
    {
        _sx = floor(ghost_tx / 26) * 26 + 13;
        _sy = floor(ghost_ty / 26) * 26 + 13;
    }
    if (room_exists(_sr) && _sgx >= 0 && _sgy >= 0 && _sx > 0 && _sy > 0)
    {
        ds_map_set(_char, "checkpointLocation", room_get_name(_sr));
        ds_map_set(_char, "playerGridX", _sgx);
        ds_map_set(_char, "playerGridY", _sgy);
        ds_map_set(_char, "localX", _sx);
        ds_map_set(_char, "localY", _sy);
        ds_map_set(_char, "groundLevel", _sf);
        if (ds_map_exists(_char, "enemiesTransition"))
        {
            if (ds_map_is_list(_char, "enemiesTransition"))
            {
                ds_list_clear(ds_map_find_value(_char, "enemiesTransition"));
            }
        }
        if (ds_map_exists(_char, "enemiesTransitionPoints"))
        {
            if (ds_map_is_list(_char, "enemiesTransitionPoints"))
            {
                ds_list_clear(ds_map_find_value(_char, "enemiesTransitionPoints"));
            }
        }
        if (instance_exists(o_coop_act))
        {
            o_coop_act.jn_fix = 1;
        }
    }
}
for (var _ds = 0; _ds < 6; _ds++)
{
    ds_map_delete(_game, "coopSpot" + string(_ds));
}
if (w_old >= 0)
{
    buffer_delete(w_old);
    w_old = -1;
}
w_ready = 2;
w_joined = 1;
global.coop_guest = 1;
food_skip = 180;
