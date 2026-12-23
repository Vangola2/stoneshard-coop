if (coop_state == 3)
{
    if (ds_map_find_value(async_load, "id") == coop_sock && ds_map_find_value(async_load, "type") == 3)
    {
        var _size = ds_map_find_value(async_load, "size");
        if (_size >= 7 && _size <= 32000)
        {
            buffer_fill(coop_in, 0, 1, 0, 32768);
            buffer_copy(ds_map_find_value(async_load, "buffer"), 0, _size, coop_in, 0);
            event_user(0);
        }
    }
}
