if (!instance_exists(o_player))
{
    exit;
}
if (!ds_exists(o_player.Body_Parts_map, 1))
{
    exit;
}
var _ru = (global.language == 1);
var _map = o_player.Body_Parts_map;
var _limb = ["rhand", "lhand", "rlegs", "legs"];
var _all = ["rhand", "lhand", "rlegs", "legs", "head", "tors"];
var _bad = (dn_falls > 1);
for (var _i = 0; _i < 6; _i++)
{
    if (ds_map_exists(_map, _all[_i]))
    {
        if (ds_map_find_value(_map, _all[_i]) <= 25)
        {
            _bad = 1;
        }
    }
}
var _first = "";
var _shift = irandom(3);
for (var _a = 0; _a < 4; _a++)
{
    var _na = _limb[(_a + _shift) mod 4];
    if (_first == "" && ds_map_exists(_map, _na))
    {
        if (ds_map_find_value(_map, _na) > 0)
        {
            _first = _na;
        }
    }
}
var _second = "";
_shift = irandom(5);
for (var _b = 0; _b < 6; _b++)
{
    var _nb = _all[(_b + _shift) mod 6];
    if (_second == "" && _nb != _first && ds_map_exists(_map, _nb))
    {
        if (ds_map_find_value(_map, _nb) > 20)
        {
            _second = _nb;
        }
    }
}
var _goal1 = 10;
var _goal2 = 40;
if (_bad)
{
    _goal1 = 0;
    _goal2 = 20;
}
with (o_player)
{
    scr_delete_buff_type(o_db_bleed_parent);
    if (_first != "")
    {
        scr_injuryChange(id, _first, min(-1, _goal1 - ds_map_find_value(_map, _first)));
    }
    if (_second != "")
    {
        scr_injuryChange(id, _second, min(-1, _goal2 - ds_map_find_value(_map, _second)));
    }
    scr_bodyPartsConditionChange(id);
    scr_pain_change(id, 25);
    scr_psy_change("MoraleSituational", -10, "coop_fall");
    stats_is_change = 1;
}
var _text = "";
for (var _p = 0; _p < 2; _p++)
{
    var _part = _first;
    if (_p == 1)
    {
        _part = _second;
    }
    if (_part != "")
    {
        var _word = _part;
        if (_part == "rhand")
        {
            _word = "right arm";
            if (_ru)
            {
                _word = "правая рука";
            }
        }
        if (_part == "lhand")
        {
            _word = "left arm";
            if (_ru)
            {
                _word = "левая рука";
            }
        }
        if (_part == "rlegs")
        {
            _word = "right leg";
            if (_ru)
            {
                _word = "правая нога";
            }
        }
        if (_part == "legs")
        {
            _word = "left leg";
            if (_ru)
            {
                _word = "левая нога";
            }
        }
        if (_part == "head")
        {
            _word = "head";
            if (_ru)
            {
                _word = "голова";
            }
        }
        if (_part == "tors")
        {
            _word = "torso";
            if (_ru)
            {
                _word = "торс";
            }
        }
        if (_text != "")
        {
            _text += ", ";
        }
        _text += _word;
    }
}
if (_text != "")
{
    var _msg = " gets up with injuries: ";
    if (_ru)
    {
        _msg = " встаёт с травмами: ";
    }
    scr_actionsLogUpdate("~r~" + scr_id_get_name(o_player.id) + "~/~" + _msg + _text);
}
