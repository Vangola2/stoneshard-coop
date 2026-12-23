var _room = buffer_read(coop_in, 6);
var _u = string(real(buffer_read(coop_in, 6)));
if (!coop_same || coop_leader || _room != room || !ds_map_exists(l_want, _u) || ds_map_exists(l_inst, _u))
{
    exit;
}
coop_json = buffer_read(coop_in, 11);
ds_map_delete(l_want, _u);
event_user(14);
if (instance_exists(coop_made))
{
    ds_list_add(l_ids, _u);
    ds_map_add(l_inst, _u, coop_made);
    ds_map_set(l_rev, string(real(coop_made)), _u);
    scr_locationRoomEntityInitSavable(coop_made, 0);
}
else
{
    ds_map_set(l_bad, _u, 1);
}
