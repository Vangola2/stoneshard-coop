var _net = o_coop_net.id;
if (!instance_exists(o_player))
{
    open_key = "";
    cur = -4;
    if (instance_exists(o_mainMenuButton))
    {
        ds_map_clear(done);
        ds_map_clear(pend);
        ds_map_clear(pend_t);
        ds_list_clear(q_key);
        ds_list_clear(q_js);
        b_peer = 0;
    }
    exit;
}
if (age_room != room)
{
    age_room = room;
    age = 0;
}
age += 1;
var _link = (_net.coop_state >= 2 && current_time - _net.coop_last_seen < 5000 && (_net.w_joined || _net.w_shared));
var _prefix = string(room) + "_" + string(global.playerGridX) + "_" + string(global.playerGridY) + "_" + string(global.floor_counter) + "_";

var _c = -4;
var _par = -4;
with (o_container)
{
    if (instance_exists(parent))
    {
        if (object_is_ancestor(parent.object_index, c_container) || object_is_ancestor(parent.object_index, c_abstract_chest))
        {
            var _nm = object_get_name(parent.object_index);
            if (string_pos("bank", _nm) == 0 && string_pos("aravan", _nm) == 0 && string_pos("carvan", _nm) == 0 && string_pos("player_chest", _nm) == 0)
            {
                _c = id;
                _par = parent;
            }
        }
    }
}
if (_c != -4)
{
    if (cur != _c)
    {
        cur = _c;
        cur_par = _par;
        cur_key = _prefix + scr_locationRoomEntityContainersInstanceGetHash(_par);
        cur_short = string_copy(md5_string_utf8(cur_key), 1, 10);
        cur_yield = 0;
        tie = 0;
        if (_link && ghost_open == cur_short)
        {
            cur_yield = 1;
        }
    }
    if (_link && !_net.coop_leader && ghost_open == cur_short)
    {
        tie += 1;
        if (tie > 30)
        {
            cur_yield = 1;
        }
    }
    else
    {
        tie = 0;
    }
    if (cur_yield)
    {
        open_key = "";
        _net.coop_dbg = "Your friend is looking in this container, wait";
        with (cur)
        {
            event_user(15);
        }
    }
    else
    {
        open_key = cur_short;
    }
}
else
{
    if (cur != -4)
    {
        if (!cur_yield && instance_exists(cur_par))
        {
            var _m = scr_locationRoomEntityContainersSaveDataGet(cur_par);
            var _js = json_encode(_m);
            ds_map_destroy(_m);
            ds_map_set(done, cur_key, _js);
            if (ds_map_exists(pend, cur_key))
            {
                ds_map_delete(pend, cur_key);
            }
            if (_link)
            {
                ds_list_add(q_key, cur_key);
                ds_list_add(q_js, _js);
                _net.coop_dbg = "container shared";
            }
        }
        cur = -4;
        cur_par = -4;
        open_key = "";
    }
}

if (ds_map_size(pend) > 0 && age > 20 && (age mod 10) == 0)
{
    var _near = 0;
    var _now = scr_timeGetTimestamp();
    var _names = ds_map_keys_to_array(pend);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (_now - ds_map_find_value(pend_t, _names[_i]) > 7200)
        {
            ds_map_delete(pend, _names[_i]);
        }
        else
        {
            if (string_pos(_prefix, _names[_i]) == 1)
            {
                _near = 1;
            }
        }
    }
    if (_near)
    {
        var _pend = pend;
        var _done = done;
        var _busy = cur_par;
        with (o_stuff)
        {
            if (id != _busy && (object_is_ancestor(object_index, c_container) || object_is_ancestor(object_index, c_abstract_chest)))
            {
                var _k = _prefix + scr_locationRoomEntityContainersInstanceGetHash(id);
                if (ds_map_exists(_pend, _k))
                {
                    var _txt = ds_map_find_value(_pend, _k);
                    var _in = json_decode(_txt);
                    if (_in >= 0)
                    {
                        scr_locationRoomEntityContainersSaveDataSet(id, _in);
                        ds_map_destroy(_in);
                    }
                    ds_map_delete(_pend, _k);
                    ds_map_set(_done, _k, _txt);
                    _net.coop_dbg = "container updated by friend";
                }
            }
        }
    }
}

if (!_link)
{
    exit;
}
if (_net.coop_leader && _net.ghost_room >= 0 && _net.ghost_uid != b_peer)
{
    b_peer = _net.ghost_uid;
    var _all = ds_map_keys_to_array(done);
    for (var _a = 0; _a < array_length(_all); _a++)
    {
        ds_list_add(q_key, _all[_a]);
        ds_list_add(q_js, ds_map_find_value(done, _all[_a]));
    }
}
if (b_buf >= 0 && b_acked == b_id)
{
    buffer_delete(b_buf);
    b_buf = -1;
}
if (b_buf < 0 && ds_list_size(q_key) > 0)
{
    var _raw = buffer_create(4096, 1, 1);
    buffer_write(_raw, 11, ds_list_find_value(q_key, 0));
    buffer_write(_raw, 11, ds_list_find_value(q_js, 0));
    ds_list_delete(q_key, 0);
    ds_list_delete(q_js, 0);
    b_buf = buffer_compress(_raw, 0, buffer_tell(_raw));
    buffer_delete(_raw);
    b_size = buffer_get_size(b_buf);
    b_id = 1 + (get_timer() mod 1999999999);
    b_wait = 0;
    if (b_size > 30000)
    {
        buffer_delete(b_buf);
        b_buf = -1;
    }
}
b_wait -= 1;
if (b_buf >= 0 && b_wait <= 0)
{
    b_wait = 30;
    var _o = _net.coop_out;
    buffer_seek(_o, 0, 0);
    buffer_write(_o, 1, 199);
    buffer_write(_o, 1, 18);
    buffer_write(_o, 1, 14);
    buffer_write(_o, 6, _net.coop_uid);
    buffer_write(_o, 6, b_id);
    buffer_write(_o, 3, b_size);
    var _pos = buffer_tell(_o);
    buffer_copy(b_buf, 0, b_size, _o, _pos);
    buffer_seek(_o, 0, _pos + b_size);
    with (_net)
    {
        event_user(4);
    }
}
