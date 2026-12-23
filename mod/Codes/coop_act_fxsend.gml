var _net = o_coop_net.id;
if (!_net.coop_same || !_net.coop_leader || !instance_exists(o_player))
{
    exit;
}
var _out = _net.coop_out;
var _ids = _net.h_ids;
var _cnt = 0;
var _open = 0;
for (var _i = 0; _i <= ds_list_size(_ids); _i++)
{
    var _last = (_i == ds_list_size(_ids));
    if (_open)
    {
        if (_last || buffer_tell(_out) > 520 || _cnt >= 40)
        {
            var _end = buffer_tell(_out);
            buffer_poke(_out, 11, 1, _cnt);
            buffer_seek(_out, 0, _end);
            with (_net)
            {
                event_user(4);
            }
            _open = 0;
        }
    }
    if (!_last)
    {
        var _e = ds_list_find_value(_ids, _i);
        var _ok = 0;
        if (instance_exists(_e))
        {
            _ok = (_e.HP > 0);
        }
        if (_ok)
        {
            if (!_open)
            {
                _open = 1;
                _cnt = 0;
                buffer_seek(_out, 0, 0);
                buffer_write(_out, 1, 199);
                buffer_write(_out, 1, 18);
                buffer_write(_out, 1, 16);
                buffer_write(_out, 6, _net.coop_uid);
                buffer_write(_out, 6, room);
                buffer_write(_out, 1, 0);
            }
            _cnt += 1;
            var _bo = array_create(24);
            var _bd = array_create(24);
            var _bs = array_create(24);
            var _bn = 0;
            for (var _b = 0; _b < ds_list_size(_e.buffs); _b++)
            {
                var _f = ds_list_find_value(_e.buffs, _b);
                if (instance_exists(_f) && _bn < 24)
                {
                    fx_ask = _f.object_index;
                    event_user(7);
                    if (fx_yes && is_real(_f.duration))
                    {
                        _bo[_bn] = fx_ask;
                        _bd[_bn] = clamp(round(_f.duration), -1, 30000);
                        _bs[_bn] = 1;
                        if (is_real(_f.stage))
                        {
                            _bs[_bn] = clamp(round(_f.stage), 0, 255);
                        }
                        _bn += 1;
                    }
                }
            }
            buffer_write(_out, 6, real(_e));
            buffer_write(_out, 1, _bn);
            for (var _w = 0; _w < _bn; _w++)
            {
                buffer_write(_out, 3, _bo[_w]);
                buffer_write(_out, 4, _bd[_w]);
                buffer_write(_out, 1, _bs[_w]);
            }
            var _pn = array_create(12);
            var _pv = array_create(12);
            var _pc = 0;
            var _pk = ds_map_find_first(_e.Body_Parts_map);
            while (!is_undefined(_pk))
            {
                var _val = ds_map_find_value(_e.Body_Parts_map, _pk);
                if (is_string(_pk) && is_real(_val) && _pc < 12)
                {
                    if (_val < 99.5 || variable_instance_exists(_e, "coop_hurt"))
                    {
                        _pn[_pc] = _pk;
                        _pv[_pc] = clamp(_val, 0, 100);
                        _pc += 1;
                    }
                }
                _pk = ds_map_find_next(_e.Body_Parts_map, _pk);
            }
            if (_pc > 0)
            {
                _e.coop_hurt = 1;
            }
            buffer_write(_out, 1, _pc);
            for (var _z = 0; _z < _pc; _z++)
            {
                buffer_write(_out, 11, _pn[_z]);
                buffer_write(_out, 8, _pv[_z]);
            }
        }
    }
}
