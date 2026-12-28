var _net = o_coop_net.id;
var _can = (instance_exists(o_player) && _net.coop_state >= 2 && current_time - _net.coop_last_seen < 5000);
if (chat_on)
{
    var _close = !_can;
    chat_text = string_copy(keyboard_string, 1, 120);
    chat_show = chat_text;
    var _pairs = "іiїïєеґгІIЇÏЄЕҐГ—-«\"»\"";
    for (var _z = 1; _z < string_length(_pairs); _z += 2)
    {
        chat_show = string_replace_all(chat_show, string_char_at(_pairs, _z), string_char_at(_pairs, _z + 1));
    }
    if (string_length(keyboard_string) > 120)
    {
        keyboard_string = chat_text;
    }
    if (keyboard_check_pressed(27))
    {
        _close = 1;
    }
    if (keyboard_check_pressed(13))
    {
        _close = 1;
        var _say = chat_show;
        _say = string_replace_all(_say, "|", "/");
        _say = string_replace_all(_say, "~", "-");
        _say = string_replace_all(_say, "$", "S");
        _say = string_replace_all(_say, "\n", " ");
        _say = string_replace_all(_say, "\r", "");
        if (_can && string_char_at(_say, 1) == "/")
        {
            rs_cmd = _say;
        }
        else if (_can && string_length(string_replace_all(_say, " ", "")) > 0)
        {
            ds_list_add(_net.ev_q, "12|" + _say + "|0|0|0|0|");
            var _who = me_name;
            if (_who == "")
            {
                _who = scr_id_get_name(o_player.id);
            }
            lg_busy = 1;
            scr_actionsLogUpdate("~y~" + _who + ":~/~ ~w~" + _say + "~/~");
            lg_busy = 0;
        }
    }
    keyboard_clear(13);
    keyboard_clear(27);
    keyboard_clear(32);
    for (var _k = 33; _k <= 46; _k++)
    {
        keyboard_clear(_k);
    }
    for (var _f = 112; _f <= 123; _f++)
    {
        keyboard_clear(_f);
    }
    if (_close)
    {
        chat_on = 0;
        chat_text = "";
        chat_show = "";
        keyboard_string = "";
        global.consoleEnabled = 0;
    }
    else
    {
        global.consoleEnabled = 1;
    }
}
else
{
    if (_can && keyboard_check_pressed(13) && !global.consoleEnabled && !scr_is_cutscene())
    {
        chat_on = 1;
        chat_text = "";
        keyboard_string = "";
        global.consoleEnabled = 1;
        keyboard_clear(13);
    }
}
if (rs_cmd != "" && !chat_on)
{
    event_user(1);
}
