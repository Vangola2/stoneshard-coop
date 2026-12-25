if (!instance_exists(o_player) || current_time - coop_last_seen > 5000)
{
    exit;
}
if (!variable_global_exists("playerSpriteArray"))
{
    exit;
}
if (!is_array(global.playerSpriteArray))
{
    exit;
}
var _spr = global.playerSpriteArray[0];
if (!sprite_exists(_spr))
{
    exit;
}
if (variable_global_exists("playerSpritePartsArray"))
{
    var _sig = "";
    for (var _pp = 0; _pp < global.playerSpritePartsArrayHeight; _pp++)
    {
        var _one = global.playerSpritePartsArray[_pp];
        _sig += string(_one[0]) + ":" + string(_one[1]) + ",";
    }
    if (_sig != look_sig)
    {
        look_sig = _sig;
        look_soon = 3;
    }
}
if (look_soon > 0)
{
    look_soon -= 1;
    if (look_soon == 0)
    {
        look_tick = 0;
    }
}
look_tick -= 1;
if (look_tick <= 0 || _spr != look_seen)
{
    look_tick = 120;
    look_seen = _spr;
    var _file = "coop_look_out_" + look_tag + ".png";
    sprite_save(_spr, 0, _file);
    if (file_exists(_file))
    {
        var _buf = buffer_load(_file);
        file_delete(_file);
        if (_buf >= 0)
        {
            var _size = buffer_get_size(_buf);
            var _hash = buffer_md5(_buf, 0, _size);
            if (_hash != look_hash && _size > 0 && _size < 30000)
            {
                if (look_buf >= 0)
                {
                    buffer_delete(look_buf);
                }
                look_buf = _buf;
                look_size = _size;
                look_hash = _hash;
                look_xo = sprite_get_xoffset(_spr);
                look_yo = sprite_get_yoffset(_spr);
                look_id = 1 + (get_timer() mod 1999999999);
                look_wait = 0;
                look_try = 0;
            }
            else
            {
                buffer_delete(_buf);
            }
        }
    }
}
look_wait -= 1;
if (look_id != 0 && look_acked != look_id && look_wait <= 0)
{
    look_wait = 30;
    look_try += 1;
    if (look_try > 5)
    {
        look_wait = 90;
    }
    if (instance_exists(o_coop_act) && (look_try == 1 || look_try == 10))
    {
        with (o_coop_act)
        {
            lg_text = "my look sent, try " + string(other.look_try) + ", size " + string(other.look_size);
            event_user(8);
        }
    }
    buffer_seek(coop_out, 0, 0);
    buffer_write(coop_out, 1, 199);
    buffer_write(coop_out, 1, 19);
    buffer_write(coop_out, 1, 11);
    buffer_write(coop_out, 6, coop_uid);
    buffer_write(coop_out, 6, look_id);
    buffer_write(coop_out, 4, look_xo);
    buffer_write(coop_out, 4, look_yo);
    buffer_write(coop_out, 3, look_size);
    var _pos = buffer_tell(coop_out);
    buffer_copy(look_buf, 0, look_size, coop_out, _pos);
    buffer_seek(coop_out, 0, _pos + look_size);
    event_user(4);
}
