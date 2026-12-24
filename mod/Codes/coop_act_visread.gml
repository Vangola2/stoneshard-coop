var _net = o_coop_net.id;
var _in = _net.coop_in;
var _seq = buffer_read(_in, 6);
var _room = buffer_read(_in, 6);
if (_net.ghost_uid != vs_uid)
{
    vs_uid = _net.ghost_uid;
    vs_got = 0;
}
if (_seq <= vs_got || !_net.coop_same || _room != room || !instance_exists(o_player) || !instance_exists(o_controller))
{
    exit;
}
vs_got = _seq;
var _now = current_time;
var _cnt = buffer_read(_in, 1);
for (var _i = 0; _i < _cnt; _i++)
{
    var _u = string(real(buffer_read(_in, 6)));
    var _kind = buffer_read(_in, 1);
    var _spr = buffer_read(_in, 6);
    var _img = buffer_read(_in, 1);
    var _x = buffer_read(_in, 4);
    var _y = buffer_read(_in, 4);
    var _xs = buffer_read(_in, 4) / 100;
    var _ys = buffer_read(_in, 4) / 100;
    var _ang = buffer_read(_in, 4);
    var _alp = buffer_read(_in, 1) / 100;
    var _col = buffer_read(_in, 5);
    var _dep = buffer_read(_in, 4);
    var _offx = _x;
    var _offy = _y;
    if (_kind >= 2)
    {
        if (!instance_exists(o_coop_friend))
        {
            _spr = -1;
        }
        else
        {
            _x = o_coop_friend.x + _offx;
            _y = o_coop_friend.y + _offy;
        }
    }
    if (sprite_exists(_spr))
    {
        var _v = -4;
        if (ds_map_exists(vs_map, _u))
        {
            _v = ds_map_find_value(vs_map, _u);
        }
        if (!instance_exists(_v))
        {
            var _twin = 0;
            with (c_tile_mark)
            {
                if (_kind < 2 && sprite_index == _spr && point_distance(x, y, _x, _y) < 6)
                {
                    _twin = 1;
                }
            }
            with (o_abstract_stuff)
            {
                if (_kind < 2 && sprite_index == _spr && point_distance(x, y, _x, _y) < 6)
                {
                    _twin = 1;
                }
            }
            if (!_twin)
            {
                _v = instance_create_depth(_x, _y, _dep, o_coop_fx);
                _v.cx = -1;
                _v.cy = -1;
                _v.kind = _kind;
                ds_map_set(vs_map, _u, _v);
            }
        }
        if (instance_exists(_v))
        {
            _v.sprite_index = _spr;
            _v.image_index = _img;
            _v.image_speed = 0;
            _v.x = _x;
            _v.y = _y;
            _v.image_xscale = _xs;
            _v.image_yscale = _ys;
            _v.image_angle = _ang;
            _v.image_alpha = _alp;
            _v.image_blend = _col;
            _v.depth = _dep;
            _v.seen = _now;
            _v.seq = _seq;
            _v.kind = _kind;
            _v.offx = _offx;
            _v.offy = _offy;
            _v.xs = _xs;
            if (_kind == 1 && _v.cx < 0)
            {
                var _cx = floor(_x / 26);
                var _cy = floor(_y / 26);
                if (_cx > 0 && _cy > 0 && _cx < ds_grid_width(o_controller.posgrid) && _cy < ds_grid_height(o_controller.posgrid))
                {
                    var _on = ds_grid_get(o_controller.posgrid, _cx, _cy);
                    var _full = 0;
                    if (!is_undefined(_on))
                    {
                        _full = instance_exists(_on);
                    }
                    if (!_full && astar_get_cell(o_controller.newgrid, _cx, _cy) >= 0)
                    {
                        scr_collision_add(o_controller.newgrid, _cx, _cy);
                        _v.cx = _cx;
                        _v.cy = _cy;
                    }
                }
            }
        }
    }
}
with (o_coop_fx)
{
    if (seq != _seq)
    {
        seen = 0;
    }
}
var _un = buffer_read(_in, 1);
for (var _j = 0; _j < _un; _j++)
{
    var _who = buffer_read(_in, 6);
    var _obj = buffer_read(_in, 6);
    var _od = buffer_read(_in, 4);
    var _ox = buffer_read(_in, 2);
    var _oy = buffer_read(_in, 2);
    var _tgt = -4;
    if (_net.coop_leader)
    {
        if (ds_list_find_index(_net.h_ids, _who) >= 0)
        {
            _tgt = _who;
        }
    }
    else
    {
        if (ds_map_exists(_net.m_inst, string(real(_who))))
        {
            _tgt = ds_map_find_value(_net.m_inst, string(real(_who)));
        }
    }
    if (instance_exists(_tgt) && object_exists(_obj))
    {
        var _key = string(real(_who)) + "_" + string(real(_obj));
        ds_map_set(vu_seen, _key, _now);
        if (!ds_map_exists(vu_first, _key))
        {
            ds_map_set(vu_first, _key, _now);
        }
        var _have = 0;
        if (ds_map_exists(vu_inst, _key))
        {
            _have = instance_exists(ds_map_find_value(vu_inst, _key));
        }
        if (!_have && _now - ds_map_find_value(vu_first, _key) > 500)
        {
            if (_tgt.HP > 0 && !scr_onUnitEffectExists(_tgt, _obj))
            {
                var _made = scr_onUnitEffectCreate(_tgt, _obj, _od, _ox, _oy, 1);
                if (instance_exists(_made))
                {
                    _made.coop_vs = 1;
                    ds_map_set(vu_inst, _key, _made);
                }
            }
        }
    }
}
event_user(14);
