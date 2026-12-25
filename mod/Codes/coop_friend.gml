f_engaged = 0;
if (instance_exists(f_skill))
{
    f_skill.target_group = f_skill_group;
}
f_skill = -4;
if (!coop_same || ghost_max <= 0 || !instance_exists(o_player) || !instance_exists(o_controller))
{
    if (instance_exists(o_coop_friend))
    {
        var _gone = o_coop_friend.id;
        with (o_enemy)
        {
            if (target == _gone)
            {
                target = -4;
                if (state == "npc combat")
                {
                    state = "alarm";
                }
            }
        }
        with (o_coop_friend)
        {
            is_full_destroy = 0;
            is_destroy_collision_clear = 0;
            instance_destroy();
        }
    }
    exit;
}

var _px = floor(ghost_tx / 26) * 26 + 13;
var _py = floor(ghost_ty / 26) * 26 + 13;
if (!instance_exists(o_coop_friend))
{
    var _made = instance_create_depth(_px, _py, 0, o_coop_friend);
    _made.HP = max(1, ceil(ghost_hp));
    f_last = _made.HP;
    _made.coop_px = _made.xx;
    _made.coop_py = _made.yy;
}
var _f = o_coop_friend.id;
var _mate = 0;
var _foe = 0;
var _src = _f.last_attacker;
for (var _up = 0; _up < 4; _up++)
{
    if (instance_exists(_src) && !_foe)
    {
        if (object_is_ancestor(_src.object_index, o_enemy))
        {
            _foe = 1;
        }
        else
        {
            if (!is_player(_src) && variable_instance_exists(_src, "owner"))
            {
                _src = _src.owner;
            }
            else
            {
                if (is_player(_src))
                {
                    _mate = 1;
                }
                _src = -4;
            }
        }
    }
}
if (!coop_leader)
{
    _foe = 0;
}
if (_f.HP < f_last - 0.01 && (_foe || _mate))
{
    f_total += f_last - _f.HP;
    f_attacker = 0;
    if (_foe && instance_exists(_src))
    {
        f_attacker = real(_src);
    }
    coop_dbg = "friend was hit for " + string(f_last - _f.HP);
    coop_send_in = 0;
}
_f.max_hp = max(1, round(ghost_max));
_f.bHP = _f.max_hp;
_f.HP = max(0, min(_f.max_hp, ceil(ghost_hp - (f_total - ghost_ack))));
if (ds_exists(_f.Body_Parts_map, 1))
{
    var _bk = ds_map_find_first(_f.Body_Parts_map);
    while (!is_undefined(_bk))
    {
        var _bd = _f.injury_point - ds_map_find_value(_f.Body_Parts_map, _bk);
        if (_bd > 0.01 && (_foe || _mate))
        {
            var _wear = 0;
            var _by = "0";
            if (_foe)
            {
                _by = string(real(_src));
            }
            if (is_real(_f.duration_damage))
            {
                _wear = _f.duration_damage * 0.1;
            }
            ds_list_add(ev_q, "2|" + _bk + "|" + string_format(_bd, 1, 3) + "|" + string_format(_wear, 1, 4) + "|" + _by + "|0|");
        }
        ds_map_set(_f.Body_Parts_map, _bk, _f.injury_point);
        _bk = ds_map_find_next(_f.Body_Parts_map, _bk);
    }
}
for (var _bi = ds_list_size(_f.buffs) - 1; _bi >= 0; _bi--)
{
    var _bf = ds_list_find_value(_f.buffs, _bi);
    if (!is_undefined(_bf) && instance_exists(_bf))
    {
        var _bn = object_get_name(_bf.object_index);
        if (object_is_ancestor(_bf.object_index, o_debuff) && _bn != "o_db_wormhole")
        {
            var _bo = _bf.owner;
            var _by = "";
            if (instance_exists(_bo))
            {
                if (object_is_ancestor(_bo.object_index, o_enemy))
                {
                    if (coop_leader)
                    {
                        _by = string(real(_bo));
                    }
                }
                else
                {
                    if (is_player(_bo) || (real(_bo) == real(_f) && string_pos("," + _bn + ",", ",o_db_daze,o_db_confuse,o_db_nause,o_db_stun,o_db_stagger,o_db_immob,o_db_mute,") > 0))
                    {
                        _by = "0";
                    }
                }
            }
            if (_by != "" && string_pos("o_db_inj", _bn) == 0 && _bn != "o_db_knockbacked" && _bn != "o_db_chain_struck")
            {
                ds_list_add(ev_q, "1|" + _bn + "|" + string(_bf.duration) + "|" + string(_bf.stage) + "|" + _by + "|0|");
                coop_dbg = "friend got " + _bn;
                ds_list_add(ft_name, scr_actionsLogGetName(_bf));
                ds_list_add(ft_time, current_time);
            }
            _bf.actionsLogDrop = 0;
            if (_bn == "o_db_stasis")
            {
                _bf.save_counter = 0;
            }
            with (_bf)
            {
                instance_destroy();
            }
        }
        if (_bn == "o_b_seal_reflection")
        {
            if (!variable_instance_exists(_bf, "coop_told"))
            {
                _bf.coop_told = 1;
                ds_list_add(ev_q, "1|" + _bn + "|" + string(_bf.duration) + "|" + string(_bf.stage) + "|0|0|");
                coop_dbg = "friend got " + _bn;
            }
        }
    }
}
var _wash = 0;
with (o_seal_of_cleansing)
{
    if (!variable_instance_exists(id, "coop_told") && instance_exists(owner) && instance_exists(target))
    {
        if (is_player(owner) && object_is_ancestor(target.object_index, o_unit))
        {
            if (target == _f || scr_tile_distance(_f, target) == 1)
            {
                coop_told = 1;
                _wash = 1;
            }
        }
    }
}
if (_wash)
{
    ds_list_add(ev_q, "9|0|0|0|0|0|");
    coop_dbg = "friend was cleansed";
}
if (_f.xx != _f.coop_px || _f.yy != _f.coop_py)
{
    var _kx = floor(_f.xx / 26);
    var _ky = floor(_f.yy / 26);
    if (_kx >= 0 && _ky >= 0 && _kx < ds_grid_width(o_controller.posgrid) && _ky < ds_grid_height(o_controller.posgrid))
    {
        if (ds_grid_get(o_controller.posgrid, _kx, _ky) == _f)
        {
            ds_grid_set(o_controller.posgrid, _kx, _ky, -4);
            scr_collision_clear(o_controller.newgrid, _kx, _ky, 1);
        }
        ds_list_add(ev_q, "3|0|" + string(_f.xx) + "|" + string(_f.yy) + "|0|0|");
        ghost_tx = _f.xx;
        ghost_ty = _f.yy;
        f_hold = ev_first + ds_list_size(ev_q) - 1;
        f_hold_x = _f.xx;
        f_hold_y = _f.yy;
        f_hold_t = current_time;
        coop_send_in = 0;
        _px = _kx * 26 + 13;
        _py = _ky * 26 + 13;
        coop_dbg = "friend was moved";
    }
}
_f.coop_px = _px;
_f.coop_py = _py;
f_last = _f.HP;
_f.Stun_Immunity = 0;
_f.last_attacker = -4;
_f.x = _px;
_f.y = _py;
_f.xx = _px;
_f.yy = _py;
_f.draw_x = _px;
_f.draw_y = _py;
if (_f.grid_x != floor(_px / 26) || _f.grid_y != floor(_py / 26))
{
    _f.xPreviousTurn = _f.grid_x;
    _f.yPreviousTurn = _f.grid_y;
}
_f.grid_x = floor(_px / 26);
_f.grid_y = floor(_py / 26);
if (ghost_name != "")
{
    _f.name = ghost_name;
}

if (f_fix > 0)
{
    f_fix -= 1;
    if (f_fix == 0)
    {
        var _stuck = 0;
        var _ox = floor(o_player.xx / 26);
        var _oy = floor(o_player.yy / 26);
        with (o_enemy)
        {
            if (HP > 0 && floor(xx / 26) == _ox && floor(yy / 26) == _oy)
            {
                _stuck = 1;
            }
        }
        if (_stuck)
        {
            var _done = 0;
            for (var _sx = -1; _sx <= 1; _sx++)
            {
                for (var _sy = -1; _sy <= 1; _sy++)
                {
                    if (!_done && _ox + _sx > 0 && _oy + _sy > 0 && _ox + _sx < ds_grid_width(o_controller.posgrid) && _oy + _sy < ds_grid_height(o_controller.posgrid))
                    {
                        if (astar_get_cell(o_controller.newgrid, _ox + _sx, _oy + _sy) >= 0)
                        {
                            _done = 1;
                            with (o_player)
                            {
                                scr_change_coordinat((_ox + _sx) * 26 + 13, (_oy + _sy) * 26 + 13);
                            }
                        }
                    }
                }
            }
        }
    }
}

var _bounce = 0;
with (o_tempest)
{
    if (instance_exists(owner))
    {
        if (is_player(owner) && target != _f)
        {
            _bounce = 1;
        }
    }
}
if (_bounce)
{
    _f.visible = 0;
    f_hid = 1;
}
else
{
    if (f_hid)
    {
        f_hid = 0;
        _f.visible = 1;
    }
}

if (global.skill_activate)
{
    if (collision_point(mouse_x, mouse_y, _f, 0, 0))
    {
        var _cell = (floor(mouse_x / 26) == _f.grid_x && floor(mouse_y / 26) == _f.grid_y);
        if (_cell || !collision_point(mouse_x, mouse_y, o_enemy, 0, 0))
        {
            var _act = -4;
            with (o_skill)
            {
                if (is_activate && (pointed == "Target Object" || pointed == "Target Ally"))
                {
                    if (target_group == -4 || target_group == o_enemy)
                    {
                        _act = id;
                    }
                }
            }
            if (instance_exists(_act))
            {
                f_skill = _act;
                f_skill_group = _act.target_group;
                _act.target_group = o_coop_friend;
            }
        }
    }
}

if (!coop_leader)
{
    exit;
}

f_tick -= 1;
var _pick = (f_tick <= 0);
if (_pick)
{
    f_tick = 8;
}
var _me = o_player.id;
var _alive = (_f.HP > 0 && !ghost_down);
var _fell = 0;
if (instance_exists(o_coop_act))
{
    _fell = o_coop_act.dn_on;
}
var _n = 0;
var _hot = 0;
var _now = o_controller.turns;
with (o_enemy)
{
    if ((!is_o_NPC_ancestor || (is_player_enemy && !is_neutral && (state == "attack" || state == "npc combat"))) && !isFakeMob && HP > 0 && ai_is_on)
    {
        if (_pick && !is_neutral && state != "flee")
        {
            if (!scr_is_prey_animal())
            {
                var _df = scr_tile_distance(id, _f);
                var _dp = scr_tile_distance(id, _me);
                var _mad = 0;
                if (variable_instance_exists(id, "coop_mad"))
                {
                    _mad = (coop_mad > _now && coop_mad <= _now + 8);
                }
                var _sf = scr_enemy_vision_check(_f, id, 1);
                if (_sf && target == _f)
                {
                    coop_mad = _now + 4;
                }
                if (_alive && (_sf || _mad) && (_fell || !scr_enemy_vision_check(_me, id, 1) || _df < _dp || (target == _f && _df <= _dp + 1)))
                {
                    target = _f;
                    scr_stateNPCCombatAbs();
                }
                else
                {
                    if (target == _f)
                    {
                        target = _me;
                        if (scr_enemy_vision_check(_me, id, 1))
                        {
                            scr_stateAttackAbs();
                        }
                        else
                        {
                            is_absolute_state_transition = 0;
                            state = "alarm";
                        }
                    }
                }
            }
        }
        if (target == _f && !scr_is_prey_animal())
        {
            _n += 1;
        }
        if (_pick && !is_neutral && !is_o_NPC_ancestor && !scr_is_prey_animal())
        {
            if (state == "attack" || state == "npc combat" || state == "alarm" || state == "search")
            {
                if (min(scr_tile_distance(id, _f), scr_tile_distance(id, _me)) <= 14)
                {
                    _hot += 1;
                }
            }
        }
    }
}
f_engaged = _n;
if (_pick)
{
    f_hot = _hot;
}
