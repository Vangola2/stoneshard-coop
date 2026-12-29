if (!instance_exists(o_coop_box))
{
    instance_create_depth(0, 0, 0, o_coop_box);
}
with (o_coop_box)
{
    event_user(0);
}
if (!instance_exists(o_coop_hud))
{
    instance_create_depth(0, 0, 0, o_coop_hud);
}
if (!instance_exists(o_coop_van))
{
    instance_create_depth(0, 0, 0, o_coop_van);
}
if (!instance_exists(o_coop_act))
{
    instance_create_depth(0, 0, 0, o_coop_act);
}
global.coop_guest = (w_joined && instance_exists(o_player));
if (food_skip > 0 && instance_exists(o_player) && instance_exists(o_controller))
{
    food_skip -= 1;
}
if (global.coop_guest && !coop_leader && coop_state >= 2 && current_time - coop_last_seen < 15000)
{
    coop_clock = 1;
    global.timeScale = 0;
}
else
{
    if (coop_clock)
    {
        coop_clock = 0;
        global.timeScale = 1;
        ghost_time = -1;
        sl_hours = 0;
        sl_save = 0;
    }
}
with (o_coop_van)
{
    event_user(0);
}
with (o_coop_act)
{
    event_user(0);
}
if (keyboard_check_pressed(45) && coop_state == 0)
{
    coop_port = 27620;
    coop_sock = network_create_socket_ext(1, coop_port);
    if (coop_sock < 0)
    {
        coop_port = 27621;
        coop_sock = network_create_socket_ext(1, coop_port);
    }
    if (coop_sock < 0)
    {
        coop_msg = "LAN: could not open port 27620 or 27621";
    }
    else
    {
        coop_uid = 1 + (get_timer() mod 1999999999);
        coop_since = current_time;
        coop_leader = 1;
        age_uid = -1;
        ds_list_clear(ev_q);
        ev_first = 1;
        coop_last_seen = -100000;
        coop_sent = 0;
        coop_got = 0;
        coop_state = 3;
    }
}

if (keyboard_check_pressed(35) && coop_state != 0)
{
    if (coop_state == 3)
    {
        network_destroy(coop_sock);
        coop_sock = -1;
    }
    else
    {
        if (coop_has_peer)
        {
            steam_net_close_p2p_session(coop_peer);
        }
        steam_lobby_leave();
        rj_since = 0;
        rj_have = file_exists("coop_lobby.bin");
    }
    coop_state = 0;
    coop_has_peer = 0;
    ghost_room = -1;
    coop_msg = coop_help;
}

if (keyboard_check_pressed(36) && coop_state == 0)
{
    if (steam_initialised())
    {
        coop_state = 1;
        coop_msg = "Creating lobby...";
        steam_lobby_create(1, 2);
    }
    else
    {
        coop_msg = "Steam is not running. Insert - LAN test";
    }
}
else
{
    if (keyboard_check_pressed(36) && coop_state == 2)
    {
        steam_lobby_activate_invite_overlay();
    }
}

if (keyboard_check_pressed(34) && !instance_exists(o_player) && coop_state == 0 && rj_have && steam_initialised())
{
    var _rb = buffer_load("coop_lobby.bin");
    if (_rb >= 0)
    {
        if (buffer_get_size(_rb) >= 8)
        {
            coop_state = 1;
            coop_msg = "Returning to the last game...";
            steam_lobby_join_id(buffer_read(_rb, 12));
        }
        buffer_delete(_rb);
    }
}
if (keyboard_check_pressed(34) && instance_exists(o_player) && !instance_exists(o_globalmapInteractiveBase))
{
    ui_hide = !ui_hide;
}

if (keyboard_check_pressed(46) && !o_coop_act.lost)
{
    if (!coop_leader && coop_joint && current_time - coop_last_seen < 5000)
    {
        coop_nowait = 0;
        if (instance_exists(o_player))
        {
            var _no = "In battle only the host can skip waiting: the enemies move on his turns";
            if (global.language == 1)
            {
                _no = "В бою не ждать может только хост: враги ходят на его ходах";
            }
            scr_actionsLogUpdate(_no);
        }
    }
    else
    {
        coop_nowait = !coop_nowait;
    }
}

if (coop_state != 2 && coop_state != 3)
{
    event_user(2);
    event_user(3);
    event_user(6);
    event_perform(2, 0);
    exit;
}

if (coop_state == 2)
{
    var _me = steam_get_user_steam_id();
    var _found = 0;
    var _count = steam_lobby_get_member_count();
    for (var i = 0; i < _count; i++)
    {
        var _id = steam_lobby_get_member_id(i);
        if (_id != _me)
        {
            coop_peer = _id;
            _found = 1;
        }
    }
    coop_has_peer = _found;
    if (_count <= 0)
    {
        if (rj_since == 0)
        {
            rj_since = current_time;
            rj_next = current_time + 4000;
        }
        if (current_time > rj_next && current_time - rj_since < 180000 && rj_id != 0)
        {
            rj_next = current_time + 8000;
            steam_lobby_join_id(rj_id);
        }
    }
    else
    {
        rj_since = 0;
    }

    if (!coop_has_peer)
    {
        ghost_room = -1;
        coop_msg = "Lobby open, waiting. Home - invite, End - leave";
        if (rj_since != 0)
        {
            coop_msg = "Steam connection lost, trying to come back. End - leave";
        }
        event_user(2);
        event_user(3);
        event_user(6);
        event_perform(2, 0);
        st_peer = 0;
        exit;
    }
    if (st_peer != coop_peer)
    {
        st_peer = coop_peer;
        st_since = current_time;
        st_raw = 0;
        st_ver = 0;
        st_hello = -100000;
        coop_last_seen = -100000;
        steam_net_set_auto_accept_p2p_sessions(1);
        steam_net_accept_p2p_session(coop_peer);
    }

    if (coop_last_seen > st_since && current_time - coop_last_seen > 3000 && current_time - st_fix > 3000)
    {
        st_fix = current_time;
        if (!coop_leader && current_time - coop_last_seen > 9000)
        {
            steam_net_close_p2p_session(coop_peer);
        }
        steam_net_accept_p2p_session(coop_peer);
    }
    for (var _fs = 0; _fs < 2; _fs++)
    {
        if (ds_list_size(fq_buf) > 0)
        {
            var _fb = ds_list_find_value(fq_buf, 0);
            var _fl = buffer_get_size(_fb);
            var _fn = min(800, _fl - fq_pos * 800);
            buffer_seek(fr_out, 0, 0);
            buffer_write(fr_out, 1, 199);
            buffer_write(fr_out, 1, 21);
            buffer_write(fr_out, 1, 15);
            buffer_write(fr_out, 6, coop_uid);
            buffer_write(fr_out, 11, ds_list_find_value(fq_tag, 0));
            buffer_write(fr_out, 3, _fl);
            buffer_write(fr_out, 3, fq_pos);
            buffer_write(fr_out, 3, _fn);
            var _fp = buffer_tell(fr_out);
            buffer_copy(_fb, fq_pos * 800, _fn, fr_out, _fp);
            steam_net_packet_set_type(0);
            steam_net_packet_send(coop_peer, fr_out, _fp + _fn);
            fq_pos += 1;
            if (fq_pos * 800 >= _fl)
            {
                buffer_delete(_fb);
                ds_list_delete(fq_buf, 0);
                ds_list_delete(fq_tag, 0);
                fq_pos = 0;
            }
        }
    }

    var _guard = 0;
    while (_guard < 64 && steam_net_packet_receive())
    {
        _guard++;
        var _size = steam_net_packet_get_size();
        if (steam_net_packet_get_sender_id() == coop_peer && _size >= 7 && _size <= 32000)
        {
            buffer_fill(coop_in, 0, 1, 0, 32768);
            buffer_seek(coop_in, 0, 0);
            steam_net_packet_get_data(coop_in);
            st_raw += 1;
            st_ver = buffer_peek(coop_in, 1, 1);
            event_user(0);
        }
    }
}

ghost_x += (ghost_tx - ghost_x) * 0.25;
ghost_y += (ghost_ty - ghost_y) * 0.25;

if (!instance_exists(o_coop_ghost))
{
    instance_create_depth(0, 0, 0, o_coop_ghost);
}
o_coop_ghost.x = ghost_x;
o_coop_ghost.y = ghost_y;
o_coop_ghost.depth = -ceil(ghost_y);

event_user(2);
event_user(3);
event_user(5);
event_perform(2, 0);
event_user(6);
event_user(9);
event_perform(2, 1);
event_perform(2, 6);
event_perform(2, 10);

coop_send_in -= 1;
if (coop_send_in <= 0)
{
    coop_send_in = 5;
    event_user(1);
    event_user(4);
    coop_sent++;
}

st_lim = 5000;
if (instance_exists(o_player) && !coop_nowait && instance_exists(o_coop_act))
{
    if (coop_leader)
    {
        st_lim = 20000;
    }
    else
    {
        if (w_joined && !o_coop_act.lost_skip)
        {
            st_lim = 63000;
        }
    }
}
if (current_time - coop_last_seen > st_lim)
{
    ghost_room = -1;
}
if (current_time - coop_last_seen > 5000)
{
    if (coop_state == 3)
    {
        coop_msg = "LAN port " + string(coop_port) + ", waiting for the other game. End - stop";
    }
    else
    {
        coop_msg = "Friend is in the lobby, connecting " + string(floor((current_time - st_since) / 1000)) + " s (packets " + string(st_raw) + "). End - leave";
        if (st_ver != 0 && st_ver != 21)
        {
            coop_msg = "DIFFERENT MOD VERSIONS (friend " + string(st_ver) + ", you 21). Install the same coop.win";
        }
    }
}
else
{
    coop_msg = "Connected. End - leave";
}
