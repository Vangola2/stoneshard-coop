var _room = buffer_read(coop_in, 6);
var _n = buffer_read(coop_in, 1);
if (!coop_same || coop_leader || _room != room || !instance_exists(o_player) || !instance_exists(o_controller))
{
    exit;
}

if (!m_ready || m_room != room)
{
    ds_list_clear(m_ids);
    ds_map_clear(m_inst);
    ds_map_clear(m_rev);
    ds_map_clear(m_hp);
    ds_map_clear(m_total);
    ds_map_clear(m_seen);
    ds_map_clear(m_killed);
    ds_map_clear(m_born);
    m_room = room;
    m_ready = 1;
    with (o_enemy)
    {
        if (!is_o_NPC_ancestor && HP > 0)
        {
            instance_destroy_enemy_not_execute();
        }
    }
}

for (var i = 0; i < _n; i++)
{
    var _u = string(real(buffer_read(coop_in, 6)));
    var _obj = buffer_read(coop_in, 3);
    var _x = buffer_read(coop_in, 3);
    var _y = buffer_read(coop_in, 3);
    var _hp = buffer_read(coop_in, 8);
    var _mhp = buffer_read(coop_in, 8);
    var _dir = buffer_read(coop_in, 2);
    var _ap = buffer_read(coop_in, 8);
    var _st = buffer_read(coop_in, 11);
    var _bs = buffer_read(coop_in, 3);
    var _as = buffer_read(coop_in, 3);
    var _ice = (abs(_dir) > 1);
    _dir = sign(_dir);
    var _calm = 0;
    if (string_char_at(_st, 1) == "~")
    {
        _calm = 1;
        _st = string_delete(_st, 1, 1);
    }
    var _story = 0;
    if (object_exists(_obj))
    {
        _story = object_is_ancestor(_obj, o_brewery_npc);
    }

    var _folk = 0;
    if (object_exists(_obj))
    {
        _folk = object_is_ancestor(_obj, o_NPC);
    }
    if (_folk && !ds_map_exists(m_inst, _u))
    {
        var _rev = m_rev;
        var _near = -4;
        var _best = 100000;
        if (_hp <= 0)
        {
            _best = 120;
            if (_hp < -0.5)
            {
                _best = 0;
            }
        }
        with (o_NPC)
        {
            if (object_index == _obj && HP > 0 && state != "transition" && state != "KO" && !ds_map_exists(_rev, string(real(id))))
            {
                var _dd = point_distance(xx, yy, _x, _y);
                if (_dd < _best)
                {
                    _best = _dd;
                    _near = id;
                }
            }
        }
        if (instance_exists(_near))
        {
            with (_near)
            {
                can_drop_loot = 0;
                state = "idle";
                scr_update_FSM_NPC();
                is_neutral = _calm;
                is_player_enemy = !_calm;
                if (_story)
                {
                    can_talk = 0;
                }
                if (fight_sprite != -4 && !_calm)
                {
                    scr_npc_change_sprite_idle(fight_sprite);
                }
                max_hp = _mhp;
                HP = max(1, _hp);
                if (_hp <= 0)
                {
                    max_hp = max(1, max_hp);
                    last_attacker = -4;
                    HP = 0;
                }
            }
            _near.coop_x = _near.xx;
            _near.coop_y = _near.yy;
            _near.coop_hold = 0;
            ds_list_add(m_ids, _u);
            ds_map_add(m_inst, _u, _near);
            ds_map_add(m_rev, string(real(_near)), _u);
            ds_map_add(m_hp, _u, _hp);
            ds_map_add(m_total, _u, _ap);
            ds_map_add(m_seen, _u, current_time);
            ds_map_add(m_born, _u, current_time);
            if (_hp <= 0)
            {
                ds_map_add(m_killed, _u, 1);
            }
            coop_dbg = "townsman follows the host";
        }
    }
    else if (!ds_map_exists(m_inst, _u))
    {
        if (_hp > 0 && object_exists(_obj))
        {
            var _new = -4;
            if (object_is_ancestor(_obj, o_enemy) && !object_is_ancestor(_obj, o_NPC))
            {
                _new = scr_enemy_create(_x, _y, _obj, 0, 0);
            }
            if (instance_exists(_new))
            {
                with (_new)
                {
                    roomEntityIsLoaded = 1;
                    skip_turn = 0;
                    can_drop_loot = 0;
                    if (loot_corpse > 0)
                    {
                        coop_ct = corpse_type;
                        corpse_type = -4;
                    }
                    max_hp = _mhp;
                    HP = _hp;
                    scr_enemy_registration();
                }
                _new.coop_x = _new.xx;
                _new.coop_y = _new.yy;
                _new.coop_hold = 0;
                ds_list_add(m_ids, _u);
                ds_map_add(m_inst, _u, _new);
                ds_map_add(m_rev, string(real(_new)), _u);
                ds_map_add(m_hp, _u, _hp);
                ds_map_add(m_total, _u, _ap);
                ds_map_add(m_seen, _u, current_time);
                ds_map_add(m_born, _u, current_time);
            }
        }
    }
    else
    {
        ds_map_set(m_seen, _u, current_time);
        var _p = ds_map_find_value(m_inst, _u);
        if (!ds_map_exists(m_killed, _u) && instance_exists(_p))
        {
            if (_p.HP > 0)
            {
                _p.can_drop_loot = 0;
                if (_hp < -0.5)
                {
                    ds_map_add(m_killed, _u, 1);
                    var _scare = o_player.id;
                    if (instance_exists(o_coop_friend))
                    {
                        if (point_distance(_p.x, _p.y, o_coop_friend.x, o_coop_friend.y) < point_distance(_p.x, _p.y, o_player.x, o_player.y))
                        {
                            _scare = o_coop_friend.id;
                        }
                    }
                    with (_p)
                    {
                        last_attacker = -4;
                        if (object_is_ancestor(object_index, o_bird_parent))
                        {
                            direction = point_direction(_scare.x, _scare.y, x, y);
                            event_user(1);
                        }
                        else
                        {
                            instance_destroy_enemy_not_execute();
                        }
                    }
                }
                else if (_hp <= 0)
                {
                    ds_map_add(m_killed, _u, 1);
                    if (_mhp > 0.5 && !_p.is_o_NPC_ancestor)
                    {
                        _p.last_attacker = o_player.id;
                    }
                    else
                    {
                        _p.last_attacker = -4;
                    }
                    if (!_p.is_o_NPC_ancestor && _x > 0 && _y > 0 && (_p.xx != _x || _p.yy != _y))
                    {
                        scr_change_coordinat(_x, _y, _p, 1, 1, 0, 0);
                        _p.coop_x = _p.xx;
                        _p.coop_y = _p.yy;
                    }
                    _p.HP = 0;
                }
                else
                {
                    var _last = ds_map_find_value(m_hp, _u);
                    if (_p.HP < _last - 0.01 && _p.HP < _p.max_hp - 0.01 && current_time - ds_map_find_value(m_born, _u) > 700)
                    {
                        ds_map_set(m_total, _u, ds_map_find_value(m_total, _u) + (_last - _p.HP));
                        coop_dbg = "I hit #" + _u + ": HP " + string(_last) + " -> " + string(_p.HP) + ", sent total " + string(ds_map_find_value(m_total, _u));
                    }
                    var _set = max(1, min(_mhp, _hp - (ds_map_find_value(m_total, _u) - _ap)));
                    _p.max_hp = _mhp;
                    _p.HP = _set;
                    ds_map_set(m_hp, _u, _set);
                    if (_p.is_o_NPC_ancestor)
                    {
                        if (_calm != _p.is_neutral && _story)
                        {
                            _p.is_neutral = _calm;
                            _p.is_player_enemy = !_calm;
                            with (_p)
                            {
                                if (!_calm && fight_sprite != -4)
                                {
                                    scr_npc_change_sprite_idle(fight_sprite);
                                }
                                if (_calm && default_sprite != -4)
                                {
                                    scr_npc_change_sprite_idle(default_sprite);
                                }
                            }
                            if (!_calm)
                            {
                                coop_dbg = "quest character became hostile";
                            }
                        }
                        if (_story)
                        {
                            _p.can_talk = 0;
                        }
                    }
                    _p.state = _st;
                    if (_st == "flee" && !_calm)
                    {
                        var _flag = 0;
                        with (o_unit_state_indicator_flee)
                        {
                            if (owner == _p)
                            {
                                _flag = 1;
                            }
                        }
                        if (!_flag)
                        {
                            scr_stateIndicatorDestroy(_p);
                            var _game = 0;
                            if (is_array(_p.flee_array))
                            {
                                for (var _fa = 0; _fa < array_length(_p.flee_array); _fa++)
                                {
                                    if (_p.flee_array[_fa] == "Player")
                                    {
                                        _game = 1;
                                    }
                                }
                            }
                            with (scr_stateIndicatorCreate(o_unit_state_indicator_flee, _p))
                            {
                                is_prey_animal = _game;
                            }
                        }
                    }
                    if (_p.xx == _x && _p.yy == _y)
                    {
                        _p.coop_hold = 0;
                    }
                    if ((_p.xx != _x || _p.yy != _y) && current_time >= _p.coop_hold && _p.xx == _p.coop_x && _p.yy == _p.coop_y)
                    {
                        var _far = (point_distance(_p.xx, _p.yy, _x, _y) > 80);
                        scr_change_coordinat(_x, _y, _p, _far, 1, 0, 0);
                        _p.coop_x = _p.xx;
                        _p.coop_y = _p.yy;
                    }
                    _p.image_xscale = _dir * abs(_p.image_xscale);
                    if (!_calm && !object_is_ancestor(_p.object_index, o_bird_parent))
                    {
                        with (_p)
                        {
                            if (!variable_instance_exists(id, "coop_as"))
                            {
                                coop_as = 0;
                                coop_ac = 0;
                                coop_hs = 0;
                                coop_sd = 1;
                                coop_ia = 0;
                            }
                            if (_bs > 0 && !is_o_NPC_ancestor && sprite_exists(_bs))
                            {
                                if (default_sprite != _bs)
                                {
                                    var _stand = (sprite_index == default_sprite);
                                    default_sprite = _bs;
                                    if (_stand)
                                    {
                                        sprite_index = _bs;
                                        spr = _bs;
                                        scr_set_hl();
                                    }
                                }
                            }
                            if (_as > 0 && sprite_exists(_as))
                            {
                                if (_ice)
                                {
                                    if (sprite_index != _as)
                                    {
                                        sprite_index = _as;
                                        spr = _as;
                                        scr_set_hl();
                                    }
                                    image_speed = 0;
                                    coop_as = _as;
                                    coop_ac = 0;
                                }
                                else if (coop_as != _as)
                                {
                                    coop_as = _as;
                                    coop_ac = 0;
                                    scr_npc_change_animation(_as, 1, image_xscale);
                                }
                                else if (sprite_index != _as)
                                {
                                    coop_ac += 1;
                                    if (coop_ac >= 4)
                                    {
                                        coop_ac = 0;
                                        if (!coop_hs)
                                        {
                                            coop_hs = 1;
                                            coop_sd = set_default_sprite;
                                            coop_ia = isIdleAnimation;
                                        }
                                        set_default_sprite = 0;
                                        isIdleAnimation = 1;
                                        scr_npc_change_animation(_as, 1, image_xscale);
                                    }
                                }
                                else
                                {
                                    coop_ac = 0;
                                }
                            }
                            else
                            {
                                coop_as = 0;
                                var _home = _bs;
                                if (_home > 0 && sprite_exists(_home) && sprite_index != _home)
                                {
                                    coop_ac += 1;
                                    if (coop_ac >= 10 || coop_hs)
                                    {
                                        coop_ac = 0;
                                        if (is_o_NPC_ancestor)
                                        {
                                            scr_npc_change_sprite_idle(_home);
                                        }
                                        else
                                        {
                                            sprite_index = _home;
                                            spr = _home;
                                            image_index = 0;
                                            image_speed = !_ice;
                                            is_life = 1;
                                            scr_set_hl();
                                        }
                                    }
                                }
                                else
                                {
                                    coop_ac = 0;
                                }
                                if (coop_hs)
                                {
                                    coop_hs = 0;
                                    set_default_sprite = coop_sd;
                                    isIdleAnimation = coop_ia;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
