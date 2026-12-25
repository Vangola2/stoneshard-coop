var _on = (coop_same && !coop_leader && m_ready && m_room == room);

if (!_on)
{
    if (m_ready)
    {
        if (m_room == room && instance_exists(o_player))
        {
            for (var i = 0; i < ds_list_size(m_ids); i++)
            {
                var _q = ds_map_find_value(m_inst, ds_list_find_value(m_ids, i));
                if (instance_exists(_q))
                {
                    _q.can_drop_loot = 1;
                if (variable_instance_exists(_q, "coop_ct"))
                {
                    _q.corpse_type = _q.coop_ct;
                }
                    if (ds_list_find_index(o_player.enemylist, _q) < 0)
                    {
                        ds_list_add(o_player.enemylist, _q);
                    }
                }
            }
        }
        m_ready = 0;
        m_room = -1;
        ds_list_clear(m_ids);
        ds_map_clear(m_inst);
        ds_map_clear(m_rev);
        ds_map_clear(m_hp);
        ds_map_clear(m_total);
        ds_map_clear(m_seen);
        ds_map_clear(m_killed);
        ds_map_clear(m_born);
    }
    exit;
}

for (var j = ds_list_size(m_ids) - 1; j >= 0; j--)
{
    var _u = ds_list_find_value(m_ids, j);
    var _p = ds_map_find_value(m_inst, _u);
    var _here = instance_exists(_p);
    if (!ds_map_exists(m_killed, _u))
    {
        var _last = ds_map_find_value(m_hp, _u);
        var _now = 0;
        if (_here)
        {
            _now = _p.HP;
        }
        if (_now <= 0)
        {
            ds_map_set(m_total, _u, ds_map_find_value(m_total, _u) + 100000);
            ds_map_add(m_killed, _u, 1);
            coop_dbg = "I killed #" + _u;
        }
        else
        {
            if (_now < _last - 0.01 && _now < _p.max_hp - 0.01 && current_time - ds_map_find_value(m_born, _u) > 700)
            {
                ds_map_set(m_total, _u, ds_map_find_value(m_total, _u) + (_last - _now));
                coop_dbg = "I hit #" + _u + ": HP " + string(_last) + " -> " + string(_now) + ", sent total " + string(ds_map_find_value(m_total, _u));
            }
            ds_map_set(m_hp, _u, _now);
        }
    }
    if (_here)
    {
        var _at = ds_list_find_index(o_player.enemylist, _p);
        if (_at >= 0)
        {
            ds_list_delete(o_player.enemylist, _at);
        }
    }
    if (current_time - coop_last_seen > 700)
    {
        ds_map_set(m_seen, _u, current_time);
    }
    if (current_time - ds_map_find_value(m_seen, _u) > 4000)
    {
        if (_here && !ds_map_exists(m_killed, _u))
        {
            if (_p.is_o_NPC_ancestor)
            {
                with (_p)
                {
                    can_drop_loot = 1;
                    if (object_is_ancestor(object_index, o_brewery_npc))
                    {
                        can_talk = 1;
                    }
                    is_neutral = 1;
                    is_player_enemy = 0;
                    previous_target = -4;
                    target = -4;
                    state = "idle";
                    scr_update_FSM_NPC();
                    if (default_sprite != -4)
                    {
                        scr_npc_change_sprite_idle(default_sprite);
                    }
                }
                if (ds_list_find_index(o_player.enemylist, _p) < 0)
                {
                    ds_list_add(o_player.enemylist, _p);
                }
            }
            else
            {
                with (_p)
                {
                    instance_destroy_enemy_not_execute();
                }
            }
        }
        ds_map_delete(m_rev, string(real(_p)));
        ds_map_delete(m_inst, _u);
        ds_map_delete(m_hp, _u);
        ds_map_delete(m_total, _u);
        ds_map_delete(m_seen, _u);
        ds_map_delete(m_killed, _u);
        ds_map_delete(m_born, _u);
        ds_list_delete(m_ids, j);
    }
}

var _rv = m_rev;
var _tot = m_total;
var _kil = m_killed;
with (o_enemy_pass_flesh_explosion)
{
    if (save_counter > 0 && instance_exists(owner))
    {
        var _bk = string(real(owner.id));
        if (ds_map_exists(_rv, _bk))
        {
            save_counter = 0;
            var _bu = ds_map_find_value(_rv, _bk);
            if (!variable_instance_exists(owner.id, "coop_boom") && !ds_map_exists(_kil, _bu))
            {
                owner.coop_boom = 1;
                ds_map_set(_tot, _bu, ds_map_find_value(_tot, _bu) + 100000);
            }
        }
    }
}
with (o_enemy_pass_inevitable_doom)
{
    if (save_counter > 0 && instance_exists(owner))
    {
        if (ds_map_exists(_rv, string(real(owner.id))))
        {
            save_counter = 0;
        }
    }
}

m_tick -= 1;
if (m_tick <= 0)
{
    m_tick = 6;
    var _rev = m_rev;
    var _evq = ev_q;
    with (o_NPC)
    {
        if (!variable_instance_exists(id, "coop_nh"))
        {
            coop_nh = HP;
        }
        if (HP < coop_nh - 0.01 && !ds_map_exists(_rev, string(real(id))) && is_player(last_attacker))
        {
            var _lost = coop_nh - HP;
            if (HP <= 0 || state == "KO")
            {
                _lost = 100000;
            }
            ds_list_add(_evq, "10|" + object_get_name(object_index) + "|" + string(xx) + "|" + string(yy) + "|" + string(_lost) + "|0|");
        }
        coop_nh = HP;
    }
    with (o_enemy)
    {
        if (!is_o_NPC_ancestor && HP > 0 && !ds_map_exists(_rev, string(real(id))))
        {
            instance_destroy_enemy_not_execute();
        }
    }

    var _count = 0;
    buffer_seek(coop_out, 0, 0);
    buffer_write(coop_out, 1, 199);
    buffer_write(coop_out, 1, 20);
    buffer_write(coop_out, 1, 3);
    buffer_write(coop_out, 6, coop_uid);
    buffer_write(coop_out, 6, room);
    buffer_write(coop_out, 1, 0);
    for (var n = 0; n < ds_list_size(m_ids); n++)
    {
        var _v = ds_list_find_value(m_ids, n);
        var _t = ds_map_find_value(m_total, _v);
        if (_t > 0 && _count < 120)
        {
            buffer_write(coop_out, 6, real(_v));
            buffer_write(coop_out, 8, _t);
            _count++;
        }
    }
    if (_count > 0)
    {
        var _end = buffer_tell(coop_out);
        buffer_poke(coop_out, 11, 1, _count);
        buffer_seek(coop_out, 0, _end);
        event_user(4);
    }
}
