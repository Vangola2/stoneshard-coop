var _net = o_coop_net.id;
var _cmd = rs_cmd;
rs_cmd = "";
var _ru = (global.language == 1);
var _skills = (string_pos("нав", _cmd) > 0 || string_pos("Нав", _cmd) > 0 || string_pos("НАВ", _cmd) > 0 || string_pos("skill", _cmd) > 0);
var _stats = (string_pos("стат", _cmd) > 0 || string_pos("Стат", _cmd) > 0 || string_pos("СТАТ", _cmd) > 0 || string_pos("stat", _cmd) > 0);
if (!instance_exists(o_player) || !instance_exists(o_skillmenu) || !instance_exists(o_skill_fast_panel))
{
    exit;
}
var _tell = "";
if (string_pos("/сброс", _cmd) != 1 && string_pos("/Сброс", _cmd) != 1 && string_pos("/СБРОС", _cmd) != 1 && string_pos("/reset", _cmd) != 1)
{
    _tell = "Unknown command. /reset - refund skill and attribute points";
    if (_ru)
    {
        _tell = "Нет такой команды. /сброс - вернуть очки навыков и характеристик";
    }
}
else if (o_player.HP <= 0 || o_player.in_battle > 0 || _net.coop_joint || global.skill_activate || instance_exists(o_smoothRoomChanger) || instance_exists(o_skill_confirm_panel))
{
    _tell = "Not now: only outside of battle";
    if (_ru)
    {
        _tell = "Сейчас нельзя: сброс работает только вне боя";
    }
}
if (_tell != "")
{
    scr_actionsLogUpdate(_tell);
    exit;
}

var _count = 0;
var _kids = ds_list_create();
with (o_skill_category)
{
    for (var _i = 0; _i < array_length(skill); _i++)
    {
        var _one = skill[_i];
        if (!is_string(_one))
        {
            with (_one)
            {
                if (!is_enemy_skill && object_index != o_skill_butchering_ico && object_index != o_pass_skill_halt && object_index != o_pass_skill_resourcefulness)
                {
                    if (is_open)
                    {
                        _count += 1;
                        if (_skills)
                        {
                            if (class == "spell")
                            {
                                if (passive)
                                {
                                    global.open_spells_passive = max(0, global.open_spells_passive - 1);
                                }
                                else
                                {
                                    global.open_spells = max(0, global.open_spells - 1);
                                    if (branch == "arcanistics")
                                    {
                                        global.open_spells_arcane = max(0, global.open_spells_arcane - 1);
                                    }
                                }
                                if (category != "utility")
                                {
                                    global.open_spells_sorcery = max(0, global.open_spells_sorcery - 1);
                                }
                                if (string_count("offensive", string(scr_get_value_Dmap(skill, "Tags"))) > 0)
                                {
                                    global.open_spells_offensive = max(0, global.open_spells_offensive - 1);
                                }
                            }
                            if (scr_get_value_Dmap(skill, "Metacategory") == "weapon" || category == "weapon")
                            {
                                global.open_weapon_skills = max(0, global.open_weapon_skills - 1);
                                if (branch == "swords" || branch == "maces" || branch == "daggers" || branch == "axes")
                                {
                                    global.open_weapon_one_hand_skills = max(0, global.open_weapon_one_hand_skills - 1);
                                }
                            }
                            if (!created_on_start)
                            {
                                if (category == "utility")
                                {
                                    global.open_utility_skills = max(0, global.open_utility_skills - 1);
                                }
                                if (branch == "survival")
                                {
                                    global.open_survival_skill = max(0, global.open_survival_skill - 1);
                                }
                            }
                            if (branch == "bows")
                            {
                                global.open_ranged_skill = max(0, global.open_ranged_skill - 1);
                            }
                            if (branch == "dual wielding")
                            {
                                global.open_dual_skill = max(0, global.open_dual_skill - 1);
                            }
                            if (branch == "armor")
                            {
                                global.open_armor_skill = max(0, global.open_armor_skill - 1);
                            }
                            if (variable_instance_exists(id, "child_skill"))
                            {
                                if (is_real(child_skill))
                                {
                                    if (child_skill > 0)
                                    {
                                        ds_list_add(_kids, child_skill);
                                    }
                                }
                            }
                            is_open = 0;
                        }
                    }
                    if (_skills)
                    {
                        can_learn = 0;
                    }
                }
            }
        }
    }
}
if (_skills)
{
    for (var _k = 0; _k < ds_list_size(_kids); _k++)
    {
        with (ds_list_find_value(_kids, _k))
        {
            if (on_panel)
            {
                if (is_activate)
                {
                    event_perform(2, 10);
                    alarm[10] = -1;
                    scr_guiInteractiveEventPerform(id, 23);
                }
                instance_destroy();
            }
        }
    }
    with (o_skill_fast_panel)
    {
        for (var _a = 0; _a < ds_list_size(skills); _a++)
        {
            var _set = ds_list_find_value(skills, _a);
            for (var _b = 0; _b < ds_list_size(_set); _b++)
            {
                if (ds_list_find_index(_kids, ds_list_find_value(_set, _b)) >= 0)
                {
                    ds_list_set(_set, _b, -4);
                }
            }
        }
    }
    with (o_skillConnectionsRender)
    {
        for (var _p = 0; _p < pointsArrayLength; _p++)
        {
            variable_struct_set(pointsArray[_p], "active", 0);
        }
        for (var _l = 0; _l < linesArrayLength; _l++)
        {
            variable_struct_set(linesArray[_l], "active", 0);
        }
        event_user(0);
    }
    with (o_skill_category)
    {
        event_user(0);
    }
    scr_atr_incr("SP", _count);
}
ds_list_destroy(_kids);

var _points = 0;
var _known = 0;
var _hero = scr_atr("playerClass");
if (is_string(_hero))
{
    var _base = ds_map_find_value(global.classesMap, _hero);
    if (!is_undefined(_base))
    {
        _known = 1;
        var _names = "STR,AGL,PRC,Vitality,WIL,";
        while (string_length(_names) > 0)
        {
            var _cut = string_pos(",", _names);
            var _nm = string_copy(_names, 1, _cut - 1);
            _names = string_delete(_names, 1, _cut);
            var _start = ds_map_find_value(_base, _nm);
            if (!is_undefined(_start))
            {
                var _more = round(scr_atr(_nm) - real(_start));
                if (_more > 0)
                {
                    _points += _more;
                    if (_stats)
                    {
                        scr_atr_set_simple(_nm, real(_start));
                    }
                }
            }
        }
        if (_stats && _points > 0)
        {
            scr_atr_incr("AP", _points);
        }
    }
}
if (_skills || _stats)
{
    scr_atr_calc(o_player);
    with (o_character_panel)
    {
        event_user(10);
    }
    with (o_skill_ico)
    {
        event_user(1);
    }
}
if (_skills)
{
    _tell = "skill points refunded: " + string(_count);
    if (_ru)
    {
        _tell = "возвращено очков навыков: " + string(_count);
    }
}
if (_stats)
{
    if (_tell != "")
    {
        _tell += ", ";
    }
    if (_ru)
    {
        _tell += "возвращено очков характеристик: " + string(_points);
        if (!_known)
        {
            _tell = "не нашел начальные характеристики героя, их сбросить не могу";
        }
    }
    else
    {
        _tell += "attribute points refunded: " + string(_points);
        if (!_known)
        {
            _tell = "starting attributes of this hero are unknown, cannot refund them";
        }
    }
}
if (!_skills && !_stats)
{
    _tell = "Can be refunded: skills " + string(_count) + ", attributes " + string(_points) + ". Type /reset skills or /reset stats";
    if (_ru)
    {
        _tell = "Можно вернуть очков: навыки " + string(_count) + ", характеристики " + string(_points) + ". Напиши /сброс навыки или /сброс статы";
    }
    scr_actionsLogUpdate(_tell);
}
else
{
    scr_actionsLogUpdate("~lg~" + scr_id_get_name(o_player.id) + "~/~: " + _tell);
    _net.coop_dbg = "points reset: skills " + string(_skills) + " " + string(_count) + ", stats " + string(_stats) + " " + string(_points);
}
