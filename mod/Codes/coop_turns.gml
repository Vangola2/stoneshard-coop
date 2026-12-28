coop_same = 0;
coop_battle = 0;
if (coop_state >= 2 && ghost_room == room && instance_exists(o_player) && instance_exists(o_controller))
{
    coop_same = 1;
    if (variable_global_exists("playerGridX") && variable_global_exists("playerGridY"))
    {
        if (is_real(global.playerGridX) && is_real(global.playerGridY))
        {
            if (global.playerGridX != ghost_gx || global.playerGridY != ghost_gy)
            {
                coop_same = 0;
            }
        }
    }
    if (is_real(global.floor_counter))
    {
        if (global.floor_counter != 0 && ghost_floor != 0 && global.floor_counter != ghost_floor)
        {
            coop_same = 0;
        }
    }
    if (o_player.in_battle > 0 || f_engaged > 0)
    {
        coop_battle = 1;
        bt_turn = o_controller.turns;
    }
    else
    {
        if (bt_turn >= 0)
        {
            if (coop_leader && f_hot > 0 && o_controller.turns >= bt_turn && o_controller.turns - bt_turn < 6)
            {
                coop_battle = 1;
            }
            else
            {
                bt_turn = -1;
            }
        }
    }
}

if (coop_same && (coop_battle || ghost_battle))
{
    if (!coop_joint)
    {
        coop_joint = 1;
        coop_age = current_time;
        coop_taken = max(0, ghost_taken);
        coop_turns = o_controller.turns;
    }
    if (o_controller.turns > coop_turns)
    {
        coop_taken = min(30000, coop_taken + (o_controller.turns - coop_turns));
        coop_send_in = 0;
    }
    coop_turns = o_controller.turns;
}
else
{
    coop_joint = 0;
    coop_taken = -1;
}

if (coop_state == 2)
{
    var _boss = steam_lobby_get_data("coop_host");
    coop_leader = steam_lobby_is_owner();
    if (is_string(_boss))
    {
        if (string_length(_boss) > 3)
        {
            coop_leader = (_boss == string(steam_get_user_steam_id()));
        }
    }
}

coop_wait = 0;
if (coop_joint && !(coop_nowait && (coop_leader || current_time - coop_last_seen > 5000)))
{
    if (ghost_taken < 0)
    {
        if (current_time - coop_age < 1000)
        {
            coop_wait = 1;
        }
    }
    else
    {
        if (coop_leader)
        {
            if (coop_taken > ghost_taken)
            {
                coop_wait = 1;
            }
        }
        else
        {
            if (coop_taken >= ghost_taken)
            {
                coop_wait = 1;
            }
        }
    }
}

if (instance_exists(o_coop_act))
{
    if (o_coop_act.lost_lock)
    {
        coop_wait = 1;
    }
}

if (instance_exists(o_player))
{
    var _bag = ds_list_find_index(o_player.lock_items, id);
    if (coop_wait && _bag < 0)
    {
        ds_list_add(o_player.lock_items, id);
        with (o_gui_context)
        {
            instance_destroy();
        }
    }
    if (!coop_wait && _bag >= 0)
    {
        ds_list_delete(o_player.lock_items, _bag);
    }
    if (coop_wait)
    {
        scr_stop_player();
        if (!o_player.lock_movement)
        {
            o_player.lock_movement = 1;
            coop_lock = 1;
        }
    }
    else
    {
        if (coop_lock)
        {
            coop_lock = 0;
            if (scr_unitTurnGetTime() <= 0)
            {
                o_player.lock_movement = 0;
            }
        }
    }
}
else
{
    coop_lock = 0;
}
