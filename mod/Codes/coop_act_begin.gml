var _net = o_coop_net.id;
if (_net.w_in_have != gp_have)
{
    gp_have = _net.w_in_have;
    gp_t = current_time;
}
if (instance_exists(o_mainMenuButton) && !instance_exists(o_player) && _net.coop_state >= 2 && !_net.coop_leader)
{
    if (_net.w_ready == 0 && _net.w_old < 0 && _net.w_in_have > 0 && current_time - gp_t < 4000)
    {
        mouse_clear(1);
    }
}
if (!instance_exists(o_player) || !instance_exists(o_controller))
{
    exit;
}
if (dn_on)
{
    scr_stop_player();
    var _fight = (_net.coop_joint || o_player.in_battle > 0);
    dn_tick += 1;
    if (_fight)
    {
        dn_rest = current_time;
        if (dn_tick > 45 && !_net.coop_wait && (!lost || current_time - lost_t > 60000))
        {
            var _did = 0;
            with (o_player)
            {
                lock_movement = 0;
                if (scr_unitTurnGetTime() < 0 && (is_allow_actions() || other.dn_tick > 300))
                {
                    _did = 1;
                    scr_allturn();
                }
            }
            if (_did)
            {
                dn_tick = 0;
                dn_left -= 1;
                _net.coop_send_in = 0;
                if (dn_left <= 0)
                {
                    dn_on = 0;
                    dn_dead = 1;
                    nd_on = 0;
                    global.playerNoDeathMode = 0;
                    o_player.HP = 0;
                    exit;
                }
            }
        }
    }
    else
    {
        if (current_time - dn_rest > 8000)
        {
            dn_on = 0;
            dn_calm = current_time;
            o_player.HP = max(3, ceil(o_player.max_hp * 0.15));
            o_player.lock_movement = 0;
            o_player.image_angle = 0;
            event_user(4);
            exit;
        }
    }
    o_player.lock_movement = 1;
    exit;
}

if (_net.coop_same && _net.ghost_down && mouse_check_button_pressed(1) && !global.skill_activate)
{
    var _near = (abs(floor(_net.ghost_tx / 26) - o_player.grid_x) <= 1 && abs(floor(_net.ghost_ty / 26) - o_player.grid_y) <= 1);
    var _over = (abs(mouse_x - _net.ghost_x) < 24 && mouse_y > _net.ghost_y - 30 && mouse_y < _net.ghost_y + 14);
    if (_near && _over)
    {
        mouse_clear(1);
        if (!_net.coop_wait && current_time - dn_sent > 1500)
        {
            var _ok = 0;
            with (o_player)
            {
                if (is_allow_actions() && scr_unitTurnGetTime() < 0)
                {
                    _ok = 1;
                    scr_stop_player();
                    scr_allturn();
                }
            }
            if (_ok)
            {
                dn_sent = current_time;
                ds_list_add(_net.ev_q, "17|0|0|0|0|0|");
                _net.ev_wait = 0;
                var _msg = " helps the friend up";
                if (global.language == 1)
                {
                    _msg = " поднимает напарника";
                }
                scr_actionsLogUpdate("~lg~" + scr_id_get_name(o_player.id) + "~/~" + _msg);
            }
        }
    }
}
