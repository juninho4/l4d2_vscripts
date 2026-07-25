::JJJ_RandomPistols_Map <-
{
	SINGLE = "models/v_models/v_pistolA.mdl",
	DUAL = "models/v_models/v_dual_pistolA.mdl",
	WORLD = ["models/w_models/weapons/w_pistol_B.mdl", "models/w_models/weapons/w_pistol_A.mdl", "models/w_models/weapons/w_pistol_A_dual.mdl"]

	map = Director.GetMapName(),
	gamemode = Director.GetGameModeBase(),

	function PreChangeModel(pistol, dual, spawn = false)
	{
		if(pistol.ValidateScriptScope())
		{
			local scope = pistol.GetScriptScope();
			if(!("JJJ_randompistols" in scope))
			{
				scope.JJJ_randompistols <- dual ? [0, 0, 0] : [0, 0];
			}

			local values = scope.JJJ_randompistols;
			if(values.len() == 3)
			{
				pistol.SetBodygroup(3, values[2]);
				pistol.SetBodygroup(4, values[1]);
			}
			else if(values.len() == 2)
			{
				pistol.SetBodygroup(3, values[1]);
			}

			NetProps.SetPropInt(pistol, "m_nSkin", values[0]);
			if(spawn)
			{
				NetProps.SetPropInt(pistol, "m_nWeaponSkin", values[0]);
			}

			return scope.JJJ_randompistols;
		}
		return dual ? [0, 0, 0] : [0, 0];
	}

	// * DEMAND #2
	c1m2_pos = [Vector(-4942.0, -1817.0, 464.0), Vector(-4951.0, -1817.0, 464.0), Vector(-4960.0, -1817.0, 464.0), Vector(-4971.0, -1817.0, 464.0)], // * DEMAND #3
	c1m2_skin = [4, 3, 2, 1],

	function weapon_pistol_spawn(pistol, map_table)
	{
		local dual = (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1)

		// * DEMAND #2
		local C1M2 = null;
		/*
		if(c1m2 && (c1m2_idx.find(pistol.GetEntityIndex()) != null) && (c1m2_skin.len() > 0))
		{
			local random_idx = RandomInt(0, c1m2_skin.len() - 1)
			C1M2 = c1m2_skin[random_idx];
			c1m2_skin.remove(random_idx);
		}
		*/
		// * DEMAND #3
		if((map == "c1m2_streets") && (gamemode != "survival") && (gamemode != "scavenge"))
		{
			if(c1m2_pos.len() > 0 && c1m2_skin.len() > 0)
			{
				local pos1 = pistol.GetOrigin();
				local pos2 = c1m2_pos[0];
				if(pos1.x == pos2.x && pos1.y == pos2.y && pos1.z == pos2.z)
				{
					c1m2_pos.remove(0);
					C1M2 = c1m2_skin.pop();
				}
			}

		}

		local values = ::JJJ_RandomPistols.SetVariables(pistol, dual, C1M2);

		map_table[pistol.GetOrigin().ToKVString()] <- values;
		if(WORLD.find(pistol.GetModelName()) != null)
		{
			PreChangeModel(pistol, dual, true);
		}
	}

	function CheckWeaponSpawn(pistol)
	{
		local selection_list = ["any", "any_pistol", "weapon_pistol"];
		local selection = NetProps.GetPropString(pistol, "m_iszWeaponToSpawn");
		return (selection_list.find(selection) != null);
	}

	function weapon_spawn(pistol, map_table)
	{
		local dual = (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1);

		local values = ::JJJ_RandomPistols.SetVariables(pistol, dual);

		map_table[pistol.GetOrigin().ToKVString()] <- values;
		if(CheckWeaponSpawn(pistol) && WORLD.find(pistol.GetModelName()) != null)
		{
			PreChangeModel(pistol, dual, true);
		}
	}

	function weapon_pistol(pistol, map_table)
	{
		local dual = (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1)

		local values = ::JJJ_RandomPistols.SetVariables(pistol, dual);

		map_table[pistol.GetOrigin().ToKVString()] <- values;
		if(WORLD.find(pistol.GetModelName()) != null)
		{
			PreChangeModel(pistol, dual);
		}
	}

	function OnGameEvent_round_start_pre_entity(params, run = false)
	{
		// if(gamemode == "versus")
		// {

		// }
		if(Director.IsSessionStartMap())
		{
			// * hard rain.
			SaveTable("JJJ_randompistols_c4", {});
			// * transition
			SaveTable("JJJ_randompistols_trans", {});
		}

		// * hard rain.
		local c4_table = {};
		local c4_maps_1 = ["c4m1_milltown_a", "c4m2_sugarmill_a"]
		RestoreTable("JJJ_randompistols_c4", c4_table);

		if(("JJJ_randompistols_rspn" in getroottable() && (gamemode != "survival" && gamemode != "scavenge")) || run)
		{
			if("JJJ_randompistols_rspn" in getroottable()) { delete ::JJJ_randompistols_rspn; }

			SaveTable("JJJ_randompistols_map", {});

			local map_table = {};
			local classnames = ["weapon_pistol_spawn", "weapon_spawn", "weapon_pistol"];

			foreach(j, c in classnames)
			{
				for(local pistol; pistol = Entities.FindByClassname(pistol, c);)
				{
					if(!pistol.IsValid()) { continue; }
					if(NetProps.GetPropEntity(pistol, "m_hOwner") == null)
					{
						// I can't believe this actually works lmao
						this[c](pistol, map_table);

						// * hard rain
						if(c4_maps_1.find(map) != null && pistol.ValidateScriptScope())
						{
							local scope = pistol.GetScriptScope();
							if("JJJ_randompistols" in scope)
							{
								c4_table[pistol.GetOrigin().ToKVString()] <- ::JJJ_RandomPistols.SetVariables(pistol, (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1));
							}
						}
					}
				}
			}
			SaveTable("JJJ_randompistols_map", map_table);
		}

		// * hard rain
		SaveTable("JJJ_randompistols_c4", c4_table);

		IncludeScript("JJJ_randompistols_map2", getroottable());
	}
	
	l4d1 = ["l4d1coop", "l4d1vs", "l4d1survival"],
	mutation = Director.GetGameMode(),

	function OnGameEvent_player_connect_full(params)
	{
		if(gamemode == "survival" || gamemode == "scavenge") // survival 1, scavenge 1
		{
			if("JJJ_randompistols_rspn" in getroottable())
			{
				OnGameEvent_round_start_pre_entity({}, true);
			}
		}
		// coop and realism.
		// setting variables when not first session.
		else if(!Director.IsSessionStartMap())
		{
			if(gamemode == "coop" || gamemode == "realism")
			{
				if("JJJ_randompistols_rspn" in getroottable())
				{
					OnGameEvent_round_start_pre_entity({}, true);
				}
				else
				{
					IncludeScript("JJJ_randompistols_map2", getroottable());
				}
			}
		}
		// * L4D1 MUTATION
		else if(l4d1.find(mutation) != null)
		{
			OnGameEvent_round_start_pre_entity({}, true);
		}
	}

	function OnGameEvent_round_freeze_end(params) // survival and scavenge only.
	{
		if(gamemode == "survival" || gamemode == "scavenge") // survival 2, scavenge 2
		{
			if(!("JJJ_randompistols_rspn" in getroottable()))
			{
				// no choice but to use delay.
				DoEntFire("!self", "RunScriptCode", "IncludeScript(\"JJJ_randompistols_map2\", getroottable())", 0.01, null, Entities.First());
			}
			return;
		}
		// coop, realism and versus.
		// mission losses and not first session
		else if(!("JJJ_randompistols_rspn" in getroottable())) // coop 2, realism 2, versus 2
		{
			// * L4D1 MUTATION
			if(l4d1.find(mutation) != null)
			{
				DoEntFire("!self", "RunScriptCode", "IncludeScript(\"JJJ_randompistols_map2\", getroottable())", 0.0, null, Entities.First());
			}
			else
			{
				IncludeScript("JJJ_randompistols_map2", getroottable());
			}
		}
	}

	/**
	 * TRANSITION MAINTAIN PISTOL SKINS
	 */

	function SavePistol()
	{
		local trans_table = {};
		SaveTable("JJJ_randompistols_trans", trans_table);

		local changelevel = null;
		local survivor = null;
		local touching = false;
		if(gamemode == "coop" || gamemode == "realism")
		{
			while(changelevel = Entities.FindByClassname(changelevel, "info_changelevel"))
			{
				while(survivor = Entities.FindByClassname(survivor, "player"))
				{
					if(survivor.IsValid() && survivor.IsSurvivor() && !survivor.IsDead() && !survivor.IsDying() && changelevel.IsTouching(survivor))
						{ touching = true; break; }
				}
				if(touching) { break; }
			}
			if(survivor == null) { return; }
		}
		else if(gamemode == "versus")
		{
			changelevel = Entities.FindByClassname(changelevel, "info_changelevel");
		}

		if(changelevel == null) { return; }

		local landmark = null;
		local landmark_name = NetProps.GetPropString(changelevel, "m_landmarkName");
		while(landmark = Entities.FindByClassname(landmark, "info_landmark"))
		{
			if(landmark.GetName() == landmark_name) { break; }
		}
		if(landmark == null) { return; }
		trans_table[landmark_name + "_"] <- 0;

		local classnames = ["weapon_pistol_spawn", "weapon_spawn", "weapon_pistol"];
		foreach(j, c in classnames)
		{
			for(local pistol; pistol = Entities.FindByClassname(pistol, c);)
			{
				if(!pistol.IsValid()) { continue; }
				if(pistol.ValidateScriptScope() && NetProps.GetPropEntity(pistol, "m_hOwner") == null)
				{
					local scope = pistol.GetScriptScope();
					if("JJJ_randompistols" in scope)
					{
						// at first i want to try parenting the pistol to the info_landmark to save the local origin.
						// but i have thought of a better idea.
						local origin = (pistol.GetOrigin() - landmark.GetOrigin()).ToKVString();

						trans_table[origin] <- ::JJJ_RandomPistols.ArrayToTable(scope.JJJ_randompistols);
					}
				}
			}
		}
		SaveTable("JJJ_randompistols_trans", trans_table);
	}

	function OnGameEvent_map_transition(params)
	{
		SavePistol();
	}
}

__CollectEventCallbacks(::JJJ_RandomPistols_Map, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);