var _net = o_coop_net.id;
if (!instance_exists(o_player))
{
    exit;
}
if (!global.UI_is_on || scr_is_cutscene())
{
    exit;
}
var _font = draw_get_font();
var _ha = draw_get_halign();
var _va = draw_get_valign();
draw_set_font(global.f_dmg);
draw_set_halign(1);
draw_set_valign(1);
var _ru = (global.language == 1);
if (_net.coop_same)
{
    var _up = -44;
    if (instance_exists(o_coop_friend))
    {
        _up = o_coop_friend.bbox_top - o_coop_friend.y - 9;
    }
    var _nick = _net.ghost_name;
    if (_nick != "")
    {
        scr_draw_text_transformed_shadow(_net.ghost_x, _net.ghost_y + _up, _nick, 0.5, 0.5, 0, make_colour_rgb(114, 222, 142), 0.95);
    }
    if (me_name != "" && o_player.visible)
    {
        scr_draw_text_transformed_shadow(o_player.draw_x, o_player.bbox_top - o_player.y + o_player.draw_y - 9, me_name, 0.5, 0.5, 0, make_colour_rgb(190, 190, 190), 0.8);
    }
    if (gray > 0.2)
    {
        var _turn = "Waiting for ";
        if (_ru)
        {
            _turn = "Ходит ";
        }
        scr_draw_text_transformed_shadow(global.cameraX + floor(global.cameraWidth / 2), global.cameraY + 58, _turn + _nick, 1, 1, 0, make_colour_rgb(190, 190, 190), gray);
    }
}
if (chat_on)
{
    draw_set_halign(0);
    var _cur = "";
    if ((current_time div 400) mod 2)
    {
        _cur = "_";
    }
    var _lead = "Say: ";
    if (_ru)
    {
        _lead = "Чат: ";
    }
    var _cx = global.cameraX + 5;
    var _cy = global.cameraY + global.cameraHeight - 58;
    draw_sprite_ext(s_point, 0, _cx - 3, _cy - 6, string_width(_lead + chat_show + "_") * 0.5 + 8, 13, 0, 0, 0.65);
    scr_draw_text_transformed_shadow(_cx, _cy, _lead + chat_show + _cur, 0.5, 0.5, 0, 16777215, 1);
}
draw_set_font(_font);
draw_set_halign(_ha);
draw_set_valign(_va);
