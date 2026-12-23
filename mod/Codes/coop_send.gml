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
        if (ds_list_find_index(fq_tag, _tag) < 0 && ds_list_size(fq_tag) < 24)
        {
            var _copy = buffer_create(_len, 0, 1);
            buffer_copy(coop_out, 0, _len, _copy, 0);
            ds_list_add(fq_buf, _copy);
            ds_list_add(fq_tag, _tag);
        }
        st_big += 1;
    }
    else
    {
        steam_net_packet_set_type(_mode);
        steam_net_packet_send(coop_peer, coop_out, _len);
    }
}
