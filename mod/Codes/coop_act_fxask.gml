fx_yes = 0;
if (object_is_ancestor(fx_ask, o_debuff) || object_is_ancestor(fx_ask, o_buff))
{
    fx_yes = 1;
    if (object_is_ancestor(fx_ask, o_invisible_buff) || object_is_ancestor(fx_ask, o_condition_debuff) || object_is_ancestor(fx_ask, o_condition_debuff_permanent) || object_is_ancestor(fx_ask, o_wound_debuff))
    {
        fx_yes = 0;
    }
    if (string_pos("o_db_inj", object_get_name(fx_ask)) > 0 || fx_ask == o_db_knockbacked)
    {
        fx_yes = 0;
    }
}
