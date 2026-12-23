var _f = file_text_open_append("coop_log.txt");
if (_f >= 0)
{
    file_text_write_string(_f, date_datetime_string(date_current_datetime()) + "  " + lg_text);
    file_text_writeln(_f);
    file_text_close(_f);
}
