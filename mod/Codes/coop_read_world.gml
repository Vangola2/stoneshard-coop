var _id = buffer_read(coop_in, 6);
var _size = buffer_read(coop_in, 6);
var _off = buffer_read(coop_in, 6);
var _len = buffer_read(coop_in, 3);
var _data = buffer_tell(coop_in);
if (coop_leader || w_ready != 0 || _size <= 0 || _size > 67108864 || _len <= 0 || _len > 8000 || _off + _len > _size)
{
    exit;
}
if (_id != w_in_id)
{
    if (w_in_have > 0 && current_time - w_req_t < 5000 && w_in_id != 0)
    {
        exit;
    }
    ds_map_clear(w_in_map);
    if (w_in >= 0)
    {
        buffer_delete(w_in);
    }
    w_in = buffer_create(_size, 0, 1);
    w_in_id = _id;
    w_in_size = _size;
    w_in_have = 0;
    w_req_have = 0;
}
if (_size == w_in_size && _off >= w_in_have && !ds_map_exists(w_in_map, _off))
{
    buffer_copy(coop_in, _data, _len, w_in, _off);
    ds_map_add(w_in_map, _off, _len);
    while (ds_map_exists(w_in_map, w_in_have))
    {
        w_in_have += ds_map_find_value(w_in_map, w_in_have);
    }
    w_req_t = current_time;
    if (w_in_have >= w_in_size)
    {
        w_played = 0;
        w_ready = 1;
    }
}
