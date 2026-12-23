if (coop_state < 2 || !instance_exists(o_player) || !instance_exists(o_controller))
{
    exit;
}

if (l_visit != o_player.id)
{
    l_visit = o_player.id;
    l_start = current_time;
    l_tick = 0;
    ds_map_clear(l_new);
    ds_list_clear(l_ids);
    ds_map_clear(l_inst);
    ds_map_clear(l_rev);
    ds_map_clear(l_origin);
    ds_map_clear(l_from);
    ds_map_clear(l_taken);
    ds_map_clear(l_want);
    ds_map_clear(l_up);
    ds_map_clear(l_bad);
    ds_map_clear(l_gone);
}

if (current_time - l_start < 1500)
{
    var _probe = instance_create_depth(0, 0, 0, o_coop_ghost);
    l_mark = real(_probe);
    with (_probe)
    {
        instance_destroy();
    }
    exit;
}

if (l_role != coop_leader)
{
    for (var r = 0; r < ds_list_size(l_ids); r++)
    {
        var _o = ds_map_find_value(l_inst, ds_list_find_value(l_ids, r));
        if (instance_exists(_o))
        {
            ds_map_set(l_new, string(real(_o)), current_time);
        }
    }
    l_role = coop_leader;
    ds_list_clear(l_ids);
    ds_map_clear(l_inst);
    ds_map_clear(l_rev);
    ds_map_clear(l_origin);
    ds_map_clear(l_from);
    ds_map_clear(l_taken);
    ds_map_clear(l_want);
    ds_map_clear(l_up);
    ds_map_clear(l_bad);
    ds_map_clear(l_gone);
}

var _mark = l_mark;
var _new = l_new;
var _rev = l_rev;
with (o_loot)
{
    if (variable_instance_exists(id, "roomEntityType") && real(id) > _mark && !ds_map_exists(_rev, string(real(id))) && !ds_map_exists(_new, string(real(id))))
    {
        if (!object_is_ancestor(object_index, o_abstractGrow) && roomEntityType != "static")
        {
            culling = 0;
            ds_map_add(_new, string(real(id)), current_time);
        }
    }
}

l_tick -= 1;
if (l_tick > 0)
{
    exit;
}
l_tick = 12;

var _key = ds_map_find_first(l_new);
while (!is_undefined(_key))
{
    var _next = ds_map_find_next(l_new, _key);
    var _i = real(_key);
    if (!instance_exists(_i))
    {
        ds_map_delete(l_new, _key);
    }
    else
    {
        if (current_time - ds_map_find_value(l_new, _key) > 700 && _i.speed == 0)
        {
            if (!coop_same || coop_leader)
            {
                if (coop_leader && ds_list_size(l_ids) < 120)
                {
                    ds_list_add(l_ids, _key);
                    ds_map_add(l_inst, _key, _i);
                    ds_map_add(l_rev, _key, _key);
                    ds_map_delete(l_new, _key);
                }
            }
            else
            {
                ds_map_add(l_up, _key, current_time);
                ds_map_add(l_rev, _key, "");
                ds_map_delete(l_new, _key);
            }
        }
    }
    _key = _next;
}

if (coop_leader)
{
    for (var a = ds_list_size(l_ids) - 1; a >= 0; a--)
    {
        var _u = ds_list_find_value(l_ids, a);
        if (!instance_exists(ds_map_find_value(l_inst, _u)))
        {
            ds_list_delete(l_ids, a);
            ds_map_delete(l_inst, _u);
            ds_map_delete(l_from, _u);
        }
    }
    if (coop_same)
    {
        var _n = ds_list_size(l_ids);
        var _gn = min(60, ds_map_size(l_gone));
        buffer_seek(coop_out, 0, 0);
        buffer_write(coop_out, 1, 199);
        buffer_write(coop_out, 1, 17);
        buffer_write(coop_out, 1, 4);
        buffer_write(coop_out, 6, coop_uid);
        buffer_write(coop_out, 6, room);
        buffer_write(coop_out, 1, _n + _gn);
        for (var b = 0; b < _n; b++)
        {
            var _v = ds_list_find_value(l_ids, b);
            var _f = 0;
            if (ds_map_exists(l_from, _v))
            {
                _f = real(ds_map_find_value(l_from, _v));
            }
            buffer_write(coop_out, 6, real(_v));
            buffer_write(coop_out, 6, _f);
        }
        var _gk = ds_map_find_first(l_gone);
        for (var g = 0; g < _gn; g++)
        {
            var _gx = ds_map_find_next(l_gone, _gk);
            buffer_write(coop_out, 6, 0);
            buffer_write(coop_out, 6, real(_gk));
            if (current_time - ds_map_find_value(l_gone, _gk) > 3000)
            {
                ds_map_delete(l_gone, _gk);
            }
            _gk = _gx;
        }
        event_user(4);
    }
    exit;
}

if (!coop_same)
{
    exit;
}

for (var c = ds_list_size(l_ids) - 1; c >= 0; c--)
{
    var _w = ds_list_find_value(l_ids, c);
    if (!instance_exists(ds_map_find_value(l_inst, _w)))
    {
        ds_map_set(l_taken, _w, 1);
        ds_map_delete(l_inst, _w);
        ds_list_delete(l_ids, c);
    }
}

var _nw = min(6, ds_map_size(l_want));
var _nt = min(100, ds_map_size(l_taken));
if (_nw + _nt > 0)
{
    buffer_seek(coop_out, 0, 0);
    buffer_write(coop_out, 1, 199);
    buffer_write(coop_out, 1, 17);
    buffer_write(coop_out, 1, 5);
    buffer_write(coop_out, 6, coop_uid);
    buffer_write(coop_out, 6, room);
    buffer_write(coop_out, 1, _nw);
    buffer_write(coop_out, 1, _nt);
    var _k1 = ds_map_find_first(l_want);
    for (var d = 0; d < _nw; d++)
    {
        buffer_write(coop_out, 6, real(_k1));
        _k1 = ds_map_find_next(l_want, _k1);
    }
    var _k2 = ds_map_find_first(l_taken);
    for (var e = 0; e < _nt; e++)
    {
        buffer_write(coop_out, 6, real(_k2));
        _k2 = ds_map_find_next(l_taken, _k2);
    }
    event_user(4);
}

var _sent = 0;
var _k3 = ds_map_find_first(l_up);
while (!is_undefined(_k3))
{
    var _after = ds_map_find_next(l_up, _k3);
    var _it = real(_k3);
    if (instance_exists(_it))
    {
        if (_sent < 4)
        {
            _sent++;
            ds_map_set(l_up, _k3, current_time);
            var _m = scr_locationRoomEntityLootSaveDataGet(_it);
            coop_json = json_encode(_m);
            ds_map_destroy(_m);
            if (string_byte_length(coop_json) < 30000)
            {
                buffer_seek(coop_out, 0, 0);
                buffer_write(coop_out, 1, 199);
                buffer_write(coop_out, 1, 17);
                buffer_write(coop_out, 1, 7);
                buffer_write(coop_out, 6, coop_uid);
                buffer_write(coop_out, 6, room);
                buffer_write(coop_out, 6, _it);
                buffer_write(coop_out, 11, coop_json);
                event_user(4);
            }
        }
    }
    else
    {
        if (current_time - ds_map_find_value(l_up, _k3) > 5000)
        {
            ds_map_delete(l_up, _k3);
        }
    }
    _k3 = _after;
}
