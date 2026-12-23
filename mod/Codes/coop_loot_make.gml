coop_made = -4;
var _map = json_decode(coop_json);
if (_map < 0)
{
    exit;
}
var _ok = 0;
var _name = ds_map_find_value(_map, "object_name");
if (is_string(_name))
{
    var _oi = asset_get_index(_name);
    _ok = 1;
    if (_oi >= 0)
    {
        _ok = object_is_ancestor(_oi, o_loot);
    }
}
if (_ok)
{
    coop_made = scr_locationRoomEntityLootInstanceCreate(_map);
    if (instance_exists(coop_made))
    {
        with (coop_made)
        {
            culling = 0;
            scr_locationRoomEntityGenerateType(id, "dynamic");
        }
        scr_locationRoomEntityLootSaveDataSet(coop_made, _map);
    }
}
ds_map_destroy(_map);
