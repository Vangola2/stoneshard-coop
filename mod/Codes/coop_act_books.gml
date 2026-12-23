var _read = scr_atr("Books_Read");
if (!is_undefined(_read) && ds_exists(_read, 2))
{
    with (o_inv_book)
    {
        if (ds_exists(data, 1) && !instance_exists(o_open_book))
        {
            if (ds_map_exists(data, "is_execute") && ds_list_find_index(_read, idName) < 0)
            {
                ds_map_delete(data, "is_execute");
                mid_text = ds_map_find_value_ext(global.book_mid_text, idName, "");
                o_coop_net.coop_dbg = "a book read by the friend can be read by you too";
            }
        }
    }
}
var _food = scr_atr("recipesFoodOpened");
var _tool = scr_atr("recipesConsumsOpened");
if (!is_undefined(_food) && !is_undefined(_tool) && ds_exists(_food, 2) && ds_exists(_tool, 2))
{
    with (o_inv_recipes)
    {
        if (ds_exists(data, 1))
        {
            var _own = _food;
            var _line = 76;
            if (object_is_ancestor(object_index, o_inv_recipes_craft))
            {
                _own = _tool;
                _line = 78;
            }
            var _left = ds_map_find_value(data, "charge");
            if (!is_undefined(_left) && ds_list_find_index(_own, idName) < 0)
            {
                if (_left == 0)
                {
                    charge = 1;
                    ds_map_replace(data, "charge", 1);
                    mid_text = string_replace_all(mid_text, "\n\n~r~" + ds_list_find_value(global.other_hover, _line) + "~/~", "");
                    o_coop_net.coop_dbg = "a recipe learned by the friend can be learned by you too";
                }
            }
        }
    }
}
