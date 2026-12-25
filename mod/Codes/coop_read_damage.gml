var _room = buffer_read(coop_in, 6);
var _n = buffer_read(coop_in, 1);
if (!coop_same || !coop_leader || _room != room)
{
    exit;
}
for (var i = 0; i < _n; i++)
{
    var _e = real(buffer_read(coop_in, 6));
    var _t = real(buffer_read(coop_in, 8));
    if (instance_exists(_e))
    {
        if (object_is_ancestor(_e.object_index, o_enemy))
        {
            var _key = string(real(_e));
            var _old = 0;
            if (ds_map_exists(h_applied, _key))
            {
                _old = ds_map_find_value(h_applied, _key);
            }
            if (_t > _old + 0.01)
            {
                var _before = _e.HP;
                ds_map_set(h_applied, _key, _t);
                if (_e.is_o_NPC_ancestor)
                {
                    if (_before > 0 && _e.state != "KO" && instance_exists(o_player))
                    {
                        _e.last_attacker = o_player.id;
                        with (o_player)
                        {
                            scr_simple_damage(_e, min(_before, _t - _old));
                        }
                        if (instance_exists(_e))
                        {
                            if (object_is_ancestor(_e.object_index, o_brewery_npc) && _e.is_neutral)
                            {
                                scr_dialogue_complete("__brewery_route_ruined", 1);
                                with (o_brewery_npc)
                                {
                                    if (is_neutral)
                                    {
                                        scr_npc_transition_to_enemy(0);
                                        scr_stateAttackAbs(1);
                                    }
                                }
                            }
                        }
                    }
                }
                else if (_before > 0)
                {
                    if (_before - (_t - _old) <= 0)
                    {
                        if (instance_exists(o_player))
                        {
                            _e.last_attacker = o_player.id;
                        }
                    }
                    else
                    {
                        if (instance_exists(o_coop_friend))
                        {
                            _e.last_attacker = o_coop_friend.id;
                            with (_e)
                            {
                                if (scr_is_prey_animal())
                                {
                                    coop_run = 1;
                                    coop_hurt = 1;
                                }
                                if (!scr_is_prey_animal() && ai_is_on)
                                {
                                    is_neutral = 0;
                                    target = o_coop_friend.id;
                                    if (instance_exists(o_controller))
                                    {
                                        coop_mad = o_controller.turns + 8;
                                    }
                                    scr_stateNPCCombatAbs();
                                }
                            }
                        }
                    }
                    _e.HP = max(0, _before - (_t - _old));
                    if (_e.HP <= 0)
                    {
                        with (o_skill_passive)
                        {
                            if (owner == _e)
                            {
                                target = _e;
                                damage = _t - _old;
                                event_user(12);
                            }
                        }
                        if (instance_exists(_e))
                        {
                            if (_e.HP > 0)
                            {
                                coop_dbg = "#" + _key + " is not dead yet: last breath";
                            }
                        }
                    }
                }
                coop_dbg = "friend hit #" + _key + ": HP " + string(_before) + " -> " + string(_e.HP);
            }
        }
        else
        {
            coop_dbg = "hit rejected, not an enemy #" + string(real(_e));
        }
    }
    else if (_t < 100000)
    {
        coop_dbg = "hit rejected, no enemy #" + string(real(_e));
    }
}
