var _net = o_coop_net.id;
var _cut = 0;
if (instance_exists(o_coop_act))
{
    _cut = o_coop_act.lost_lock;
}
if (_net.coop_wait && (_net.coop_same || _cut) && instance_exists(o_player))
{
    gray_wait += 1;
}
else
{
    gray_wait = 0;
}
if (gray_wait > 10)
{
    gray = min(1, gray + 0.08);
}
else
{
    if (gray_wait == 0)
    {
        gray = max(0, gray - 0.12);
    }
}
