var _room = buffer_read(coop_in, 6);
var _n = buffer_read(coop_in, 1);
if (!coop_same || coop_leader || _room != room || !instance_exists(o_player))
{
    exit;
}
if (l_visit != o_player.id || current_time - l_start < 1500)
{
    exit;
}
var _seen = ds_map_create();
for (var i = 0; i < _n; i++)
{
    var _u = string(real(buffer_read(coop_in, 6)));
    var _f = string(real(buffer_read(coop_in, 6)));
    if (_u == "0")
    {
        if (ds_map_exists(l_up, _f))
        {
            ds_map_delete(l_up, _f);
            if (instance_exists(real(_f)))
            {
                with (real(_f))
                {
                    instance_destroy();
                }
            }
        }
        continue;
    }
    ds_map_set(_seen, _u, 1);
    if (!ds_map_exists(l_inst, _u) && !ds_map_exists(l_taken, _u) && !ds_map_exists(l_bad, _u))
    {
        if (ds_map_exists(l_up, _f))
        {
            ds_map_delete(l_up, _f);
            if (instance_exists(real(_f)))
            {
                ds_list_add(l_ids, _u);
                ds_map_add(l_inst, _u, real(_f));
                ds_map_set(l_rev, _f, _u);
                scr_locationRoomEntityInitSavable(real(_f), 0);
            }
            else
            {
                ds_map_set(l_taken, _u, 1);
            }
        }
        else
        {
            ds_map_set(l_want, _u, 1);
        }
    }
}
for (var j = ds_list_size(l_ids) - 1; j >= 0; j--)
{
    var _w = ds_list_find_value(l_ids, j);
    if (!ds_map_exists(_seen, _w))
    {
        var _p = ds_map_find_value(l_inst, _w);
        if (instance_exists(_p))
        {
            with (_p)
            {
                instance_destroy();
            }
        }
        ds_map_delete(l_inst, _w);
        ds_list_delete(l_ids, j);
    }
}
var _k = ds_map_find_first(l_taken);
while (!is_undefined(_k))
{
    var _nx = ds_map_find_next(l_taken, _k);
    if (!ds_map_exists(_seen, _k))
    {
        ds_map_delete(l_taken, _k);
    }
    _k = _nx;
}
_k = ds_map_find_first(l_want);
while (!is_undefined(_k))
{
    var _ny = ds_map_find_next(l_want, _k);
    if (!ds_map_exists(_seen, _k))
    {
        ds_map_delete(l_want, _k);
    }
    _k = _ny;
}
ds_map_destroy(_seen);
