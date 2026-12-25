if (coop_same && coop_leader)
{
    var _hk = room_get_name(room) + "_" + string(global.playerGridX) + "_" + string(global.playerGridY) + "_" + string(global.floor_counter) + "_" + string(real(o_controller.id));
    if (h_room != room || h_key != _hk)
    {
        h_room = room;
        h_key = _hk;
        ds_map_clear(h_px);
        ds_map_clear(h_py);
        ds_list_clear(mv_id);
        ds_list_clear(mv_x);
        ds_list_clear(mv_y);
        ds_list_clear(mv_t);
        ds_list_clear(h_ids);
        ds_map_clear(h_dead);
        ds_map_clear(h_left);
        ds_map_clear(h_applied);
        ds_map_clear(h_cred);
        ds_map_clear(h_npo);
        ds_map_clear(h_npx);
        ds_map_clear(h_npy);
        ds_map_clear(h_story);
    }
    for (var _m = 0; _m < ds_list_size(mv_id); _m++)
    {
        var _a = ds_list_find_value(mv_id, _m);
        var _ax = ds_list_find_value(mv_x, _m);
        var _ay = ds_list_find_value(mv_y, _m);
        var _fin = (current_time - ds_list_find_value(mv_t, _m) > 3500);
        if (!instance_exists(_a))
        {
            _fin = 1;
        }
        else if (_a.HP <= 0 || (floor(_a.xx / 26) == floor(_ax / 26) && floor(_a.yy / 26) == floor(_ay / 26)))
        {
            _fin = 1;
        }
        if (!_fin)
        {
            var _cx = floor(_ax / 26);
            var _cy = floor(_ay / 26);
            if (_cx < 0 || _cy < 0 || _cx >= ds_grid_width(o_controller.posgrid) || _cy >= ds_grid_height(o_controller.posgrid))
            {
                _fin = 1;
            }
            else if (astar_get_cell(o_controller.newgrid, _cx, _cy) >= 0)
            {
                with (_a)
                {
                    scr_change_coordinat(_ax, _ay);
                }
                _fin = 1;
            }
            else
            {
                var _b = ds_grid_get(o_controller.posgrid, _cx, _cy);
                if (!is_undefined(_b) && instance_exists(_b))
                {
                    var _pair = 0;
                    for (var _v = 0; _v < ds_list_size(mv_id); _v++)
                    {
                        if (ds_list_find_value(mv_id, _v) == _b)
                        {
                            _pair = (floor(ds_list_find_value(mv_x, _v) / 26) == floor(_a.xx / 26) && floor(ds_list_find_value(mv_y, _v) / 26) == floor(_a.yy / 26));
                        }
                    }
                    if (_pair && _b != _a.id && object_is_ancestor(_b.object_index, o_enemy) && !_b.is_o_NPC_ancestor && !_a.is_o_NPC_ancestor && _b.HP > 0)
                    {
                        var _ox = _a.xx;
                        var _oy = _a.yy;
                        scr_change_coordinat(_ax, _ay, _a.id);
                        scr_change_coordinat(_ox, _oy, _b.id);
                        ds_grid_set(o_controller.posgrid, floor(_a.xx / 26), floor(_a.yy / 26), _a.id);
                        scr_collision_add_enemy(o_controller.newgrid, floor(_a.xx / 26), floor(_a.yy / 26));
                        ds_grid_set(o_controller.posgrid, floor(_b.xx / 26), floor(_b.yy / 26), _b.id);
                        scr_collision_add_enemy(o_controller.newgrid, floor(_b.xx / 26), floor(_b.yy / 26));
                        coop_dbg = "friend swapped two enemies";
                        _fin = 1;
                    }
                }
                if (!_fin && current_time - ds_list_find_value(mv_t, _m) > 1800)
                {
                    _fin = 1;
                    var _nb = 100000;
                    var _nx = -1;
                    var _ny = -1;
                    for (var _ox = -1; _ox <= 1; _ox++)
                    {
                        for (var _oy = -1; _oy <= 1; _oy++)
                        {
                            var _gx = _cx + _ox;
                            var _gy = _cy + _oy;
                            if (_gx > 0 && _gy > 0 && _gx < ds_grid_width(o_controller.posgrid) && _gy < ds_grid_height(o_controller.posgrid))
                            {
                                if (astar_get_cell(o_controller.newgrid, _gx, _gy) >= 0)
                                {
                                    var _gd = point_distance(_gx * 26 + 13, _gy * 26 + 13, _a.xx, _a.yy);
                                    if (_gd < _nb)
                                    {
                                        _nb = _gd;
                                        _nx = _gx * 26 + 13;
                                        _ny = _gy * 26 + 13;
                                    }
                                }
                            }
                        }
                    }
                    if (_nx > 0 && point_distance(_ax, _ay, _a.xx, _a.yy) > 40)
                    {
                        with (_a)
                        {
                            scr_change_coordinat(_nx, _ny);
                        }
                    }
                }
            }
        }
        if (_fin)
        {
            ds_list_delete(mv_id, _m);
            ds_list_delete(mv_x, _m);
            ds_list_delete(mv_y, _m);
            ds_list_delete(mv_t, _m);
            _m -= 1;
        }
    }
    h_tick -= 1;
    if (h_tick <= 0)
    {
        h_tick = 6;
        var _ids = h_ids;
        var _npo = h_npo;
        var _npx = h_npx;
        var _npy = h_npy;
        var _tale = h_story;
        with (o_NPC)
        {
            if (!variable_instance_exists(id, "coop_nh"))
            {
                coop_nh = HP;
                coop_ht = -100000;
            }
            if (HP < coop_nh - 0.01)
            {
                coop_ht = current_time;
            }
            coop_nh = HP;
            if (HP > 0 && state != "transition")
            {
                var _nk = string(real(id));
                ds_map_set(_npo, _nk, object_index);
                ds_map_set(_npx, _nk, xx);
                ds_map_set(_npy, _nk, yy);
                var _hot = (current_time - coop_ht < 8000);
                if (!is_neutral && (state == "attack" || state == "flee" || state == "npc combat" || state == "search" || state == "alarm"))
                {
                    _hot = 1;
                }
                if (!is_neutral && is_player_enemy)
                {
                    _hot = 1;
                }
                if (object_is_ancestor(object_index, o_brewery_npc))
                {
                    _hot = 1;
                    ds_map_set(_tale, _nk, 1);
                }
                var _where = ds_list_find_index(_ids, id);
                if (_hot && _where < 0)
                {
                    ds_list_add(_ids, id);
                }
                if (!_hot && _where >= 0)
                {
                    ds_list_delete(_ids, _where);
                }
            }
        }
        var _keys = ds_map_keys_to_array(h_npo);
        for (var _q = 0; _q < array_length(_keys); _q++)
        {
            var _gone = real(_keys[_q]);
            if (!instance_exists(_gone))
            {
                var _spot = -1;
                for (var _w = 0; _w < ds_list_size(h_ids); _w++)
                {
                    if (real(ds_list_find_value(h_ids, _w)) == _gone)
                    {
                        _spot = _w;
                    }
                }
                if (!ds_map_exists(h_dead, _keys[_q]))
                {
                    var _body = 0;
                    var _bx = ds_map_find_value(h_npx, _keys[_q]);
                    var _by = ds_map_find_value(h_npy, _keys[_q]);
                    with (o_abstract_corpse)
                    {
                        if (point_distance(x, y, _bx, _by) < 40)
                        {
                            _body = 1;
                        }
                    }
                    if (_body)
                    {
                        if (_spot < 0)
                        {
                            ds_list_add(h_ids, _gone);
                        }
                        ds_map_add(h_dead, _keys[_q], current_time);
                    }
                    else if (ds_map_exists(h_story, _keys[_q]))
                    {
                        if (_spot < 0)
                        {
                            ds_list_add(h_ids, _gone);
                        }
                        ds_map_add(h_dead, _keys[_q], current_time);
                        ds_map_set(h_left, _keys[_q], 1);
                        ds_map_delete(h_story, _keys[_q]);
                        ds_map_delete(h_npo, _keys[_q]);
                    }
                    else
                    {
                        if (_spot >= 0)
                        {
                            ds_list_delete(h_ids, _spot);
                        }
                        ds_map_delete(h_npo, _keys[_q]);
                    }
                }
                else
                {
                    if (_spot < 0)
                    {
                        ds_map_delete(h_npo, _keys[_q]);
                    }
                }
            }
        }
        with (o_enemy)
        {
            if (!is_o_NPC_ancestor && !isFakeMob && HP > 0)
            {
                if (ds_list_find_index(_ids, id) < 0)
                {
                    ds_list_add(_ids, id);
                }
            }
        }
        for (var i = ds_list_size(h_ids) - 1; i >= 0; i--)
        {
            var _id = ds_list_find_value(h_ids, i);
            var _alive = 0;
            if (instance_exists(_id))
            {
                if (_id.HP > 0)
                {
                    _alive = 1;
                    if (!_id.is_o_NPC_ancestor)
                    {
                        ds_map_set(h_px, string(real(_id)), _id.xx);
                        ds_map_set(h_py, string(real(_id)), _id.yy);
                    }
                    var _la = _id.last_attacker;
                    if (is_player(_la) || ds_map_exists(h_applied, string(real(_id))))
                    {
                        ds_map_set(h_cred, string(real(_id)), 1);
                    }
                    else
                    {
                        if (instance_exists(_la))
                        {
                            ds_map_set(h_cred, string(real(_id)), 0);
                        }
                    }
                }
            }
            if (!_alive)
            {
                if (!ds_map_exists(h_dead, string(real(_id))))
                {
                    ds_map_add(h_dead, string(real(_id)), current_time);
                }
                if (current_time - coop_last_seen > 700)
                {
                    ds_map_set(h_dead, string(real(_id)), current_time);
                }
                if (current_time - ds_map_find_value(h_dead, string(real(_id))) > 3000)
                {
                    ds_map_delete(h_dead, string(real(_id)));
                    ds_map_delete(h_left, string(real(_id)));
                    ds_map_delete(h_applied, string(real(_id)));
                    ds_map_delete(h_cred, string(real(_id)));
                    ds_list_delete(h_ids, i);
                }
            }
        }
        var _total = ds_list_size(h_ids);
        var _pos = 0;
        var _first = 1;
        while (_first || _pos < _total)
        {
            _first = 0;
            var _n = min(24, _total - _pos);
            buffer_seek(coop_out, 0, 0);
            buffer_write(coop_out, 1, 199);
            buffer_write(coop_out, 1, 19);
            buffer_write(coop_out, 1, 2);
            buffer_write(coop_out, 6, coop_uid);
            buffer_write(coop_out, 6, room);
            buffer_write(coop_out, 1, _n);
            for (var k = 0; k < _n; k++)
            {
                var _e = ds_list_find_value(h_ids, _pos + k);
                var _obj = 0;
                var _ex = 0;
                var _ey = 0;
                var _hp = 0;
                var _mhp = 1;
                if (ds_map_exists(h_cred, string(real(_e))))
                {
                    _mhp = ds_map_find_value(h_cred, string(real(_e)));
                }
                var _dir = 1;
                var _bs = 0;
                var _as = 0;
                var _st = "idle";
                if (!ds_map_exists(h_dead, string(real(_e))) && instance_exists(_e))
                {
                    _obj = _e.object_index;
                    _ex = _e.xx;
                    _ey = _e.yy;
                    _hp = _e.HP;
                    _mhp = _e.max_hp;
                    if (_e.image_xscale < 0)
                    {
                        _dir = -1;
                    }
                    if (_e.is_o_NPC_ancestor)
                    {
                        if (_e.sprite_index != _e.default_sprite && _e.sprite_index != _e.fight_sprite && _e.image_speed > 0)
                        {
                            _as = _e.sprite_index;
                        }
                        else
                        {
                            _bs = _e.sprite_index;
                        }
                    }
                    else
                    {
                        _bs = _e.default_sprite;
                        if (_e.sprite_index != _bs)
                        {
                            _as = _e.sprite_index;
                        }
                    }
                    if (_e.image_speed == 0)
                    {
                        _dir *= 2;
                    }
                    if (_bs < 0 || _bs > 65535)
                    {
                        _bs = 0;
                    }
                    if (_as < 0 || _as > 65535)
                    {
                        _as = 0;
                    }
                    if (is_string(_e.state))
                    {
                        _st = string_copy(_e.state, 1, 12);
                        if (instance_exists(o_coop_friend) && _st == "npc combat")
                        {
                            if (_e.target == o_coop_friend.id)
                            {
                                _st = "attack";
                            }
                        }
                    }
                    if (_e.is_o_NPC_ancestor)
                    {
                        if (_e.is_neutral && object_is_ancestor(_obj, o_brewery_npc))
                        {
                            _st = "~" + _st;
                        }
                    }
                }
                if (_obj != 0)
                {
                    if (_e.is_o_NPC_ancestor && _st == "KO")
                    {
                        _hp = 0;
                    }
                }
                else
                {
                    var _ek = string(real(_e));
                    if (ds_map_exists(h_left, _ek) && !ds_map_exists(h_npo, _ek))
                    {
                        _hp = -1;
                    }
                    if (ds_map_exists(h_px, _ek))
                    {
                        _ex = ds_map_find_value(h_px, _ek);
                        _ey = ds_map_find_value(h_py, _ek);
                    }
                    if (ds_map_exists(h_npo, _ek))
                    {
                        _obj = ds_map_find_value(h_npo, _ek);
                        _ex = ds_map_find_value(h_npx, _ek);
                        _ey = ds_map_find_value(h_npy, _ek);
                    }
                }
                var _ap = 0;
                if (ds_map_exists(h_applied, string(real(_e))))
                {
                    _ap = ds_map_find_value(h_applied, string(real(_e)));
                }
                buffer_write(coop_out, 6, real(_e));
                buffer_write(coop_out, 3, _obj);
                buffer_write(coop_out, 3, _ex);
                buffer_write(coop_out, 3, _ey);
                buffer_write(coop_out, 8, _hp);
                buffer_write(coop_out, 8, _mhp);
                buffer_write(coop_out, 2, _dir);
                buffer_write(coop_out, 8, _ap);
                buffer_write(coop_out, 11, _st);
                buffer_write(coop_out, 3, _bs);
                buffer_write(coop_out, 3, _as);
            }
            event_user(4);
            _pos += _n;
        }
    }
}
else
{
    if (!coop_leader || (coop_state != 2 && coop_state != 3) || !instance_exists(o_player) || !instance_exists(o_controller))
    {
        h_room = -1;
    }
    else
    {
        if (h_key != room_get_name(room) + "_" + string(global.playerGridX) + "_" + string(global.playerGridY) + "_" + string(global.floor_counter) + "_" + string(real(o_controller.id)))
        {
            h_room = -1;
        }
    }
}
