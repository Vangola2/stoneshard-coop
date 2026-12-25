var _net = o_coop_net.id;
var _now = current_time;
if (lg_time == 0 || lg_state == "")
{
    if (file_exists("coop_log.txt"))
    {
        var _sz = file_bin_open("coop_log.txt", 0);
        var _big = file_bin_size(_sz);
        file_bin_close(_sz);
        if (_big > 400000)
        {
            file_delete("coop_log.txt");
        }
    }
    lg_text = "===== game started, mod 0.29.2";
    event_user(8);
}
if (_now - lg_time > 1500)
{
    lg_text = "my game froze for " + string(_now - lg_time) + " ms";
    event_user(8);
}
lg_time = _now;
var _age0 = _now - _net.coop_last_seen;
if (_net.coop_state >= 2 && lg_seen && _age0 > 1500)
{
    lg_gap = _age0;
}
else
{
    if (lg_gap > 0 && _net.coop_state >= 2)
    {
        lg_text = "no packets from the friend for " + string(lg_gap) + " ms, queue " + string(ds_list_size(_net.fq_buf)) + ", world part " + string(_net.mir_size);
        event_user(8);
    }
    lg_gap = 0;
}
lg_seen = (_net.coop_last_seen > 0);
var _ls = "state " + string(_net.coop_state) + ", host " + string(_net.coop_leader) + ", together " + string(_net.coop_same) + ", mobs shared " + string(_net.m_ready) + ", friend room " + string(_net.ghost_room) + ", my room " + room_get_name(room);
if (_ls != lg_state)
{
    lg_state = _ls;
    lg_text = _ls;
    event_user(8);
}
if (!instance_exists(o_player) || !instance_exists(o_controller))
{
    f_room = -4;
    f_age = 0;
    f_key = "";
    ds_map_clear(tr_map);
    ds_map_clear(hv_map);
    ds_map_clear(hv_inst);
    ds_map_clear(dr_map);
    tr_ready = 0;
    dn_on = 0;
    if (!instance_exists(o_player))
    {
        dn_dead = 0;
        dn_falls = 0;
        lk_seen = 0;
        lk_note = 0;
        lost = 0;
        lost_lock = 0;
        pp_seen = 0;
    }
    if (nd_on)
    {
        nd_on = 0;
        global.playerNoDeathMode = 0;
    }
    global.coop_traps = 0;
    global.coop_hold = 0;
    exit;
}

var _key = room_get_name(room) + "_" + string(_net.block_x) + "_";
if (is_real(global.playerGridX) && is_real(global.playerGridY))
{
    _key = room_get_name(room) + "_" + string(global.playerGridX) + "_" + string(global.playerGridY);
}
if (f_room != o_controller.id || f_key != _key)
{
    f_room = o_controller.id;
    f_key = _key;
    f_age = 0;
    ds_map_clear(tr_map);
    ds_map_clear(hv_map);
    ds_map_clear(hv_inst);
    ds_map_clear(dr_map);
    tr_ready = 0;
    at_prev = o_player.diss;
}
f_age += 1;
global.coop_traps = (_net.coop_same && !_net.coop_leader && _net.w_joined);
global.coop_hold = (_net.coop_same && !_net.coop_leader && _net.m_ready);
fx_tick -= 1;
if (fx_tick <= 0)
{
    fx_tick = 12;
    event_user(5);
}

if (_net.coop_state < 2)
{
    lk_seen = 0;
    lk_note = 0;
    lost_skip = 0;
    pp_seen = 0;
}
var _gap = _now - _net.coop_last_seen;
if (_net.coop_state >= 2 && _gap < 1000)
{
    lk_seen = 1;
    pp_seen = 1;
    if (_net.w_joined && !_net.coop_leader && _net.coop_state == 2)
    {
        if (lk_uid == 0)
        {
            lk_uid = _net.ghost_uid;
        }
        lk_note = (lk_uid != _net.ghost_uid);
    }
}
if (!_net.w_joined)
{
    lk_uid = 0;
    lk_note = 0;
}
if (_net.coop_state >= 2 && lk_seen && _gap > 4000)
{
    if (!lost)
    {
        lost = 1;
        lost_t = _now;
        lost_skip = 0;
    }
}
else
{
    lost = 0;
}
if (lost && keyboard_check_pressed(46))
{
    lost_skip = 1;
}
lost_lock = (lost && _net.w_joined && !_net.coop_leader && !lost_skip && _now - lost_t < 60000);

var _hx = array_create(8);
var _hy = array_create(8);
var _ho = array_create(8);
var _hd = array_create(8);
var _hn = 0;
with (c_hit_parent)
{
    if (!variable_instance_exists(id, "coop_k"))
    {
        coop_k = 1;
        if (_hn < 8)
        {
            _hx[_hn] = x;
            _hy[_hn] = y;
            _ho[_hn] = object_get_name(object_index);
            _hd[_hn] = 0;
            if (variable_instance_exists(id, "direct"))
            {
                if (is_real(direct))
                {
                    _hd[_hn] = direct;
                }
            }
            _hn += 1;
        }
    }
}
var _open = (_net.coop_same && ds_list_size(_net.ev_q) < 120);
var _was = at_prev;
at_prev = o_player.diss;
if (_open && o_player.diss < min(_was, _was / 1.5) - 60)
{
    var _best = -1;
    var _bd = 90;
    for (var _i = 0; _i < _hn; _i++)
    {
        var _dd = point_distance(o_player.x, o_player.y, _hx[_i], _hy[_i]);
        if (_ho[_i] != "" && _dd < _bd)
        {
            _bd = _dd;
            _best = _i;
        }
    }
    var _line = "13|0|" + string(floor(o_player.drawdir + 180) mod 360);
    if (_best >= 0)
    {
        _line = "13|0|" + string(floor(_hd[_best])) + "|" + _ho[_best] + "|" + string(floor(_hx[_best])) + "|" + string(floor(_hy[_best])) + "|";
        _ho[_best] = "";
    }
    else
    {
        _line += "|-|0|0|";
    }
    ds_list_add(_net.ev_q, _line);
    _net.ev_wait = min(_net.ev_wait, 1);
}
if (_net.coop_leader)
{
    with (o_enemy)
    {
        if (!variable_instance_exists(id, "coop_pd"))
        {
            coop_pd = diss;
        }
        if (_open && HP > 0 && diss < min(coop_pd, coop_pd / 1.5) - 60)
        {
            var _best2 = -1;
            var _bd2 = 110;
            for (var _j = 0; _j < _hn; _j++)
            {
                var _d2 = point_distance(x, y, _hx[_j], _hy[_j]);
                if (_ho[_j] != "" && _d2 < _bd2)
                {
                    _bd2 = _d2;
                    _best2 = _j;
                }
            }
            var _line2 = "13|" + string(real(id)) + "|" + string(floor(drawdir + 180) mod 360);
            if (_best2 >= 0)
            {
                _line2 = "13|" + string(real(id)) + "|" + string(floor(_hd[_best2])) + "|" + _ho[_best2] + "|" + string(floor(_hx[_best2])) + "|" + string(floor(_hy[_best2])) + "|";
                _ho[_best2] = "";
            }
            else
            {
                _line2 += "|-|0|0|";
            }
            ds_list_add(_net.ev_q, _line2);
        }
        coop_pd = diss;
    }
}
if (_open)
{
    for (var _r = 0; _r < _hn; _r++)
    {
        if (_ho[_r] != "")
        {
            ds_list_add(_net.ev_q, "13|-1|" + string(floor(_hd[_r])) + "|" + _ho[_r] + "|" + string(floor(_hx[_r])) + "|" + string(floor(_hy[_r])) + "|");
        }
    }
    with (o_shell)
    {
        if (!variable_instance_exists(id, "coop_k"))
        {
            if (speed > 2 && sprite_exists(sprite_index) && instance_exists(target))
            {
                coop_k = 1;
                var _thrown = (object_index == o_throwed_loot);
                if (point_distance(x, y, target.x, target.y) > 30 - 14 * _thrown)
                {
                    var _what = sprite_get_name(sprite_index);
                    if (_thrown)
                    {
                        var _way = "S";
                        if (is_string(type))
                        {
                            if (type == "spear")
                            {
                                _way = "P";
                            }
                        }
                        _what += ":" + _way + string(floor(image_index));
                    }
                    ds_list_add(_net.ev_q, "14|" + _what + "|" + string(floor(x)) + "|" + string(floor(y)) + "|" + string(floor(target.x)) + "|" + string(floor(target.y - 12)) + "|");
                    _net.ev_wait = min(_net.ev_wait, 1);
                    _net.coop_dbg = "shot sent: " + sprite_get_name(sprite_index);
                }
            }
        }
    }
}

tr_tick -= 1;
if (tr_tick <= 0 && f_age > 60)
{
    tr_tick = 6;
    var _tm = tr_map;
    var _tq = _net.ev_q;
    var _say = (_net.coop_state >= 2 && _gap < 30000 && ds_list_size(_net.ev_q) < 300);
    var _new = tr_ready;
    var _lead = _net.coop_leader;
    var _fk = f_key;
    with (o_trap)
    {
        var _tk = string(real(id));
        var _head = "16|" + object_get_name(object_index) + "|" + string(x) + "|" + string(y) + "|" + _fk + "|";
        if (!ds_map_exists(_tm, _tk))
        {
            ds_map_add(_tm, _tk, _head);
            coop_v = visible;
            coop_d = is_disarm;
            if (_say && _new && !variable_instance_exists(id, "coop_in"))
            {
                if (faction_key == "Player" || (_lead && object_index == o_webtrap))
                {
                    var _kind = "N";
                    if (faction_key == "Player")
                    {
                        _kind = "P";
                    }
                    ds_list_add(_tq, _head + _kind + string(floor(duration)) + "|");
                }
            }
        }
        else
        {
            if (visible && !coop_v && _say)
            {
                ds_list_add(_tq, _head + "R|");
            }
            coop_v = visible;
            if (is_disarm && !coop_d && _say)
            {
                ds_list_add(_tq, _head + "D|");
            }
            if (!is_disarm && coop_d && _say && faction_key == "Player")
            {
                ds_list_add(_tq, _head + "P" + string(floor(duration)) + "|");
            }
            coop_d = is_disarm;
        }
    }
    tr_ready = 1;
    var _log = br_log;
    var _hm = hv_map;
    var _hi = hv_inst;
    with (o_interactive_harvest)
    {
        if (!variable_instance_exists(id, "coop_e"))
        {
            coop_e = is_execute;
        }
        if (is_execute && !coop_e)
        {
            var _bl = "18|" + object_get_name(object_index) + "|" + string(x) + "|" + string(y) + "|" + _fk + "|B|";
            ds_list_add(_log, _bl);
            if (_say)
            {
                ds_list_add(_tq, _bl);
            }
        }
        coop_e = is_execute;
    }
    with (o_abstractGrow)
    {
        var _gk = string(real(id));
        if (!ds_map_exists(_hm, _gk))
        {
            ds_map_add(_hm, _gk, "18|" + object_get_name(object_index) + "|" + string(x) + "|" + string(y) + "|" + _fk + "|G|");
            ds_map_add(_hi, _gk, id);
        }
    }
    var _gs = ds_map_keys_to_array(hv_map);
    for (var _g = 0; _g < array_length(_gs); _g++)
    {
        var _gi = ds_map_find_value(hv_inst, _gs[_g]);
        if (!instance_exists(_gi))
        {
            var _off = 0;
            if (instance_exists(o_cullingController))
            {
                _off = (ds_list_find_index(o_cullingController.deactivatedInstancesList, _gi) >= 0);
            }
            if (!_off)
            {
                ds_list_add(_log, ds_map_find_value(hv_map, _gs[_g]));
                if (_say)
                {
                    ds_list_add(_tq, ds_map_find_value(hv_map, _gs[_g]));
                }
                ds_map_delete(hv_map, _gs[_g]);
                ds_map_delete(hv_inst, _gs[_g]);
            }
        }
    }
    var _ks = ds_map_keys_to_array(tr_map);
    for (var _t = 0; _t < array_length(_ks); _t++)
    {
        if (!instance_exists(real(_ks[_t])))
        {
            if (_say)
            {
                ds_list_add(_tq, ds_map_find_value(tr_map, _ks[_t]) + "X|");
            }
            ds_map_delete(tr_map, _ks[_t]);
        }
    }
}

if (!_net.coop_same || f_age < 70)
{
    rs_done = 0;
}
else
{
    if (!rs_done && _net.coop_leader)
    {
        rs_done = 1;
        dr_all = 1;
        var _cnt = 0;
        for (var _lg = ds_list_size(br_log) - 1; _lg >= 0; _lg--)
        {
            var _ln = ds_list_find_value(br_log, _lg);
            if (_cnt < 200 && string_pos("|" + f_key + "|", _ln) > 0)
            {
                ds_list_add(_net.ev_q, _ln);
                _cnt += 1;
            }
        }
    }
    if (jn_fix)
    {
        jn_fix = 0;
        var _ox = floor(o_player.xx / 26);
        var _oy = floor(o_player.yy / 26);
        if (_ox == floor(_net.ghost_tx / 26) && _oy == floor(_net.ghost_ty / 26))
        {
            var _done = 0;
            for (var _far = 1; _far <= 2; _far++)
            {
                for (var _sx = -1; _sx <= 1; _sx++)
                {
                    for (var _sy = -1; _sy <= 1; _sy++)
                    {
                        var _nx = _ox + _sx;
                        var _ny = _oy + _sy;
                        if (!_done && abs(_sx) + abs(_sy) == _far && _nx > 0 && _ny > 0 && _nx < ds_grid_width(o_controller.posgrid) && _ny < ds_grid_height(o_controller.posgrid))
                        {
                            if (astar_get_cell(o_controller.newgrid, _nx, _ny) >= 0)
                            {
                                _done = 1;
                                with (o_player)
                                {
                                    scr_change_coordinat(_nx * 26 + 13, _ny * 26 + 13);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

if (f_age > 60 && (f_age mod 6) == 0)
{
    event_user(9);
}
event_user(15);
event_user(10);
event_user(14);
event_user(12);
if (_net.coop_state >= 2 && (f_age mod 15) == 0)
{
    event_user(11);
}
todo_tick -= 1;
if (todo_tick <= 0 && f_age > 70 && ds_list_size(todo) > 0)
{
    todo_tick = 10;
    event_user(3);
}
