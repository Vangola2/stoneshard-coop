var _gray = 0;
if (instance_exists(o_coop_hud))
{
    _gray = o_coop_hud.gray;
}
if (_gray > 0.01 && instance_exists(o_shader_start) && instance_exists(o_player))
{
    var _gw = surface_get_width(application_surface);
    var _gh = surface_get_height(application_surface);
    if (surface_exists(gr_surf))
    {
        if (surface_get_width(gr_surf) != _gw || surface_get_height(gr_surf) != _gh)
        {
            surface_free(gr_surf);
        }
    }
    if (!surface_exists(gr_surf))
    {
        gr_surf = surface_create(_gw, _gh);
    }
    if (surface_exists(gr_surf))
    {
        gpu_set_blendmode_ext(2, 1);
        surface_set_target(gr_surf);
        draw_clear_alpha(0, 0);
        draw_surface(application_surface, 0, 0);
        surface_reset_target();
        shader_set(shd_saturation);
        shader_set_uniform_f(o_shader_start.uSaturationAmount, 1 - _gray * 0.95);
        draw_surface_stretched(gr_surf, camera_get_view_x(global.cameraMain), camera_get_view_y(global.cameraMain), camera_get_view_width(global.cameraMain), camera_get_view_height(global.cameraMain));
        shader_reset();
        gpu_set_blendmode(0);
    }
}
for (var _q = ds_list_size(sh_list) - 1; _q >= 0; _q--)
{
    var _fly = ds_list_find_value(sh_list, _q);
    var _part = (current_time - _fly[5]) / _fly[6];
    if (_part >= 1)
    {
        ds_list_delete(sh_list, _q);
    }
    else
    {
        var _fx = lerp(_fly[1], _fly[3], _part);
        var _fy = lerp(_fly[2], _fly[4], _part);
        var _fd = point_direction(_fly[1], _fly[2], _fly[3], _fly[4]);
        if (_fly[7] == "")
        {
            draw_sprite_ext(_fly[0], floor(current_time / 80), _fx, _fy + 6, 1, 1, _fd, 0, 0.3);
            draw_sprite_ext(_fly[0], floor(current_time / 80), _fx, _fy - 14 * (_part - _part * _part), 1, 1, _fd, 16777215, 1);
        }
        else
        {
            var _far = point_distance(_fly[1], _fly[2], _fly[3], _fly[4]);
            var _spin = _far * (1 - _part) * 3;
            if (_fly[7] == "P")
            {
                var _sd = 1;
                if (_fly[3] < _fly[1])
                {
                    _sd = -1;
                }
                _spin = _fd - 40 * _part * _sd + 180;
            }
            draw_sprite_ext(_fly[0], _fly[8], _fx, _fy + 6, 1, 1, _spin, 0, 0.3);
            draw_sprite_ext(_fly[0], _fly[8], _fx, _fy - 80 * (_part - _part * _part), 1, 1, _spin, 16777215, 1);
        }
    }
}
var _net = o_coop_net.id;
if (!instance_exists(o_player) || !global.UI_is_on || scr_is_cutscene())
{
    exit;
}
var _font = draw_get_font();
var _ha = draw_get_halign();
var _va = draw_get_valign();
draw_set_font(global.f_dmg);
draw_set_valign(1);
draw_set_halign(1);
var _ru = (global.language == 1);
var _cx = global.cameraX + floor(global.cameraWidth / 2);
var _cy = global.cameraY;
var _nick = _net.ghost_name;
if (_nick == "")
{
    _nick = "Friend";
}
if (dn_on)
{
    var _a = "YOU ARE DOWN. Turns left: " + string(dn_left);
    var _b = "Your friend has to come up and click on you";
    if (_ru)
    {
        _a = "ТЫ УПАЛ. Осталось ходов: " + string(dn_left);
        _b = "Напарник должен подойти вплотную и кликнуть по тебе";
    }
    scr_draw_text_transformed_shadow(_cx, _cy + 78, _a, 1, 1, 0, make_colour_rgb(220, 60, 50), 1);
    scr_draw_text_transformed_shadow(_cx, _cy + 92, _b, 0.5, 0.5, 0, make_colour_rgb(200, 200, 200), 1);
}
if (_net.coop_same && _net.ghost_down)
{
    var _c = "DOWN: " + string(_net.ghost_left) + "  click to help up";
    if (_ru)
    {
        _c = "УПАЛ: " + string(_net.ghost_left) + "  клик вплотную - поднять";
    }
    scr_draw_text_transformed_shadow(_net.ghost_x, _net.ghost_y - 26, _c, 0.5, 0.5, 0, make_colour_rgb(240, 90, 70), 1);
}
if (mn_on)
{
    var _over = -1;
    if (mouse_x >= mn_x && mouse_x < mn_x + 104)
    {
        _over = floor((mouse_y - mn_y - 13) / 13);
    }
    var _oldc = draw_get_colour();
    var _olda = draw_get_alpha();
    draw_set_alpha(0.92);
    draw_set_colour(make_colour_rgb(16, 14, 18));
    draw_rectangle(mn_x, mn_y, mn_x + 104, mn_y + 40, 0);
    draw_set_colour(make_colour_rgb(110, 96, 74));
    draw_rectangle(mn_x, mn_y, mn_x + 104, mn_y + 40, 1);
    if (_over == 0 || _over == 1)
    {
        draw_set_colour(make_colour_rgb(58, 48, 36));
        draw_rectangle(mn_x + 2, mn_y + 13 + _over * 13, mn_x + 102, mn_y + 25 + _over * 13, 0);
    }
    draw_set_alpha(_olda);
    draw_set_colour(_oldc);
    var _m1 = "Share my map";
    var _m2 = "Cancel";
    if (_ru)
    {
        _m1 = "Поделиться картой";
        _m2 = "Отмена";
    }
    scr_draw_text_transformed_shadow(mn_x + 52, mn_y + 7, _nick, 0.5, 0.5, 0, make_colour_rgb(230, 200, 110), 1);
    scr_draw_text_transformed_shadow(mn_x + 52, mn_y + 19, _m1, 0.5, 0.5, 0, make_colour_rgb(220, 220, 220), 1);
    scr_draw_text_transformed_shadow(mn_x + 52, mn_y + 32, _m2, 0.5, 0.5, 0, make_colour_rgb(160, 160, 160), 1);
}
if (lost_lock)
{
    var _s = string(ceil((60000 - (current_time - lost_t)) / 1000));
    var _l = "CONNECTION LOST, waiting " + _s + " s";
    var _m = "Delete - do not wait, play on alone";
    if (_ru)
    {
        _l = "СВЯЗЬ ПОТЕРЯНА, жду " + _s + " с";
        _m = "Delete - не ждать и играть дальше одному";
    }
    scr_draw_text_transformed_shadow(_cx, _cy + 58, _l, 1, 1, 0, make_colour_rgb(230, 170, 60), 1);
    scr_draw_text_transformed_shadow(_cx, _cy + 72, _m, 0.5, 0.5, 0, make_colour_rgb(200, 200, 200), 1);
}
else if (lost && _net.coop_leader && _net.coop_same)
{
    var _hl = "NO CONNECTION WITH THE FRIEND, waiting for him";
    var _hm = "Delete - do not wait";
    if (_ru)
    {
        _hl = "НЕТ СВЯЗИ С ДРУГОМ, жду его";
        _hm = "Delete - не ждать";
    }
    scr_draw_text_transformed_shadow(_cx, _cy + 58, _hl, 1, 1, 0, make_colour_rgb(230, 170, 60), 1);
    scr_draw_text_transformed_shadow(_cx, _cy + 72, _hm, 0.5, 0.5, 0, make_colour_rgb(200, 200, 200), 1);
}
else
{
    if (lk_note)
    {
        var _n = "The host restarted the game. Exit to the main menu and load again to get his world";
        if (_ru)
        {
            _n = "Хост перезапустил игру. Выйди в главное меню и загрузись снова, чтобы взять его мир";
        }
        scr_draw_text_transformed_shadow(_cx, _cy + 40, _n, 0.5, 0.5, 0, make_colour_rgb(230, 170, 60), 1);
    }
}

if (_net.coop_state >= 2 && pp_seen)
{
    var _w = 112;
    var _x = global.cameraX + floor(global.cameraWidth) - _w - 6;
    var _y = _cy + 40;
    var _tint = 16777215;
    if (lost || _net.ghost_down)
    {
        _tint = make_colour_rgb(110, 90, 90);
    }
    draw_sprite_ext(s_point, 0, _x - 1, _y - 1, _w + 2, 34, 0, make_colour_rgb(92, 78, 58), 0.9);
    draw_sprite_ext(s_point, 0, _x, _y, _w, 32, 0, make_colour_rgb(18, 15, 20), 0.88);
    draw_sprite_ext(s_point, 0, _x + 2, _y + 2, 24, 28, 0, make_colour_rgb(40, 34, 40), 1);
    var _spr = s_npc_merc01;
    if (sprite_exists(_net.look_sprite))
    {
        _spr = _net.look_sprite;
    }
    var _pl = max(0, sprite_get_xoffset(_spr) - 11);
    var _pt = max(0, sprite_get_yoffset(_spr) - 30);
    var _pw = min(22, sprite_get_width(_spr) - _pl);
    var _ph = min(26, sprite_get_height(_spr) - _pt);
    draw_sprite_part_ext(_spr, 0, _pl, _pt, _pw, _ph, _x + 3, _y + 3, 1, 1, _tint, 1);

    draw_set_halign(0);
    var _short = _nick;
    while (string_length(_short) > 3 && string_width(_short) * 0.5 > 62)
    {
        _short = string_copy(_short, 1, string_length(_short) - 1);
    }
    scr_draw_text_transformed_shadow(_x + 29, _y + 5, _short, 0.5, 0.5, 0, make_colour_rgb(114, 222, 142), 1);
    draw_set_halign(2);
    scr_draw_text_transformed_shadow(_x + _w - 3, _y + 5, string(_net.ghost_lvl), 0.5, 0.5, 0, make_colour_rgb(214, 190, 120), 1);

    var _bw = _w - 31;
    var _hpf = 0;
    var _mpf = 0;
    if (_net.ghost_max > 0)
    {
        _hpf = clamp(_net.ghost_hp / _net.ghost_max, 0, 1);
    }
    if (_net.ghost_mmp > 0)
    {
        _mpf = clamp(_net.ghost_mp / _net.ghost_mmp, 0, 1);
    }
    pp_hp += (_hpf - pp_hp) * 0.08;
    if (pp_hp < _hpf)
    {
        pp_hp = _hpf;
    }
    draw_sprite_ext(s_point, 0, _x + 28, _y + 11, _bw, 9, 0, make_colour_rgb(46, 14, 16), 1);
    draw_sprite_ext(s_point, 0, _x + 28, _y + 11, _bw * pp_hp, 9, 0, make_colour_rgb(196, 150, 90), 1);
    draw_sprite_ext(s_point, 0, _x + 28, _y + 11, _bw * _hpf, 9, 0, make_colour_rgb(158, 34, 36), 1);
    draw_sprite_ext(s_point, 0, _x + 28, _y + 21, _bw, 9, 0, make_colour_rgb(14, 20, 46), 1);
    draw_sprite_ext(s_point, 0, _x + 28, _y + 21, _bw * _mpf, 9, 0, make_colour_rgb(44, 82, 168), 1);
    draw_set_halign(1);
    scr_draw_text_transformed_shadow(_x + 28 + floor(_bw / 2), _y + 15, string(ceil(_net.ghost_hp)) + "/" + string(ceil(_net.ghost_max)), 0.5, 0.5, 0, 16777215, 1);
    scr_draw_text_transformed_shadow(_x + 28 + floor(_bw / 2), _y + 25, string(floor(_net.ghost_mp)) + "/" + string(ceil(_net.ghost_mmp)), 0.5, 0.5, 0, 16777215, 1);

    var _st = "";
    var _col = make_colour_rgb(190, 190, 190);
    if (lost)
    {
        _st = "no connection " + string(floor((current_time - _net.coop_last_seen) / 1000)) + " s";
        if (_ru)
        {
            _st = "нет связи " + string(floor((current_time - _net.coop_last_seen) / 1000)) + " с";
        }
        _col = make_colour_rgb(230, 170, 60);
    }
    else
    {
        if (_net.ghost_room < 0)
        {
            _st = "not in the game";
            if (_ru)
            {
                _st = "не в игре";
            }
        }
        else
        {
            if (_net.ghost_own && _net.coop_leader)
            {
                _st = "in his OWN world";
                if (_ru)
                {
                    _st = "в СВОЕМ мире, не в твоем";
                }
                _col = make_colour_rgb(230, 170, 60);
            }
            else if (_net.ghost_down)
            {
                _st = "DOWN, turns left: " + string(_net.ghost_left);
                if (_ru)
                {
                    _st = "УПАЛ, ходов: " + string(_net.ghost_left);
                }
                _col = make_colour_rgb(240, 90, 70);
            }
            else
            {
                if (!_net.coop_same)
                {
                    _st = "on another map";
                    if (_ru)
                    {
                        _st = "на другой карте";
                    }
                }
            }
        }
    }
    if (_st != "")
    {
        scr_draw_text_transformed_shadow(_x + floor(_w / 2), _y + 39, _st, 0.5, 0.5, 0, _col, 1);
    }
}
draw_set_font(_font);
draw_set_halign(_ha);
draw_set_valign(_va);
