var _id = buffer_read(coop_in, 6);
var _xo = buffer_read(coop_in, 4);
var _yo = buffer_read(coop_in, 4);
var _len = buffer_read(coop_in, 3);
var _data = buffer_tell(coop_in);
if (_id == look_have || _len <= 0 || _len > 30000)
{
    exit;
}
look_have = _id;
var _file = "coop_look_in_" + look_tag + ".png";
var _png = buffer_create(_len, 0, 1);
buffer_copy(coop_in, _data, _len, _png, 0);
buffer_save(_png, _file);
buffer_delete(_png);
if (file_exists(_file))
{
    var _new = sprite_add(_file, 1, 0, 0, _xo, _yo);
    file_delete(_file);
    if (sprite_exists(_new))
    {
        if (sprite_get_width(_new) <= 256 && sprite_get_height(_new) <= 256)
        {
            if (sprite_exists(look_sprite))
            {
                sprite_delete(look_sprite);
            }
            look_sprite = _new;
            if (instance_exists(o_coop_act))
            {
                with (o_coop_act)
                {
                    lg_text = "friend look received, size " + string(_len);
                    event_user(8);
                }
            }
        }
        else
        {
            sprite_delete(_new);
        }
    }
}
