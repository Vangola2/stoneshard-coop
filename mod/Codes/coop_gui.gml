var _font = draw_get_font();
var _col = draw_get_color();
var _ha = draw_get_halign();
var _va = draw_get_valign();
var _al = draw_get_alpha();
draw_set_font(f_consolas);
draw_set_halign(0);
draw_set_valign(0);
draw_set_alpha(1);
var _t = "CO-OP 0.23: " + coop_msg;
if (instance_exists(o_player))
{
    _t += "  PageDown - hide, Enter - chat";
}
if (coop_state == 0 && rj_have && !instance_exists(o_player))
{
    _t += "\nPageDown - return to your last Steam game (if your friend is still there)";
}
if (coop_state == 3 || (coop_state == 2 && coop_has_peer))
{
    _t += "  sent " + string(coop_sent) + " / got " + string(coop_got) + "  big " + string(st_big) + "/" + string(st_bigin);
    if (coop_same)
    {
        _t += "  same map";
        if (coop_joint)
        {
            _t += "\nBATTLE  my turns " + string(coop_taken) + " / friend " + string(ghost_taken);
            if (coop_wait)
            {
                _t += "  - FRIEND'S MOVE (Delete - don't wait)";
            }
            else
            {
                if (coop_nowait)
                {
                    _t += "  - not waiting (Delete - wait again)";
                }
                else
                {
                    _t += "  - YOUR MOVE";
                }
            }
        }
        else
        {
            _t += "\nfree movement";
        }
        if (coop_same)
        {
            if (coop_leader)
            {
                _t += "\nHOST, enemies shared: " + string(ds_list_size(h_ids));
            }
            else
            {
                _t += "\nGUEST, enemies from host: " + string(ds_list_size(m_ids));
            }
            _t += "   friend HP: " + string(ceil(ghost_hp)) + "/" + string(ceil(ghost_max));
            _t += "   shared loot: " + string(ds_list_size(l_ids));
            _t += "\n" + coop_dbg;
        }
    }
    else
    {
        if (ghost_room != -1)
        {
            _t += "  friend is on another map";
            if (instance_exists(o_coop_van))
            {
                if (o_coop_van.tr_on)
                {
                    _t += "\n" + coop_dbg;
                }
            }
        }
    }
}
if (coop_state >= 2 && instance_exists(o_mainMenuButton) && current_time - coop_last_seen < 5000)
{
    if (coop_leader)
    {
        _t += "\nYou are HOST. Load your character, your friend will get your world";
    }
    else
    {
        if (w_ready == 1)
        {
            _t += "\nHOST WORLD RECEIVED - now LOAD a saved character, you will appear next to the host.\nNew character: start it, exit to main menu, then load it here";
        }
        else
        {
            if (w_old >= 0)
            {
                _t += "\nThe host moved, updating his world: " + string(floor(w_in_have / 1024)) + " / " + string(ceil(w_in_size / 1024)) + " KB";
            }
            else if (ghost_room < 0)
            {
                _t += "\nYou are GUEST. Wait here: the host has to load a character first";
            }
            else
            {
                _t += "\nYou are GUEST. Downloading host world: " + string(floor(w_in_have / 1024)) + " / " + string(ceil(w_in_size / 1024)) + " KB";
            }
        }
    }
}
if (coop_state >= 2 && instance_exists(o_player) && !coop_leader)
{
    if (w_joined)
    {
        _t += "\nplaying in the host world, quests, time and sleep belong to the host";
    }
    else
    {
        if (instance_exists(o_coop_van))
        {
            if (w_ready == 1 && !o_coop_van.bk_ok)
            {
                _t += "\n" + coop_dbg;
            }
        }
        _t += "\nOWN WORLD: maps may differ. Exit to main menu, wait for the host world, load this character";
    }
}
if (coop_state == 3 && instance_exists(o_mainMenuButton))
{
    _t += "\nTwo games on one PC: pick your character with LOAD, never use CONTINUE";
}
if (ui_hide && instance_exists(o_player))
{
    _t = "";
    if (coop_state >= 2)
    {
        if (current_time - coop_last_seen > 5000)
        {
            _t = "CO-OP: no connection with your friend";
        }
        else
        {
            if (instance_exists(o_coop_van))
            {
                if (o_coop_van.tr_on)
                {
                    _t = coop_dbg;
                }
            }
        }
    }
}
if (instance_exists(o_coop_van) && instance_exists(o_mainMenuButton) && !instance_exists(o_player))
{
    if (o_coop_van.bk_open)
    {
        _t += "\n\nSAVE BACKUPS   PageUp - next / close, R - restore as a new character";
        for (var _b = 0; _b < ds_list_size(o_coop_van.bk_text); _b++)
        {
            var _mark = "   ";
            if (_b == o_coop_van.bk_sel)
            {
                _mark = " > ";
            }
            _t += "\n" + _mark + ds_list_find_value(o_coop_van.bk_text, _b);
        }
    }
    else
    {
        _t += "\nPageUp - save backups";
        if (o_coop_van.bk_note != "")
        {
            _t += "\n" + o_coop_van.bk_note;
        }
    }
}
draw_set_color(0);
draw_text(9, 9, _t);
draw_set_color(16777215);
draw_text(8, 8, _t);
draw_set_font(_font);
draw_set_color(_col);
draw_set_halign(_ha);
draw_set_valign(_va);
draw_set_alpha(_al);
