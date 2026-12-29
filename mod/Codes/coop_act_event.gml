var _net = o_coop_net.id;
var _code = ev_p[0];
if (_code == "15" || _code == "16" || _code == "18" || _code == "19" || _code == "25")
{
    if (ds_list_size(todo) > 2000)
    {
        ds_list_delete(todo, 0);
    }
    ds_list_add(todo, _code + "|" + ev_p[1] + "|" + ev_p[2] + "|" + ev_p[3] + "|" + ev_p[4] + "|" + ev_p[5] + "|");
    todo_tick = 0;
    if (_code != "16" && (_code != "19" || ev_p[5] == "DX"))
    {
        ds_list_add(br_log, _code + "|" + ev_p[1] + "|" + ev_p[2] + "|" + ev_p[3] + "|" + ev_p[4] + "|" + ev_p[5] + "|");
    }
    exit;
}
if (_code == "24")
{
    if (as_due == 0 && instance_exists(o_player) && current_time - as_t > 20000)
    {
        as_due = current_time;
    }
    exit;
}
if (_code == "23")
{
    if (_net.coop_leader && instance_exists(o_player) && global.playerGridX != -4)
    {
        var _dx = real(ev_p[1]);
        var _dy = real(ev_p[2]);
        var _df = real(ev_p[3]);
        var _old = scr_globaltile_dungeon_get("DungeonSeed", _dx, _dy);
        if (_df > 0 && _df < 12 && is_string(_old))
        {
            var _rest = _old + "<";
            var _new = "";
            var _set = 0;
            var _n = 0;
            while (string_length(_rest) > 0 || _n < _df)
            {
                var _val = "-4";
                if (string_length(_rest) > 0)
                {
                    var _cut = string_pos("<", _rest);
                    _val = string_copy(_rest, 1, _cut - 1);
                    _rest = string_delete(_rest, 1, _cut);
                }
                _n += 1;
                if (_n == _df && (_val == "-4" || _val == ""))
                {
                    _val = ev_p[4];
                    _set = 1;
                }
                if (_n > 1)
                {
                    _new += "<";
                }
                _new += _val;
            }
            if (_set)
            {
                scr_globaltile_dungeon_set("DungeonSeed", _new, _dx, _dy);
                _net.coop_dbg = "friend entered floor " + string(_df) + " first, I will use his plan";
            }
        }
    }
    exit;
}
if (_code == "21" || _code == "22")
{
    if (ds_list_size(mp_in) < 3000)
    {
        ds_list_add(mp_in, ev_p);
    }
    exit;
}
if (!instance_exists(o_player))
{
    exit;
}
if (_code == "17")
{
    if (dn_on)
    {
        dn_on = 0;
        dn_tick = 0;
        dn_calm = current_time;
        with (o_player)
        {
            HP = max(5, ceil(max_hp * 0.25));
            scr_delete_buff_type(o_physical_debuff);
            stats_is_change = 1;
            image_angle = 0;
            lock_movement = 0;
        }
        event_user(4);
    }
    exit;
}
if (!_net.coop_same)
{
    exit;
}
if (_code == "26")
{
    var _bx = real(ev_p[1]);
    var _by = real(ev_p[2]);
    var _many = 0;
    with (o_burning_decails)
    {
        if (point_distance(x, y, _bx, _by) < 9)
        {
            _many += 1;
        }
    }
    if (_many < 3)
    {
        var _burn = instance_create_depth(_bx, _by, 0, o_burning_decails);
        if (instance_exists(_burn))
        {
            _burn.coop_t = 1;
        }
    }
    exit;
}
if (_code == "27")
{
    var _tk = asset_get_index(ev_p[1]);
    var _tc = real(ev_p[2]);
    if (object_exists(_tk))
    {
        with (_tk)
        {
            if (object_index == _tk && floor(x / 26) * 10000 + floor(y / 26) == _tc)
            {
                var _ta = ds_list_find_index(_net.tl_id, id);
                if (_ta >= 0)
                {
                    ds_list_delete(_net.tl_id, _ta);
                    ds_list_delete(_net.tl_d, _ta);
                    ds_list_delete(_net.tl_n, _ta);
                }
                if (animation_destroy)
                {
                    duration = 0;
                    is_execute = true;
                }
                else
                {
                    instance_destroy();
                }
            }
        }
    }
    exit;
}
if (_code == "20")
{
    if (_net.coop_leader)
    {
        var _kind = asset_get_index(ev_p[1]);
        var _kx = real(ev_p[2]);
        var _ky = real(ev_p[3]);
        var _all = real(ev_p[4]);
        var _npc = -4;
        var _far = 400;
        with (o_NPC)
        {
            if (object_index == _kind && HP > 0 && state != "KO" && state != "transition")
            {
                var _nd = point_distance(xx, yy, _kx, _ky);
                if (_nd < _far)
                {
                    _far = _nd;
                    _npc = id;
                }
            }
        }
        if (instance_exists(_npc))
        {
            with (_npc)
            {
                scr_npc_transition_to_enemy(_all);
                scr_stateAttackAbs(1);
            }
            _net.coop_dbg = "friend's talk angered " + ev_p[1];
        }
    }
    exit;
}
if (_code == "14")
{
    var _pic = ev_p[1];
    var _way = "";
    var _img = 0;
    var _col = string_pos(":", _pic);
    if (_col > 0)
    {
        _way = string_char_at(_pic, _col + 1);
        _img = real(string_delete(_pic, 1, _col + 1));
        _pic = string_copy(_pic, 1, _col - 1);
    }
    var _spr = asset_get_index(_pic);
    if (sprite_exists(_spr) && ds_list_size(sh_list) < 40)
    {
        var _sx = real(ev_p[2]);
        var _sy = real(ev_p[3]);
        var _ex = real(ev_p[4]);
        var _ey = real(ev_p[5]);
        var _fly = array_create(9);
        _fly[7] = _way;
        _fly[8] = _img;
        _fly[0] = _spr;
        _fly[1] = _sx;
        _fly[2] = _sy;
        _fly[3] = _ex;
        _fly[4] = _ey;
        _fly[5] = current_time;
        _fly[6] = max(260, point_distance(_sx, _sy, _ex, _ey) * 2);
        ds_list_add(sh_list, _fly);
        _net.coop_dbg = "shot seen: " + ev_p[1];
        var _by = -4;
        var _bd = 45;
        with (o_unit)
        {
            if (HP > 0 && !is_player(id))
            {
                var _pd = point_distance(x, y - 6, _sx, _sy);
                if (_pd < _bd)
                {
                    _bd = _pd;
                    _by = id;
                }
            }
        }
        if (instance_exists(_by))
        {
            _by.diss = min(300, _by.diss + 120);
            _by.drawdir = point_direction(_sx, _sy, _ex, _ey) + 180;
            if (_way == "")
            {
                with (_by)
                {
                    scr_audio_play_at(choose(snd_arrow_hit_1, snd_arrow_hit_2));
                }
            }
            else
            {
                with (_by)
                {
                    scr_audio_play_at(snd_throw);
                }
            }
        }
    }
    exit;
}
if (_code == "13")
{
    var _who = -4;
    var _dir = real(ev_p[2]);
    if (ev_p[1] == "0")
    {
        if (instance_exists(o_coop_friend))
        {
            _who = o_coop_friend.id;
        }
    }
    else
    {
        if (!_net.coop_leader && ds_map_exists(_net.m_inst, ev_p[1]))
        {
            _who = ds_map_find_value(_net.m_inst, ev_p[1]);
        }
    }
    if (instance_exists(_who))
    {
        _who.diss = max(-300, _who.diss - 250);
        _who.drawdir = _dir + 180;
        if (variable_instance_exists(_who, "coop_pd"))
        {
            _who.coop_pd = -300;
        }
    }
    var _obj = asset_get_index(ev_p[3]);
    if (ev_p[3] != "-" && object_exists(_obj))
    {
        if (!object_is_ancestor(_obj, c_hit_parent))
        {
            exit;
        }
        var _tx = real(ev_p[4]);
        var _ty = real(ev_p[5]);
        var _fx = instance_create_depth(_tx, _ty, -_ty - 60, _obj);
        if (instance_exists(_fx))
        {
            _fx.coop_k = 1;
            _fx.direct = _dir;
            _fx.direction = _dir;
            var _cut = (_obj == o_hit_slash || _obj == o_hit_rapture);
            if (_cut)
            {
                _fx.direction = _dir + 90;
                if (lengthdir_x(10, _dir) > 0.1)
                {
                    _fx.image_xscale = -1;
                }
                if (lengthdir_y(10, _dir) < -0.1)
                {
                    _fx.image_yscale = -1;
                }
            }
            with (_fx)
            {
                if (_obj == o_hit_blunt || _obj == o_hit_blunt2)
                {
                    scr_audio_play_at(choose(snd_unarmed_hit_1, snd_unarmed_hit_2, snd_unarmed_hit_3, snd_unarmed_hit_4));
                }
                else
                {
                    scr_audio_play_at(choose(snd_weapon_slashing_impact_1, snd_weapon_slashing_impact_2, snd_weapon_slashing_impact_3, snd_weapon_slashing_impact_4));
                }
            }
        }
        var _near = -4;
        var _best = 30;
        with (o_unit)
        {
            if (id != _who && HP > 0)
            {
                var _dd = point_distance(x, y - 10, _tx, _ty);
                if (_dd < _best)
                {
                    _best = _dd;
                    _near = id;
                }
            }
        }
        if (instance_exists(_near))
        {
            _near.diss = min(300, _near.diss + 200);
            _near.drawdir = _dir;
        }
    }
}
