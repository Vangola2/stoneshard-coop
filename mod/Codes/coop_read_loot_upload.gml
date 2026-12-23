var _room = buffer_read(coop_in, 6);
var _f = string(real(buffer_read(coop_in, 6)));
if (!coop_same || !coop_leader || _room != room || !instance_exists(o_player))
{
    exit;
}
if (ds_map_exists(l_origin, _f))
{
    if (!instance_exists(ds_map_find_value(l_origin, _f)))
    {
        ds_map_set(l_gone, _f, current_time);
    }
    exit;
}
if (l_visit != o_player.id || current_time - l_start < 1500 || ds_list_size(l_ids) >= 120)
{
    exit;
}
coop_json = buffer_read(coop_in, 11);
event_user(14);
ds_map_add(l_origin, _f, coop_made);
if (instance_exists(coop_made))
{
    var _u = string(real(coop_made));
    ds_list_add(l_ids, _u);
    ds_map_add(l_inst, _u, coop_made);
    ds_map_set(l_rev, _u, _u);
    ds_map_set(l_from, _u, _f);
}
