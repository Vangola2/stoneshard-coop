var _kind = br_code;
br_code = "15";
if (br_echo || !instance_exists(o_player) || !instance_exists(o_coop_net) || f_age < 60)
{
    exit;
}
var _net = o_coop_net.id;
var _line = _kind + "|" + object_get_name(br_obj) + "|" + string(br_x) + "|" + string(br_y) + "|" + f_key + "|0|";
if (ds_list_size(br_log) > 1500)
{
    ds_list_delete(br_log, 0);
}
ds_list_add(br_log, _line);
if (_net.coop_state < 2 || current_time - _net.coop_last_seen > 60000 || ds_list_size(_net.ev_q) > 300)
{
    exit;
}
ds_list_add(_net.ev_q, _line);
