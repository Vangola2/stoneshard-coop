var _net = o_coop_net.id;
var _link = (_net.coop_state >= 2 && current_time - _net.coop_last_seen < 5000);
if (!instance_exists(o_sleepController))
{
    t_seen = 0;
}
if (!instance_exists(o_player))
{
    if (instance_exists(o_mainMenuButton))
    {
        t_js = "";
        tr_on = 0;
        rl_on = 0;
        st_mark = 0;
        if (!instance_exists(o_smoothRoomChanger))
        {
            event_user(4);
        }
    }
    st_open = 0;
    exit;
}
if (global.playerGridX == -4)
{
    exit;
}

if (instance_exists(o_sleepController) && !t_seen)
{
    t_seen = 1;
    if (_net.coop_leader && _net.w_shared && _link)
    {
        var _st = o_sleepController.sleepType;
        if (_st >= 12 && _st <= 15)
        {
            event_user(1);
        }
    }
}

if (global.coop_guest)
{
    with (o_globalmapInteractiveCaravan)
    {
        caravanFodder = 0;
    }
    with (o_globalmapInteractiveCoachman)
    {
        gold = 0;
    }
    if (instance_exists(o_globalmap_cart_confirm_panel))
    {
        instance_destroy(o_globalmap_cart_confirm_panel);
        _net.coop_dbg = "Only the host decides where to go";
    }
    with (o_caravanUpgrade)
    {
        if (!is_open)
        {
            can_learn = 0;
        }
    }

    if ((tr_on || rl_on) && o_player.HP > 0)
    {
        var _free = (o_player.in_battle <= 0 && !instance_exists(o_dialogue) && !instance_exists(o_smoothRoomChanger) && !instance_exists(o_sleepController));
        if (tr_on)
        {
            _net.coop_dbg = "The host is travelling, you go with him";
            if (!_free)
            {
                _net.coop_dbg = "The host has left. Finish the fight or the talk and you will follow";
            }
        }
        if (_free)
        {
            if (tr_on)
            {
                var _to = asset_get_index(tr_room);
                var _go = 1;
                if (tr_type == 14)
                {
                    _go = (global.playerGridX == tr_x && global.playerGridY == tr_y && room == _to);
                }
                if (!room_exists(_to))
                {
                    _go = 0;
                }
                tr_on = 0;
                rl_on = 0;
                if (_go)
                {
                    with (o_player)
                    {
                        scr_stop_player();
                        scr_atr_set_simple("localX", x);
                        scr_atr_set_simple("localY", y);
                    }
                    with (o_fogrender)
                    {
                        event_user(1);
                    }
                    global.playerGridX = tr_x;
                    global.playerGridY = tr_y;
                    global.position_tag = tr_tag;
                    if (tr_type == 15)
                    {
                        scr_smoothFastTravel(_to, tr_hours, 0);
                    }
                    else
                    {
                        scr_smoothSaveSleep(-4, tr_type, tr_hours, 0, 0, 0, _to, room_speed, room_speed);
                    }
                    if (instance_exists(o_sleepController))
                    {
                        o_sleepController.coop_ok = 1;
                    }
                }
            }
            else
            {
                rl_on = 0;
                if (instance_exists(o_caravanSaver))
                {
                    with (o_player)
                    {
                        scr_stop_player();
                        scr_atr_set_simple("localX", x);
                        scr_atr_set_simple("localY", y);
                    }
                    with (o_fogrender)
                    {
                        event_user(1);
                    }
                    global.position_tag = "caravan";
                    scr_smoothRoomChange(room, [4], room_speed / 2, 1, room_speed / 2);
                    _net.coop_dbg = "The host has upgraded the caravan";
                }
            }
        }
    }
}

if (!instance_exists(o_coop_box) || (!_net.w_joined && !_net.w_shared) || !variable_global_exists("caravanStashDataList4"))
{
    exit;
}
if (!ds_exists(global.caravanStashDataList1, 2) || !ds_exists(global.caravanStashDataList4, 2))
{
    exit;
}
if (instance_exists(o_stash_inventory))
{
    if (_link && o_coop_box.ghost_open == "stash")
    {
        st_tie += 1;
        if (!st_open || (!_net.coop_leader && st_tie > 30))
        {
            st_open = 0;
            if (o_coop_box.open_key == "stash")
            {
                o_coop_box.open_key = "";
            }
            _net.coop_dbg = "Your friend is looking in the stash, wait";
            with (o_stash_inventory)
            {
                event_user(2);
            }
        }
    }
    else
    {
        st_tie = 0;
        st_open = 1;
    }
    if (st_open)
    {
        o_coop_box.open_key = "stash";
    }
    exit;
}
if (st_open)
{
    st_open = 0;
    st_tick = 0;
}
st_tie = 0;
if (o_coop_box.open_key == "stash")
{
    o_coop_box.open_key = "";
}
var _want = 1;
if (_net.coop_leader)
{
    _want = _net.w_out_id;
}
var _all = (st_mark != _want);
st_mark = _want;
st_tick -= 1;
if (st_tick > 0 && !_all)
{
    exit;
}
st_tick = 30;
for (var _n = 1; _n <= 4; _n++)
{
    var _key = "stash" + string(_n);
    var _var = "caravanStashDataList" + string(_n);
    var _got = 0;
    if (ds_map_exists(o_coop_box.pend, _key))
    {
        var _in = json_decode(ds_map_find_value(o_coop_box.pend, _key));
        ds_map_delete(o_coop_box.pend, _key);
        if (_in >= 0)
        {
            if (ds_map_is_list(_in, "l"))
            {
                var _new = ds_map_find_value(_in, "l");
                ds_map_delete(global.saveDataMap, _var);
                ds_map_add_list(global.saveDataMap, _var, _new);
                variable_global_set(_var, _new);
                _got = 1;
                _net.coop_dbg = "stash updated by friend";
            }
        }
    }
    var _list = variable_global_get(_var);
    var _w = st_wrap[_n];
    if (ds_map_exists(_w, "l"))
    {
        if (ds_map_find_value(_w, "l") != _list)
        {
            ds_map_delete(_w, "l");
        }
    }
    if (!ds_map_exists(_w, "l"))
    {
        ds_map_add_list(_w, "l", _list);
    }
    var _js = json_encode(_w);
    var _md = md5_string_utf8(_js);
    if (_md != st_md[_n])
    {
        st_md[_n] = _md;
        if (!_got && !_all)
        {
            ds_list_add(o_coop_box.q_key, _key);
            ds_list_add(o_coop_box.q_js, _js);
            _net.coop_dbg = "stash shared";
        }
    }
}
