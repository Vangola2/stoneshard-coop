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
var _box = o_coop_box.id;
if (instance_exists(o_stash_inventory))
{
    var _quiet = current_time - _net.coop_last_seen;
    var _near = (_net.coop_state >= 2 && _quiet < 30000);
    var _wait = 0;
    if (_near && string_pos(";stash;", _box.ghost_open) > 0)
    {
        st_tie += 1;
        if (!st_open || (!_net.coop_leader && st_tie > 3))
        {
            _wait = 1;
        }
    }
    else
    {
        st_tie = 0;
        if (!st_open)
        {
            if (_near && _quiet > 2000)
            {
                _wait = 1;
            }
            for (var _q = 1; _q <= 4; _q++)
            {
                if (ds_map_exists(_box.pend, "stash" + string(_q)))
                {
                    _wait = 1;
                }
            }
        }
    }
    if (!_wait)
    {
        st_open = 1;
        _box.ok_st = "stash";
        exit;
    }
    st_open = 0;
    st_tick = 0;
    _box.ok_st = "";
    _net.coop_dbg = "Your friend is looking in the stash, wait";
    var _junk = ds_list_create();
    with (o_stash_inventory)
    {
        stashList = _junk;
    }
    if (instance_exists(o_stash_inventory_right) && instance_exists(o_inventory_categories_menu))
    {
        with (o_inventory_categories_menu)
        {
            categoryEvent = 1;
            event_user(0);
        }
    }
    with (o_stash_inventory_right)
    {
        closeLeftMenu = false;
    }
    with (o_stash_inventory)
    {
        event_user(2);
    }
    ds_list_destroy(_junk);
    var _say = "Your friend is using the caravan stash, wait a moment";
    if (global.language == 1)
    {
        _say = "Друг ещё не закончил с хранилищем каравана, подожди немного";
    }
    if (current_time - st_say > 1500 && instance_exists(o_coop_hud))
    {
        st_say = current_time;
        with (o_coop_hud)
        {
            lg_busy = 1;
            scr_actionsLogUpdate(_say);
            lg_busy = 0;
        }
    }
    exit;
}
if (st_open)
{
    st_open = 0;
    st_tick = 0;
    _box.hold += "stash;";
    _box.hold_t = current_time;
    _box.hold_n = 0;
}
st_tie = 0;
_box.ok_st = "";
for (var _r = 1; _r <= 4; _r++)
{
    if (ds_map_exists(_box.pend, "stash" + string(_r)))
    {
        st_tick = 0;
    }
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
    var _w = st_wrap[_n];
    var _got = 0;
    var _js = "";
    var _md = "";
    for (var _pass = 0; _pass < 2; _pass++)
    {
        var _list = variable_global_get(_var);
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
        _js = json_encode(_w);
        _md = md5_string_utf8(_js);
        if (_pass == 0 && ds_map_exists(_box.pend, _key))
        {
            var _txt = ds_map_find_value(_box.pend, _key);
            ds_map_delete(_box.pend, _key);
            var _at = ds_list_find_index(_box.q_key, _key);
            var _mine = (_md != st_md[_n] && !_all && st_md[_n] != "");
            if (_net.coop_leader && (_at >= 0 || (_box.b_buf >= 0 && _box.b_acked != _box.b_id && _box.b_key == _key)))
            {
                _mine = 1;
            }
            if (_mine)
            {
                with (o_coop_act)
                {
                    lg_text = "stash " + string(_n) + ": both changed it, my version stays";
                    event_user(8);
                }
            }
            else
            {
                var _in = json_decode(_txt);
                if (_in >= 0)
                {
                    if (ds_map_is_list(_in, "l"))
                    {
                        if (_at >= 0)
                        {
                            ds_list_delete(_box.q_key, _at);
                            ds_list_delete(_box.q_js, _at);
                        }
                        ds_map_delete(_w, "l");
                        var _new = ds_map_find_value(_in, "l");
                        ds_map_delete(global.saveDataMap, _var);
                        ds_map_add_list(global.saveDataMap, _var, _new);
                        variable_global_set(_var, _new);
                        _got = 1;
                        _net.coop_dbg = "stash updated by friend";
                    }
                }
            }
        }
    }
    if (_md != st_md[_n])
    {
        st_md[_n] = _md;
        if (!_got && !_all)
        {
            ds_list_add(_box.q_key, _key);
            ds_list_add(_box.q_js, _js);
            _net.coop_dbg = "stash shared";
        }
    }
}
