if (coop_same && !coop_leader && m_ready && m_room == room && instance_exists(o_player))
{
    var _tick = 0;
    if (instance_exists(o_controller))
    {
        if (fx_turn >= 0 && o_controller.turns > fx_turn)
        {
            _tick = min(5, o_controller.turns - fx_turn);
        }
        fx_turn = o_controller.turns;
    }
    for (var _i = 0; _i < ds_list_size(m_ids); _i++)
    {
        var _u = ds_list_find_value(m_ids, _i);
        var _p = ds_map_find_value(m_inst, _u);
        if (instance_exists(_p) && !ds_map_exists(m_killed, _u))
        {
            if (_tick > 0)
            {
                for (var _lb = ds_list_size(_p.buffs) - 1; _lb >= 0; _lb--)
                {
                    var _lf = ds_list_find_value(_p.buffs, _lb);
                    if (!is_undefined(_lf) && instance_exists(_lf))
                    {
                        if (object_is_ancestor(_lf.object_index, o_buff) && _lf.object_index != o_db_wormhole && _lf.have_duration && instance_exists(_lf.owner))
                        {
                            if (is_player(_lf.owner))
                            {
                                with (_lf)
                                {
                                    duration -= _tick;
                                    if (duration < 1)
                                    {
                                        instance_destroy();
                                    }
                                }
                            }
                        }
                    }
                }
            }
            for (var _bi = 0; _bi < ds_list_size(_p.buffs); _bi++)
            {
                var _b = ds_list_find_value(_p.buffs, _bi);
                if (instance_exists(_b))
                {
                    if (object_is_ancestor(_b.object_index, o_debuff))
                    {
                        var _bn = object_get_name(_b.object_index);
                        var _new = 0;
                        if (!variable_instance_exists(_b, "coop_d"))
                        {
                            _new = 1;
                        }
                        else
                        {
                            _new = (_b.duration > _b.coop_d || _b.stage > _b.coop_s);
                        }
                        _b.coop_d = _b.duration;
                        _b.coop_s = _b.stage;
                        if (_new)
                        {
                            _b.coop_t1 = current_time;
                        }
                        if (_new && string_pos("o_db_inj", _bn) == 0 && _bn != "o_db_knockbacked")
                        {
                            var _own = _b.owner;
                            var _my = 0;
                            if (instance_exists(_own))
                            {
                                _my = is_player(_own);
                                if (!_my && _own == _p.id && !_p.is_o_NPC_ancestor)
                                {
                                    var _oi = _b.object_index;
                                    _my = !(object_is_ancestor(_oi, o_condition_debuff) || object_is_ancestor(_oi, o_condition_debuff_permanent) || object_is_ancestor(_oi, o_wound_debuff));
                                }
                                if (!_my && variable_instance_exists(_own, "owner"))
                                {
                                    if (instance_exists(_own.owner))
                                    {
                                        _my = is_player(_own.owner);
                                    }
                                }
                            }
                            if (_my)
                            {
                                ds_list_add(ev_q, "4|" + _bn + "|" + string(_b.duration) + "|" + string(_b.stage) + "|" + _u + "|0|");
                                coop_dbg = "I put " + _bn + " on #" + _u;
                            }
                        }
                    }
                }
            }
            if (!_p.is_o_NPC_ancestor && (_p.xx != _p.coop_x || _p.yy != _p.coop_y))
            {
                ds_list_add(ev_q, "5|0|" + string(_p.xx) + "|" + string(_p.yy) + "|" + _u + "|0|");
                _p.coop_x = _p.xx;
                _p.coop_y = _p.yy;
                _p.coop_hold = current_time + 3000;
            }
            var _bk = ds_map_find_first(_p.Body_Parts_map);
            while (!is_undefined(_bk))
            {
                var _cur = ds_map_find_value(_p.Body_Parts_map, _bk);
                var _vn = "coop_bp_" + _bk;
                if (variable_instance_exists(_p, _vn))
                {
                    var _was = variable_instance_get(_p, _vn);
                    if (_cur < _was - 0.01)
                    {
                        _p.coop_bt = current_time;
                        ds_list_add(ev_q, "6|" + _bk + "|" + string_format(_was - _cur, 1, 3) + "|0|" + _u + "|0|");
                    }
                }
                variable_instance_set(_p, _vn, _cur);
                _bk = ds_map_find_next(_p.Body_Parts_map, _bk);
            }
        }
    }
}

while (ds_list_size(ev_q) > 400)
{
    ds_list_delete(ev_q, 0);
    ev_first += 1;
}
ev_wait -= 1;
if (ds_list_size(ev_q) > 0 && ev_wait <= 0 && current_time - coop_last_seen < 5000)
{
    ev_wait = 6;
    var _cnt = min(20, ds_list_size(ev_q));
    buffer_seek(coop_out, 0, 0);
    buffer_write(coop_out, 1, 199);
    buffer_write(coop_out, 1, 21);
    buffer_write(coop_out, 1, 12);
    buffer_write(coop_out, 6, coop_uid);
    buffer_write(coop_out, 6, ev_first);
    buffer_write(coop_out, 1, _cnt);
    for (var _e = 0; _e < _cnt; _e++)
    {
        buffer_write(coop_out, 11, ds_list_find_value(ev_q, _e));
    }
    event_user(4);
}

if (global.coop_guest)
{
    with (o_NPC)
    {
        if (ds_exists(contract_list, 2))
        {
            if (ds_list_size(contract_list) > 0)
            {
                contract_list = ds_list_create();
            }
        }
    }
}

if (coop_leader && w_shared && instance_exists(o_player) && ghost_room >= 0 && global.playerGridX != -4)
{
    if (mir_buf >= 0 && mir_acked == mir_id)
    {
        buffer_delete(mir_buf);
        mir_buf = -1;
        mir_tick = max(4, ceil(mir_size / 300));
    }
    if (instance_exists(o_controller))
    {
        var _pk = string(real(o_controller.id)) + "_" + string(global.playerGridX) + "_" + string(global.playerGridY) + "_" + string(global.floor_counter);
        if (_pk != pr_key && !instance_exists(o_smoothRoomChanger))
        {
            pr_key = _pk;
            pr_left = 1;
            mir_tick = 0;
        }
    }
    pr_ct -= 1;
    if (pr_ct <= 0 && instance_exists(o_time_controller))
    {
        pr_ct = 30;
        var _sum = "";
        var _ci = scr_globaltile_dungeon_get("contract_map");
        if (is_real(_ci))
        {
            if (_ci >= 0)
            {
                var _cm = scr_contract_get_map(_ci);
                if (!is_undefined(_cm))
                {
                    var _tl = ds_map_find_value(_cm, "Targets");
                    if (!is_undefined(_tl))
                    {
                        _sum = string(_ci) + ":";
                        for (var _ti = 0; _ti < ds_list_size(_tl); _ti++)
                        {
                            var _tk = ds_list_find_value(_tl, _ti);
                            for (var _tj = 0; _tj + 1 < ds_list_size(_tk); _tj += 6)
                            {
                                _sum += string(ds_list_find_value(_tk, _tj + 1)) + ",";
                            }
                        }
                    }
                }
            }
        }
        if (_sum != pr_sum)
        {
            pr_sum = _sum;
            pr_con = (_sum != "");
        }
    }
    mir_tick -= 1;
    if (mir_buf < 0 && mir_tick <= 0)
    {
        mir_tick = 4;
        for (var _ms = 0; _ms < 3; _ms++)
        {
            if (mir_buf < 0)
            {
                event_perform(2, 11);
            }
        }
    }
    mir_wait -= 1;
    if (mir_buf >= 0 && mir_wait <= 0)
    {
        mir_wait = 60 + ceil(mir_size / 300);
        buffer_seek(coop_out, 0, 0);
        buffer_write(coop_out, 1, 199);
        buffer_write(coop_out, 1, 21);
        buffer_write(coop_out, 1, 13);
        buffer_write(coop_out, 6, coop_uid);
        buffer_write(coop_out, 6, mir_id);
        buffer_write(coop_out, 3, mir_size);
        var _pos = buffer_tell(coop_out);
        buffer_copy(mir_buf, 0, mir_size, coop_out, _pos);
        buffer_seek(coop_out, 0, _pos + mir_size);
        event_user(4);
    }
}

if (coop_leader)
{
    if (instance_exists(o_sleepController))
    {
        if (!sl_on && instance_exists(o_time_controller))
        {
            sl_on = 1;
            sl_from = scr_timeGetTimestamp();
            sl_kept = 0;
        }
        sl_type = o_sleepController.sleepType;
        if (o_sleepController.sleepSave)
        {
            sl_kept = 1;
        }
    }
    else
    {
        if (sl_on)
        {
            sl_on = 0;
            var _slept = round((scr_timeGetTimestamp() - sl_from) / 60);
            if ((_slept > 0 || sl_kept) && (sl_type < 12 || sl_type > 15))
            {
                ds_list_add(ev_q, "7|" + string(sl_type) + "|" + string(max(0, _slept)) + "|" + string(real(sl_kept)) + "|0|0|");
                coop_dbg = "slept " + string(_slept) + " h, friend sleeps too";
            }
        }
    }
}

if (coop_clock && instance_exists(o_player) && instance_exists(o_time_controller) && instance_exists(o_coop_van))
{
    with (o_sleepController)
    {
        if (!variable_instance_exists(id, "coop_ok") && sleepHours > 0)
        {
            sleepHours = 0;
            o_coop_net.coop_dbg = "Only the host can sleep. Your game was just saved";
        }
    }

    if (sl_hours > 0 || sl_save)
    {
        sl_wait += 1;
        if (!o_coop_act.dn_on && o_player.in_battle <= 0 && !instance_exists(o_sleepController) && !instance_exists(o_smoothRoomChanger) && !instance_exists(o_dialogue))
        {
            var _kind = 3;
            if (sl_type == 0 || sl_type == 5)
            {
                _kind = sl_type;
            }
            scr_smoothSaveSleep(-4, _kind, sl_hours, 0, sl_save, sl_hours > 0, -4, room_speed, 0);
            if (instance_exists(o_sleepController))
            {
                o_sleepController.coop_ok = 1;
                coop_dbg = "sleeping with the host: " + string(sl_hours) + " h";
                if (sl_save)
                {
                    with (o_loading)
                    {
                        alarm[0] = room_speed * 4;
                    }
                    coop_dbg += ", game saved";
                    var _told = "The game is saved together with the host";
                    if (global.language == 1)
                    {
                        _told = "Игра сохранена вместе с хостом";
                    }
                    with (o_coop_act)
                    {
                        lg_text = "sleep save made, hours " + string(other.sl_hours);
                        event_user(8);
                    }
                    if (instance_exists(o_coop_hud))
                    {
                        with (o_coop_hud)
                        {
                            lg_busy = 1;
                            scr_actionsLogUpdate(_told);
                            lg_busy = 0;
                        }
                    }
                }
                sl_hours = 0;
                sl_save = 0;
            }
        }
        if (sl_wait > 3600)
        {
            sl_hours = 0;
            sl_save = 0;
        }
    }

    if (ghost_time >= 0)
    {
        var _now = scr_timeGetTimestamp();
        var _gap = ghost_time - _now;
        if (_gap > 0)
        {
            var _go = 1;
            if (_gap >= 50 && !instance_exists(o_sleepController))
            {
                t_hold += 1;
                if (t_hold < 300 || sl_hours > 0 || o_coop_van.tr_on)
                {
                    _go = 0;
                }
            }
            if (_go)
            {
                t_hold = 0;
                scr_timePartsUpdate(min(_gap, 1440));
                with (o_time_controller)
                {
                    event_user(4);
                }
            }
        }
        else
        {
            t_hold = 0;
            if (_gap < -120)
            {
                var _left = ghost_time;
                ds_map_set(global.timeDataMap, "months", _left div 43200);
                _left = _left mod 43200;
                ds_map_set(global.timeDataMap, "days", _left div 1440);
                _left = _left mod 1440;
                ds_map_set(global.timeDataMap, "hours", _left div 60);
                ds_map_set(global.timeDataMap, "minutes", _left mod 60);
            }
        }
    }

    if (!ds_map_find_value(global.weatherDataMap, "active"))
    {
        ds_map_set(global.weatherDataMap, "progress", 0);
    }

    var _resting = 0;
    with (o_Meditative_Attitude)
    {
        if (is_activate)
        {
            _resting = 1;
        }
    }
    if (ghost_rest && !rest_seen && !_resting && coop_same && o_player.in_battle <= 0 && !instance_exists(o_dialogue))
    {
        with (o_Meditative_Attitude)
        {
            scr_guiInteractiveEventPerform(id, 4);
        }
        coop_dbg = "resting with the host";
    }
    if (!ghost_rest && _resting)
    {
        scr_rest_disable(o_player.id);
        coop_dbg = "Rest works only while the host is resting";
    }
    rest_seen = ghost_rest;
}

if (coop_same && instance_exists(o_player))
{
    var _tq = ev_q;
    var _quiet = (!t_on && !coop_leader);
    var _allow = ",o_p_fire,o_acidpool,o_inferno_tile,o_coals_and_embers_tile,o_lava_tile,o_bone_fire,o_bonelake,o_skill_aura_smoke,o_skill_aura_poison_smoke,";
    var _pcx = -1000;
    var _pcy = -1000;
    if (instance_exists(o_coop_friend))
    {
        _pcx = floor(o_coop_friend.xx / 26);
        _pcy = floor(o_coop_friend.yy / 26);
    }
    var _lead = coop_leader;
    var _back = m_rev;
    var _tls = tl_id;
    var _tld = tl_d;
    var _tln = tl_n;
    var _tkey = string(room) + "_" + string(global.playerGridX) + "_" + string(global.playerGridY) + "_" + string(global.floor_counter);
    if (instance_exists(o_controller))
    {
        _tkey += "_" + string(real(o_controller.id));
    }
    if (_tkey != tl_key || instance_exists(o_smoothRoomChanger))
    {
        tl_key = _tkey;
        ds_list_clear(_tls);
        ds_list_clear(_tld);
        ds_list_clear(_tln);
    }
    for (var _tz = ds_list_size(_tls) - 1; _tz >= 0; _tz--)
    {
        var _ti = ds_list_find_value(_tls, _tz);
        var _gone = 0;
        if (instance_exists(_ti))
        {
            if (_ti.duration > 0)
            {
                ds_list_set(_tld, _tz, _ti.duration);
            }
            else
            {
                _gone = 1;
            }
        }
        else
        {
            _gone = 1;
            if (instance_exists(o_cullingController))
            {
                if (ds_list_find_index(o_cullingController.deactivatedInstancesList, _ti) >= 0)
                {
                    _gone = 0;
                }
            }
        }
        if (_gone)
        {
            ds_list_add(_tq, "27|" + ds_list_find_value(_tln, _tz) + "|0|0|0|");
            ds_list_delete(_tls, _tz);
            ds_list_delete(_tld, _tz);
            ds_list_delete(_tln, _tz);
        }
    }
    with (o_burning_decails)
    {
        if (!variable_instance_exists(id, "coop_t"))
        {
            coop_t = 1;
            if (!_quiet && ds_list_size(_tq) < 200)
            {
                ds_list_add(_tq, "26|" + string(round(x)) + "|" + string(round(y)) + "|0|0|0|");
            }
        }
    }
    with (o_mark_spell_damage)
    {
        if (!variable_instance_exists(id, "coop_t"))
        {
            coop_t = 1;
            coop_ff = 0;
            var _tn = object_get_name(object_index);
            coop_a = (string_pos("," + _tn + ",", _allow) > 0);
            if (!_quiet && string_pos("," + _tn + ",", _allow) > 0 && duration > 0)
            {
                var _ff = 0;
                var _ou = "0";
                var _ow = owner;
                for (var _hop = 0; _hop < 3; _hop++)
                {
                    if (instance_exists(_ow))
                    {
                        if (!is_player(_ow) && !object_is_ancestor(_ow.object_index, o_unit) && variable_instance_exists(_ow, "owner"))
                        {
                            if (instance_exists(_ow.owner))
                            {
                                _ow = _ow.owner;
                            }
                        }
                    }
                }
                if (!_lead)
                {
                    _ff = 1;
                }
                if (instance_exists(_ow))
                {
                    if (is_player(_ow))
                    {
                        _ff = 1;
                    }
                    else if (object_is_ancestor(_ow.object_index, o_unit))
                    {
                        _ff = 0;
                        _ou = string(real(_ow));
                    }
                }
                var _dm = 0;
                if (variable_instance_exists(id, "damage"))
                {
                    if (is_real(damage))
                    {
                        _dm = max(0, round(damage * 10));
                    }
                }
                if (_lead || _ff)
                {
                    ds_list_add(_tq, "8|" + _tn + "|" + string(floor(x / 26) * 10000 + floor(y / 26)) + "|" + string(round(duration)) + "|" + _ou + "|" + string(_dm * 2 + _ff) + "|");
                }
            }
        }
        if (coop_a && !variable_instance_exists(id, "coop_k"))
        {
            coop_k = 1;
            var _kn = object_get_name(object_index);
            if (string_pos("," + _kn + ",", ",o_p_fire,o_acidpool,o_coals_and_embers_tile,") > 0 && duration > 0)
            {
                ds_list_add(_tls, id);
                ds_list_add(_tld, duration);
                ds_list_add(_tln, _kn + "|" + string(floor(x / 26) * 10000 + floor(y / 26)));
            }
        }
        if (coop_a)
        {
            delay = (floor(x / 26) == _pcx && floor(y / 26) == _pcy);
        }
    }
    t_on = 1;
}
else
{
    t_on = 0;
    ds_list_clear(tl_id);
    ds_list_clear(tl_d);
    ds_list_clear(tl_n);
}
