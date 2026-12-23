var _dir = working_directory + "coop_backup/";
if (keyboard_check_pressed(33))
{
    bk_note = "";
    if (!bk_open)
    {
        bk_open = 1;
        bk_sel = 0;
        ds_list_clear(bk_file);
        ds_list_clear(bk_text);
        var _list = scr_dsMapLoad(_dir, "list.map", "coop_backup", 1);
        for (var _pass = 0; _pass < 2; _pass++)
        {
            var _kind = "solo";
            var _max = 10;
            if (_pass == 1)
            {
                _kind = "coop";
                _max = 5;
            }
            var _next = 0;
            if (ds_map_exists(_list, _kind + "_next"))
            {
                _next = real(ds_map_find_value(_list, _kind + "_next"));
            }
            for (var _i = 1; _i <= _max; _i++)
            {
                var _name = _kind + string((_next + _max * 2 - _i) mod _max);
                if (ds_map_exists(_list, _name + "_text") && file_exists(_dir + _name + ".sav"))
                {
                    ds_list_add(bk_file, _name + ".sav");
                    ds_list_add(bk_text, string(ds_map_find_value(_list, _name + "_text")));
                }
            }
        }
        ds_map_destroy(_list);
        if (ds_list_size(bk_file) == 0)
        {
            bk_open = 0;
            bk_note = "No backups yet. A copy is made when you join a host world";
        }
    }
    else
    {
        bk_sel += 1;
        if (bk_sel >= ds_list_size(bk_file))
        {
            bk_open = 0;
        }
    }
}
if (bk_open && keyboard_check_pressed(82))
{
    bk_open = 0;
    var _free = "";
    for (var _c = 10; _c >= 1; _c--)
    {
        if (!scr_slotExists("character_" + string(_c)))
        {
            _free = "character_" + string(_c);
        }
    }
    if (_free == "")
    {
        bk_note = "All 10 character slots are used. Delete one and try again";
        exit;
    }
    var _save = scr_dsMapLoad(_dir, ds_list_find_value(bk_file, bk_sel), "coop_backup", 1);
    if (ds_map_empty(_save) || !ds_map_exists(_save, "gameDataMap") || !ds_map_exists(_save, "characterDataMap"))
    {
        bk_note = "This backup is damaged";
    }
    else
    {
        scr_slotSaveDataMapSave(_free, "save_1", _save);
        var _a = scr_slotSaveMapLoad(_free, "save_1");
        var _b = scr_slotMapLoad(_free);
        if (_a != -4 && _b != -4)
        {
            bk_note = "RESTORED as a separate character. Open the load menu again";
        }
        else
        {
            bk_note = "Could not restore the backup";
        }
    }
    ds_map_destroy(_save);
}
