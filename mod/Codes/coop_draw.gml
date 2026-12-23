if (instance_exists(o_coop_net))
{
    if (o_coop_net.coop_same)
    {
        var _dx = 0;
        var _dy = 0;
        var _turn = 0;
        if (instance_exists(o_coop_friend))
        {
            _dx = lengthdir_x(3 * o_coop_friend.diss / 60, o_coop_friend.drawdir);
            _dy = lengthdir_y(3 * o_coop_friend.diss / 60, o_coop_friend.drawdir);
        }
        if (o_coop_net.ghost_down)
        {
            _turn = 90;
        }
        var _spr = s_npc_merc01;
        if (sprite_exists(o_coop_net.look_sprite))
        {
            _spr = o_coop_net.look_sprite;
        }
        draw_sprite_ext(_spr, 0, x + _dx, y + _dy, o_coop_net.ghost_dir, 1, _turn, 16777215, 1);
    }
}
