if (dg_wipe != "")
{
    var _bar = string_pos("|", dg_wipe);
    scr_locationRoomDelete(string_copy(dg_wipe, 1, _bar - 1), string_delete(dg_wipe, 1, _bar));
    dg_wipe = "";
}
