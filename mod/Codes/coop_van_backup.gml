bk_ok = 0;
var _dir = working_directory + "coop_backup/";
if (!ds_exists(global.saveDataMap, 1))
{
    exit;
}
var _game = ds_map_find_value(global.saveDataMap, "gameDataMap");
var _hero = ds_map_find_value(global.saveDataMap, "characterDataMap");
if (is_undefined(_game) || is_undefined(_hero))
{
    exit;
}
var _slot = string(ds_map_find_value(global.slotsMap, "lastCharacter"));
var _when = ds_map_find_value(_game, "dateTime");
if (!is_real(_when))
{
    _when = date_current_datetime();
}
var _stamp = _slot + "/" + string_format(_when, 1, 8);
var _kind = "solo";
var _word = "own world";
var _max = 10;
if (ds_map_exists(_game, "coopWorld"))
{
    _kind = "coop";
    _word = "co-op";
    _max = 5;
}
var _list = scr_dsMapLoad(_dir, "list.map", "coop_backup", 1);
for (var _i = 0; _i < _max; _i++)
{
    if (ds_map_find_value(_list, _kind + string(_i) + "_stamp") == _stamp)
    {
        if (file_exists(_dir + _kind + string(_i) + ".sav"))
        {
            bk_ok = 1;
        }
    }
}
if (!bk_ok)
{
    var _n = 0;
    if (ds_map_exists(_list, _kind + "_next"))
    {
        _n = real(ds_map_find_value(_list, _kind + "_next")) mod _max;
    }
    var _name = _kind + string(_n);
    scr_dsMapSave(_dir, _name + ".sav", global.saveDataMap, "coop_backup", 1);
    if (file_exists(_dir + _name + ".sav"))
    {
        ds_map_set(_list, _name + "_stamp", _stamp);
        ds_map_set(_list, _name + "_text", string(ds_map_find_value(_hero, "nameKey")) + ", " + _word + ", " + date_datetime_string(date_current_datetime()));
        ds_map_set(_list, _name + "_time", date_current_datetime());
        ds_map_set(_list, _kind + "_next", (_n + 1) mod _max);
        scr_dsMapSave(_dir, "list.map", _list, "coop_backup", 1);
        bk_ok = 1;
        o_coop_net.coop_dbg = "Your save was backed up before joining";
    }
}
ds_map_destroy(_list);
