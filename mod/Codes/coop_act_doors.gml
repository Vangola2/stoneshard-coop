var _net = o_coop_net.id;
var _q = _net.ev_q;
var _fk = f_key;
var _log = br_log;
var _say = (_net.coop_state >= 2 && current_time - _net.coop_last_seen < 30000 && ds_list_size(_q) < 300);
var _all = dr_all;
dr_all = 0;
var _dm = dr_map;
with (o_door_parent)
{
    var _nm = object_get_name(object_index);
    if (string_pos("3lock", _nm) == 0 && string_pos("Bastion_Jail", _nm) == 0)
    {
        var _on = is_execute;
        if (image_speed > 0)
        {
            _on = 1;
        }
        if (image_speed < 0)
        {
            _on = 0;
        }
        var _st = "D" + string(real(_on > 0)) + string(real(is_lock > 0));
        var _head = "19|" + _nm + "|" + string(x) + "|" + string(y) + "|" + _fk + "|";
        var _first = 0;
        if (!variable_instance_exists(id, "coop_dv"))
        {
            coop_dv = _st;
            _first = 1;
        }
        if (!ds_map_exists(_dm, string(real(id))))
        {
            ds_map_add(_dm, string(real(id)), _head);
        }
        if (_say && (_all || (!_first && _st != coop_dv)))
        {
            ds_list_add(_q, _head + _st + "|");
        }
        coop_dv = _st;
    }
}
with (o_campfire_parent)
{
    if (string_pos("aravan", object_get_name(object_index)) == 0)
    {
        var _fs = "F" + string(real(image_speed != 0));
        var _fh = "19|" + object_get_name(object_index) + "|" + string(x) + "|" + string(y) + "|" + _fk + "|";
        var _fresh = 0;
        if (!variable_instance_exists(id, "coop_dv"))
        {
            coop_dv = _fs;
            _fresh = (object_index == o_campfire_crafted);
        }
        if (_say && (_all || _fresh || _fs != coop_dv))
        {
            ds_list_add(_q, _fh + _fs + "|");
        }
        coop_dv = _fs;
    }
}
var _ks = ds_map_keys_to_array(dr_map);
for (var _t = 0; _t < array_length(_ks); _t++)
{
    if (!instance_exists(real(_ks[_t])))
    {
        var _ln = ds_map_find_value(dr_map, _ks[_t]) + "DX|";
        ds_list_add(_log, _ln);
        if (_say)
        {
            ds_list_add(_q, _ln);
        }
        ds_map_delete(dr_map, _ks[_t]);
    }
}
