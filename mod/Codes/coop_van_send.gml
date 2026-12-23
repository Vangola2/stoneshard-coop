var _sc = o_sleepController.id;
if (!instance_exists(_sc.smoothChanger))
{
    exit;
}
var _rm = _sc.smoothChanger.roomNext;
if (!room_exists(_rm))
{
    exit;
}
var _keys = "seed,growSeed,mobsSeed,presetSeed,containersSeed,";
while (string_length(_keys) > 0)
{
    var _at = string_pos(",", _keys);
    var _nm = string_copy(_keys, 1, _at - 1);
    _keys = string_delete(_keys, 1, _at);
    var _cur = scr_globaltile_seed_get(_nm, global.playerGridX, global.playerGridY);
    if (is_real(_cur))
    {
        if (_cur == -1 || _cur == -2)
        {
            scr_globaltile_set(_nm, irandom(2147483000), global.playerGridX, global.playerGridY);
        }
    }
}
var _m = ds_map_create();
ds_map_add(_m, "type", _sc.sleepType);
ds_map_add(_m, "hours", _sc.sleepHours);
ds_map_add(_m, "room", room_get_name(_rm));
ds_map_add(_m, "x", global.playerGridX);
ds_map_add(_m, "y", global.playerGridY);
ds_map_add(_m, "tag", string(global.position_tag));
ds_map_add(_m, "id", string(get_timer()));
ds_map_add(_m, "v", json_encode(global.caravanDataMap));
for (var _i = 0; _i < 2; _i++)
{
    var _k = scr_globaltile_get_tile_tag(global.playerGridX, global.playerGridY);
    if (_i == 1)
    {
        _k = scr_globaltile_get_tile_tag(ds_map_find_value(global.caravanDataMap, "gridX"), ds_map_find_value(global.caravanDataMap, "gridY"));
    }
    if (ds_map_exists(global.globalmapLocationsDataMap, _k))
    {
        if (ds_map_is_map(global.globalmapLocationsDataMap, _k))
        {
            ds_map_add(_m, "k" + string(_i), _k);
            ds_map_add(_m, "j" + string(_i), json_encode(ds_map_find_value(global.globalmapLocationsDataMap, _k)));
        }
    }
}
t_js = json_encode(_m);
ds_map_destroy(_m);
o_coop_net.coop_dbg = "travelling, your friend goes too";
