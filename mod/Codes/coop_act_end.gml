var _net = o_coop_net.id;
if (instance_exists(o_coop_friend))
{
    o_coop_friend.diss /= 1.2;
}
if (!instance_exists(o_player))
{
    exit;
}
var _want = (dn_on || (_net.coop_same && !_net.ghost_down && _net.ghost_hp > 0 && !dn_dead && current_time - _net.coop_last_seen < 5000));
if (_want)
{
    nd_on = 1;
    global.playerNoDeathMode = 1;
}
else
{
    if (nd_on)
    {
        nd_on = 0;
        global.playerNoDeathMode = 0;
    }
}
if (nd_on && !dn_on && o_player.HP <= 1 && o_player.max_hp > 1)
{
    if (current_time - dn_calm > 45000)
    {
        dn_falls = 0;
    }
    dn_on = 1;
    dn_tick = 0;
    dn_rest = current_time;
    dn_left = max(2, 6 - dn_falls * 2);
    dn_falls += 1;
    _net.coop_send_in = 0;
    var _msg = " falls! The friend has " + string(dn_left) + " turns to help";
    if (global.language == 1)
    {
        _msg = " падает! У напарника " + string(dn_left) + " хода/ходов, чтобы помочь";
    }
    scr_actionsLogUpdate("~r~" + scr_id_get_name(o_player.id) + "~/~" + _msg);
}
if (dn_on)
{
    o_player.HP = 1;
    o_player.image_angle = 90;
    o_player.lock_movement = 1;
}
