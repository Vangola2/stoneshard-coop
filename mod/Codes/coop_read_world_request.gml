var _id = buffer_read(coop_in, 6);
var _off = buffer_read(coop_in, 6);
if (!coop_leader || !instance_exists(o_player))
{
    exit;
}
var _here = string(real(room)) + "_" + string(real(global.playerGridX)) + "_" + string(real(global.playerGridY)) + "_" + string(real(global.floor_counter));
if (w_out < 0 || (_id != w_out_id && (current_time - w_out_time > 20000 || _here != w_out_key)))
{
    event_perform(2, 5);
    _off = 0;
}
if (w_out < 0)
{
    exit;
}
if (_id != w_out_id)
{
    _off = 0;
}
w_out_time = current_time;
for (var _c = 0; _c < 24; _c++)
{
    if (_off >= 0 && _off < w_out_size)
    {
        var _len = min(800, w_out_size - _off);
        buffer_seek(coop_out, 0, 0);
        buffer_write(coop_out, 1, 199);
        buffer_write(coop_out, 1, 15);
        buffer_write(coop_out, 1, 9);
        buffer_write(coop_out, 6, coop_uid);
        buffer_write(coop_out, 6, w_out_id);
        buffer_write(coop_out, 6, w_out_size);
        buffer_write(coop_out, 6, _off);
        buffer_write(coop_out, 3, _len);
        var _pos = buffer_tell(coop_out);
        buffer_copy(w_out, _off, _len, coop_out, _pos);
        buffer_seek(coop_out, 0, _pos + _len);
        event_user(4);
        _off += _len;
        if (_off >= w_out_size)
        {
            w_shared = 1;
        }
    }
}
