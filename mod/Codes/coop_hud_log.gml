var _net = o_coop_net.id;
if (lg_busy || !is_string(lg_in) || !instance_exists(o_player))
{
    exit;
}
if (!_net.coop_same || current_time - _net.coop_last_seen > 5000 || ds_list_size(_net.ev_q) > 150 || string_length(lg_in) > 500)
{
    exit;
}
var _own = scr_id_get_name(o_player.id);
var _hit = 0;
if (string_length(_own) > 1)
{
    _hit = string_pos(_own, lg_in);
}
if (!_hit && instance_exists(o_coop_friend))
{
    if (string_length(o_coop_friend.name) > 1)
    {
        _hit = string_pos(o_coop_friend.name, lg_in);
    }
}
if (_hit)
{
    var _line = string_replace_all(lg_in, "|", "/");
    _line = string_replace_all(_line, "\n", " ");
    ds_list_add(_net.ev_q, "11|" + _line + "|0|0|0|0|");
}
