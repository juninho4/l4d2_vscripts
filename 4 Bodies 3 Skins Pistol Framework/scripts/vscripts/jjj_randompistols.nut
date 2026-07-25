printl("===============================");
printl("Executing Random Pistols by ???");
printl("===============================");

/**
 * UPDATE 26/12/2025
 * Fixed issues relating to switching campaigns via voting.
 * Discoveries found:
 * - Switching campaigns via voting's event order seems to be the same as transitioning to the next map, but with some exceptions.
 * - player_first_spawn event do fire and Director.IsSessionStartMap() returns true.
 * - It is not the same as using changelevel convar.
 */

::JJJ_RandomPistols <-
{
	SINGLE = "models/v_models/v_pistolA.mdl",
	DUAL = "models/v_models/v_dual_pistolA.mdl",
	WORLD = ["models/w_models/weapons/w_pistol_B.mdl", "models/w_models/weapons/w_pistol_a.mdl", "models/w_models/weapons/w_pistol_A_dual.mdl"]

	gamemode = Director.GetGameModeBase(),

	function ArrayToTable(array)
	{
		local table = {};
		for(local i = 0; i < 3; i++)
		{
			try { table[i.tostring()] <- array[i]; } catch(e) { break; }
		}
		return table;
	}

	function TableToArray(table)
	{
		local array = [];
		for(local i = 0; i < 3; i++)
		{
			try { array.append(table[i.tostring()]); } catch(e) { break; }
		}
		return array;
	}

	function SetVariables(pistol, dual, C1M2 = null)
	{
		if(pistol.ValidateScriptScope())
		{
			local scope = pistol.GetScriptScope();
			if(!("JJJ_randompistols" in scope))
			{
				scope.JJJ_randompistols <- (dual) ? [RandomInt(0, 8), RandomInt(1, 4), RandomInt(1, 4)] : [RandomInt(0, 2), RandomInt(1, 4)];
				if(C1M2 != null) { scope.JJJ_randompistols[1] = C1M2 } // * DEMAND #2
			}

			return ArrayToTable(scope.JJJ_randompistols);
		}
		return (dual) ? {"0": 0, "1": 0, "2": 0} : {"0": 0, "1": 0};
	}

	original = false,
	original_table = {}, // reserved table for survivor's original pistol in the safe room

	function OnGameEvent_round_start_post_nav(params)
	{
		// survival
		if(gamemode == "survival" || gamemode == "scavenge")
		{
			// set the same model upon survival round end.
			for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
			{
				if(survivor.IsValid() && survivor.IsSurvivor() && !survivor.IsDead() && !survivor.IsDying())
				{
					OnGameEvent_player_transitioned({userid = survivor.GetPlayerUserId()} , true);
				}
			}
		}
		else if(gamemode == "versus")
		{
			// set the same model upon team switch.
			local temp_table = {};
			RestoreTable("JJJ_randompistols_original", temp_table);	// so restoring a table also deletes the table from the list, good to know.
			if(temp_table.len() > 0)
			{
				SaveTable("JJJ_randompistols_original", temp_table); // so restoring a table also deletes the table from the list, good to know.
				for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
				{
					if(survivor.IsValid() && survivor.IsSurvivor() && !survivor.IsDead() && !survivor.IsDying())
					{
						OnGameEvent_player_transitioned({userid = survivor.GetPlayerUserId()} , true);
					}
				}
			}
		}

		else if((gamemode == "coop" || gamemode == "realism"))
		{
			// mission lost, and only will work if it's the first session, transitions will not work.
			if(Director.IsSessionStartMap())
			{
				if(!original)
				{
					RestoreTable("JJJ_randompistols_original", original_table);
					original = true;
				}
				for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
				{
					if(survivor.IsValid() && survivor.IsSurvivor() && !survivor.IsDead() && !survivor.IsDying())
					{
						local s_c = NetProps.GetPropInt(survivor, "m_survivorCharacter").tostring();
						if(s_c in original_table)
						{
							local inv_table = {};
							GetInvTable(survivor, inv_table);
							local scope = survivor.GetScriptScope();

							foreach(i, w in inv_table)
							{
								if(w.GetClassname() == "weapon_pistol")
								{
									local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);
									local values = original_table[s_c];

									// My arrays got converted to tables after transition, wtf valve
									values = TableToArray(values);

									local new_values = dual ? [0, 0, 0] : [0, 0];
									if(values.len() == 3)
									{
										new_values = dual ? values : [values[0] / 3, values[1]];
									}
									else if(values.len() == 2)
									{
										new_values = dual ? [values[0] * 3, values[1], 0] : values;
									}

									ChangeModel_Full(survivor, w, new_values);
									scope.JJJ_randompistols_state <- new_values;

									original_table[s_c] <- ArrayToTable(new_values);
									break;
								}
								scope.JJJ_randompistols_state <- [0];

								// temp
								/**
								local temp = {};
								for(local i = 0; i < 3; i ++)
								{
									try { temp[i] <- scope.JJJ_randompistols_state[i]; } catch(e) { break; }
								}
								original_table[s_c] <- temp;*/
							}
						}
					}
				}
			}
			else // mission lost and not first session
			{
				for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
				{
					if(survivor.IsValid() && survivor.ValidateScriptScope())
					{
						local scope = survivor.GetScriptScope();
						if("JJJ_randompistols_transitioned" in scope) { delete scope.JJJ_randompistols_transitioned; }
						if("JJJ_randompistols_spawned" in scope) { delete scope.JJJ_randompistols_spawned; }
					}
				}
			}
		}
	}

	function ChangeModel(ent, values, second = false) // * DEMAND #4
	{
		if(ent == null) { return; }

		NetProps.SetPropInt(ent, "m_nBody", 0);


		if(values.len() == 3)
		{
			ent.SetBodygroup(3, values[2]);
			ent.SetBodygroup(4, values[1]);
		}
		else
		{
			ent.SetBodygroup(3, second ? (values[1] + 4) : values[1]);
		}

		if(ent.GetClassname() == "predicted_viewmodel")
		{
			local w = NetProps.GetPropEntity(ent, "m_hWeapon");
			if(w != null)
			{
				if(w.GetClassname() == "weapon_pistol")
				{
					NetProps.SetPropInt(ent, "m_nSkin", values[0]);
				}
			}
			return;
		}
		NetProps.SetPropInt(ent, "m_nSkin", values[0]);
	}

	function ChangeModel_Full(survivor, pistol, values)
	{
		local active = survivor.GetActiveWeapon();
		survivor.SwitchToItem("weapon_pistol");
		ChangeModel(pistol, values);
		ChangeModel(NetProps.GetPropEntity(survivor, "m_hViewModel"), values);
		if(active != null)
		{
			survivor.SwitchToItem(active.GetClassname());
		}
	}

	GetVariables = @(dual) ((dual) ? [RandomInt(0, 8), RandomInt(1, 4), RandomInt(1, 4)] : [RandomInt(0, 2), RandomInt(1, 4)])

	// l4d1 = ["l4d1coop", "l4d1vs", "l4d1survival"],
	// mutation = Director.GetGameMode(),

	function OnGameEvent_player_first_spawn(params, a = false)
	{
		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local s = survivor.GetScriptScope();

				local inv_table = {};
				GetInvTable(survivor, inv_table);

				// local s_set = (Director.GetSurvivorSet() == 1 && !a); // * DEMAND #1
				local s_c = NetProps.GetPropInt(survivor, "m_survivorCharacter").tostring();
				foreach(i, w in inv_table)
				{
					if(w.GetClassname() == "weapon_pistol")
					{
						local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1)
						local values = GetVariables(dual);

						// * DEMAND #1
						// if(s_set || l4d1.find(mutation) != null)
						// {
							// values[1] = 4;
							// if(values.len() == 3)
							// {
								// values[2] = 4;
							// }
						// }

						local viewmodel = NetProps.GetPropEntity(survivor, "m_hViewModel");
						local model = w.GetModelName();
						if(w.GetModelName() == (dual ? DUAL : SINGLE) && viewmodel.GetModelName() == model)
						{
							ChangeModel_Full(survivor, w, values);
						}
						s.JJJ_randompistols_state <- values;

						// Goddamn player_first_spawn fires when idling and taking over a bot.
						if(!(s_c in original_table))
						{
							original_table[s_c] <- ArrayToTable(values);
						}

						// SAVE
						SaveFirstSession(survivor, ArrayToTable(values));
						return;
					}
				}
				s.JJJ_randompistols_state <- [0];

				// Goddamn player_first_spawn fires when idling and taking over a bot.
				if(!(s_c in original_table))
				{
					original_table[s_c] <- ArrayToTable(s.JJJ_randompistols_state);
				}

				// SAVE
				SaveFirstSession(survivor, ArrayToTable(s.JJJ_randompistols_state));
			}
		}
	}

	table_first = {},
	done_reset = false,
	// Saved information for pistol retrieved from incapacitated holding a melee, and dropping a zero fuel chainsaw.
	function SaveFirstSession(survivor, values)
	{
		if(Director.IsSessionStartMap() && !done_reset) { SaveTable("JJJ_randompistols_first", {}); done_reset = true; }
		RestoreTable("JJJ_randompistols_first", table_first);

		local s_c = NetProps.GetPropInt(survivor, "m_survivorCharacter").tostring();
		if(!(s_c in table_first))
		{
			table_first[s_c] <- values;
		}

		SaveTable("JJJ_randompistols_first", table_first);
	}

	// in case survivor got a pistol from give console command or GiveItem()
	// change the weapon's model to the viewmodel's model
	function VerifySurvivorScope(survivor)
	{
		if(survivor.ValidateScriptScope())
		{
			local s = survivor.GetScriptScope();
			if("JJJ_randompistols_dying" in s)
			{
				return;
			}
			local inv_table = {};
			GetInvTable(survivor, inv_table);

			local active = survivor.GetActiveWeapon();
			local viewmodel = NetProps.GetPropEntity(survivor, "m_hViewModel");

			foreach(i, w in inv_table)
			{
				if(w.GetClassname() == "weapon_pistol")
				{
					// GiveItemWithSkin viewmodel bug forces me to check the viewmodel netprops as well.
					if(w == active && NetProps.GetPropEntity(viewmodel, "m_hWeapon") == w)
					{
						local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);

						local values = dual ? [NetProps.GetPropInt(viewmodel, "m_nSkin"), viewmodel.GetBodygroup(4), viewmodel.GetBodygroup(3)] :
						[NetProps.GetPropInt(viewmodel, "m_nSkin"), viewmodel.GetBodygroup(3)];

						if(!("JJJ_randompistols_state" in s))
						{
							s.JJJ_randompistols_state <- values;
						}
						if(s.JJJ_randompistols_state != values)
						{
							s.JJJ_randompistols_state <- values;
							ChangeModel(w, values);
						}
					}
					return;
				}
			}
			s.JJJ_randompistols_state <- [0];
		}
	}

	spawns = ["weapon_spawn", "weapon_pistol_spawn"],

	function OnGameEvent_player_use(params) // userid, targetid
	{
		if("userid" in params && "targetid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			local target = EntIndexToHScript(params.targetid);
			if(survivor == null || target == null) { return; }
			if(!survivor.IsValid() || !target.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local s = survivor.GetScriptScope();
				local inv_table = {};
				GetInvTable(survivor, inv_table);
				// ! HELL
				foreach(i, w in inv_table)
				{
					if(w.GetClassname() == "weapon_pistol")
					{
						try
						{
							local d = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);
							local model = target.GetModelName();
							if(d && s.JJJ_randompistols_state.len() == 2)
							{
								if(target.GetClassname() == "weapon_pistol")
								{
									// pistol have no flashlight
									local body = NetProps.GetPropInt(target, "m_nBody");
									if(body == 0)
									{
										target.SetBodygroup(3, 1);
									}
									else if(body > 4)
									{
										NetProps.SetPropInt(target, "m_nBody", body - 4);
									}

									local values = [NetProps.GetPropInt(w, "m_nSkin") * 3 + NetProps.GetPropInt(target, "m_nSkin") // skin
									, w.GetBodygroup(3) // right
									, target.GetBodygroup(3)] // left

									ChangeModel_Full(survivor, w, values);
									s.JJJ_randompistols_state <- values;
								}
								else if(target.ValidateScriptScope())
								{
									local dual = (NetProps.GetPropInt(target, "m_isDualWielding") == 1);
									local scope = target.GetScriptScope();
									if(WORLD.find(model) == null)
									{
										SetVariables(target, dual);
									}
									else if(!("JJJ_randompistols" in scope))
									{
										scope.JJJ_randompistols <- dual ? [0, 0, 0] : [0, 0];
									}

									local skin = scope.JJJ_randompistols[0];
									local body = scope.JJJ_randompistols[1];
									if(WORLD.find(model) != null)
									{
										skin = (spawns.find(target.GetClassname()) != null) ? NetProps.GetPropInt(target, "m_nWeaponskin") : NetProps.GetPropInt(target, "m_nSkin");
										body = target.GetBodygroup(3);
									}

									local values = [NetProps.GetPropInt(w, "m_nSkin") * 3 + skin // skin
									, w.GetBodygroup(3) // right
									, body]; // left

									ChangeModel_Full(survivor, w, values);
									s.JJJ_randompistols_state <- values;
								}
							}
							else if(!d && s.JJJ_randompistols_state.len() == 1)
							{
								if(target.GetClassname() == "weapon_pistol" && target == w)
								{
									// pistol have no flashlight
									local body = NetProps.GetPropInt(target, "m_nBody");
									if(body == 0)
									{
										target.SetBodygroup(3, 1);
									}
									else if(body > 4)
									{
										NetProps.SetPropInt(target, "m_nBody", body - 4);
									}

									local values = [NetProps.GetPropInt(target, "m_nSkin"), target.GetBodygroup(3)];

									ChangeModel_Full(survivor, w, values);
									s.JJJ_randompistols_state <- values;
								}
								else if(target.ValidateScriptScope())
								{
									local dual = (NetProps.GetPropInt(target, "m_isDualWielding") == 1);
									local scope = target.GetScriptScope();
									if(WORLD.find(model) == null)
									{
										SetVariables(target, dual);
									}
									else if(!("JJJ_randompistols" in scope))
									{
										scope.JJJ_randompistols <- dual ? [0, 0, 0] : [0, 0];
									}

									local skin = scope.JJJ_randompistols[0];
									local body = scope.JJJ_randompistols[1];
									if(WORLD.find(model) != null)
									{
										skin = (spawns.find(target.GetClassname()) != null) ? NetProps.GetPropInt(target, "m_nWeaponskin") : NetProps.GetPropInt(target, "m_nSkin");
										body = target.GetBodygroup(3);
									}

									local values = [skin, body];

									ChangeModel_Full(survivor, w, values);
									s.JJJ_randompistols_state <- values;
								}
							}
						}
						catch(e) { }
						break;
					}
				}
				VerifySurvivorScope(survivor);
			}
		}
	}

	function OnGameEvent_player_bot_replace(params)
	{
		if("bot" in params && "player" in params)
		{
			local bot = GetPlayerFromUserID(params.bot);
			local player = GetPlayerFromUserID(params.player);
			if(bot == null || player == null) { return; }
			if(!bot.IsValid() || !player.IsValid()) { return; }
			if(bot.IsSurvivor() && player.ValidateScriptScope() && bot.ValidateScriptScope())
			{
				local inv_table = {}
				GetInvTable(bot, inv_table);
				local s = player.GetScriptScope();
				local scope = bot.GetScriptScope();
				foreach(i, w in inv_table)
				{
					if(w.GetClassname() == "weapon_pistol")
					{
						local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);
						if("JJJ_randompistols_state" in s)
						{
							local values = s.JJJ_randompistols_state;
							local new_values = dual ? [0, 0, 0] : [0, 0];

							if(values.len() == 3)
							{
								new_values = dual ? values : [values[0] / 3, values[1]];
							}
							else if(values.len() == 2)
							{
								new_values = dual ? [values[0] * 3, values[1], 0] : values;
							}

							ChangeModel_Full(bot, w, new_values);
							scope.JJJ_randompistols_state <- new_values;
							return;
						}
						local skin = NetProps.GetPropInt(w, "m_nSkin");
						local new_values = dual ? [skin, w.GetBodygroup(4), w.GetBodygroup(3)] : [skin, w.GetBodygroup(3)];
						ChangeModel_Full(bot, w, new_values);
						scope.JJJ_randompistols_state <- new_values;
						return;
					}
				}
				scope.JJJ_randompistols_state <- [0];
			}
		}
	}

	function OnGameEvent_bot_player_replace(params)
	{
		if("bot" in params && "player" in params)
		{
			OnGameEvent_player_bot_replace({bot = params.player, player = params.bot})
		}
	}

	function OnGameEvent_weapon_drop(params) // userid, item, propid
	{
		if("userid" in params && "item" in params && "propid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			local w = EntIndexToHScript(params.propid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(!survivor.IsSurvivor()) { return; }
			if(survivor.ValidateScriptScope() && w != null)
			{
				local scope = survivor.GetScriptScope();
				if(params.item == "pistol")
				{
					if(w.IsValid() && w.GetClassname() == "weapon_pistol")
					{
						local pistol2 = null;
						// Chimsworth's beautifully written code
						for(local p; p = Entities.FindByClassnameWithin(p, "weapon_pistol", w.GetOrigin(), 4);)
						{
							if(p != w && NetProps.GetPropEntity(p, "m_hOwner") == null)
							{
								pistol2 = p;
								break;
							}
						}
						if("JJJ_randompistols_state" in scope)
						{
							local values = scope.JJJ_randompistols_state;
							if(values.len() == 2)
							{
								ChangeModel(w, [values[0], values[1]]);
							}
							else if(values.len() == 3)
							{
								local pistol_skin = values[0] / 3;
								local pistol_body = values[1];
								local pistol2_skin = values[0] % 3;
								local pistol2_body = values[2];

								// index 0
								if(pistol_body == 0)
								{
									pistol_body = 1;
								}
								if(pistol2_body == 0)
								{
									pistol2_body = 2;
								}

								NetProps.SetPropInt(w, "m_nBody", 0);
								ChangeModel(w, [pistol_skin, pistol_body]);
								if(pistol2 != null)
								{
									NetProps.SetPropInt(pistol2, "m_nBody", 0);
									ChangeModel(pistol2, [pistol2_skin, pistol2_body], true); // * DEMAND #4
								}
							}
						}
					}
					scope.JJJ_randompistols_state <- [0];
				}
				else if(params.item == "chainsaw")
				{
					if(w.IsValid() && w.GetClassname() == "weapon_chainsaw" && w.Clip1() == 0)
					{
						OnGameEvent_player_incapacitated({userid = params.userid});
					}
				}
			}
			VerifySurvivorScope(survivor);
		}
	}

	// think function still goes before player_death, this is a helper function.
	function OnGameEvent_player_hurt(params)
	{
		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope() && survivor.GetHealth() <= 0)
			{
				survivor.GetScriptScope().JJJ_randompistols_dying <- 0;
			}
		}
	}

	function OnGameEvent_player_death(params)
	{
		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local s = survivor.GetScriptScope();
				if("JJJ_randompistols_dying" in s)
				{
					delete s.JJJ_randompistols_dying;
				}
				if("JJJ_randompistols_state" in s)
				{
					local char = NetProps.GetPropInt(survivor, "m_survivorCharacter");
					for(local body; body = Entities.FindByClassname(body, "survivor_death_model");)
					{
						if(NetProps.GetPropInt(body, "m_nCharacterType") == char && body.ValidateScriptScope())
						{
							local scope = body.GetScriptScope();
							scope.JJJ_randompistols_state <- s.JJJ_randompistols_state;
							return;
						}
					}
				}
			}
		}
	}

	function OnGameEvent_player_spawn(params)
	{
		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local s = survivor.GetScriptScope();

				// From player_transitioned, for player_first_spawn
				if(gamemode != "survival" && gamemode != "versus" && !Director.IsSessionStartMap()) // * UPDATE 26/12/2025
				{

					if("JJJ_randompistols_died" in s) // survivor died from previous map
					{
						delete s.JJJ_randompistols_died;
						OnGameEvent_player_first_spawn({userid = params.userid}, true);
						if("JJJ_randompistols_transitioned" in s) { delete s.JJJ_randompistols_transitioned; }
						if("JJJ_randompistols_spawned" in s) { delete s.JJJ_randompistols_spawned; }
						return;
					}
					// stoppid player_spawn and player_transitioned may switch orders because the player died from previous chapter.
					else
					{
						s.JJJ_randompistols_spawned <- 0;
						if("JJJ_randompistols_transitioned" in s)
						{
							delete s.JJJ_randompistols_transitioned;
							if("JJJ_randompistols_spawned" in s)
							{
								delete s.JJJ_randompistols_spawned;
							}
							OnGameEvent_player_transitioned({userid = params.userid}, true);
							return;
						}
					}
				}

				local pistol = null;
				local inv_table = {};
				GetInvTable(survivor, inv_table);
				foreach(i, w in inv_table)
				{
					if(w.GetClassname() == "weapon_pistol")
					{
						pistol = w;
						break;
					}
				}
				if(pistol == null)
				{
					if(!("JJJ_randompistols_spawned" in s))
					{
						s.JJJ_randompistols_state <- [0];
					}
					return;
				}

				local char = NetProps.GetPropInt(survivor, "m_survivorCharacter");
				local dual = (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1);
				local viewmodel = NetProps.GetPropEntity(survivor, "m_hViewModel");

				for(local body; body = Entities.FindByClassname(body, "survivor_death_model");)
				{
					if(NetProps.GetPropInt(body, "m_nCharacterType") == char && body.ValidateScriptScope())
					{
						local scope = body.GetScriptScope();
						if("JJJ_randompistols_state" in scope)
						{
							local values = scope.JJJ_randompistols_state;

							local new_values = dual ? [0, 0, 0] : [0, 0];
							if(values.len() == 3)
							{
								new_values = dual ? values : [values[0] / 3, values[1]];
							}
							else if(values.len() == 2)
							{
								new_values = dual ? [values[0] * 3, pistol.GetBodygroup(4), pistol.GetBodygroup(3)] : values;
							}
							ChangeModel_Full(survivor, pistol, new_values);
							s.JJJ_randompistols_state <- new_values;
							return;
						}
					}
				}
				local skin = NetProps.GetPropInt(pistol, "m_nSkin");
				local new_values = dual ? [skin, pistol.GetBodygroup(4), pistol.GetBodygroup(3)] : [skin, pistol.GetBodygroup(3)];

				ChangeModel_Full(survivor, pistol, new_values);
				s.JJJ_randompistols_state <- new_values;
			}
		}
	}

	function OnGameEvent_map_transition(params)
	{
		if(gamemode == "coop" || gamemode == "realism")
		{
			local save_table = {};
			for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
			{
				if(survivor.IsValid() && survivor.IsSurvivor() && !survivor.IsDead() && !survivor.IsDying() && survivor.ValidateScriptScope())
				{
					local scope = survivor.GetScriptScope();
					if("JJJ_randompistols_state" in scope)
					{
						// hopefully using m_survivorCharacter is the best option for transition here
						local values = scope.JJJ_randompistols_state;

						save_table[NetProps.GetPropInt(survivor, "m_survivorCharacter").tostring()] <- ArrayToTable(values);
					}
				}
			}
			SaveTable("JJJ_randompistols", save_table);
		}
	}

	restored = false,
	restored_table = {}, // reserved for level transition

	function OnGameEvent_player_transitioned(params, a = false)
	{
		if(gamemode == "versus" && !a) { return; } // using this as a hook in versus, stop.

		if(Director.IsSessionStartMap()) { return; } // * UPDATE 26/12/2025

		if(!restored && !a)
		{
			RestoreTable("JJJ_randompistols", restored_table);
			restored = true;
		}

		if(!original)
		{
			RestoreTable("JJJ_randompistols_original", original_table);
			original = true;
		}

		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local s_c = NetProps.GetPropInt(survivor, "m_survivorCharacter").tostring();
				local scope = survivor.GetScriptScope();
				if(s_c in restored_table) // map transition to restore original models
				{
					local inv_table = {};
					GetInvTable(survivor, inv_table);

					foreach(i, w in inv_table)
					{
						if(w.GetClassname() == "weapon_pistol")
						{
							local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);
							local values = restored_table[s_c];

							// My arrays got converted to tables after transition, wtf valve
							values = TableToArray(values);

							local new_values = dual ? [0, 0, 0] : [0, 0];
							if(values.len() == 3)
							{
								new_values = dual ? values : [values[0] / 3, values[1]];
							}
							else if(values.len() == 2)
							{
								new_values = dual ? [values[0] * 3, values[1], 0] : values;
							}

							ChangeModel_Full(survivor, w, new_values);
							scope.JJJ_randompistols_state <- new_values;

							original_table[s_c] <- ArrayToTable(new_values);
							break;
						}
						scope.JJJ_randompistols_state <- restored_table[s_c];

						original_table[s_c] <- ArrayToTable(scope.JJJ_randompistols_state);
					}
					delete restored_table[s_c];
				}
				else if(s_c in original_table) // mission lost and not the first session, also for survival resets.
				{
					local inv_table = {};
					GetInvTable(survivor, inv_table);

					foreach(i, w in inv_table)
					{
						if(w.GetClassname() == "weapon_pistol")
						{
							local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);
							local values = original_table[s_c];

							// My arrays got converted to tables after transition, wtf valve
							values = TableToArray(values);

							local new_values = dual ? [0, 0, 0] : [0, 0];
							if(values.len() == 3)
							{
								new_values = dual ? values : [values[0] / 3, values[1]];
							}
							else if(values.len() == 2)
							{
								new_values = dual ? [values[0] * 3, values[1], 0] : values;
							}

							ChangeModel_Full(survivor, w, new_values);
							scope.JJJ_randompistols_state <- new_values;

							original_table[s_c] <- ArrayToTable(new_values);
							break;
						}

						scope.JJJ_randompistols_state <- [0];

						// temp
						/**
						local temp = {};
						for(local i = 0; i < 3; i ++)
						{
							try { temp[i] <- scope.JJJ_randompistols_state[i]; } catch(e) { break; }
						}
						original_table[s_c] <- temp;*/
					}
				}
				else // survivor died from the previous map, or something else has happened, randomize again.
				{
					// however checking if a pistol is available is not possible from this event.
					// extra parameter to make sure l4d1 survivor set rules does not apply here.
					scope.JJJ_randompistols_died <- 0; // For player_spawn
				}

				// stoppid player_spawn and player_transitioned may switch orders for whatever reason.
				if(gamemode != "versus" && gamemode != "survival")
				{
					if(!a)
					{
						scope.JJJ_randompistols_transitioned <- 0;
					}
					if("JJJ_randompistols_spawned" in scope)
					{
						delete scope.JJJ_randompistols_spawned;
						if("JJJ_randompistols_transitioned" in scope)
						{
							delete scope.JJJ_randompistols_transitioned;
						}
					}
				}
			}
		}
	}

	// Players who are incapacitated while holding a melee weapon, use original_table.
	function OnGameEvent_player_incapacitated(params)
	{
		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local scope = survivor.GetScriptScope();
				if("JJJ_randompistols_state" in scope)
				{
					if(scope.JJJ_randompistols_state.len() == 1)
					{
						local inv_table = {};
						GetInvTable(survivor, inv_table);
						foreach(i, w in inv_table)
						{
							if(w.GetClassname() == "weapon_pistol")
							{
								local s_c = NetProps.GetPropInt(survivor, "m_survivorCharacter").tostring();
								local dual = (NetProps.GetPropInt(w, "m_isDualWielding") == 1);
								local new_values = dual ? [0, 0, 0] : [0, 0];

								RestoreTable("JJJ_randompistols_first", table_first);

								if(s_c in table_first)
								{
									local values = TableToArray(table_first[s_c]);

									if(values.len() == 3)
									{
										new_values = dual ? values : [values[0] / 3, values[1]];
									}
									else if(values.len() == 2)
									{
										new_values = dual ? [values[0] * 3, values[1], 0] : values;
									}
									ChangeModel_Full(survivor, w, new_values);
								}
								scope.JJJ_randompistols_state <- new_values;

								SaveTable("JJJ_randompistols_first", table_first);
								return;
							}
						}
						scope.JJJ_randompistols_state <- [0];
					}
				}
			}
		}
	}

	function OnGameEvent_revive_success(params)
	{
		if("subject" in params && "ledge_hang" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local scope = survivor.GetScriptScope();
				local inv_table = {};
				GetInvTable(survivor, inv_table);
				foreach(i, w in inv_table)
				{
					if(w.GetClassname() == "weapon_pistol")
					{
						// SwitchToItem doesn't work in this event.
						return;
					}
				}
				scope.JJJ_randompistols_state <- [0];
			}
		}
	}

	// survivor rescued from closets.
	function OnGameEvent_survivor_rescued(params)
	{
		if("victim" in params)
		{
			OnGameEvent_player_spawn({userid = params.victim});
		}
	}

	// for coop and realism.
	function OnGameEvent_mission_lost(params)
	{
		SaveTable("JJJ_randompistols_original", original_table);
	}

	// for survival,scavenge, and versus.
	function OnGameEvent_round_end(params)
	{
		if("reason" in params && "time" in params && "message" in params)
		{
			local reason = params.reason;
			local message = params.message;
			if(gamemode == "versus")
			{
				// versus switching rounds
				if(message == "#L4D_Scenario_Restart" && reason == 5)
				{
					SaveTable("JJJ_randompistols_original", original_table);
					SaveTable("JJJ_randompistols", {});
				}
				// versus transitioning to a new map
				else if(message == "" && reason == 6)
				{
					SaveTable("JJJ_randompistols_original", {});
					SaveTable("JJJ_randompistols", {});
				}
			}
			// survival round end
			else if(gamemode == "survival" && message == "#L4D_Scenario_Restart"  && reason == 14)
			{
				SaveTable("JJJ_randompistols_original", original_table);
				SaveTable("JJJ_randompistols", {});
			}
			// scavenge team change
			else if(gamemode == "scavenge" && message == "#L4D_Scenario_Restart" && reason == 9)
			{
				SaveTable("JJJ_randompistols_original", original_table);
				SaveTable("JJJ_randompistols", {});
			}
		}
	}
	// ? and more events?
}

__CollectEventCallbacks(::JJJ_RandomPistols, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);

// yes, think hook
if(Entities.FindByName(null, "JJJ_fastestthink")) { return; }

local fastestthink = SpawnEntityFromTable("info_target", {targetname = "JJJ_fastestthink"});
if(fastestthink.ValidateScriptScope())
{
    fastestthink.GetScriptScope()["FastestThink"] <- function()
    {
        for(local s; s = Entities.FindByClassname(s, "player");)
		{
			if(s.IsValid() && s.IsSurvivor() && !s.IsDead() && !s.IsDying())
			{
				::JJJ_RandomPistols.VerifySurvivorScope(s);
			}
		}
        return 0.01;
    }
    AddThinkToEnt(fastestthink, "FastestThink");
}