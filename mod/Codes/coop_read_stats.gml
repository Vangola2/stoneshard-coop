var _json = buffer_read(coop_in, 11);
if (!instance_exists(o_coop_friend))
{
    exit;
}
var _map = json_decode(_json);
if (_map < 0)
{
    exit;
}
var _k = ds_map_find_first(_map);
while (!is_undefined(_k))
{
    var _v = ds_map_find_value(_map, _k);
    if (is_real(_v) && variable_instance_exists(o_coop_friend.id, _k))
    {
        variable_instance_set(o_coop_friend.id, _k, _v);
    }
    _k = ds_map_find_next(_map, _k);
}
ds_map_destroy(_map);
