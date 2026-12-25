buffer_seek(coop_in, 0, 0);
if (buffer_read(coop_in, 1) == 199 && buffer_read(coop_in, 1) == 20)
{
    var _type = buffer_read(coop_in, 1);
    var _uid = buffer_read(coop_in, 6);
    var _mine = (coop_state != 2 && _uid == coop_uid);
    if (_type == 15)
    {
        var _tag = buffer_read(coop_in, 11);
        var _all = buffer_read(coop_in, 3);
        var _idx = buffer_read(coop_in, 3);
        var _part = buffer_read(coop_in, 3);
        var _at = buffer_tell(coop_in);
        if (_all <= 0 || _all > 32000 || _part <= 0 || _part > 800 || _idx * 800 + _part > _all)
        {
            exit;
        }
        if (!ds_map_exists(fr_buf, _tag))
        {
            while (ds_list_size(fr_tag) >= 8)
            {
                var _old = ds_list_find_value(fr_tag, 0);
                ds_list_delete(fr_tag, 0);
                buffer_delete(ds_map_find_value(fr_buf, _old));
                ds_map_delete(fr_buf, _old);
                ds_map_delete(fr_left, _old);
                for (var _o = 0; _o < 41; _o++)
                {
                    ds_map_delete(fr_part, _old + "_" + string(_o));
                }
            }
            ds_list_add(fr_tag, _tag);
            ds_map_add(fr_buf, _tag, buffer_create(_all, 0, 1));
            ds_map_add(fr_left, _tag, ceil(_all / 800));
        }
        var _pk = _tag + "_" + string(_idx);
        if (ds_map_exists(fr_part, _pk))
        {
            exit;
        }
        ds_map_add(fr_part, _pk, 1);
        var _whole = ds_map_find_value(fr_buf, _tag);
        buffer_copy(coop_in, _at, _part, _whole, _idx * 800);
        var _left = ds_map_find_value(fr_left, _tag) - 1;
        ds_map_set(fr_left, _tag, _left);
        if (_left > 0)
        {
            exit;
        }
        for (var _c = 0; _c < 41; _c++)
        {
            ds_map_delete(fr_part, _tag + "_" + string(_c));
        }
        ds_list_delete(fr_tag, ds_list_find_index(fr_tag, _tag));
        ds_map_delete(fr_buf, _tag);
        ds_map_delete(fr_left, _tag);
        buffer_fill(coop_in, 0, 1, 0, 32768);
        buffer_copy(_whole, 0, _all, coop_in, 0);
        buffer_delete(_whole);
        if (buffer_peek(coop_in, 2, 1) != 15)
        {
            st_bigin += 1;
            event_user(0);
        }
        exit;
    }
    if (!_mine && _type == 2)
    {
        event_user(7);
    }
    if (!_mine && _type == 3)
    {
        event_user(8);
    }
    if (!_mine && _type == 4)
    {
        event_user(10);
    }
    if (!_mine && _type == 5)
    {
        event_user(11);
    }
    if (!_mine && _type == 6)
    {
        event_user(12);
    }
    if (!_mine && _type == 7)
    {
        event_user(13);
    }
    if (!_mine && _type == 8)
    {
        event_perform(2, 2);
    }
    if (!_mine && _type == 9)
    {
        event_perform(2, 3);
    }
    if (!_mine && _type == 10)
    {
        event_perform(2, 4);
    }
    if (!_mine && _type == 12)
    {
        ev_from = _uid;
        event_perform(2, 8);
    }
    if (!_mine && _type == 13)
    {
        event_perform(2, 9);
    }
    if (!_mine && _type == 14)
    {
        with (o_coop_box)
        {
            event_user(1);
        }
    }
    if (!_mine && _type == 16 && instance_exists(o_coop_act))
    {
        with (o_coop_act)
        {
            event_user(6);
        }
    }
    if (!_mine && _type == 17 && instance_exists(o_coop_act))
    {
        with (o_coop_act)
        {
            event_user(13);
        }
    }
    if (!_mine && _type == 11)
    {
        event_perform(2, 7);
    }
    if (!_mine && _type == 1)
    {
        ghost_uid = _uid;
        var _room = buffer_read(coop_in, 6);
        var _gx = buffer_read(coop_in, 4);
        var _gy = buffer_read(coop_in, 4);
        ghost_tx = buffer_read(coop_in, 8);
        ghost_ty = buffer_read(coop_in, 8);
        ghost_dir = buffer_read(coop_in, 2);
        ghost_battle = buffer_read(coop_in, 1);
        ghost_taken = buffer_read(coop_in, 4);
        var _age = buffer_read(coop_in, 6);
        ghost_hp = buffer_read(coop_in, 8);
        ghost_max = buffer_read(coop_in, 8);
        ghost_hit = buffer_read(coop_in, 8);
        ghost_ack = buffer_read(coop_in, 8);
        ghost_attacker = buffer_read(coop_in, 6);
        look_acked = buffer_read(coop_in, 6);
        var _evu = buffer_read(coop_in, 6);
        var _eva = buffer_read(coop_in, 6);
        mir_acked = buffer_read(coop_in, 6);
        ghost_time = buffer_read(coop_in, 6);
        ghost_rest = buffer_read(coop_in, 1);
        ghost_mp = buffer_read(coop_in, 8);
        ghost_mmp = buffer_read(coop_in, 8);
        ghost_lvl = buffer_read(coop_in, 1);
        ghost_down = buffer_read(coop_in, 1);
        ghost_left = buffer_read(coop_in, 1);
        ghost_floor = buffer_read(coop_in, 4);
        ghost_own = buffer_read(coop_in, 1);
        ghost_lamp = buffer_read(coop_in, 1);
        ghost_lampx = buffer_read(coop_in, 2);
        ghost_lampy = buffer_read(coop_in, 2);
        ghost_seed = buffer_read(coop_in, 6);
        var _bh = buffer_read(coop_in, 6);
        var _bo = buffer_read(coop_in, 11);
        if (instance_exists(o_coop_box))
        {
            o_coop_box.b_acked = _bh;
            o_coop_box.ghost_open = _bo;
        }
        if (_evu == coop_uid)
        {
            while (ds_list_size(ev_q) > 0 && ev_first <= _eva)
            {
                ds_list_delete(ev_q, 0);
                ev_first += 1;
            }
        }
        if (f_hold > 0)
        {
            if (ev_first > f_hold || current_time - f_hold_t > 4000)
            {
                f_hold = 0;
            }
            else
            {
                ghost_tx = f_hold_x;
                ghost_ty = f_hold_y;
            }
        }
        if (coop_state == 3)
        {
            var _older = (current_time - coop_since) - _age;
            if (age_uid != ghost_uid || _older < age_min)
            {
                age_uid = ghost_uid;
                age_min = _older;
            }
            _older = age_min;
            if (abs(_older) <= 400)
            {
                coop_leader = (coop_uid > ghost_uid);
            }
            else
            {
                coop_leader = (_older > 0);
            }
        }
        if (ghost_uid != f_uid)
        {
            f_uid = ghost_uid;
            f_total = ghost_ack;
        }
        if (ghost_uid != hit_uid)
        {
            hit_uid = ghost_uid;
            hit_ack = ghost_hit;
        }
        ghost_name = buffer_read(coop_in, 11);
        if (_room != ghost_room || _gx != ghost_gx || _gy != ghost_gy)
        {
            ghost_x = ghost_tx;
            ghost_y = ghost_ty;
        }
        ghost_room = _room;
        ghost_gx = _gx;
        ghost_gy = _gy;
        coop_last_seen = current_time;
        if (ghost_hit > hit_ack + 0.5)
        {
            var _dmg = ghost_hit - hit_ack;
            hit_ack = ghost_hit;
            if (coop_same && instance_exists(o_player))
            {
                global.coop_mute = 1;
                var _who = -4;
                var _akey = string(real(ghost_attacker));
                var _ff = (ghost_attacker == 0 && instance_exists(o_coop_friend));
                if (_ff)
                {
                    with (o_coop_friend)
                    {
                        scr_pure_damage(id, o_player.id, _dmg);
                    }
                }
                if (!coop_leader && ds_map_exists(m_inst, _akey))
                {
                    _who = ds_map_find_value(m_inst, _akey);
                }
                if (instance_exists(_who))
                {
                    o_player.last_attacker = _who;
                    with (_who)
                    {
                        scr_pure_damage(_who, o_player.id, _dmg);
                    }
                }
                else
                {
                    if (!_ff)
                    {
                        with (o_player)
                        {
                            scr_pure_damage(-4, id, _dmg);
                        }
                    }
                }
                global.coop_mute = 0;
                coop_dbg = "I was hit for " + string(_dmg);
            }
        }
        coop_got++;
    }
}
