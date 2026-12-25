f_stats -= 1;
if (f_stats <= 0 && coop_same && instance_exists(o_player))
{
    f_stats = 180;
    var _names = "STR,AGL,PRC,Vitality,WIL,Damage_Received,Head_DEF,Body_DEF,Arms_DEF,Legs_DEF,DEF,EVS,PRR,Crit_Avoid,Fortitude,Block_Power,Block_PowerMax,Block_Recovery,Physical_Resistance,Slashing_Resistance,Piercing_Resistance,Blunt_Resistance,Rending_Resistance,Magic_Resistance,Nature_Resistance,Fire_Resistance,Frost_Resistance,Shock_Resistance,Poison_Resistance,Caustic_Resistance,Arcane_Resistance,Sacred_Resistance,Unholy_Resistance,Psionic_Resistance,Bleeding_Resistance,Knockback_Resistance,Stun_Resistance,Pain_Resistance,";
    var _map = ds_map_create();
    while (string_length(_names) > 0)
    {
        var _at = string_pos(",", _names);
        var _nm = string_copy(_names, 1, _at - 1);
        _names = string_delete(_names, 1, _at);
        if (variable_instance_exists(o_player.id, _nm))
        {
            var _val = variable_instance_get(o_player.id, _nm);
            if (is_real(_val))
            {
                ds_map_set(_map, _nm, _val);
            }
        }
    }
    buffer_seek(coop_out, 0, 0);
    buffer_write(coop_out, 1, 199);
    buffer_write(coop_out, 1, 19);
    buffer_write(coop_out, 1, 8);
    buffer_write(coop_out, 6, coop_uid);
    buffer_write(coop_out, 11, json_encode(_map));
    ds_map_destroy(_map);
    event_user(4);
}

if (instance_exists(o_player))
{
    w_played = 1;
}
if (instance_exists(o_mainMenuButton) && !instance_exists(o_player))
{
    if (w_ready == 2 && w_played)
    {
        w_played = 0;
        w_ready = 0;
        w_in_id = 0;
        w_in_have = 0;
        w_joined = 0;
    }
    var _live = string(ghost_room) + "_" + string(ghost_gx) + "_" + string(ghost_gy) + "_" + string(ghost_floor);
    if (_live != w_mv_key)
    {
        w_mv_key = _live;
        w_mv_t = current_time;
    }
    if (!coop_leader && ghost_room >= 0)
    {
        if (w_ready == 0 && w_in_have == 0)
        {
            w_in_key = _live;
        }
        if (w_ready == 1 && _live != w_in_key && current_time - w_mv_t > 3000)
        {
            if (w_old >= 0)
            {
                buffer_delete(w_old);
            }
            w_old = w_in;
            w_in = -1;
            w_in_id = 0;
            w_in_have = 0;
            w_ready = 0;
            ds_map_clear(w_in_map);
            w_req_have = -100000;
            w_req_t = -100000;
            w_in_key = _live;
        }
    }
}
var _seek = (instance_exists(o_mainMenuButton) && !instance_exists(o_player));
if (instance_exists(o_player) && !w_joined && coop_state >= 2)
{
    _seek = 1;
}
if (_seek)
{
    if (!coop_leader && w_ready == 0 && ghost_room >= 0)
    {
        if (w_in_have >= w_req_have + 19200 || current_time - w_req_t > 700)
        {
            w_req_have = w_in_have;
            w_req_t = current_time;
            buffer_seek(coop_out, 0, 0);
            buffer_write(coop_out, 1, 199);
            buffer_write(coop_out, 1, 19);
            buffer_write(coop_out, 1, 10);
            buffer_write(coop_out, 6, coop_uid);
            buffer_write(coop_out, 6, w_in_id);
            buffer_write(coop_out, 6, w_in_have);
            event_user(4);
        }
    }
}

if ((w_joined || w_shared) && instance_exists(o_player) && instance_exists(o_controller))
{
    w_seed_tick -= 1;
    if (w_seed_tick <= 0)
    {
        w_seed_tick = 45;
        if (is_real(global.playerGridX) && is_real(global.playerGridY))
        {
            if (global.playerGridX >= 0 && global.playerGridY >= 0)
            {
                for (var _dx = -1; _dx <= 1; _dx++)
                {
                    for (var _dy = -1; _dy <= 1; _dy++)
                    {
                        for (var _s = 0; _s < 5; _s++)
                        {
                            var _key = "seed";
                            if (_s == 1)
                            {
                                _key = "growSeed";
                            }
                            if (_s == 2)
                            {
                                _key = "mobsSeed";
                            }
                            if (_s == 3)
                            {
                                _key = "presetSeed";
                            }
                            if (_s == 4)
                            {
                                _key = "containersSeed";
                            }
                            var _tx = global.playerGridX + _dx;
                            var _ty = global.playerGridY + _dy;
                            if (_tx >= 0 && _ty >= 0 && _tx < global.worldWidth && _ty < global.worldHeight && (_dx != 0 || _dy != 0))
                            {
                                var _cur = scr_globaltile_seed_get(_key, _tx, _ty);
                                if (is_real(_cur))
                                {
                                    if (_cur == -1 || _cur == -2)
                                    {
                                        var _mix = (abs(real(global.seed)) + _tx * 73856093 + _ty * 19349663 + (_s + 1) * 83492791) mod 2147483647;
                                        scr_globaltile_set(_key, _mix, _tx, _ty);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
