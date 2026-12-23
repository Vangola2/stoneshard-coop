if (block_on && (block_room != room || !instance_exists(o_controller)))
{
    block_on = 0;
}

var _cx = floor(ghost_tx / 26);
var _cy = floor(ghost_ty / 26);
var _want = coop_same;
if (_want)
{
    if (floor(o_player.x / 26) == _cx && floor(o_player.y / 26) == _cy)
    {
        _want = 0;
    }
    if (floor(o_player.xx / 26) == _cx && floor(o_player.yy / 26) == _cy)
    {
        _want = 0;
    }
}

if (block_on && (!_want || block_x != _cx || block_y != _cy))
{
    block_on = 0;
    var _free = 1;
    if (block_x >= 0 && block_y >= 0 && block_x < ds_grid_width(o_controller.posgrid) && block_y < ds_grid_height(o_controller.posgrid))
    {
        var _unit = ds_grid_get(o_controller.posgrid, block_x, block_y);
        if (is_undefined(_unit))
        {
            _unit = -4;
        }
        if (instance_exists(_unit))
        {
            if (_unit.object_index == o_coop_friend)
            {
                ds_grid_set(o_controller.posgrid, block_x, block_y, -4);
            }
            else
            {
                _free = 0;
            }
        }
    }
    if (_free)
    {
        scr_collision_clear(o_controller.newgrid, block_x, block_y, 1);
    }
}

if (block_on && instance_exists(o_coop_friend) && block_x >= 0 && block_y >= 0 && block_x < ds_grid_width(o_controller.posgrid) && block_y < ds_grid_height(o_controller.posgrid))
{
    var _have = ds_grid_get(o_controller.posgrid, block_x, block_y);
    if (is_undefined(_have))
    {
        _have = -4;
    }
    if (!instance_exists(_have))
    {
        ds_grid_set(o_controller.posgrid, block_x, block_y, o_coop_friend.id);
    }
}

if (_want)
{
    if (astar_get_cell(o_controller.newgrid, _cx, _cy) >= 0)
    {
        scr_collision_add_enemy(o_controller.newgrid, _cx, _cy);
        block_on = 1;
        block_room = room;
        block_x = _cx;
        block_y = _cy;
        if (instance_exists(o_coop_friend))
        {
            ds_grid_set(o_controller.posgrid, _cx, _cy, o_coop_friend.id);
        }
    }
}
