var _net = o_coop_net.id;
var _in = _net.coop_in;
var _room = buffer_read(_in, 6);
var _n = buffer_read(_in, 1);
if (!_net.coop_same || _net.coop_leader || !_net.m_ready || _room != room || !instance_exists(o_player))
{
    exit;
}
var _now = current_time;
for (var _i = 0; _i < _n; _i++)
{
    var _u = string(real(buffer_read(_in, 6)));
    var _bn = buffer_read(_in, 1);
    var _bo = array_create(_bn + 1);
    var _bd = array_create(_bn + 1);
    var _bs = array_create(_bn + 1);
    for (var _r = 0; _r < _bn; _r++)
    {
        _bo[_r] = buffer_read(_in, 3);
        _bd[_r] = buffer_read(_in, 4);
        _bs[_r] = buffer_read(_in, 1);
    }
    var _pc = buffer_read(_in, 1);
    var _pn = array_create(_pc + 1);
    var _pv = array_create(_pc + 1);
    for (var _q = 0; _q < _pc; _q++)
    {
        _pn[_q] = buffer_read(_in, 11);
        _pv[_q] = buffer_read(_in, 8);
    }
    var _p = -4;
    if (ds_map_exists(_net.m_inst, _u) && !ds_map_exists(_net.m_killed, _u))
    {
        _p = ds_map_find_value(_net.m_inst, _u);
    }
    var _go = 0;
    if (instance_exists(_p))
    {
        _go = (_p.HP > 0);
    }
    if (_go)
    {
        for (var _b = ds_list_size(_p.buffs) - 1; _b >= 0; _b--)
        {
            var _f = -4;
            if (_b < ds_list_size(_p.buffs))
            {
                _f = ds_list_find_value(_p.buffs, _b);
            }
            if (instance_exists(_f))
            {
                fx_ask = _f.object_index;
                event_user(7);
                if (fx_yes && !object_is_ancestor(fx_ask, o_debuff))
                {
                    if (instance_exists(_f.owner))
                    {
                        if (is_player(_f.owner))
                        {
                            fx_yes = 0;
                            for (var _w = 0; _w < _bn; _w++)
                            {
                                if (_bo[_w] == fx_ask)
                                {
                                    _bo[_w] = -1;
                                }
                            }
                        }
                    }
                }
                if (fx_yes)
                {
                    var _at = -1;
                    for (var _k = 0; _k < _bn; _k++)
                    {
                        if (_bo[_k] == fx_ask)
                        {
                            _at = _k;
                        }
                    }
                    if (_at >= 0)
                    {
                        _bo[_at] = -1;
                        _f.coop_ok = 1;
                        var _mine = 0;
                        if (variable_instance_exists(_f, "coop_t1"))
                        {
                            _mine = (_now - _f.coop_t1 < 2500);
                        }
                        if (!_mine && (_f.duration != _bd[_at] || _f.stage != _bs[_at]))
                        {
                            var _step = (_f.stage != _bs[_at]);
                            _f.duration = _bd[_at];
                            _f.stage = _bs[_at];
                            _f.coop_d = _f.duration;
                            _f.coop_s = _f.stage;
                            if (_step)
                            {
                                with (_f)
                                {
                                    event_user(5);
                                }
                                _p.stats_is_change = 1;
                            }
                        }
                    }
                    else if (_f.have_duration || object_is_ancestor(fx_ask, o_debuff))
                    {
                        if (!variable_instance_exists(_f, "coop_t1"))
                        {
                            _f.coop_t1 = _now;
                        }
                        if (_now - _f.coop_t1 > 2500)
                        {
                            if (_f.duration <= 1.5)
                            {
                                _f.duration = 0;
                            }
                            with (_f)
                            {
                                instance_destroy();
                            }
                            _p.stats_is_change = 1;
                        }
                    }
                }
            }
        }
        for (var _a = 0; _a < _bn; _a++)
        {
            var _obj = _bo[_a];
            var _hold = 0;
            var _vn = "coop_no_" + string(_obj);
            if (_obj >= 0)
            {
                if (variable_instance_exists(_p, _vn))
                {
                    _hold = (_now - variable_instance_get(_p, _vn) < 4000);
                }
                if (!object_exists(_obj))
                {
                    _hold = 1;
                }
            }
            if (_obj >= 0 && !_hold)
            {
                variable_instance_set(_p, _vn, _now);
                var _own = _p;
                if (object_is_ancestor(_obj, o_debuff) && instance_exists(o_coop_friend))
                {
                    _own = o_coop_friend.id;
                }
                with (_own)
                {
                    scr_effect_create(_obj, _bd[_a], _p, _own, _bs[_a]);
                }
                if (instance_exists(_p))
                {
                    for (var _s = 0; _s < ds_list_size(_p.buffs); _s++)
                    {
                        var _g = ds_list_find_value(_p.buffs, _s);
                        if (instance_exists(_g))
                        {
                            if (_g.object_index == _obj)
                            {
                                _g.duration = _bd[_a];
                                _g.stage = _bs[_a];
                                _g.coop_d = _bd[_a] + 1;
                                _g.coop_s = _bs[_a];
                                _g.coop_t1 = _now - 100000;
                                with (_g)
                                {
                                    event_user(5);
                                }
                            }
                        }
                    }
                    _p.stats_is_change = 1;
                }
            }
        }
        var _bt = 0;
        if (instance_exists(_p))
        {
            if (variable_instance_exists(_p, "coop_bt"))
            {
                _bt = (_now - _p.coop_bt < 2500);
            }
        }
        if (instance_exists(_p) && !_bt)
        {
            for (var _c = 0; _c < _pc; _c++)
            {
                if (ds_map_exists(_p.Body_Parts_map, _pn[_c]))
                {
                    var _dif = _pv[_c] - ds_map_find_value(_p.Body_Parts_map, _pn[_c]);
                    if (abs(_dif) > 0.5)
                    {
                        with (_p)
                        {
                            scr_injuryChange(id, _pn[_c], _dif);
                            ds_map_set(Body_Parts_map, _pn[_c], _pv[_c]);
                            scr_bodyPartsConditionChange(id);
                            stats_is_change = 1;
                        }
                        variable_instance_set(_p, "coop_bp_" + _pn[_c], _pv[_c]);
                    }
                }
            }
        }
    }
}
