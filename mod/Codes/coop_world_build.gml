if (w_out >= 0)
{
    buffer_delete(w_out);
    w_out = -1;
}
if (!ds_exists(global.saveDataMap, 1) || global.playerGridX == -4)
{
    exit;
}
if (!ds_map_exists(global.saveDataMap, "globalmapDataMap") || !variable_global_exists("globalmapFogGrid") || !variable_global_exists("globalmapPaperGrid"))
{
    exit;
}
if (!ds_exists(global.globalmapFogGrid, 5) || !ds_exists(global.globalmapPaperGrid, 5))
{
    exit;
}
scr_globalmapFogSave();
scr_globalmapPaperSave();
var _raw = buffer_create(65536, 1, 1);
var _list = "globalmapDataMap,locationsRoomsDataMap,containersLootDataMap,timeDataMap,weatherDataMap,smokeDataMap,locationsFogDataMap,factionsDataMap,questsDataMap,contractsDataMap,journalDataMap,caravanDataMap,";
while (string_length(_list) > 0)
{
    var _at = string_pos(",", _list);
    var _key = string_copy(_list, 1, _at - 1);
    _list = string_delete(_list, 1, _at);
    if (ds_map_exists(global.saveDataMap, _key))
    {
        var _m = ds_map_find_value(global.saveDataMap, _key);
        if (ds_exists(_m, 1))
        {
            buffer_write(_raw, 1, 1);
            buffer_write(_raw, 11, _key);
            buffer_write(_raw, 11, json_encode(_m));
        }
    }
}
var _nums = "seed,dungeonSeed,currentDungeonVersion,";
while (string_length(_nums) > 0)
{
    var _at2 = string_pos(",", _nums);
    var _key2 = string_copy(_nums, 1, _at2 - 1);
    _nums = string_delete(_nums, 1, _at2);
    if (ds_map_exists(global.gameDataMap, _key2))
    {
        var _v = ds_map_find_value(global.gameDataMap, _key2);
        if (is_real(_v))
        {
            buffer_write(_raw, 1, 2);
            buffer_write(_raw, 11, _key2);
            buffer_write(_raw, 9, _v);
        }
    }
}
if (instance_exists(o_player))
{
    var _spot = array_create(6);
    _spot[0] = room;
    _spot[1] = real(global.playerGridX);
    _spot[2] = real(global.playerGridY);
    _spot[3] = o_player.xx;
    _spot[4] = o_player.yy;
    _spot[5] = real(global.floor_counter);
    for (var _sp = 0; _sp < 6; _sp++)
    {
        buffer_write(_raw, 1, 2);
        buffer_write(_raw, 11, "coopSpot" + string(_sp));
        buffer_write(_raw, 9, _spot[_sp]);
    }
    w_out_key = string(real(room)) + "_" + string(_spot[1]) + "_" + string(_spot[2]) + "_" + string(_spot[5]);
}
var _subs = "roomsDropMap,saveGraphMap,roomsDropCurrentMap,";
while (string_length(_subs) > 0)
{
    var _at3 = string_pos(",", _subs);
    var _key3 = string_copy(_subs, 1, _at3 - 1);
    _subs = string_delete(_subs, 1, _at3);
    if (ds_map_exists(global.gameDataMap, _key3))
    {
        var _n = ds_map_find_value(global.gameDataMap, _key3);
        if (ds_exists(_n, 1))
        {
            buffer_write(_raw, 1, 3);
            buffer_write(_raw, 11, _key3);
            buffer_write(_raw, 11, json_encode(_n));
        }
    }
}
for (var _sn = 1; _sn <= 4; _sn++)
{
    var _skey = "caravanStashDataList" + string(_sn);
    if (ds_map_exists(global.saveDataMap, _skey))
    {
        if (ds_map_is_list(global.saveDataMap, _skey))
        {
            var _sw = ds_map_create();
            ds_map_add_list(_sw, "l", ds_map_find_value(global.saveDataMap, _skey));
            buffer_write(_raw, 1, 4);
            buffer_write(_raw, 11, _skey);
            buffer_write(_raw, 11, json_encode(_sw));
            ds_map_delete(_sw, "l");
        }
    }
}
buffer_write(_raw, 1, 0);
w_out = buffer_compress(_raw, 0, buffer_tell(_raw));
buffer_delete(_raw);
w_out_size = buffer_get_size(w_out);
w_out_id = 1 + (get_timer() mod 1999999999);
w_out_time = current_time;
w_shared = 1;
ds_map_clear(mir_hash);
if (mir_buf >= 0)
{
    buffer_delete(mir_buf);
    mir_buf = -1;
}
var _count = 5 + ds_map_size(global.globalmapLocationsDataMap);
var _names = ds_map_keys_to_array(global.globalmapLocationsDataMap);
for (var _n2 = 0; _n2 < _count; _n2++)
{
    var _key = "#Q";
    if (_n2 == 1)
    {
        _key = "#C";
    }
    if (_n2 == 2)
    {
        _key = "#J";
    }
    if (_n2 == 3)
    {
        _key = "#W";
    }
    if (_n2 == 4)
    {
        _key = "#V";
    }
    if (_n2 > 4)
    {
        _key = _names[_n2 - 5];
    }
    var _js = "";
    var _hs = "";
    if (_key == "#W")
    {
        var _wm = ds_map_create();
        ds_map_add(_wm, "w", json_encode(global.weatherDataMap));
        ds_map_add(_wm, "s", json_encode(global.smokeDataMap));
        _js = json_encode(_wm);
        ds_map_destroy(_wm);
        _hs = string(ds_map_find_value(global.weatherDataMap, "active")) + "/" + string(ds_map_find_value(global.weatherDataMap, "duration")) + "/" + string(ds_map_find_value(global.weatherDataMap, "thunderstorm")) + "/" + string(ds_map_find_value(global.smokeDataMap, "active")) + "/" + string(ds_map_find_value(global.smokeDataMap, "duration"));
    }
    if (_key == "#Q")
    {
        _js = json_encode(global.questsDataMap);
    }
    if (_key == "#C")
    {
        _js = json_encode(ds_map_find_value(global.saveDataMap, "contractsDataMap"));
    }
    if (_key == "#J")
    {
        _js = json_encode(global.journalDataMap);
    }
    if (string_char_at(_key, 1) != "#")
    {
        var _tm = ds_map_find_value(global.globalmapLocationsDataMap, _key);
        if (is_real(_tm) && ds_map_is_map(global.globalmapLocationsDataMap, _key))
        {
            _js = json_encode(_tm);
        }
    }
    if (_key == "#V")
    {
        _js = json_encode(global.caravanDataMap);
    }
    if (_js != "")
    {
        if (_hs == "")
        {
            _hs = _js;
        }
        ds_map_set(mir_hash, _key, md5_string_utf8(_hs));
    }
}
