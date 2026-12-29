var _first = buffer_read(coop_in, 6);
var _num = buffer_read(coop_in, 1);
if (ev_from != ev_uid)
{
    ev_uid = ev_from;
    ev_last = _first - 1;
}
for (var _i = 0; _i < _num; _i++)
{
    var _line = buffer_read(coop_in, 11);
    var _seq = _first + _i;
    if (_seq > ev_last)
    {
        ev_last = _seq;
        var _parts = array_create(6);
        for (var _k = 0; _k < 6; _k++)
        {
            var _cut = string_pos("|", _line);
            _parts[_k] = string_copy(_line, 1, _cut - 1);
            _line = string_delete(_line, 1, _cut);
        }
        var _code = _parts[0];
        var _high = 0;
        if (string_length(_code) == 2)
        {
            _high = (real(_code) >= 13);
        }
        if (_high && instance_exists(o_coop_act))
        {
            with (o_coop_act)
            {
                ev_p = _parts;
                event_user(2);
            }
        }
        if (_code == "7" && !coop_leader)
        {
            sl_type = real(_parts[1]);
            sl_hours = real(_parts[2]);
            sl_save = (_parts[3] == "1");
            sl_wait = 0;
        }
        if (_code == "8" && coop_same && instance_exists(o_player) && instance_exists(o_controller))
        {
            var _obj = asset_get_index(_parts[1]);
            var _cell = real(_parts[2]);
            var _tx = (_cell div 10000) * 26 + 13;
            var _ty = (_cell mod 10000) * 26 + 13;
            var _dur = real(_parts[3]);
            var _mix = real(_parts[5]);
            var _dup = 0;
            if (object_exists(_obj))
            {
                with (o_mark_spell_damage)
                {
                    if (object_index == _obj && floor(x / 26) == floor(_tx / 26) && floor(y / 26) == floor(_ty / 26))
                    {
                        duration = max(duration, _dur);
                        _dup = 1;
                    }
                }
                if (!_dup)
                {
                    var _to = -4;
                    if (_mix mod 2)
                    {
                        _to = o_player.id;
                    }
                    else
                    {
                        if (!coop_leader && ds_map_exists(m_inst, _parts[4]))
                        {
                            _to = ds_map_find_value(m_inst, _parts[4]);
                        }
                    }
                    if (object_is_ancestor(_obj, c_skill_aura_smoke) && !instance_exists(o_smoke_everyturn_event_controller))
                    {
                        instance_create_depth(_tx, _ty, 0, o_smoke_everyturn_event_controller);
                    }
                    var _tile = instance_create_depth(_tx, _ty, 0, _obj);
                    with (o_burning_decails)
                    {
                        coop_t = 1;
                    }
                    if (instance_exists(_tile))
                    {
                        _tile.coop_t = 1;
                        _tile.coop_a = 1;
                        _tile.coop_ff = _mix mod 2;
                        _tile.duration = _dur;
                        _tile.owner = _to;
                        _tile.damage = (_mix div 2) / 10;
                        if (object_is_ancestor(_obj, c_skill_aura_smoke))
                        {
                            with (_tile)
                            {
                                activation_duration = 1;
                                event_user(0);
                            }
                        }
                    }
                }
            }
        }
        if ((_code == "11" || _code == "12") && instance_exists(o_player) && instance_exists(o_coop_hud))
        {
            var _show = _parts[1];
            if (_code == "12")
            {
                var _from = ghost_name;
                if (_from == "")
                {
                    _from = "Friend";
                }
                _show = "~lg~" + _from + ":~/~ ~w~" + _show + "~/~";
            }
            var _twice = 0;
            for (var _tw = ds_list_size(ft_name) - 1; _tw >= 0; _tw--)
            {
                var _old = (current_time - ds_list_find_value(ft_time, _tw) > 4000);
                var _tn = ds_list_find_value(ft_name, _tw);
                var _same = 0;
                if (!_old && !_twice && _code == "11" && is_string(_tn))
                {
                    if (string_length(_tn) > 2)
                    {
                        _same = (string_pos(_tn, _show) > 0);
                    }
                }
                if (_same)
                {
                    _twice = 1;
                }
                if (_old || _same)
                {
                    ds_list_delete(ft_name, _tw);
                    ds_list_delete(ft_time, _tw);
                }
            }
            if (!_twice)
            {
                with (o_coop_hud)
                {
                    lg_busy = 1;
                    scr_actionsLogUpdate(_show);
                    lg_busy = 0;
                }
            }
        }
        if (_code == "10" && coop_same && coop_leader && instance_exists(o_player))
        {
            var _kind = asset_get_index(_parts[1]);
            var _hx = real(_parts[2]);
            var _hy = real(_parts[3]);
            var _victim = -4;
            var _close = 200;
            with (o_NPC)
            {
                if (object_index == _kind && HP > 0 && state != "KO" && state != "transition")
                {
                    var _dd = point_distance(xx, yy, _hx, _hy);
                    if (_dd < _close)
                    {
                        _close = _dd;
                        _victim = id;
                    }
                }
            }
            if (instance_exists(_victim))
            {
                var _hurt = min(_victim.HP, real(_parts[4]));
                _victim.last_attacker = o_player.id;
                with (o_player)
                {
                    scr_simple_damage(_victim, _hurt);
                }
                coop_dbg = "friend attacked " + _parts[1];
            }
        }
        if (!_high && _code != "8" && _code != "10" && _code != "11" && _code != "12" && coop_same && instance_exists(o_player) && instance_exists(o_controller))
        {
            if (_code == "1" || _code == "2" || _code == "3" || _code == "9")
            {
                var _tgt = o_player.id;
                var _own = o_player.id;
                if (!coop_leader && ds_map_exists(m_inst, _parts[4]))
                {
                    var _who = ds_map_find_value(m_inst, _parts[4]);
                    if (instance_exists(_who))
                    {
                        _own = _who;
                    }
                }
                if (_code == "1")
                {
                    var _obj = asset_get_index(_parts[1]);
                    var _dur = real(_parts[2]);
                    var _stg = real(_parts[3]);
                    if (object_exists(_obj))
                    {
                        var _made = -4;
                        with (_own)
                        {
                            _made = scr_effect_create(_obj, _dur, _tgt, _own, _stg);
                        }
                        if (instance_exists(_tgt))
                        {
                            var _have = -4;
                            for (var _z = 0; _z < ds_list_size(_tgt.buffs); _z++)
                            {
                                var _zb = ds_list_find_value(_tgt.buffs, _z);
                                if (instance_exists(_zb))
                                {
                                    if (_zb.object_index == _obj)
                                    {
                                        _have = _zb;
                                    }
                                }
                            }
                            if (instance_exists(_have))
                            {
                                with (_have)
                                {
                                    duration = _dur;
                                    stage = _stg;
                                    event_user(5);
                                }
                            }
                            _tgt.stats_is_change = 1;
                        }
                        coop_dbg = "I got " + _parts[1];
                    }
                }
                if (_code == "2")
                {
                    var _part = _parts[1];
                    var _loss = real(_parts[2]);
                    var _wear = real(_parts[3]);
                    if (ds_map_exists(_tgt.Body_Parts_map, _part))
                    {
                        with (_tgt)
                        {
                            scr_injuryChange(id, _part, -_loss);
                            scr_bodyPartsConditionChange(id);
                            stats_is_change = 1;
                            if (_wear > 0)
                            {
                                scr_duration_decrese(_wear, scr_get_body_slot(_part), _own);
                            }
                        }
                    }
                }
                if (_code == "9")
                {
                    with (_tgt)
                    {
                        scr_delete_buff_type(o_magical_debuff);
                        scr_delete_buff_type(o_physical_debuff);
                        scr_delete_buff_type(o_magical_buff);
                        scr_delete_buff_type(o_physical_buff);
                        stats_is_change = 1;
                    }
                    coop_dbg = "I was cleansed";
                }
                if (_code == "3")
                {
                    var _cx = floor(real(_parts[2]) / 26);
                    var _cy = floor(real(_parts[3]) / 26);
                    var _gw = ds_grid_width(o_controller.posgrid);
                    var _gh = ds_grid_height(o_controller.posgrid);
                    var _go = 0;
                    if (_cx > 0 && _cy > 0 && _cx < _gw && _cy < _gh)
                    {
                        if (astar_get_cell(o_controller.newgrid, _cx, _cy) >= 0)
                        {
                            _go = 1;
                        }
                        else
                        {
                            var _occ = ds_grid_get(o_controller.posgrid, _cx, _cy);
                            if (!is_undefined(_occ) && instance_exists(_occ))
                            {
                                if (_occ.object_index == o_coop_friend)
                                {
                                    _go = 1;
                                }
                                else
                                {
                                    if (object_is_ancestor(_occ.object_index, o_enemy))
                                    {
                                        _go = 1;
                                        f_fix = 60;
                                    }
                                }
                            }
                        }
                        for (var _rad = 1; _rad <= 2; _rad++)
                        {
                            for (var _sx = -_rad; _sx <= _rad; _sx++)
                            {
                                for (var _sy = -_rad; _sy <= _rad; _sy++)
                                {
                                    if (!_go && _cx + _sx > 0 && _cy + _sy > 0 && _cx + _sx < _gw && _cy + _sy < _gh)
                                    {
                                        if (astar_get_cell(o_controller.newgrid, _cx + _sx, _cy + _sy) >= 0)
                                        {
                                            _go = 1;
                                            _cx += _sx;
                                            _cy += _sy;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if (_go)
                    {
                        with (_tgt)
                        {
                            scr_stop_player();
                            scr_change_coordinat(_cx * 26 + 13, _cy * 26 + 13);
                        }
                        with (o_fogrender)
                        {
                            event_user(2);
                        }
                        coop_dbg = "I was moved";
                    }
                }
            }
            else if (coop_leader)
            {
                var _tgt = -4;
                if (ds_list_find_index(h_ids, real(_parts[4])) >= 0)
                {
                    _tgt = real(_parts[4]);
                }
                else
                {
                    for (var _hi = 0; _hi < ds_list_size(h_ids); _hi++)
                    {
                        if (real(ds_list_find_value(h_ids, _hi)) == real(_parts[4]))
                        {
                            _tgt = ds_list_find_value(h_ids, _hi);
                        }
                    }
                }
                if (instance_exists(_tgt))
                {
                    if (_tgt.HP > 0)
                    {
                        if (_code == "4")
                        {
                            var _own = o_player.id;
                            var _obj = asset_get_index(_parts[1]);
                            var _dur = real(_parts[2]);
                            var _stg = real(_parts[3]);
                            if (object_exists(_obj))
                            {
                                var _made = -4;
                                with (_own)
                                {
                                    _made = scr_effect_create(_obj, _dur, _tgt, _own, _stg);
                                }
                                if (instance_exists(_tgt))
                                {
                                    var _have = -4;
                                    for (var _z = 0; _z < ds_list_size(_tgt.buffs); _z++)
                                    {
                                        var _zb = ds_list_find_value(_tgt.buffs, _z);
                                        if (instance_exists(_zb))
                                        {
                                            if (_zb.object_index == _obj)
                                            {
                                                _have = _zb;
                                            }
                                        }
                                    }
                                    if (instance_exists(_have))
                                    {
                                        with (_have)
                                        {
                                            duration = _dur;
                                            stage = _stg;
                                            event_user(5);
                                        }
                                    }
                                    _tgt.stats_is_change = 1;
                                }
                                coop_dbg = "friend put " + _parts[1] + " on #" + _parts[4];
                            }
                        }
                        if (_code == "5")
                        {
                            for (var _mq = ds_list_size(mv_id) - 1; _mq >= 0; _mq--)
                            {
                                if (ds_list_find_value(mv_id, _mq) == _tgt)
                                {
                                    ds_list_delete(mv_id, _mq);
                                    ds_list_delete(mv_x, _mq);
                                    ds_list_delete(mv_y, _mq);
                                    ds_list_delete(mv_t, _mq);
                                }
                            }
                            ds_list_add(mv_id, _tgt);
                            ds_list_add(mv_x, real(_parts[2]));
                            ds_list_add(mv_y, real(_parts[3]));
                            ds_list_add(mv_t, current_time);
                        }
                        if (_code == "6")
                        {
                            var _part = _parts[1];
                            var _loss = real(_parts[2]);
                            if (ds_map_exists(_tgt.Body_Parts_map, _part))
                            {
                                with (_tgt)
                                {
                                    scr_injuryChange(id, _part, -_loss);
                                    scr_bodyPartsConditionChange(id);
                                    stats_is_change = 1;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
