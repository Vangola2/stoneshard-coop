var _r = -1;
var _px = 0;
var _py = 0;
var _dir = 1;
var _mx = 0;
var _my = 0;
var _name = "";
var _hp = 0;
var _time = -1;
var _rest = 0;
var _boxh = 0;
var _boxo = "";
if (instance_exists(o_coop_box))
{
    _boxh = o_coop_box.b_have;
    _boxo = ";" + o_coop_box.ok_ch + ";" + o_coop_box.ok_st + ";" + o_coop_box.hold;
}
var _mhp = 0;
var _mp = 0;
var _mmp = 0;
var _lvl = 0;
var _down = 0;
var _left = 0;
if (instance_exists(o_coop_act))
{
    _down = o_coop_act.dn_on;
    _left = max(0, o_coop_act.dn_left);
}
if (instance_exists(o_player))
{
    _r = room;
    _hp = o_player.HP;
    if (instance_exists(o_time_controller))
    {
        _time = scr_timeGetTimestamp();
    }
    with (o_Meditative_Attitude)
    {
        if (is_activate)
        {
            _rest = 1;
        }
    }
    _mhp = o_player.max_hp;
    _mp = o_player.MP;
    _mmp = o_player.max_mp;
    _lvl = clamp(floor(o_player.LVL), 0, 255);
    _px = o_player.x;
    _py = o_player.y;
    if (o_player.image_xscale < 0)
    {
        _dir = -1;
    }
    if (variable_global_exists("playerGridX") && variable_global_exists("playerGridY"))
    {
        if (is_real(global.playerGridX) && is_real(global.playerGridY))
        {
            _mx = global.playerGridX;
            _my = global.playerGridY;
        }
    }
}
if (steam_initialised())
{
    _name = string_copy(steam_get_persona_name(), 1, 24);
}
if (instance_exists(o_coop_hud))
{
    _name = o_coop_hud.me_name;
}
buffer_seek(coop_out, 0, 0);
buffer_write(coop_out, 1, 199);
buffer_write(coop_out, 1, 21);
buffer_write(coop_out, 1, 1);
buffer_write(coop_out, 6, coop_uid);
buffer_write(coop_out, 6, _r);
buffer_write(coop_out, 4, _mx);
buffer_write(coop_out, 4, _my);
buffer_write(coop_out, 8, _px);
buffer_write(coop_out, 8, _py);
buffer_write(coop_out, 2, _dir);
buffer_write(coop_out, 1, coop_battle);
buffer_write(coop_out, 4, coop_taken);
buffer_write(coop_out, 6, current_time - coop_since);
buffer_write(coop_out, 8, _hp);
buffer_write(coop_out, 8, _mhp);
buffer_write(coop_out, 8, f_total);
buffer_write(coop_out, 8, hit_ack);
buffer_write(coop_out, 6, f_attacker);
buffer_write(coop_out, 6, look_have);
buffer_write(coop_out, 6, ev_uid);
buffer_write(coop_out, 6, ev_last);
buffer_write(coop_out, 6, mir_have);
buffer_write(coop_out, 6, _time);
buffer_write(coop_out, 1, _rest);
buffer_write(coop_out, 8, _mp);
buffer_write(coop_out, 8, _mmp);
buffer_write(coop_out, 1, _lvl);
buffer_write(coop_out, 1, _down);
buffer_write(coop_out, 1, _left);
var _deep = 0;
if (instance_exists(o_player) && is_real(global.floor_counter))
{
    _deep = global.floor_counter;
}
buffer_write(coop_out, 4, _deep);
var _own = 0;
if (instance_exists(o_player) && !coop_leader && !w_joined)
{
    _own = 1;
}
buffer_write(coop_out, 1, _own);
var _lamp = 0;
var _lx = 0;
var _ly = 0;
if (instance_exists(o_player))
{
    with (o_onUnitEffectCandleFireLight)
    {
        if (ownerIsPlayer && !isDestroyable && instance_exists(light))
        {
            _lamp = 3;
            _lx = light.x - o_player.x;
            _ly = light.y - o_player.y;
        }
    }
    with (o_onUnitEffectLantern)
    {
        if (ownerIsPlayer && !isDestroyable && instance_exists(light))
        {
            _lamp = 2;
            _lx = light.x - o_player.x;
            _ly = light.y - o_player.y;
        }
    }
    with (o_onUnitEffectTorchFireLight)
    {
        if (ownerIsPlayer && !isDestroyable && instance_exists(light))
        {
            _lamp = 1;
            _lx = light.x - o_player.x;
            _ly = light.y - o_player.y;
        }
    }
}
buffer_write(coop_out, 1, _lamp);
buffer_write(coop_out, 2, clamp(round(_lx), -60, 60));
buffer_write(coop_out, 2, clamp(round(_ly), -60, 60));
var _plan = 0;
if (instance_exists(o_coop_act))
{
    _plan = o_coop_act.dg_seed;
}
buffer_write(coop_out, 6, _plan);
buffer_write(coop_out, 6, _boxh);
buffer_write(coop_out, 11, _boxo);
buffer_write(coop_out, 11, _name);
