var _new = v_map;
v_map = -1;
if (_new < 0)
{
    exit;
}
if (!ds_map_is_list(_new, "upgradesList") || !ds_map_is_list(_new, "followersList") || !ds_map_is_map(_new, "eventsMap") || !ds_map_is_map(_new, "roomMap") || !ds_map_is_map(_new, "appearancesMap"))
{
    exit;
}
var _ev = ds_map_find_value(_new, "eventsMap");
if (!ds_map_is_list(_ev, "caravan_events_triggered") || !ds_map_is_list(_ev, "caravan_scenes_triggered") || !ds_map_is_map(_ev, "caravan_event_active"))
{
    exit;
}
var _nx = ds_map_find_value(_new, "gridX");
var _ny = ds_map_find_value(_new, "gridY");
if (is_real(_nx) && is_real(_ny))
{
    if (_nx >= 0 && _ny >= 0)
    {
        if (_nx != scr_caravanPositionGetX() || _ny != scr_caravanPositionGetY())
        {
            scr_caravanPositionSet(_nx, _ny);
        }
    }
}
var _sig = array_create(2);
for (var _pass = 0; _pass < 2; _pass++)
{
    if (_pass == 1)
    {
        ds_map_delete(global.saveDataMap, "caravanDataMap");
        ds_map_add_map(global.saveDataMap, "caravanDataMap", _new);
        global.caravanDataMap = _new;
        global.caravanUpgradesList = ds_map_find_value(_new, "upgradesList");
        global.caravanFollowersList = ds_map_find_value(_new, "followersList");
        global.caravanEventsMap = _ev;
        global.caravanRoomMap = ds_map_find_value(_new, "roomMap");
        global.caravanAppearancesMap = ds_map_find_value(_new, "appearancesMap");
        global.caravanCartPath = ds_map_find_value(_new, "cartPath");
        global.caravan_events_triggered = ds_map_find_value(_ev, "caravan_events_triggered");
        global.caravan_scenes_triggered = ds_map_find_value(_ev, "caravan_scenes_triggered");
        global.caravan_event_active = ds_map_find_value(_ev, "caravan_event_active");
        if (!ds_map_is_map(_ev, "caravan_event_postponed"))
        {
            ds_map_delete(_ev, "caravan_event_postponed");
            ds_map_add_map(_ev, "caravan_event_postponed", ds_map_create());
        }
        global.caravan_event_postponed = ds_map_find_value(_ev, "caravan_event_postponed");
        if (!ds_map_is_list(_new, "chickenTimestampsList"))
        {
            ds_map_delete(_new, "chickenTimestampsList");
            ds_map_add_list(_new, "chickenTimestampsList", ds_list_create());
        }
    }
    var _s = "";
    for (var _u = 0; _u < ds_list_size(global.caravanUpgradesList); _u++)
    {
        _s += string(ds_list_find_value(global.caravanUpgradesList, _u)) + ",";
    }
    for (var _f = 0; _f < ds_list_size(global.caravanFollowersList); _f++)
    {
        var _who = ds_list_find_value(global.caravanFollowersList, _f);
        if (ds_exists(_who, 1))
        {
            _s += string(ds_map_find_value(_who, "npc_key")) + ",";
        }
    }
    _s += json_encode(global.caravanAppearancesMap);
    _sig[_pass] = _s;
}
if (_sig[0] != _sig[1] && instance_exists(o_caravanSaver))
{
    rl_on = 1;
}
