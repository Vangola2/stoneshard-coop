var _len = buffer_tell(coop_out);
if (coop_state == 3)
{
    network_send_udp(coop_sock, "127.0.0.1", 27620, coop_out, _len);
    network_send_udp(coop_sock, "127.0.0.1", 27621, coop_out, _len);
    network_send_broadcast(coop_sock, 27620, coop_out, _len);
    network_send_broadcast(coop_sock, 27621, coop_out, _len);
}
if (coop_state == 2)
{
    var _mode = 0;
    if (current_time - coop_last_seen > 2000 && current_time - st_hello > 500)
    {
        st_hello = current_time;
        _mode = 2;
    }
    if (_len > 900)
    {
        var _tag = string_copy(buffer_md5(coop_out, 0, _len), 1, 10);
        var _cnt = ceil(_len / 800);
        steam_net_packet_set_type(0);
        for (var _p = 0; _p < _cnt; _p++)
        {
            var _n = min(800, _len - _p * 800);
            buffer_seek(fr_out, 0, 0);
            buffer_write(fr_out, 1, 199);
            buffer_write(fr_out, 1, 15);
            buffer_write(fr_out, 1, 15);
            buffer_write(fr_out, 6, coop_uid);
            buffer_write(fr_out, 11, _tag);
            buffer_write(fr_out, 3, _len);
            buffer_write(fr_out, 3, _p);
            buffer_write(fr_out, 3, _n);
            var _pos = buffer_tell(fr_out);
            buffer_copy(coop_out, _p * 800, _n, fr_out, _pos);
            steam_net_packet_send(coop_peer, fr_out, _pos + _n);
        }
        st_big += 1;
    }
    else
    {
        steam_net_packet_set_type(_mode);
        steam_net_packet_send(coop_peer, coop_out, _len);
    }
}
