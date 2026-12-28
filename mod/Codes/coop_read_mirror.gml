var _id = buffer_read(coop_in, 6);
var _len = buffer_read(coop_in, 3);
var _data = buffer_tell(coop_in);
if (!global.coop_guest || coop_leader || _id == mir_have || _len <= 0 || _len > 30000)
{
    exit;
}
var _zip = buffer_create(_len, 0, 1);
buffer_copy(coop_in, _data, _len, _zip, 0);
var _raw = buffer_decompress(_zip);
buffer_delete(_zip);
if (_raw < 0)
{
    exit;
}
mir_have = _id;
buffer_seek(_raw, 0, 0);
var _key = buffer_read(_raw, 11);
var _map = json_decode(buffer_read(_raw, 11));
buffer_delete(_raw);
if (_map < 0)
{
    exit;
}
if (_key == "#V" && instance_exists(o_coop_van))
{
    o_coop_van.v_map = _map;
    with (o_coop_van)
    {
        event_user(2);
    }
}
if (_key == "#T" && instance_exists(o_coop_van))
{
    o_coop_van.v_map = json_decode(ds_map_find_value(_map, "v"));
    with (o_coop_van)
    {
        event_user(2);
        tr_type = ds_map_find_value(_map, "type");
        tr_hours = ds_map_find_value(_map, "hours");
        tr_room = ds_map_find_value(_map, "room");
        tr_x = ds_map_find_value(_map, "x");
        tr_y = ds_map_find_value(_map, "y");
        tr_tag = ds_map_find_value(_map, "tag");
        tr_on = 1;
    }
    for (var _tn = 0; _tn < 2; _tn++)
    {
        if (ds_map_exists(_map, "k" + string(_tn)))
        {
            var _tk = ds_map_find_value(_map, "k" + string(_tn));
            var _tv = json_decode(ds_map_find_value(_map, "j" + string(_tn)));
            if (_tv >= 0)
            {
                if (ds_map_exists(global.globalmapLocationsDataMap, _tk))
                {
                    ds_map_delete(global.globalmapLocationsDataMap, _tk);
                }
                ds_map_add_map(global.globalmapLocationsDataMap, _tk, _tv);
            }
        }
    }
    ds_map_destroy(_map);
}
if (_key == "#Q")
{
    var _names = ds_map_keys_to_array(_map);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _nm = _names[_i];
        if (ds_map_is_map(_map, _nm))
        {
            if (ds_map_exists(global.questsDataMap, _nm))
            {
                ds_map_delete(global.questsDataMap, _nm);
            }
            ds_map_add_map(global.questsDataMap, _nm, ds_map_find_value(_map, _nm));
        }
    }
}
if (_key == "#C")
{
    if (ds_map_is_list(_map, "contractsDatabaseList") && ds_map_is_list(_map, "contractsDataList"))
    {
        ds_map_delete(global.saveDataMap, "contractsDataMap");
        ds_map_add_map(global.saveDataMap, "contractsDataMap", _map);
        global.contractsDatabaseList = ds_map_find_value(_map, "contractsDatabaseList");
        global.contractsDataList = ds_map_find_value(_map, "contractsDataList");
        with (o_time_controller)
        {
            contract_list = global.contractsDataList;
        }
        var _ct = ds_map_find_value(global.journalDataMap, "diaryTask");
        if (is_real(_ct) && instance_exists(o_time_controller) && instance_exists(o_diary))
        {
            if (_ct >= 0 && !ds_map_find_value(global.journalDataMap, "diaryQuest"))
            {
                var _cn = scr_contract_get_map(_ct);
                if (!is_undefined(_cn))
                {
                    scr_journalDiaryUpdate(_cn, 0, 0, 1, 0);
                }
            }
        }
    }
}
if (_key == "#J")
{
    var _part = "questsList,contractsList,tasksCompletedList,tasksFailedList,";
    while (string_length(_part) > 0)
    {
        var _at = string_pos(",", _part);
        var _ln = string_copy(_part, 1, _at - 1);
        _part = string_delete(_part, 1, _at);
        if (ds_map_is_list(_map, _ln) && ds_map_is_list(global.journalDataMap, _ln))
        {
            ds_list_copy(ds_map_find_value(global.journalDataMap, _ln), ds_map_find_value(_map, _ln));
        }
    }
    ds_map_set(global.journalDataMap, "diaryTask", ds_map_find_value(_map, "diaryTask"));
    ds_map_set(global.journalDataMap, "diaryQuest", ds_map_find_value(_map, "diaryQuest"));
}
if (_key == "#D")
{
    var _dm = ds_map_find_value(global.characterDataMap, "Dialogue_Complete");
    if (is_real(_dm))
    {
        if (mir_dfirst)
        {
            mir_dfirst = 0;
            var _dk = ds_map_keys_to_array(_dm);
            for (var _dq = 0; _dq < array_length(_dk); _dq++)
            {
                if (string_pos("quest", _dk[_dq]) == 1 || string_pos("__", _dk[_dq]) == 1)
                {
                    if (!ds_map_exists(_map, _dk[_dq]))
                    {
                        ds_map_set(_dm, _dk[_dq], 0);
                    }
                }
            }
        }
        var _dn = ds_map_keys_to_array(_map);
        for (var _dw = 0; _dw < array_length(_dn); _dw++)
        {
            var _dv = ds_map_find_value(_map, _dn[_dw]);
            var _dh = (string_pos("quest", _dn[_dw]) == 1 || string_pos("__", _dn[_dw]) == 1);
            if (is_real(_dv) || is_bool(_dv))
            {
                if (_dv || _dh)
                {
                    ds_map_set(_dm, _dn[_dw], _dv);
                }
            }
        }
    }
    ds_map_destroy(_map);
}
if (_key == "#Q" || _key == "#J")
{
    var _task = ds_map_find_value(global.journalDataMap, "diaryTask");
    var _isq = ds_map_find_value(global.journalDataMap, "diaryQuest");
    if (is_string(_task) && _isq)
    {
        if (ds_map_exists(global.questsDataMap, _task))
        {
            scr_journalDiaryUpdate(ds_map_find_value(global.questsDataMap, _task), 1, 0);
        }
    }
}
if (_key == "#W")
{
    for (var _w = 0; _w < 2; _w++)
    {
        var _from = "w";
        var _to = global.weatherDataMap;
        if (_w == 1)
        {
            _from = "s";
            _to = global.smokeDataMap;
        }
        var _in = json_decode(ds_map_find_value(_map, _from));
        if (_in >= 0)
        {
            var _wk = ds_map_find_first(_in);
            while (!is_undefined(_wk))
            {
                ds_map_set(_to, _wk, ds_map_find_value(_in, _wk));
                _wk = ds_map_find_next(_in, _wk);
            }
            ds_map_destroy(_in);
        }
    }
    ds_map_destroy(_map);
}
if (string_char_at(_key, 1) != "#")
{
    var _have = ds_map_find_value(global.globalmapLocationsDataMap, _key);
    if (!is_undefined(_have) && is_real(_have) && ds_map_is_map(_map, "npc_data"))
    {
        if (ds_map_is_map(_have, "npc_data"))
        {
            var _na = ds_map_find_value(_have, "npc_data");
            var _nb = ds_map_find_value(_map, "npc_data");
            var _fresh = 0;
            if (ds_map_is_map(_have, "economic_data") && ds_map_is_map(_map, "economic_data"))
            {
                var _ta = ds_map_find_value(ds_map_find_value(_have, "economic_data"), "Settlement_Restock_Timestamp");
                var _tb = ds_map_find_value(ds_map_find_value(_map, "economic_data"), "Settlement_Restock_Timestamp");
                if (is_real(_ta) && is_real(_tb))
                {
                    if (_tb - _ta > 120)
                    {
                        _fresh = 1;
                    }
                    else if (_ta > _tb)
                    {
                        ds_map_set(ds_map_find_value(_map, "economic_data"), "Settlement_Restock_Timestamp", _ta);
                    }
                }
            }
            var _nk = ds_map_keys_to_array(_na);
            for (var _nq = 0; _nq < array_length(_nk); _nq++)
            {
                var _nm2 = _nk[_nq];
                if (ds_map_is_map(_na, _nm2))
                {
                    var _mine = json_decode(json_encode(ds_map_find_value(_na, _nm2)));
                    if (!ds_map_is_map(_nb, _nm2))
                    {
                        ds_map_add_map(_nb, _nm2, _mine);
                    }
                    else if (ds_map_is_list(_mine, "trade_list"))
                    {
                        var _his = ds_map_find_value(_nb, _nm2);
                        var _own = "is_restock,is_restock_gold,item_slots_count,restock_timestamp,gold_restock_timestamp,is_settlement_restock,";
                        while (string_length(_own) > 0)
                        {
                            var _oc = string_pos(",", _own);
                            var _of = string_copy(_own, 1, _oc - 1);
                            _own = string_delete(_own, 1, _oc);
                            if (ds_map_exists(_mine, _of))
                            {
                                ds_map_set(_his, _of, ds_map_find_value(_mine, _of));
                            }
                        }
                        if (_fresh)
                        {
                            ds_map_set(_his, "is_settlement_restock", 1);
                        }
                        ds_map_delete(_his, "trade_list");
                        ds_map_add_list(_his, "trade_list", ds_map_find_value(_mine, "trade_list"));
                        if (ds_map_is_list(_mine, "singular_stock"))
                        {
                            ds_map_delete(_his, "singular_stock");
                            ds_map_add_list(_his, "singular_stock", ds_map_find_value(_mine, "singular_stock"));
                        }
                    }
                }
            }
        }
    }
    if (!is_undefined(_have) && is_real(_have) && ds_map_is_map(_map, "dungeon"))
    {
        if (ds_map_is_map(_have, "dungeon"))
        {
            var _dm = ds_map_find_value(_have, "dungeon");
            var _dn = ds_map_find_value(_map, "dungeon");
            var _full = 0;
            if (ds_map_is_map(_dn, "saveGraphMap"))
            {
                _full = (ds_map_size(ds_map_find_value(_dn, "saveGraphMap")) > 0);
            }
            if (!_full && ds_map_is_map(_dm, "saveGraphMap"))
            {
                var _gm = ds_map_find_value(_dm, "saveGraphMap");
                if (ds_map_size(_gm) > 0)
                {
                    if (ds_map_exists(_dn, "saveGraphMap"))
                    {
                        ds_map_delete(_dn, "saveGraphMap");
                    }
                    ds_map_add_map(_dn, "saveGraphMap", json_decode(json_encode(_gm)));
                    ds_map_set(_dn, "DungeonSeed", ds_map_find_value(_dm, "DungeonSeed"));
                }
            }
        }
    }
    if (ds_map_exists(global.globalmapLocationsDataMap, _key))
    {
        ds_map_delete(global.globalmapLocationsDataMap, _key);
    }
    ds_map_add_map(global.globalmapLocationsDataMap, _key, _map);
}
