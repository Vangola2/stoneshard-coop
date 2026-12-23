var _room = buffer_read(coop_in, 6);
var _nw = buffer_read(coop_in, 1);
var _nt = buffer_read(coop_in, 1);
if (!coop_same || !coop_leader || _room != room)
{
    exit;
}
for (var i = 0; i < _nw; i++)
{
    var _u = string(real(buffer_read(coop_in, 6)));
    if (ds_map_exists(l_inst, _u))
    {
        var _it = ds_map_find_value(l_inst, _u);
        if (instance_exists(_it))
        {
            var _m = scr_locationRoomEntityLootSaveDataGet(_it);
            coop_json = json_encode(_m);
            ds_map_destroy(_m);
            if (string_byte_length(coop_json) < 30000)
            {
                buffer_seek(coop_out, 0, 0);
                buffer_write(coop_out, 1, 199);
                buffer_write(coop_out, 1, 17);
                buffer_write(coop_out, 1, 6);
                buffer_write(coop_out, 6, coop_uid);
                buffer_write(coop_out, 6, room);
                buffer_write(coop_out, 6, real(_u));
                buffer_write(coop_out, 11, coop_json);
                event_user(4);
            }
        }
    }
}
for (var j = 0; j < _nt; j++)
{
    var _t = string(real(buffer_read(coop_in, 6)));
    if (ds_map_exists(l_inst, _t))
    {
        var _g = ds_map_find_value(l_inst, _t);
        if (instance_exists(_g))
        {
            with (_g)
            {
                instance_destroy();
            }
        }
    }
}
