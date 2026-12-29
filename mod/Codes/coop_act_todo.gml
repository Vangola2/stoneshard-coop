var _net = o_coop_net.id;
var _keep = ds_list_create();
for (var _i = 0; _i < ds_list_size(todo); _i++)
{
    var _line = ds_list_find_value(todo, _i);
    var _p = array_create(6);
    for (var _k = 0; _k < 6; _k++)
    {
        var _cut = string_pos("|", _line);
        _p[_k] = string_copy(_line, 1, _cut - 1);
        _line = string_delete(_line, 1, _cut);
    }
    if (_p[4] == f_key)
    {
        ds_list_delete(todo, _i);
        _i -= 1;
        var _obj = asset_get_index(_p[1]);
        var _x = real(_p[2]);
        var _y = real(_p[3]);
        if (object_exists(_obj) && _p[0] == "15")
        {
            var _hit = -4;
            var _best = 20;
            with (_obj)
            {
                if (object_index == _obj && variable_instance_exists(id, "HP"))
                {
                    var _dd = point_distance(x, y, _x, _y);
                    if (_dd < _best && HP > 0)
                    {
                        _best = _dd;
                        _hit = id;
                    }
                }
            }
            if (_hit == -4 && instance_exists(o_cullingController))
            {
                var _far = o_cullingController.deactivatedInstancesList;
                for (var _c = 0; _c < ds_list_size(_far); _c++)
                {
                    var _in = ds_list_find_value(_far, _c);
                    if (_in.object_index == _obj)
                    {
                        var _d2 = point_distance(_in.x, _in.y, _x, _y);
                        if (_d2 < _best)
                        {
                            _best = _d2;
                            _hit = _in;
                        }
                    }
                }
            }
            if (_hit != -4)
            {
                _hit.coop_b = 1;
                _hit.loot_script = -4;
                _hit.loot_script_key = "";
                _hit.is_execute = 0;
                _hit.last_attacker = -4;
                _hit.can_broke = 1;
                _hit.HP = 0;
            }
        }
        if (object_exists(_obj) && _p[0] == "25")
        {
            var _grave = -4;
            with (_obj)
            {
                if (object_index == _obj && point_distance(x, y, _x, _y) < 6)
                {
                    _grave = id;
                }
            }
            if (_grave != -4)
            {
                with (_grave)
                {
                    coop_b = 1;
                    event_user(2);
                }
                _net.coop_dbg = "friend dug up a grave";
            }
            else
            {
                if (instance_exists(o_cullingController))
                {
                    var _gl = o_cullingController.deactivatedInstancesList;
                    for (var _g = 0; _g < ds_list_size(_gl); _g++)
                    {
                        var _gin = ds_list_find_value(_gl, _g);
                        if (_gin.object_index == _obj)
                        {
                            if (point_distance(_gin.x, _gin.y, _x, _y) < 6)
                            {
                                _grave = _gin;
                            }
                        }
                    }
                }
                if (_grave != -4)
                {
                    ds_list_add(_keep, _p[0] + "|" + _p[1] + "|" + _p[2] + "|" + _p[3] + "|" + _p[4] + "|" + _p[5] + "|");
                }
            }
        }
        if (object_exists(_obj) && _p[0] == "18")
        {
            var _plant = -4;
            with (_obj)
            {
                if (object_index == _obj && point_distance(x, y, _x, _y) < 6)
                {
                    _plant = id;
                }
            }
            if (_plant != -4)
            {
                if (_p[5] == "B")
                {
                    with (_plant)
                    {
                        if (!is_execute)
                        {
                            instance_destroy(highsign);
                            highsign = -4;
                            mask_index = s_empty;
                            image_index = 1;
                            is_execute = true;
                            coop_e = 1;
                            scr_unitInterractImpact();
                        }
                    }
                }
                else
                {
                    ds_map_delete(hv_map, string(real(_plant)));
                    ds_map_delete(hv_inst, string(real(_plant)));
                    with (_plant)
                    {
                        instance_destroy();
                    }
                }
            }
            else
            {
                if (instance_exists(o_cullingController))
                {
                    var _hid = o_cullingController.deactivatedInstancesList;
                    for (var _h = 0; _h < ds_list_size(_hid); _h++)
                    {
                        var _hin = ds_list_find_value(_hid, _h);
                        if (_hin.object_index == _obj)
                        {
                            if (point_distance(_hin.x, _hin.y, _x, _y) < 6)
                            {
                                _plant = _hin;
                            }
                        }
                    }
                }
                if (_plant != -4)
                {
                    ds_list_add(_keep, _p[0] + "|" + _p[1] + "|" + _p[2] + "|" + _p[3] + "|" + _p[4] + "|" + _p[5] + "|");
                }
            }
        }
        if (object_exists(_obj) && _p[0] == "19")
        {
            var _w = _p[5];
            var _thing = -4;
            with (_obj)
            {
                if (object_index == _obj && point_distance(x, y, _x, _y) < 6)
                {
                    _thing = id;
                }
            }
            if (string_char_at(_w, 1) == "D" && _thing != -4 && object_is_ancestor(_obj, o_door_parent))
            {
                if (_w == "DX")
                {
                    ds_map_delete(dr_map, string(real(_thing)));
                    _thing.destroyed = 1;
                }
                else
                {
                    var _need = (string_char_at(_w, 2) == "1");
                    var _lk = (string_char_at(_w, 3) == "1");
                    var _crypt = object_is_ancestor(_obj, o_cryptdoor_parent);
                    var _busy = 0;
                    if (!_need)
                    {
                        with (o_unit)
                        {
                            if (floor(xx / 26) == floor(_x / 26) && floor(yy / 26) == floor(_y / 26))
                            {
                                _busy = 1;
                            }
                        }
                    }
                    with (_thing)
                    {
                        var _cur = (is_execute > 0);
                        if (image_speed > 0)
                        {
                            _cur = 1;
                        }
                        if (image_speed < 0)
                        {
                            _cur = 0;
                        }
                        is_lock = _lk;
                        if (_need && !_cur)
                        {
                            bugsSpawned = 1;
                            is_lock = 0;
                            if (_crypt)
                            {
                                scr_audio_play_at(snd_cryptdoor_vertical);
                                image_speed = 1;
                                mask_index = s_empty;
                            }
                            else
                            {
                                scr_audio_play_at(sound_open);
                                image_speed = 0.5;
                                is_visisble_lock = 0;
                            }
                        }
                        if (!_need && _cur && !_busy && !_crypt)
                        {
                            scr_audio_play_at(sound_close);
                            image_speed = -0.5;
                        }
                        var _end = (is_execute > 0);
                        if (image_speed > 0)
                        {
                            _end = 1;
                        }
                        if (image_speed < 0)
                        {
                            _end = 0;
                        }
                        coop_dv = "D" + string(real(_end)) + string(real(is_lock > 0));
                    }
                }
            }
            if (string_char_at(_w, 1) == "F" && object_is_ancestor(_obj, o_campfire_parent))
            {
                var _lit = (string_char_at(_w, 2) == "1");
                if (_thing == -4 && _obj == o_campfire_crafted)
                {
                    _thing = instance_create_depth(_x, _y, 0, o_campfire_crafted);
                    if (instance_exists(_thing))
                    {
                        _thing.image_speed = 0;
                        _thing.coop_dv = "F0";
                    }
                }
                if (_thing != -4)
                {
                    with (_thing)
                    {
                        if (_lit && image_speed == 0)
                        {
                            scr_audio_play_at(snd_kindle_fire);
                            image_speed = 0.8;
                        }
                        if (!_lit && image_speed != 0)
                        {
                            scr_audio_play_at(snd_kindle_fire_off);
                            image_speed = 0;
                            image_index = 0;
                        }
                        coop_dv = _w;
                    }
                }
            }
        }
        if (object_exists(_obj) && _p[0] == "16")
        {
            if (object_is_ancestor(_obj, o_trap))
            {
                var _what = string_copy(_p[5], 1, 1);
                var _trap = -4;
                with (_obj)
                {
                    if (object_index == _obj && point_distance(x, y, _x, _y) < 6)
                    {
                        _trap = id;
                    }
                }
                if (_what == "P" || _what == "N")
                {
                    if (!instance_exists(_trap))
                    {
                        _trap = instance_create_depth(_x, _y, 0, _obj);
                        if (instance_exists(_trap))
                        {
                            _trap.coop_in = 1;
                        }
                    }
                    if (instance_exists(_trap))
                    {
                        var _dur = real(string_delete(_p[5], 1, 1));
                        with (_trap)
                        {
                            visible = true;
                            locate = 1;
                            image_alpha = 1;
                            is_disarm = 0;
                            duration = _dur;
                            if (_what == "P")
                            {
                                faction_key = "Player";
                            }
                            if (_obj == o_bear_trap)
                            {
                                image_index = image_number - 1;
                                image_speed = -1;
                                alarm[0] = -1;
                            }
                            coop_v = 1;
                            coop_d = 0;
                        }
                    }
                }
                else
                {
                    if (instance_exists(_trap))
                    {
                        if (_what == "R")
                        {
                            _trap.visible = true;
                            _trap.locate = 1;
                            _trap.coop_v = 1;
                        }
                        if (_what == "D")
                        {
                            with (_trap)
                            {
                                visible = true;
                                locate = 1;
                                is_disarm = 1;
                                diss = 200;
                                if (image_number > 1 && play_animation)
                                {
                                    image_speed = 1;
                                }
                                coop_v = 1;
                                coop_d = 1;
                                scr_audio_play_at(sound_dmg);
                            }
                        }
                        if (_what == "X")
                        {
                            ds_map_delete(tr_map, string(real(_trap)));
                            with (_trap)
                            {
                                instance_destroy();
                            }
                        }
                    }
                }
            }
        }
    }
}
for (var _z = 0; _z < ds_list_size(_keep); _z++)
{
    ds_list_add(todo, ds_list_find_value(_keep, _z));
}
ds_list_destroy(_keep);
