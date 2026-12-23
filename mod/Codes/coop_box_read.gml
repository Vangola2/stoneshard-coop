var _b = o_coop_net.coop_in;
var _id = buffer_read(_b, 6);
var _len = buffer_read(_b, 3);
var _data = buffer_tell(_b);
if (_id == b_have || _len <= 0 || _len > 30000 || !instance_exists(o_player) || (!o_coop_net.w_joined && !o_coop_net.w_shared))
{
    exit;
}
var _zip = buffer_create(_len, 0, 1);
buffer_copy(_b, _data, _len, _zip, 0);
var _raw = buffer_decompress(_zip);
buffer_delete(_zip);
if (_raw < 0)
{
    exit;
}
b_have = _id;
buffer_seek(_raw, 0, 0);
var _key = buffer_read(_raw, 11);
var _js = buffer_read(_raw, 11);
buffer_delete(_raw);
ds_map_set(pend, _key, _js);
ds_map_set(pend_t, _key, scr_timeGetTimestamp());
