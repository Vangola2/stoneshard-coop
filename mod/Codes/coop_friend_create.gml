event_inherited();
target = -4;
sprite_index_mask_previous = -1;
skill_id_name = array_create(0);
is_enemy = 1;
name = "Friend";
HP = 100;
max_hp = 100;
visible = 1;
scr_locationRoomEntityInitSavable(id, 0);
var _own = ",enemylist,data,buffer_buff_data,map_skills,pass_skill,";
if (instance_exists(o_player))
{
    var _names = variable_instance_get_names(o_player.id);
    for (var i = 0; i < array_length(_names); i++)
    {
        var _nm = _names[i];
        if (!variable_instance_exists(id, _nm) && string_pos("," + _nm + ",", _own) == 0)
        {
            var _val = variable_instance_get(o_player.id, _nm);
            if (!is_method(_val) && !is_struct(_val))
            {
                variable_instance_set(id, _nm, _val);
            }
        }
    }
}
var _kind = 0;
while (_kind < 5)
{
    var _list = "Duration_Resistance=0,Hunger_Resistance=0,Immunity=0,Magic_Resistance_Hands=0,Magic_Resistance_Head=0,Magic_Resistance_Legs=0,Magic_Resistance_Tors=0,Morale=0,Nature_Resistance_Hands=0,Nature_Resistance_Head=0,Nature_Resistance_Legs=0,Nature_Resistance_Tors=0,Noise_Produced=0,Pattern=0,Physical_Resistance_Hands=0,Physical_Resistance_Head=0,Physical_Resistance_Legs=0,Physical_Resistance_Tors=0,ReputationGainContract=0,ReputationGainGlobal=0,STL=0,Swimming_Cost=0,Sword_Duration_Resistance=0,Toxicity_Resistance=0,bArmor_Piercing=0,bBlock_Power=0,bBlock_Recovery=0,bCRT=0,bCTA=0,bDEF=0,bDMG=0,bDamage_Returned=0,bEVS=0,bFMB=0,bFortitude=0,bHealth_Restoration=0,bHit_Chance=0,bMP_Restoration=0,bManasteal=0,bPRR=0,bPain_Resistance=0,bSwimming_Cost=0,desc=0,max_dmg=0,max_hp_cosnt=0,mobIndex=0,priorityAreaFire=0,priorityAreaInferno=0,priorityAreaMagma=0,priorityBurningOffering=0,priorityDanger=0,priorityEarthQuake=0,priorityStunAvoid=0,priorityTrapBear=0,priorityTrapSpike=0,blood_counter=0,inside_particles=0,Received_XP=100,VIT=10,bSTR=10,bAGL=10,bPRC=10,bVIT=10,bWIL=10,bHP=100,bMP=100,brange=1,melee_range=1,imaginaryFriendsKilled=0,minibossTrophy=-4,isBoss=0,is_deal_damage=0,is_quest=0,is_quest_corpse=0,skip_turn=0,footsteps_sprite=-4,isMiniboss=0,reload=1,isGroundLockTurn=0,isStaticSave=0,loot_script=-4,fight_sprite=-4,fly_buff=-4,can_swap=0,havePenaltyAttack=1,haveKnockbackSkills=0,blood_emit=1,sound_animation_playing=0,tongue_yshift=0,targetAlpha=1,alarmPercent=0,canDisarm=0,logFOVTurns=0,Damage_Received=100,alert_snd=-4,child=-4,target_choosed=-4,is_broke=1,have_shield=0,ammo=-4,ammoCount=0,suspicious_turns=25,is_suspicious=0,is_agred=0,corpse_image_index=0,type_col=16777215,corpse_sprite=-4,gain_xp=0,cursor=-4,is_permanent_animation=0,threat_sound_array=-4,threat_sound=-4,move_target=-4,bHealing_Received=100,animation_CD=0,skill_target=-4,is_turn_sound=0,isCrossbowmanEnemy=0,crossbowIsLoaded=0,flee_limit=0,is_ally_death=0,ai_script=-4,skill_range=1,idle_sound=-4,is_use_skill=0,is_attack=0,loot_corpse=-4,contract_loot=-4,create_unit=0,open_arcane_spells=0,is_fake_mage=0,sound_out=-4,sound_emitter=-4,is_corpse_spawn=0,last_skill=-4,lock_movement=0,STR=10,AGL=10,PRC=10,Vitality=10,WIL=10,bVSN=0,bmax_hp=0,Head_DEF=0,Body_DEF=0,Arms_DEF=0,Legs_DEF=0,bHead_DEF=0,bBody_DEF=0,bArms_DEF=0,bLegs_DEF=0,Bleeding_Resistance_Head=0,Bleeding_Resistance_Tors=0,Bleeding_Resistance_Hands=0,Bleeding_Resistance_Legs=0,Poison_Resistance_Head=0,Poison_Resistance_Tors=0,Poison_Resistance_Hands=0,Poison_Resistance_Legs=0,";
    if (_kind == 1)
    {
        _list = "spawn_type,id_name,suspicious_text,skill,suspicious_voice_tag,hostile_voice_tag,attack_voice_tag,skill_voice_tag,dead_voice_tag,movement_voice_tag,injury_voice_tag,retreat_voice_tag,retreat_ally_voice_tag,bleed_voice_tag,interruption_voice_tag,_debug_final,material_type,hide_type,idle_undead_speech,type,class,sex,unitParamName,";
    }
    if (_kind == 2)
    {
        _list = "loot_list_meat,loot_list_add,trap_found_list,sound_animation_list,idle_animation,consum_list,trail_list,pass_skill,enemylist,";
    }
    if (_kind == 3)
    {
        _list = "data,questions_close_map,map_skills,buffer_buff_data,unitInventory,skill_sets_map,";
    }
    if (_kind == 4)
    {
        _list = "tileArrayDebug,skill_active_set,jumpCoordsArray,";
    }
    while (string_length(_list) > 0)
    {
        var _at = string_pos(",", _list);
        var _part = string_copy(_list, 1, _at - 1);
        _list = string_delete(_list, 1, _at);
        var _def = 0;
        if (_kind == 0)
        {
            var _eq = string_pos("=", _part);
            _def = real(string_delete(_part, 1, _eq));
            _part = string_copy(_part, 1, _eq - 1);
        }
        if (!variable_instance_exists(id, _part))
        {
            if (_kind == 1)
            {
                _def = "";
            }
            if (_kind == 2)
            {
                _def = ds_list_create();
            }
            if (_kind == 3)
            {
                _def = ds_map_create();
            }
            if (_kind == 4)
            {
                _def = array_create(0);
            }
            variable_instance_set(id, _part, _def);
        }
    }
    _kind += 1;
}
susp_x = x;
susp_y = y;
xPreviousTurn = floor(x / 26);
yPreviousTurn = floor(y / 26);
lock_movement = 0;
last_skill = -4;
is_simple = 1;
max_mp = 100;
MP = 100;
bMP = 100;
attributes_owner_depender = 0;
size = "coop";
is_hostile = 0;
state = "idle";
if (variable_global_exists("enemy_balance_csv"))
{
    var _tab = global.enemy_balance_csv;
    for (var _r = 1; _r < array_length(_tab); _r++)
    {
        var _line = _tab[_r];
        if (mobIndex <= 0 && _line[0] == "Generic NPC")
        {
            mobIndex = _r;
        }
    }
}
Stun_Immunity = 0;
