depth = -11100;
gray = 0;
gray_wait = 0;
gray_was = 0;
chat_on = 0;
chat_text = "";
lg_in = "";
lg_busy = 0;
me_name = "";
if (steam_initialised())
{
    me_name = string_copy(steam_get_persona_name(), 1, 24);
}
var _pairs = "іiїïєеґгІIЇÏЄЕҐГ—-«\"»\"";
for (var _z = 1; _z < string_length(_pairs); _z += 2)
{
    me_name = string_replace_all(me_name, string_char_at(_pairs, _z), string_char_at(_pairs, _z + 1));
}
chat_show = "";
global.coop_mute = 0;

rs_cmd = "";
