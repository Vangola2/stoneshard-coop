var _type = ds_map_find_value(async_load, "event_type");
var _keep = 0;

if (_type == "lobby_created" && coop_state == 1)
{
    if (ds_map_find_value(async_load, "success"))
    {
        coop_state = 2;
        steam_lobby_set_data("coop_host", string(steam_get_user_steam_id()));
        _keep = 1;
        steam_lobby_activate_invite_overlay();
    }
    else
    {
        coop_state = 0;
        coop_msg = "Lobby failed. Home - try again";
    }
}

if (_type == "lobby_join_requested" && coop_state != 3)
{
    if (coop_state == 2)
    {
        steam_lobby_leave();
    }
    coop_state = 1;
    coop_has_peer = 0;
    ghost_room = -1;
    coop_msg = "Joining...";
    steam_lobby_join_id(ds_map_find_value(async_load, "lobby_id"));
}

if (_type == "lobby_joined")
{
    if (ds_map_find_value(async_load, "success"))
    {
        coop_state = 2;
        _keep = 1;
    }
    else
    {
        if (rj_since == 0)
        {
            coop_state = 0;
            coop_msg = "Could not join. Home - host";
        }
    }
}

if (_keep)
{
    rj_id = steam_lobby_get_lobby_id();
    var _rb = buffer_create(8, 0, 1);
    buffer_write(_rb, 12, rj_id);
    buffer_save(_rb, "coop_lobby.bin");
    buffer_delete(_rb);
    rj_have = 1;
}
