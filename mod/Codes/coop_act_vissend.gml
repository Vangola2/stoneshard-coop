vs_tick -= 1;
if (vs_tick > 0)
{
    exit;
}
vs_tick = 4;
var _net = o_coop_net.id;
if (!_net.coop_same || !instance_exists(o_player) || instance_exists(o_smoothRoomChanger))
{
    exit;
}
var _p = array_create(26);
var _k = array_create(26);
var _n = 0;
with (o_stone_spikes_instance)
{
    culling = 2;
}
with (o_stone_spikes_vengeance)
{
    culling = 2;
}
with (o_runic_boulder)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (HP > 0)
        {
            _p[_n] = id;
            _k[_n] = 1;
            _n += 1;
        }
    }
}
with (o_stone_spikes_instance)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (1)
        {
            _p[_n] = id;
            _k[_n] = 1;
            _n += 1;
        }
    }
}
with (o_stone_spikes_vengeance)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (1)
        {
            _p[_n] = id;
            _k[_n] = 1;
            _n += 1;
        }
    }
}
var _shared = ",o_p_fire,o_acidpool,o_inferno_tile,o_coals_and_embers_tile,o_lava_tile,o_bone_fire,o_bonelake,o_skill_aura_smoke,o_skill_aura_poison_smoke,";
with (c_tile_mark)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02 && string_pos("trap", object_get_name(object_index)) == 0 && string_pos("," + object_get_name(object_index) + ",", _shared) == 0 && object_index != o_invisible_mark && !object_is_ancestor(object_index, o_invisible_mark))
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_spells)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_shell_damage)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02 && !variable_instance_exists(id, "coop_k"))
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_aoe_spell_animated)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_rock_toss)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_phantom_bats)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_constrict)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_stonespikescracks)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_petrificationcracks)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_stonespikes_end)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_runicboulder_end)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_acidpool_end)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_bonelake_end)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_crimsonbanner_end)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_shockwave_tile)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (visible && sprite_index != s_empty && image_alpha > 0.02)
        {
            _p[_n] = id;
            _k[_n] = 0;
            _n += 1;
        }
    }
}
with (o_onUnitEffectSprite)
{
    if (_n < 26 && sprite_exists(sprite_index))
    {
        if (ownerIsPlayer && isVisible && !isHidden && sprite_index != s_empty && string_pos("," + object_get_name(object_index) + ",", other.vs_self) > 0)
        {
            _p[_n] = id;
            _k[_n] = 2;
            _n += 1;
        }
    }
}
var _un = 0;
var _ui = array_create(12);
var _uo = array_create(12);
var _ud = array_create(12);
var _ux = array_create(12);
var _uy = array_create(12);
var _lead = _net.coop_leader;
var _rev = _net.m_rev;
var _ids = _net.h_ids;
with (o_onUnitEffectSprite)
{
    if (_un < 12 && !ownerIsPlayer && !isDestroyable && !variable_instance_exists(id, "coop_vs"))
    {
        if (instance_exists(owner) && string_pos("," + object_get_name(object_index) + ",", other.vs_unit) > 0)
        {
            var _who = -1;
            var _own = owner.id;
            if (_lead)
            {
                if (ds_list_find_index(_ids, _own) >= 0)
                {
                    _who = real(_own);
                }
            }
            else
            {
                if (ds_map_exists(_rev, string(real(_own))))
                {
                    _who = real(ds_map_find_value(_rev, string(real(_own))));
                }
            }
            if (_who > 0)
            {
                _ui[_un] = _who;
                _uo[_un] = object_index;
                _ud[_un] = clamp(depthOffset, -30000, 30000);
                _ux[_un] = clamp(offsetBaseX, -120, 120);
                _uy[_un] = clamp(offsetBaseY, -120, 120);
                _un += 1;
            }
        }
    }
}
if (_n + _un == 0)
{
    vs_idle += 1;
    if (vs_idle > 6)
    {
        exit;
    }
}
else
{
    vs_idle = 0;
}
vs_seq += 1;
var _out = _net.coop_out;
buffer_seek(_out, 0, 0);
buffer_write(_out, 1, 199);
buffer_write(_out, 1, 19);
buffer_write(_out, 1, 17);
buffer_write(_out, 6, _net.coop_uid);
buffer_write(_out, 6, vs_seq);
buffer_write(_out, 6, room);
buffer_write(_out, 1, _n);
for (var _i = 0; _i < _n; _i++)
{
    var _e = _p[_i];
    var _ex = _e.x;
    var _ey = _e.y;
    var _dp = _e.depth;
    var _sx = _e.image_xscale;
    if (_k[_i] == 2 && _e.object_index == o_onUnitEffectLantern)
    {
        _ex = _e.x - o_player.x;
        _ey = _e.y - o_player.y;
        _dp = 0;
        _k[_i] = 4;
    }
    if (_k[_i] == 2)
    {
        _sx = _e.scaleBaseX;
        _ex = _e.offsetBaseX;
        _ey = _e.offsetBaseY;
        _dp = 0;
        if (_e.depthOffset >= 0)
        {
            _k[_i] = 3;
        }
        if (_e.noFlip)
        {
            _k[_i] += 2;
        }
    }
    buffer_write(_out, 6, real(_e));
    buffer_write(_out, 1, _k[_i]);
    buffer_write(_out, 6, _e.sprite_index);
    buffer_write(_out, 1, clamp(floor(_e.image_index), 0, 255));
    buffer_write(_out, 4, clamp(round(_ex), -30000, 30000));
    buffer_write(_out, 4, clamp(round(_ey), -30000, 30000));
    buffer_write(_out, 4, clamp(round(_sx * 100), -30000, 30000));
    buffer_write(_out, 4, clamp(round(_e.image_yscale * 100), -30000, 30000));
    buffer_write(_out, 4, round(_e.image_angle) mod 360);
    buffer_write(_out, 1, clamp(round(_e.image_alpha * 100), 0, 100));
    buffer_write(_out, 5, _e.image_blend);
    buffer_write(_out, 4, clamp(round(_dp), -30000, 30000));
}
buffer_write(_out, 1, _un);
for (var _j = 0; _j < _un; _j++)
{
    buffer_write(_out, 6, _ui[_j]);
    buffer_write(_out, 6, _uo[_j]);
    buffer_write(_out, 4, _ud[_j]);
    buffer_write(_out, 2, _ux[_j]);
    buffer_write(_out, 2, _uy[_j]);
}
with (_net)
{
    event_user(4);
}
