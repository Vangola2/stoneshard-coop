var _today = (scr_timeGetTimestamp() - 361) div 1440;
if (_today != mir_day)
{
    if (mir_day >= 0)
    {
        var _old = ds_map_keys_to_array(mir_hash);
        for (var _o = 0; _o < array_length(_old); _o++)
        {
            if (string_char_at(_old[_o], 1) != "#")
            {
                ds_map_delete(mir_hash, _old[_o]);
            }
        }
    }
    mir_day = _today;
}
var _total = 6 + ds_map_size(global.globalmapLocationsDataMap);
if (mir_scan >= _total)
{
    mir_scan = 0;
}
var _key = "#Q";
if (mir_scan == 1)
{
    _key = "#C";
}
if (mir_scan == 2)
{
    _key = "#J";
}
if (mir_scan == 3)
{
    _key = "#W";
}
if (mir_scan == 4)
{
    _key = "#V";
}
if (mir_scan == 5)
{
    _key = "#D";
}
if (mir_scan > 5)
{
    var _names = ds_map_keys_to_array(global.globalmapLocationsDataMap);
    _key = _names[mir_scan - 6];
}
mir_scan += 1;
if (pr_left > 0)
{
    pr_left -= 1;
    var _spot = string(global.playerGridX) + "_" + string(global.playerGridY);
    if (ds_map_exists(global.globalmapLocationsDataMap, _spot))
    {
        _key = _spot;
    }
}
else if (pr_con)
{
    pr_con = 0;
    _key = "#C";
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
if (_key == "#D")
{
    var _dc = ds_map_find_value(global.characterDataMap, "Dialogue_Complete");
    if (is_real(_dc))
    {
        _js = json_encode(_dc);
    }
}
if (_key == "#V")
{
    _js = json_encode(global.caravanDataMap);
}
if (instance_exists(o_coop_van))
{
    if (o_coop_van.t_js != "")
    {
        _key = "#T";
        _js = o_coop_van.t_js;
        _hs = _js;
        o_coop_van.t_js = "";
    }
}
if (_js == "")
{
    exit;
}
if (_hs == "")
{
    _hs = _js;
}
var _md = md5_string_utf8(_hs);
if (ds_map_exists(mir_hash, _key))
{
    if (ds_map_find_value(mir_hash, _key) == _md)
    {
        exit;
    }
}
ds_map_set(mir_hash, _key, _md);
var _raw = buffer_create(4096, 1, 1);
buffer_write(_raw, 11, _key);
buffer_write(_raw, 11, _js);
mir_buf = buffer_compress(_raw, 0, buffer_tell(_raw));
buffer_delete(_raw);
mir_size = buffer_get_size(mir_buf);
mir_key = _key;
mir_id = 1 + (get_timer() mod 1999999999);
mir_wait = 0;
if (mir_size > 30000)
{
    buffer_delete(mir_buf);
    mir_buf = -1;
    coop_dbg = "world part too big: " + _key;
}
