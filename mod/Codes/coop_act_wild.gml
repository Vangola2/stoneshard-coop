var _net = o_coop_net.id;
if (!_net.coop_leader || !_net.coop_same || !instance_exists(o_coop_friend) || !instance_exists(o_controller) || !instance_exists(o_player))
{
    wl_x = -1;
    exit;
}
if (instance_exists(o_smoothRoomChanger) || instance_exists(o_sleepController))
{
    exit;
}
var _f = o_coop_friend.id;
var _fx = floor(_net.ghost_tx / 26);
var _fy = floor(_net.ghost_ty / 26);
var _went = 0;
if (wl_x >= 0)
{
    _went = min(3, max(abs(_fx - wl_x), abs(_fy - wl_y)));
}
wl_x = _fx;
wl_y = _fy;
var _mine = (o_controller.turns != wl_turn);
wl_turn = o_controller.turns;
if (_went > 0)
{
    with (o_bird_parent)
    {
        if (HP > 0 && !is_flying && !last_attacker)
        {
            if (scr_tile_distance(id, _f) <= 3)
            {
                direction = point_direction(_f.x, _f.y, x, y);
                event_user(1);
            }
        }
    }
}
with (o_animals)
{
    if (HP > 0 && ai_is_on && !is_o_NPC_ancestor && !isFakeMob && !object_is_ancestor(object_index, o_bird_parent))
    {
        if (scr_is_prey_animal())
        {
            if (!variable_instance_exists(id, "coop_run"))
            {
                coop_run = 0;
                coop_hurt = 0;
            }
            var _d = scr_tile_distance(id, _f);
            if (coop_hurt || (_went > 0 && _d <= 9 && scr_enemy_vision_check(_f, id, 1)))
            {
                if (!coop_run)
                {
                    scr_audio_play_at(alert_snd);
                }
                coop_run = 1;
            }
            if (coop_run && _d > 16)
            {
                coop_run = 0;
            }
            var _steps = _went;
            if (coop_hurt)
            {
                _steps = max(1, _steps);
            }
            coop_hurt = 0;
            if (coop_run)
            {
                target = _f;
                alarmPercent = 100;
                state = "flee";
                var _gone = 0;
                if (!_mine && _steps > 0 && ds_list_empty(lock_turn))
                {
                    for (var _s = 0; _s < _steps; _s++)
                    {
                        if (!_gone)
                        {
                            var _exit = instance_nearest(x, y, o_tile_transition);
                            if (instance_exists(_exit))
                            {
                                if (scr_tile_distance(_exit, id) <= 1)
                                {
                                    _gone = 1;
                                }
                            }
                            if (!_gone)
                            {
                                var _best = scr_tile_distance_xy(xx, yy, _f.xx, _f.yy) * 100 + point_distance(xx, yy, _f.xx, _f.yy);
                                var _bx = -1;
                                var _by = -1;
                                for (var _ox = -1; _ox <= 1; _ox++)
                                {
                                    for (var _oy = -1; _oy <= 1; _oy++)
                                    {
                                        var _nx = floor(xx / 26) + _ox;
                                        var _ny = floor(yy / 26) + _oy;
                                        if (_nx > 0 && _ny > 0 && _nx < ds_grid_width(o_controller.posgrid) - 1 && _ny < ds_grid_height(o_controller.posgrid) - 1)
                                        {
                                            if (astar_get_cell(o_controller.newgrid, _nx, _ny) >= 0)
                                            {
                                                var _px = _nx * 26 + 13;
                                                var _py = _ny * 26 + 13;
                                                var _score = scr_tile_distance_xy(_px, _py, _f.xx, _f.yy) * 100 + point_distance(_px, _py, _f.xx, _f.yy);
                                                if (_score > _best)
                                                {
                                                    _best = _score;
                                                    _bx = _px;
                                                    _by = _py;
                                                }
                                            }
                                        }
                                    }
                                }
                                if (_bx > 0)
                                {
                                    if (_bx != xx)
                                    {
                                        image_xscale = abs(image_xscale) * sign(_bx - xx);
                                    }
                                    scr_change_coordinat(_bx, _by, id, 0, 1, 0, 0);
                                }
                            }
                        }
                    }
                }
                if (_gone)
                {
                    ai_is_on = 0;
                    instance_destroy_enemy_not_execute();
                }
            }
        }
    }
}
