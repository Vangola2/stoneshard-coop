var _now = current_time;
var _live = o_coop_net.coop_same;
with (o_coop_fx)
{
    if (_now - seen > 4000 || !_live)
    {
        if (cx >= 0 && instance_exists(o_controller))
        {
            scr_collision_clear(o_controller.newgrid, cx, cy, 1, 1);
        }
        instance_destroy();
    }
    else if (kind >= 2 && instance_exists(o_coop_friend))
    {
        var _flip = 1;
        if (kind < 4)
        {
            _flip = sign(o_coop_net.ghost_dir);
            if (_flip == 0)
            {
                _flip = 1;
            }
        }
        x = o_coop_friend.x + offx * _flip;
        y = o_coop_friend.y + offy;
        image_xscale = xs * _flip;
        depth = o_coop_friend.depth - 2;
        if (kind == 3 || kind == 5)
        {
            depth = o_coop_friend.depth + 1;
        }
    }
}
var _ks = ds_map_keys_to_array(vu_seen);
for (var _i = 0; _i < array_length(_ks); _i++)
{
    if (_now - ds_map_find_value(vu_seen, _ks[_i]) > 700)
    {
        if (ds_map_exists(vu_inst, _ks[_i]))
        {
            var _fx = ds_map_find_value(vu_inst, _ks[_i]);
            if (instance_exists(_fx))
            {
                scr_onUnitEffectDestroy(_fx, 1);
            }
            ds_map_delete(vu_inst, _ks[_i]);
        }
        ds_map_delete(vu_first, _ks[_i]);
        ds_map_delete(vu_seen, _ks[_i]);
    }
}
if (ds_map_size(vs_map) > 200)
{
    var _vk = ds_map_keys_to_array(vs_map);
    for (var _q = 0; _q < array_length(_vk); _q++)
    {
        if (!instance_exists(ds_map_find_value(vs_map, _vk[_q])))
        {
            ds_map_delete(vs_map, _vk[_q]);
        }
    }
}
