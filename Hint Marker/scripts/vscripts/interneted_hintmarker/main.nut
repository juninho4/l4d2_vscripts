printl("===================================");
printl("Executing Hint Marker by Interneted");
printl("===================================");

// Thanks to Shadowysn and Nescius
// for reminding me that rulescript_base.nuc and response_rules.nuc variables
// are defined already in the g_rr scope (from response_testbed.nuc)

if(!("Interneted_ResponseHook" in getroottable()))
{
	::Interneted_ResponseHook <- {};

	local criteria = { key = "interneted_response_hook", func = function(query) { foreach(func in ::Interneted_ResponseHook) { func(query); } } };
	local group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, matchonce = false })
	// * it's honestly really cool that you can make table act as an object from a class.
	// * but i'll just stick to the object instead.
	local rule = g_rr.RRule("interneted_response_hook", [criteria], [null], group_params);
	g_rr.rr_AddDecisionRule(rule);
}

::Interneted_HintMarker <-
{
	Settings =
	{
		Convars =
		{
			chat_cmd = 0,
			look_cmd = 1,
			dominated_enable = 1,
			hanging_enable = 1,
			dot_product = 1,
			use_context = 1,
			english_only = 0,
			allow_remark = 0,
		}
		SpotMarker =
		{
			enable = 1,
			r = 200,
			g = 200,
			b = 200,
			use_range = 1800.0,
			duration = 10.0,
			instructionhint_enable = 1,
			instructionhint_r = 200,
			instructionhint_g = 200,
			instructionhint_b = 200,
			suppress_hint = 0,
			range = 1000.0,
			beam_enable = 1,
			emit_sound = 1,
			sound_name = "buttons/blip1.wav",
			ring_start_radius = 50.0,
			ring_end_radius = 40.0,
			ring_width = 2.0,
			sprite_height = 50.0,
			anim_loop_interval = 1,
		},
		SurvivorMarker =
		{
			enable = 1,
			r = 0,
			g = 200,
			b = 0,
			use_range = 1000.0,
			duration = 10.0,
			instructionhint_enable = 1,
			instructionhint_r = 0,
			instructionhint_g = 200,
			instructionhint_b = 0,
			suppress_hint = 0,
			range = 2000.0,
			glow_enable = 1,
			glow_range = 2000,
			glow_flash = 0,
			chat_vocalize_enable = 1,
			emit_sound = 1,
			sound_name = "player/suit_denydevice.wav",
		},
		InfectedMarker =
		{
			enable = 1
			r = 255,
			g = 120,
			b = 203,
			use_range = 1000.0,
			duration = 10.0,
			instructionhint_enable = 1,
			instructionhint_r = 255,
			instructionhint_g = 0,
			instructionhint_b = 0,
			suppress_hint = 0,
			range = 2500.0,
			glow_enable = 1,
			glow_range = 2500,
			glow_flash = 0,
			chat_vocalize_enable = 1,
			emit_sound = 1,
			sound_name = "items/suitchargeok1.wav",
			si_flag = 255,
		},
		ItemMarker =
		{
			enable = 1
			r = 0,
			g = 255,
			b = 255,
			use_range = 200.0
			duration = 10.0,
			instructionhint_enable = 1,
			instructionhint_r = 0,
			instructionhint_g = 255,
			instructionhint_b = 255,
			suppress_hint = 0,
			glow_enable = 1,
			range = 2500.0,
			glow_range = 2500,
			glow_flash = 0,
			chat_vocalize_enable = 1,
			emit_sound = 1,
			sound_name = "buttons/blip1.wav",
		}
	}

	function ParseConfigFile()
	{
		local settings = { Convars = "/convars.cfg", SpotMarker = "/spot_marker.cfg", SurvivorMarker = "/survivor_marker.cfg", InfectedMarker = "/infected_marker.cfg", ItemMarker = "/item_marker.cfg" }

		local convars =
		[
			["chat_cmd", @(v) (typeof(v) == "integer")],
			["look_cmd", @(v) (typeof(v) == "integer")],
			["dominated_enable", @(v) (typeof(v) == "integer")],
			["hanging_enable", @(v) (typeof(v) == "integer")],
			["dot_product", @(v) (typeof(v) == "integer")],
			["use_context", @(v) (typeof(v) == "integer")],
			["english_only", @(v) (typeof(v) == "integer")],
			["allow_remark", @(v) (typeof(v) == "integer")],

			["enable", @(v) (typeof(v) == "integer")],
			["r", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)],
			["g", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)],
			["b", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)],
			["use_range", @(v) ((typeof(v) == "integer" || typeof(v) == "float") && v >= 0)],
			["duration", @(v) ((typeof(v) == "integer" || typeof(v) == "float") && v >= 1)],
			["instructionhint_enable", @(v) (typeof(v) == "integer")],
			["instructionhint_r", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)],
			["instructionhint_g", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)],
			["instructionhint_b", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)],
			["suppress_hint", @(v) (typeof(v) == "integer")],
			["range", @(v) ((typeof(v) == "integer" || typeof(v) == "float") && v >= 0)],

			["beam_enable", @(v) (typeof(v) == "integer")],

			["glow_enable", @(v) (typeof(v) == "integer")],
			["glow_range", @(v) (typeof(v) == "integer" && v >= 0)],
			["glow_flash", @(v) (typeof(v) == "integer" && (v == 0 || v == 1))],
			["chat_vocalize_enable", @(v) (typeof(v) == "integer")],

			["emit_sound", @(v) (typeof(v) == "integer")],
			["sound_name", @(v) (typeof(v) == "string")],

			["ring_start_radius", @(v) ((typeof(v) == "integer" || typeof(v) == "float") && v >= 0)],
			["ring_end_radius", @(v) ((typeof(v) == "integer" || typeof(v) == "float") && v >= 0)],
			["ring_width", @(v) ((typeof(v) == "integer" || typeof(v) == "float") && v >= 0)],
			["sprite_height", @(v) ((typeof(v) == "integer" || typeof(v) == "float"))],
			["anim_loop_interval", @(v) (typeof(v) == "integer" && v > 0)],

			["si_flag", @(v) (typeof(v) == "integer" && v >= 0 && v <= 255)]
		];

		local function SerializeSettings(setting)
		{
			local filename = RULE_NAME + settings[setting];
			local sData = "{\n";
			foreach(i, arr in convars)
			{
				local convar = arr[0];
				if(convar in Settings[setting])
				{
					local value = Settings[setting][convar];
					sData = sData + "\t" + convar + " = " + ((typeof(value) == "string") ? ("\"" + value + "\"") : (value)) + "\n";
				}
			}
			sData = sData + "}\t" // y
			StringToFile(filename, sData);
		}

		foreach(setting, table in Settings)
		{
			local tData;
			local do_serialize = false;
			if(tData = FileToString(RULE_NAME + settings[setting]))
			{
				try
				{
					tData = compilestring("return " + tData)();
					foreach(i, arr in convars)
					{
						local convar = arr[0];
						local func = arr[1];
						if(convar in table)
						{
							local value = table[arr[0]];
							if(convar in tData)
							{
								if(func(tData[convar]))
								{
									value = tData[convar];
								} else { do_serialize = true; }
							}
							else { do_serialize = true; }
							// setting the value
							table[convar] = value;
						}
					}
				}
				catch(e) { do_serialize = true; }
			} else { do_serialize = true; }
			if(do_serialize)
			{
				SerializeSettings(setting);
			}
		}

	}

	RULE_NAME = "interneted_hintmarker",

	CARRIABLE =
	{
		"models/props_junk/propanecanister001a.mdl"	: "weapon_propanetank",
		"models/props_equipment/oxygentank01.mdl"	: "weapon_oxygentank",
		"models/props_junk/gascan001a.mdl"			: "weapon_gascan",
		"models/props_junk/explosive_box001.mdl"	: "weapon_fireworkcrate",
		"models/props_junk/gnome.mdl"				: "weapon_gnome",
	},

	function RunFunction(query)
	{
		if(CheckQuery(query) && RULE_NAME in query)
		{
			for(local player; player = Entities.FindByClassname(player, "player");)
			{
				if(player.GetNetworkIDString() == query[RULE_NAME] && player.IsSurvivor() && player.IsValid())
				{
					local concepts = "";
					if("concept" in query)
					{
						local concept = query.concept;
						if((concept == "PlayerLook" || concept == "PlayerLookHere") && "subject" in query && Settings.SurvivorMarker.enable > 0)
						{
							if(query.subject.tolower() != "none")
							{
								concepts = [0, query.subject]; // survivor
							}
						}
						else if(concept == "PlayerWarnSpecial" && "specialtype" in query && Settings.InfectedMarker.enable > 0)
						{
							local temp = ["SMOKER", "BOOMER", "HUNTER", "SPITTER", "JOCKEY", "CHARGER", "WITCH", "TANK"]
							local idx = temp.find(query.specialtype);
							if(idx != null)
							{
								if((Settings.InfectedMarker.si_flag & pow(2, idx).tointeger()) > 0)
								{
									concepts = [1, idx + 1]; // special infected
								}
							}
						}
						else if(concept == "PlayerSpotWeapon" && Settings.ItemMarker.enable > 0)
						{
							if("weaponname" in query)
							{
								local temp =
								{
									PipeBomb = ["weapon_pipe_bomb", 14],
									Molotov = ["weapon_molotov", 13],
									Rifle_Desert = ["weapon_rifle_desert", 9],
									Sniper_Military = ["weapon_sniper_military", 10],
									HuntingRifle = ["weapon_hunting_rifle", 6],
									SMG_Silenced = ["weapon_smg_silenced", 7],
									SMG = ["weapon_smg", 2],
									Shotgun_SPAS = ["weapon_shotgun_spas", 11],
									Shotgun_Chrome = ["weapon_shotgun_chrome", 8],
									SecondPistol = ["weapon_pistol", 1],
									FirstAidKit = ["weapon_first_aid_kit", 12],
									PainPills = ["weapon_pain_pills", 15],
									Adrenaline = ["weapon_adrenaline", 23],
									VomitJar = ["weapon_vomitjar", 25],
									Rifle = ["weapon_rifle", 5],
									UpgradePack_Incendiary = ["weapon_upgradepack_incendiary", 30],
									UpgradePack_Explosive = ["weapon_upgradepack_explosive", 31],
									GrenadeLauncher = ["weapon_grenade_launcher", 21],
									Defibrillator = ["weapon_defibrillator", 24],
									PumpShotgun = ["weapon_pumpshotgun", 3],
									Ammo = ["weapon_ammo_spawn", null],
									magnum = ["weapon_pistol_magnum", 32],
									Chainsaw = ["weapon_chainsaw", 20],
									Rifle_AK47 = ["weapon_rifle_ak47", 26],
									AutoShotgun = ["weapon_autoshotgun", 4],
									SMG_MP5 = ["weapon_smg_mp5", 33],
									Rifle_SG552 = ["weapon_rifle_sg552", 34],
									Sniper_Scout = ["weapon_sniper_scout", 36],
									Sniper_AWP = ["weapon_sniper_awp", 35],
									LaserSights = ["upgrade_laser_sight", null],
									M60 = ["weapon_rifle_m60", 37],
									ColaBottles = ["weapon_cola_bottles", 28]
								}
								if(query.weaponname in temp)
								{
									local v = temp[query.weaponname];
									concepts = [2, v[0], v[1]]; // weapon
								}
								else
								{
									temp =
									{
										katana = "katana",
										baseball_bat = "baseball_bat",
										cricket_bat = "cricket_bat",
										electric_guitar = "electric_guitar",
										machete = "machete",
										crowbar = "crowbar",
										tonfa = "tonfa",
										fireaxe = "fireaxe",
										frying_pan = "frying_pan",
										shovel = "shovel",
										pitchfork = "pitchfork",
										knife = "knife",
										golfclub = "golfclub",
										riotshield = "riotshield",
									}
									if(query.weaponname in temp)
									{
										concepts = [3, temp[query.weaponname]]; // melee
									}
								}
							}
						}
					}

					HintMarker(player, concepts);
					return;
				}
			}
		}
	}

	function CheckQuery(query)
	{
		if("smartlooktype" in query)
		{
			return (query.smartlooktype == "manual");
		}
		return false;
	}

	function OnGameEvent_player_spawn(params)
	{
		if("userid" in params)
		{
			local player = GetPlayerFromUserID(params.userid);
			if(!IsPlayerABot(player))
			{
				local steam_id = player.GetNetworkIDString();
				player.SetContext(RULE_NAME, steam_id, -1);
				if(player.ValidateScriptScope())
				{
					local scope = player.GetScriptScope();
					if(!(RULE_NAME in scope))
					{
						scope[RULE_NAME] <- [null, null];
					}
				}
			}
		}
	}

	// TRACE_MASK_SHOT
	MASK = 1174421507, // 100679689

	function Trace(trace_table)
	{
		local health_cabinets = [];
		for(local prop; prop = Entities.FindByClassname(prop, "prop_health_cabinet");)
		{
			if(prop.IsValid() && NetProps.GetPropInt(prop, "m_isUsed") == 1)
			{
				health_cabinets.append([prop, NetProps.GetPropInt(prop, "m_CollisionGroup")]);
				NetProps.SetPropInt(prop, "m_CollisionGroup", 10);
			}
		}

		TraceLine(trace_table);

		foreach(i, prop in health_cabinets)
		{
			try
			{
				NetProps.SetPropInt(prop[0], "m_CollisionGroup", prop[1]);
			}
			catch(e) {}
		}
	}

	function GetLookingEntity(player)
	{
		local eye_pos = player.EyePosition();
		local trace_table =
		{
			start = eye_pos,
			end = eye_pos + player.EyeAngles().Forward().Scale(999999),
			ignore = player,
			mask = MASK,
		}
		Trace(trace_table);
		if(trace_table.hit)
		{
			return [("enthit" in trace_table) ? trace_table.enthit : null, ("pos" in trace_table) ? trace_table.pos : null]
		}
		return [null, null];
	}

	function GetMeleeName(model)
	{
		switch(model)
		{
			case "models/weapons/melee/w_crowbar.mdl"			: return "crowbar";
			case "models/weapons/melee/w_frying_pan.mdl"     	: return "frying_pan";
			case "models/weapons/melee/w_fireaxe.mdl"        	: return "fireaxe";
			case "models/weapons/melee/w_machete.mdl"        	: return "machete";
			case "models/weapons/melee/w_katana.mdl"         	: return "katana";
			case "models/weapons/melee/w_tonfa.mdl"          	: return "tonfa";
			case "models/weapons/melee/w_golfclub.mdl"       	: return "golfclub";
			case "models/weapons/melee/w_bat.mdl"            	: return "baseball_bat";
			case "models/weapons/melee/w_cricket_bat.mdl"    	: return "cricket_bat";
			case "models/weapons/melee/w_electric_guitar.mdl"	: return "electric_guitar";
			case "models/w_models/weapons/w_knife_t.mdl"     	: return "knife";
			case "models/weapons/melee/w_pitchfork.mdl"      	: return "pitchfork";
			case "models/weapons/melee/w_shovel.mdl"         	: return "shovel";
			case "models/weapons/melee/v_riotshield.mdl"     	: return "riotshield";
		}
		return "generic";
	}

	function HintMarker(player, concepts = "")
	{
		if(player.IsHangingFromLedge() && Settings.Convars.hanging_enable < 1) { return; }
		if(player.IsDominatedBySpecialInfected() && Settings.Convars.dominated_enable < 1) { return; }

		local look = GetLookingEntity(player);
		local ent = look[0]; local pos = look[1]
		local remark = (Settings.Convars.allow_remark > 0)
		if(HintMarkerWithoutFOV(player, ent, pos, remark)) { return; }

		// use_context
		if(Settings.Convars.use_context > 0 && concepts != "")
		{
			if(HintMarkerWithContext(player, concepts)) { return; }
		}

		// dot_product
		if(Settings.Convars.dot_product > 0)
		{
			if(HintMarkerWithFOV(player)) { return; }
		}

		// SpotMarker
		if(ent != null && pos != null)
		{
			if((pos - player.EyePosition()).Length() <= Settings.SpotMarker.use_range && Settings.SpotMarker.enable > 0)
			{
				SpawnSpotMarker(player, pos);
				if(Settings.SpotMarker.emit_sound > 0) { PlaySound(player, Settings.SpotMarker.sound_name); }
			}
		}
	}

	function HintMarkerWithoutFOV(player, ent, pos, remark = false)
	{
		if(ent != null && pos != null)
		{
			local classname = ent.GetClassname()
			local marked = RULE_NAME + "_marked";
			if(ent.ValidateScriptScope())
			{
				local scope = ent.GetScriptScope();
				if((ent.IsPlayer() || classname == "witch"))
				{
					if(PlayerMarker(pos, player, marked, scope, ent, classname, remark)) { return true; }
				}
				else if(classname in WEAPON)
				{
					local message = ["WEAPON", classname];
					// item marker
					if(ItemMarker(pos, player, marked, scope, ent, message, remark)) { return true; }
				}
				else if(classname == "weapon_melee" || classname == "weapon_melee_spawn")
				{
					local melee_weapon = NetProps.GetPropString(ent, (classname == "weapon_melee") ? "m_strMapSetScriptName" : "m_iszMeleeWeapon").tolower(); // Any and any exist.

					if(classname == "weapon_melee_spawn")
					{
						if(melee_weapon == "any") { melee_weapon = GetMeleeName(ent.GetModelName()); }
						else if(!(melee_weapon in MELEE)) { melee_weapon = "generic"; }
					}
					else if(classname == "weapon_melee" && !(melee_weapon in MELEE))
					{
						melee_weapon = "generic";
					}
					local message = ["MELEE", melee_weapon];
					// item marker
					if(ItemMarker(pos, player, marked, scope, ent, message, remark)) { return true; }
				}
				else if(classname == "weapon_spawn")
				{
					local id = NetProps.GetPropInt(ent, "m_weaponID");
					local function GetWeaponNameFromID(ent, id)
					{
						switch(id)
						{
							case 1:		return "weapon_pistol";
							case 2: 	return "weapon_smg";
							case 3: 	return "weapon_pumpshotgun";
							case 4: 	return "weapon_autoshotgun";
							case 5: 	return "weapon_rifle";
							case 6: 	return "weapon_hunting_rifle";
							case 7: 	return "weapon_smg_silenced";
							case 8: 	return "weapon_shotgun_chrome";
							case 9: 	return "weapon_rifle_desert";
							case 10:	return "weapon_sniper_military";
							case 11:	return "weapon_shotgun_spas";
							case 12:	return "weapon_first_aid_kit";
							case 13:	return "weapon_molotov";
							case 14:	return "weapon_pipe_bomb";
							case 15:	return "weapon_pain_pills";
							case 16:	return "weapon_gascan";
							case 17:	return "weapon_propanetank";
							case 18:	return "weapon_oxygentank";
							case 19:	return GetMeleeName(ent.GetModelName());
							case 20:	return "weapon_chainsaw";
							case 21:	return "weapon_grenade_launcher";
							// 22
							case 23:	return "weapon_adrenaline";
							case 24:	return "weapon_defibrillator";
							case 25:	return "weapon_vomitjar";
							case 26:	return "weapon_rifle_ak47";
							case 27:	return "weapon_gnome";
							case 28:	return "weapon_cola_bottles";
							case 29:	return "weapon_fireworkcrate";
							case 30:	return "weapon_upgradepack_incendiary";
							case 31:	return "weapon_upgradepack_explosive";
							case 32:	return "weapon_pistol_magnum";
							case 33:	return "weapon_smg_mp5";
							case 34:	return "weapon_rifle_sg552";
							case 35:	return "weapon_sniper_awp";
							case 36:	return "weapon_sniper_scout";
							case 37:	return "weapon_rifle_m60";
							case 54:	return "prop_minigun_l4d1";
						}
						return "GENERIC";
					}
					local weapon_name = GetWeaponNameFromID(ent, id);
					local message = "GENERIC";
					if(weapon_name in WEAPON)
					{
						message = ["WEAPON", weapon_name];
					}
					else if(weapon_name in MELEE)
					{
						message = ["MELEE", weapon_name];
					}
					// item marker
					if(ItemMarker(pos, player, marked, scope, ent, message, remark)) { return true; }
				}
				else if(classname == "prop_physics")
				{
					local message = "";
					local model = ent.GetModelName();
					if(model in CARRIABLE)
					{
						message = ["WEAPON", CARRIABLE[model]];
					}
					if(message != "")
					{
						// item marker
						if(ItemMarker(pos, player, marked, scope, ent, message, remark)) { return true; }
					}

				}
			}
		}
		return false;
	}

	function HintMarkerWithContext(player, concepts)
	{
		local fov = 0.392699; // 22.5 deg / PI/8
		local idx = concepts[0];
		local eye_pos = player.EyePosition();
		local marked = RULE_NAME + "_marked";

		local ent = null;
		local pos = null;
		local function check_ent(e, angles, position)
		{
			if(!(angles <= fov) || position == null || marked in e.GetScriptScope()) { return; }

			fov = angles; // replace the old angles with the new one.
			ent = e;
			pos = position;
		}

		if(idx == 0) // survivor
		{
			local who = concepts[1];
			local response_targets = rr_GetResponseTargets();

			foreach(actor, survivor in response_targets)
			{
				if(actor == who && survivor != player && survivor.IsSurvivor() && !survivor.IsDying() && !survivor.IsDead() && (eye_pos - survivor.GetCenter()).Length() < 1000.0 && survivor.ValidateScriptScope())
				{
					check_ent(survivor, GetAnglesBetween(player, survivor), IsVisibleTo(player, survivor));
				}
			}
		}
		else if(idx == 1) // special infected
		{
			local type = concepts[1];
			local c = (type == 7) ? "witch" : "player";
			for(local infected; infected = Entities.FindByClassnameWithin(infected, c, eye_pos, 1000.0);)
			{
				if(infected.IsValid() && NetProps.GetPropInt(infected, "m_lifeState") < 1 && infected.ValidateScriptScope())
				{
					local angles = GetAnglesBetween(player, infected);
					local position = IsVisibleTo(player, infected);
					if(c == "witch")
					{
						if(!(angles <= fov)) { continue; }
					}
					else if(infected.GetZombieType() == type)
					{
						if(!(angles <= fov)) { continue; }
					}
					else { continue; }
					check_ent(infected, angles, position);
				}
			}
		}
		else if(idx == 2) // weapon
		{
			local classname = concepts[1];
			local id = concepts[2];

			local classnames = [classname, classname + "_spawn", "weapon_spawn"];
			for(local weapon; weapon = Entities.FindByClassnameWithin(weapon, "*", eye_pos, 1000.0);)
			{
				local c = weapon.GetClassname();
				if(classnames.find(c) != null)
				{
					if(weapon.IsValid() && weapon.ValidateScriptScope())
					{
						if(c == classname)
						{
							if(NetProps.GetPropEntity(weapon, "m_hOwner") != null) { continue; }
						}
						else if(c == (classname + "_spawn"))
						{
							if((NetProps.GetPropInt(weapon, "m_itemCount") <= 0) && (NetProps.GetPropInt(weapon, "m_spawnflags") & 8) == 0) { continue; }
						}
						else
						{
							if(NetProps.GetPropInt(weapon, "m_weaponID") != id) { continue; }
							if((NetProps.GetPropInt(weapon, "m_itemCount") <= 0) && (NetProps.GetPropInt(weapon, "m_spawnflags") & 8) == 0) { continue; }
						}
						check_ent(weapon, GetAnglesBetween(player, weapon), IsVisibleTo(player, weapon));
					}
				}

			}
		}
		else if(idx == 3) // melee
		{
			local name = concepts[1];

			local classnames = ["weapon_melee", "weapon_melee_spawn", "weapon_spawn"];
			for(local melee; melee = Entities.FindByClassnameWithin(melee, "*", eye_pos, 1000.0);)
			{
				local c = melee.GetClassname();
				if(classnames.find(c) != null)
				{
					if(melee.IsValid() && melee.ValidateScriptScope())
					{
						if(c == "weapon_melee")
						{
							if(NetProps.GetPropString(melee, "m_strMapSetScriptName").tolower() != name || NetProps.GetPropEntity(melee, "m_hOwner") != null) { continue; }
						}
						else if(c == "weapon_melee_spawn")
						{
							if((NetProps.GetPropInt(melee, "m_itemCount") <= 0) && (NetProps.GetPropInt(melee, "m_spawnflags") & 8) == 0) { continue; }
							local melee_weapon = NetProps.GetPropString(melee, "m_iszMeleeWeapon").tolower();
							if(melee_weapon == "any") { melee_weapon = GetMeleeName(melee.GetModelName()); }
							if(melee_weapon != name) { continue; }
						}
						else
						{
							if(NetProps.GetPropInt(melee, "m_weaponID") != 19 || GetMeleeName(ent.GetModelName()) != name) { continue; }
							if((NetProps.GetPropInt(melee, "m_itemCount") <= 0) && (NetProps.GetPropInt(melee, "m_spawnflags") & 8) == 0) { continue; }
						}
						check_ent(melee, GetAnglesBetween(player, melee), IsVisibleTo(player, melee));
					}
				}
			}
		}

		return HintMarkerWithoutFOV(player, ent, pos);
	}

	function GetAnglesBetween(player, ent)
	{
		local v1 = player.EyeAngles().Forward();
		local v2 = ent.GetCenter() - player.EyePosition();
		local angles = acos(v1.Dot(v2) / (v1.Length() * v2.Length()));
		return angles;
	}

	function IsVisibleTo(player, ent, origin = false) // entities might still be visible when tracing to its origin
	{
		local eye_pos = player.EyePosition();
		local center = origin ? ent.GetOrigin() : ent.GetCenter();
		// local trace_mask = (ent.GetClassname() == "player") ? 100679689 : MASK;

		local trace_table = { start = eye_pos, end = center, ignore = player, mask = MASK }

		Trace(trace_table);

		if(trace_table.hit) // if it does not hit, let it pass, some entities don't have their center inside their collision mesh for some reason.
		{
			if(("enthit" in trace_table) && ("pos" in trace_table))
			{
				if(trace_table.enthit == ent)
				{
					return trace_table.pos;
				}
			}
			if(!origin) // entities might still be visible when tracing to its origin
			{
				return IsVisibleTo(player, ent, true);
			}
			return null;
		}
		return center;
	}

	function HintMarkerWithFOV(player)
	{
		local eye_pos = player.EyePosition();
		local classnames = ["player"];
		if(Settings.ItemMarker.enable > 0)
		{
			classnames.extend(["prop_physics", "weapon_melee", "weapon_melee_spawn", "weapon_spawn"]);
			foreach(c, f in WEAPON)
			{
				classnames.append(c);
			}
		}
		if(Settings.InfectedMarker.enable > 0 && (Settings.InfectedMarker.si_flag & 64) > 0) { classnames.append("witch"); }

		local fov = 0.314159; // 18 deg / PI/10
		local ent = null;
		local pos = null;

		for(local e; e = Entities.FindByClassname(e, "*");)
		{
			// entity should be valid
			if(!e.IsValid()) { continue; }
			if(e == player) { continue; }
			local c = e.GetClassname();
			if(classnames.find(c) == null) { continue; }

			// has not been marked
			if(e.ValidateScriptScope())
			{
				if(RULE_NAME + "_marked" in e.GetScriptScope()) { continue; }
			}

			// not being held by a survivor
			if(NetProps.HasProp(e, "m_hOwner"))
			{
				if(NetProps.GetPropEntity(e, "m_hOwner") != null) { continue; }
			}

			// is not dead, player
			if(NetProps.HasProp(e, "m_lifeState"))
			{
				if(NetProps.GetPropInt(e, "m_lifeState") > 0) { continue; }
			}

			// weapon spawns has 0 item count, skip.
			if(NetProps.HasProp(e, "m_itemCount"))
			{
				if((NetProps.GetPropInt(e, "m_itemCount") <= 0) && (NetProps.GetPropInt(e, "m_spawnflags") & 8) == 0) { continue; }
			}

			// prop physics
			if(c == "prop_physics")
			{
				if(NetProps.GetPropInt(e, "m_isCarryable") < 1) { continue; }
				if(!(e.GetModelName() in CARRIABLE)) { continue; }
			}

			// InfectedMarker and SurvivorMarker settings
			if(c == "player")
			{
				if(e.IsSurvivor() && Settings.SurvivorMarker.enable < 1) { continue; }
				else if(!e.IsSurvivor() && (Settings.InfectedMarker.enable < 1 || (Settings.InfectedMarker.si_flag & pow(2, e.GetZombieType() - 1).tointeger()) == 0)) { continue; }
			}

			// ? since this is done with the entity's center, it's not perfect.
			// ? the entity could be in the corner and slight blocked by world geometry and it's still cannot be marked.
			// ? i have thought of doing 100 trace lines within fov, but that would degrade performance, considering i am already looping entities.
			// ? i also cannot find any unique entities that could do the job for me.
			// entity should be within fov from previous entity
			local angles = GetAnglesBetween(player, e);
			if(!(angles <= fov)) { continue; }
			fov = angles; // replace the old angles with the new one.

			local position = IsVisibleTo(player, e);
			if(position != null)
			{
				ent = e;
				pos = position;
			}
		}

		return HintMarkerWithoutFOV(player, ent, pos);
	}

	/**
	 * PLAYER MARKER
	 */
	function PlayerMarker(pos, player, marked, scope, ent, classname, remark = false)
	{
		local type = (classname == "witch") ? 7 : ent.GetZombieType();
		local key = (type < 9) ? Settings.InfectedMarker : Settings.SurvivorMarker;
		local do_execute = (type < 9) ? (key.enable && (key.si_flag & pow(2, type - 1).tointeger()) > 0) : key.enable;

		if(((pos - player.EyePosition()).Length() <= key.use_range) && do_execute && NetProps.GetPropInt(ent, "m_lifeState") < 1)
		{
			if(marked in scope && remark)
			{
				delete scope[marked];
				AutomaticStop(ent);
			}

			if(!(marked in scope))
			{
				// mark it as marked
				scope[marked] <- Time() - 0.05;

				// set glow
				if(key.glow_enable > 0)
				{
					local color = key.r | (key.g << 8) | (key.b << 16);
					local flashing = (key.glow_flash < 1) ? 0 : 1;
					SetGlow(ent, 3, color, flashing, key.glow_range);
					scope[RULE_NAME + "_glow"] <- 0;
				}

				// emit sound
				if(key.emit_sound > 0) { PlaySound(player, key.sound_name); }

				local color = [key.instructionhint_r, key.instructionhint_g, key.instructionhint_b];
				local icon = (type < 9) ? "icon_skull" : "icon_alert";
				local suppress = (key.suppress_hint > 0) ? 1 : 0;

				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.SetTempName(self);", 0.0, null, ent);
				for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
				{
					if(survivor.IsValid() && survivor.IsSurvivor() && !IsPlayerABot(survivor) && ent != survivor)
					{
						local lang = (Settings.Convars.english_only < 1) ? Convars.GetClientConvarValue("cl_language", survivor.GetEntityIndex()) : "english";
						local message = ((type < 9) ? (PLAYER[type - 1](lang)) : ent.GetPlayerName());
						if(type < 9)
						{
							message = PLAYER[type - 1](lang);
						}
						else if(IsPlayerABot(ent))
						{
							local p = GetPlayerFromUserID(NetProps.GetPropInt(ent, "m_humanSpectatorUserID"));
							if(p != null)
							{
								if(p.IsValid())
								{
									message = p.GetPlayerName();
								}
							}
						}

						// chat vocalize
						if(key.chat_vocalize_enable > 0)
						{
							ClientPrint(survivor, 3, "\x03" + player.GetPlayerName() + "\x01" + " : " + "\x04" + message);
						}
						// show hint
						if(key.instructionhint_enable > 0)
						{
							DisplayHint(survivor, RULE_NAME, message, icon, key.duration, key.range, color, suppress);
						}
					}
				}
				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.SetTempName(self);", 0.0, null, ent);

				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.UnmarkEntity(self);", key.duration, null, ent);
				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AutomaticStop(self);", key.duration, null, ent);
				return true;
			}
		}
		return false;
	}

	/**
	 * ITEM MARKER
	 */
	function ItemMarker(pos, player, marked, scope, ent, message, remark = false)
	{
		if(NetProps.HasProp(ent, "m_itemCount"))
		{
			if((NetProps.GetPropInt(ent, "m_itemCount") <= 0) && (NetProps.GetPropInt(ent, "m_spawnflags") & 8) == 0) { return false; }
		}

		if(NetProps.HasProp(ent, "m_isCarryable"))
		{
			if(NetProps.GetPropInt(ent, "m_isCarryable") < 1) { return false; }
		}

		if(((pos - player.EyePosition()).Length() <= Settings.ItemMarker.use_range) && Settings.ItemMarker.enable)
		{
			if(marked in scope && remark)
			{
				delete scope[marked];
				AutomaticStop(ent);
			}

			if(!(marked in scope))
			{
				// mark it as marked
				scope[marked] <- Time() - 0.05;

				// set glow
				if(Settings.ItemMarker.glow_enable > 0)
				{
					local color = Settings.ItemMarker.r | (Settings.ItemMarker.g << 8) | (Settings.ItemMarker.b << 16);
					local flashing = (Settings.ItemMarker.glow_flash < 1) ? 0 : 1;
					SetGlow(ent, 3, color, flashing, Settings.ItemMarker.glow_range);
					scope[RULE_NAME + "_glow"] <- 0;
				}

				// emit sound
				if(Settings.ItemMarker.emit_sound > 0) { PlaySound(player, Settings.ItemMarker.sound_name); }

				local color = [Settings.ItemMarker.instructionhint_r, Settings.ItemMarker.instructionhint_g, Settings.ItemMarker.instructionhint_b];
				local suppress = (Settings.ItemMarker.suppress_hint > 0) ? 1 : 0;
				local icon = GetItemIcon(message); // icon_interact before

				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.SetTempName(self);", 0.0, null, ent);
				for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
				{
					if(survivor.IsValid() && survivor.IsSurvivor() && !IsPlayerABot(survivor))
					{
						local lang = (Settings.Convars.english_only < 1) ? Convars.GetClientConvarValue("cl_language", survivor.GetEntityIndex()) : "english";
						local msg = (message == "GENERIC") ? GENERIC(lang) : this[message[0]][message[1]](lang);
						// chat vocalize
						if(Settings.ItemMarker.chat_vocalize_enable > 0)
						{
							ClientPrint(survivor, 3, "\x03" + player.GetPlayerName() + "\x01" + " : " + "\x04" + msg);
						}
						// show hint
						if(Settings.ItemMarker.instructionhint_enable > 0)
						{
							DisplayHint(survivor, RULE_NAME, msg, icon, Settings.ItemMarker.duration, Settings.ItemMarker.range, color, suppress);
						}
					}
				}
				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.SetTempName(self);", 0.0, null, ent);

				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.UnmarkEntity(self);", Settings.ItemMarker.duration, null, ent);
				DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AutomaticStop(self);", Settings.ItemMarker.duration, null, ent);
				return true;
			}
		}
		return false;
	}

	function GetItemIcon(message)
	{
		if(message == "GENERIC") { return "icon_equip_pistol"; }

		local weapon_type = message[0];
		local c = message[1];

		switch(c)
		{
			case "weapon_upgradepack_incendiary": case "weapon_upgradepack_incendiary_spawn": case "upgrade_ammo_incendiary":
			{ return "icon_incendiary_ammo"; }
			case "weapon_upgradepack_explosive": case "weapon_upgradepack_explosive_spawn": case "upgrade_ammo_explosive":
			{ return "icon_explosive_ammo" }
			case "weapon_first_aid_kit": case "weapon_first_aid_kit_spawn":
			{ return "icon_equip_medkit"; }
			case "weapon_defibrillator": case "weapon_defibrillator_spawn":
			{ return "icon_defibrillator"; }

			case "weapon_pain_pills": case "weapon_pain_pills_spawn":
			{ return "icon_equip_pills"; }
			case "weapon_adrenaline": case "weapon_adrenaline_spawn":
			{ return "icon_equip_adrenaline"; }

			case "upgrade_laser_sight":
			{ return "icon_laser_sight"; }
			case "weapon_ammo_spawn":
			{ return "icon_ammo"; }

			// case "weapon_pipe_bomb": case "weapon_pipe_bomb_spawn":
			// { return "icon_equip_pipebomb"; }
			// case "weapon_molotov": case "weapon_molotov_spawn":
			// { return "icon_equip_molotov"; }
			// case "weapon_vomitjar": case "weapon_vomitjar_spawn":
			// { return "icon_equip_pipebomb"; } // WHY

			case "weapon_gascan": case "weapon_gascan_spawn":
			case "weapon_oxygentank":
			case "weapon_propanetank":
			case "weapon_fireworkcrate":
			{ return "icon_gas_can"; }
			case "weapon_cola_bottles":
			{ return "icon_cola_bottles"; }

			case "weapon_pistol_magnum": case "weapon_pistol_magnum_spawn":
			{ return "icon_deagle"; }

			case "weapon_gnome":
			{ return "icon_interact"; }
		}

		return "icon_equip_pistol";
	}

	function UnmarkEntity(ent)
	{
		if(ent != null)
		{
			if(ent.ValidateScriptScope())
			{
				local scope = ent.GetScriptScope();
				local marked = RULE_NAME + "_marked";
				local time = Settings.ItemMarker.duration;
				if(ent.IsPlayer())
				{
					time = (ent.IsSurvivor()) ? Settings.SurvivorMarker.duration : Settings.InfectedMarker.duration;
				}
				else if(ent.GetClassname() == "witch")
				{
					time = Settings.InfectedMarker.duration;
				}

				if(marked in scope)
				{
					if(Time() - scope[marked] >= time)
					{
						delete scope[marked];
					}
				}
			}
		}
	}

	function AutomaticStop(ent)
	{
		if(ent != null)
		{
			if(ent.ValidateScriptScope())
			{
				local scope = ent.GetScriptScope();
				if(!(RULE_NAME + "_marked" in scope))
				{
					if(RULE_NAME + "_glow" in scope)
					{
						SetGlow(ent);
					}
					// manual hint end incase duration doesn't work.
					local hint = Entities.FindByName(null, "interneted_instructor_hint");
					if(hint == null) { hint = SpawnEntityFromTable("env_instructor_hint", { targetname = "interneted_instructor_hint" }) }
					DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.EndHint(self)", 0.0, null, ent);
					DoEntFire("!self", "EndHint", "", 0.0, null, hint);
				}
			}
		}
	}

	/**
	 * SPOT MARKER
	 */
	function SpawnSpotMarker(player, pos)
	{
		local identifier = "inter_hm_" + player.GetNetworkIDString();
		if(player.ValidateScriptScope())
		{
			// kill previous spot marker if it exists
			local scope = player.GetScriptScope();
			local pos = pos + Vector(0.0, 0.0, 5.0);
			if(RULE_NAME in scope)
			{
				foreach(i, v in scope[RULE_NAME])
				{
					if(v != null) { v.Kill(); }
				}
			}
			else { scope[RULE_NAME] <- [null, null]; }

			for(local i = 1; i < 3; i++)
			{
				local prop = Entities.FindByName(null, identifier + "_" + i)
				if(prop != null) { prop.Kill(); }
			}

			// create the new spot marker
			if(Settings.SpotMarker.beam_enable > 0)
			{
				scope[RULE_NAME][0] = SpawnRing(player, pos).weakref();
				scope[RULE_NAME][1] = SpawnSprite(player, pos).weakref();
			}


			// show hint
			// ! i want to use existing env_beam for the instructor hint instead of info_target.
			// ! it definitely works after enabling EFL_FORCE_CHECK_TRANSMIT on m_iEFlags.
			// ! but the hint will show at (env_beam's origin * 0.5), wtf, there's probably more stuff i've missed.
			// ! i can just multiply the origin by 2, but i am concerned if it will affect the hint_range.
			local info = Entities.FindByName(null, identifier);
			if(info != null) { info.Kill(); }
			info = SpawnEntityFromTable("info_target", { targetname = identifier, spawnflags = 1, origin = pos });

			// ! wtf, you can't show a hint instantly after spawning info_target, need more delay, 0.04 seems reasonable.
			if(info != null)
			{
				local color = [Settings.SpotMarker.instructionhint_r, Settings.SpotMarker.instructionhint_g, Settings.SpotMarker.instructionhint_b];
				local suppress = (Settings.SpotMarker.suppress_hint > 0) ? 1 : 0;

				for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
				{
					if(survivor.IsValid() && survivor.IsSurvivor() && !IsPlayerABot(survivor))
					{
						if(Settings.SpotMarker.instructionhint_enable > 0)
						{
							DisplayHint(survivor, identifier, player.GetPlayerName(), "icon_info", Settings.SpotMarker.duration, Settings.SpotMarker.range, color, Settings.SpotMarker.suppress_hint, 0.04);
						}
					}
				}
			}
			DoEntFire("!self", "Kill", "", Settings.SpotMarker.duration, null, info);
		}
	}

	function SpawnRing(player, pos)
	{
		// * both start and end entities must not be a static and point entities
		// * or else ring flag will not work, based on sdk13 source code.
		local prop1 = SpawnProp(player, pos, true);
		local prop2 = SpawnProp(player, pos, false);

		local settings = Settings.SpotMarker;
		local duration = (settings.duration < 1.0) ? 1.0 : settings.duration;

		local beam = SpawnEntityFromTable("env_beam", {
			origin = pos,
			LightningStart = prop1.GetName(),
			LightningEnd = prop2.GetName(),
			rendercolor = settings.r + " " + settings.g + " " + settings.b,
			renderamt = 255,
			BoltWidth = settings.ring_width.tofloat(),
			life = duration,
			NoiseAmplitude = 0,
			spawnflags = 9,

			speed = 0.0,
			framestart = 0,
			framerate = 0,
			TouchType = 0,
			dissolvetype = -1,
			ClipStyle = 2,
			HDRColorScale = 1.0,
			renderfx = 0,
			radius = 100,
			texture = "materials/sprites/laserbeam.vmt"
		});

		DoEntFire("!self", "TurnOn", "", 0.0, null, beam);
		DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateRing(self);", 0.0, null, prop1);
		DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateRing(self);", 0.0, null, prop2);

		// ! killing the entity or firing TurnOff when lifetime is infinite
		// ! does not turn off the beam, wtf
		// ! this only applies to ring beam for whatever reason
		DoEntFire("!self", "TurnOff", "", duration, null, beam);
		DoEntFire("!self", "Kill", "", duration, null, beam);
		DoEntFire("!self", "Kill", "", duration, null, prop1);
		DoEntFire("!self", "Kill", "", duration, null, prop2);

		return beam;
	}

	function SpawnProp(player, pos, start)
	{
		local temp_model = "models/error.mdl";
		if(!IsModelPrecached(temp_model)) { PrecacheModel(temp_model); }

		local settings = Settings.SpotMarker;

		local start_radius = settings.ring_start_radius.tofloat();
		local start_pos = pos + Vector(start_radius * (start ? -1 : 1), 0.0, 0.0);
		local end_radius = settings.ring_end_radius.tofloat();
		local end_pos = pos + Vector(end_radius * (start ? -1 : 1), 0.0, 0.0);
		local delay = settings.anim_loop_interval.tofloat();

		// * i was using prop_dynamic but i changed it to func_movelinear to allow the ring beam to animate smoothly
		local prop = SpawnEntityFromTable("func_movelinear",
		{
			targetname = "inter_hm_" + player.GetNetworkIDString() + (start ? "_1" : "_2"),
			model = temp_model,
			origin = start_pos,
			startsound = "",
			stopsound = "",
			blockdamage = 0.0,
		});
		NetProps.SetPropInt(prop, "m_CollisionGroup", 10);
		NetProps.SetPropInt(prop, "m_nRenderMode", 10);
		NetProps.SetPropFloat(prop, "m_flSpeed", fabs((start_radius - end_radius) / delay));
		NetProps.SetPropVector(prop, "m_vecPosition1", start_pos);
		NetProps.SetPropVector(prop, "m_vecPosition2", end_pos);

		// if(prop.ValidateScriptScope()) { prop.GetScriptScope()[RULE_NAME] <- start ? 1 : -1; }
		return prop;
	}

	function AnimateRing(prop)
	{
		if(prop != null)
		{
			// local start_vec = NetProps.GetPropVector(prop, "m_vecPosition1");
			DoEntFire("!self", "Close", "", 0.0, null, prop);
			DoEntFire("!self", "RunScriptCode", "self.SetOrigin(NetProps.GetPropVector(self, \"m_vecPosition1\"));", 0.0, null, prop);
			DoEntFire("!self", "Open", "", 0.0, null, prop);
			DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateRing(self);", Settings.SpotMarker.anim_loop_interval, null, prop);
			// if(prop.ValidateScriptScope())
			// {
			// 	local scope = prop.GetScriptScope();
			// 	local start = scope[RULE_NAME] > 0; // start or end
			// 	local i = start ? (scope[RULE_NAME] > 20) : (scope[RULE_NAME] < -20); // reached the limit?
			// 	local value = (i ? 8.0 : -0.4) * (start ? -1.0 : 1.0); // value to add
			// 	prop.SetOrigin(prop.GetOrigin() + Vector(value, 0, 0));

			// 	scope[RULE_NAME] <- (start ? 1 : -1) + (i ? 0 : scope[RULE_NAME]);
			// 	DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateRing(self);", 0.05, null, prop);
			// }
		}
	}

	function SpawnSprite(player, pos)
	{
		local settings = Settings.SpotMarker;
		local origin = pos + Vector(0.0, 0.0, settings.sprite_height.tofloat());

		local sprite = SpawnEntityFromTable("env_sprite", {
			origin = origin,
			model = "materials/vgui/icon_arrow_down.vmt",
			scale = 0.25,
			GlowProxySize = 5.0,
			HDRColorScale = 1.0,
			rendermode = 9, // 3 or 9
			spawnflags = 0,
		});
		if(sprite.ValidateScriptScope()) { sprite.GetScriptScope()[RULE_NAME] <- origin; }
		sprite.__KeyValueFromString("rendercolor", settings.r + " " + settings.g + " " + settings.b);
		sprite.__KeyValueFromInt("renderamt", 255);

		DoEntFire("!self", "ShowSprite", "", 0.0, null, sprite);
		DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateSprite(self, true);", 0.0, null, sprite);
		DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateSprite(self);", 0.01, null, sprite);
		DoEntFire("!self", "Kill", "", settings.duration, null, sprite);
		return sprite;
	}

	function AnimateSprite(sprite, start_over = false)
	{
		if(sprite != null)
		{
			if(sprite.ValidateScriptScope())
			{
				if(start_over)
				{
					sprite.SetOrigin(sprite.GetScriptScope()[RULE_NAME]);
					DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateSprite(self, true);", Settings.SpotMarker.anim_loop_interval, null, sprite);
				}
				else
				{
					local value = -0.2;
					sprite.SetOrigin(sprite.GetOrigin() + Vector(0, 0, value));
					DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.AnimateSprite(self);", 0.01, null, sprite);
				}
			}
		}
	}

	/**
	 * ENTITY MARKER
	 */
	function SetGlow(ent, type = 0, color = 0, flashing = 0, max_range = 0)
	{
		// ? i am thinking of using prop_dynamic_ornament for the glow instead of the entity itself
		// ? should i?

		// static
		NetProps.SetPropInt(ent, "m_Glow.m_nGlowRangeMin", 0);
		// dynamic
		NetProps.SetPropInt(ent, "m_Glow.m_iGlowType", type);
		NetProps.SetPropInt(ent, "m_Glow.m_glowColorOverride", color);
		NetProps.SetPropInt(ent, "m_Glow.m_bFlashing", flashing);
		NetProps.SetPropInt(ent, "m_Glow.m_nGlowRange", max_range);
	}

	function SetTempName(ent)
	{
		if(ent.ValidateScriptScope())
		{
			local scope = ent.GetScriptScope();
			local name = ent.GetName();
			if(name == RULE_NAME)
			{
				if(RULE_NAME in scope)
				{
					ent.__KeyValueFromString("targetname", scope[RULE_NAME]);
					delete scope[RULE_NAME];
				}
			}
			else
			{
				scope[RULE_NAME] <- ent.GetName();
				ent.__KeyValueFromString("targetname", RULE_NAME);
			}
		}
	}

	// remove hint and glow upon special infected and survivor death.
	function OnGameEvent_player_death(params)
	{
		if("userid" in params)
		{
			local player = GetPlayerFromUserID(params.userid);
			if(player == null) { return; }
			if(!player.IsValid()) { return; }
			OnGameEvent_witch_killed({ witchid = player.GetEntityIndex() });
		}
	}

	// Force stop
	function OnGameEvent_witch_killed(params)
	{
		if("witchid" in params)
		{
			local witch = EntIndexToHScript(params.witchid);
			if(witch == null) { return false; }
			if(!witch.IsValid()) { return false; }
			if(witch.ValidateScriptScope())
			{
				local scope = witch.GetScriptScope();
				local marked = RULE_NAME + "_marked";
				if(marked in scope)
				{
					delete scope[marked];
					AutomaticStop(witch);
					return true;
				}
			}
		}
		return false;
	}

	function RemoveMarkFromInv(survivor, classname)
	{
		local inv_table = {};
		GetInvTable(survivor, inv_table);
		foreach(i, w in inv_table)
		{
			if(w.GetClassname() == classname)
			{
				OnGameEvent_witch_killed({ witchid = w.GetEntityIndex() });
				break;
			}
		}
	}

	// remove hint and glow upon item pickup.
	function OnGameEvent_player_use(params)
	{
		if("userid" in params && "targetid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			local item = EntIndexToHScript(params.targetid);
			if(survivor == null || item == null) { return; }
			if(!survivor.IsValid() || !item.IsValid()) { return; }

			// spawn entities permanent glow fix.
			if(NetProps.HasProp(item, "m_itemCount"))
			{
				local effects = NetProps.GetPropInt(item, "m_fEffects");
				if(((NetProps.GetPropInt(item, "m_itemCount") <= 0) && (NetProps.GetPropInt(item, "m_spawnflags") & 8) == 0) || (effects & 32) > 0)
				{
					if(OnGameEvent_witch_killed({ witchid = params.targetid }))
					{
						local model = item.GetModelName();

						NetProps.SetPropInt(item, "m_fEffects", effects & ~32);
						if(!IsModelPrecached(model)) { PrecacheModel(model); }
						item.SetModel(model);
						NetProps.SetPropInt(item, "m_fEffects", effects);
					}
				}
			}

			local classname = item.GetClassname();
			if(survivor.IsSurvivor() && classname.find("weapon_") != null)
			{
				local start_idx = classname.find("_spawn");
				if(start_idx != null)
				{ classname = classname.slice(0, start_idx); }

				RemoveMarkFromInv(survivor, classname);
			}
		}
	}

	function OnGameEvent_item_pickup(params)
	{
		if("userid" in params && "item" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor())
			{
				RemoveMarkFromInv(survivor, "weapon_" + params.item);
			}
		}
	}

	function OnGameEvent_spawner_give_item(params)
	{
		if("userid" in params && "item" in params && "spawner" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			local spawner = EntIndexToHScript(params.spawner);
			if(survivor != null)
			{
				if(survivor.IsValid())
				{
					if(survivor.IsSurvivor())
					{
						RemoveMarkFromInv(survivor, params.item);
					}
				}
			}
		}
	}

	function OnGameEvent_player_bot_replace(params)
	{
		if("player" in params && "bot" in params)
		{
			local player = GetPlayerFromUserID(params.player);
			local bot = GetPlayerFromUserID(params.bot);
			if(player == null || bot == null) { return; }
			if(!player.IsValid() || !bot.IsValid()) { return; }
			OnGameEvent_witch_killed({ witchid = player.GetEntityIndex() });
		}
	}

	function OnGameEvent_bot_player_replace(params)
	{
		if("player" in params && "bot" in params)
		{
			OnGameEvent_player_bot_replace({ player = params.bot, bot = params.player });
		}
	}

	function EndHint(ent)
	{
		if(ent != null)
		{
			local hint = Entities.FindByName(null, "interneted_instructor_hint");
			if(hint == null) { hint = SpawnEntityFromTable("env_instructor_hint", { targetname = "interneted_instructor_hint" }) }

			local lesson = RULE_NAME + "_" + ent.GetEntityIndex();
			NetProps.SetPropString(hint, "m_iszName", lesson);
		}
	}

	function PlaySound(player, sound)
	{
		local clientcommand = Entities.FindByName(null, "interneted_clientcommand");
		if(clientcommand == null)
		{ clientcommand = SpawnEntityFromTable("point_clientcommand", { targetname = "interneted_clientcommand" }); }

		if(!IsSoundPrecached(sound) && sound != "") { PrecacheSound(sound); }
		DoEntFire("!self", "Command", "play " + sound, 0.0, player, clientcommand);
	}

	/**
	 * HINT
	 */

	// avoid overpopulating gamestringtables
	hints = [],

	function DisplayHint(player, target, caption, icon, duration, range, color, suppress, delay = 0.0)
	{
		local hint = Entities.FindByName(null, "interneted_instructor_hint");
		if(hint == null) { hint = SpawnEntityFromTable("env_instructor_hint", { targetname = "interneted_instructor_hint" }) }

		hints.insert(0, [target, caption, icon, duration.tointeger(), range.tofloat(), color, suppress]);
		DoEntFire("!self", "RunScriptCode", "::Interneted_HintMarker.SetupHint(self);", delay, null, hint);

		// local code = format("::Interneted_HintMarker.SetupHint(self, \"%s\", \"%s\", \"%s\", %u, %f);", target, caption, icon, duration.tointeger(), range.tofloat());
		// DoEntFire("!self", "RunScriptCode", code, 0.0, null, hint);

		DoEntFire("!self", "ShowHint", "!activator", delay, player, hint);
		DoEntFire("!self", "RunScriptCode", "StopSoundOn(\"Instructor.LessonStart\", self);", delay, null, player);
	}

	function SetupHint(hint)
	{
		// core netprop values
		NetProps.SetPropInt(hint, "m_iDisplayLimit", 0);
		NetProps.SetPropInt(hint, "m_bAutoStart", 0);
		NetProps.SetPropFloat(hint, "m_fIconOffset", 0.0);
		NetProps.SetPropString(hint, "m_iszBinding", "");
		NetProps.SetPropInt(hint, "m_bAllowNoDrawTarget", 0);
		NetProps.SetPropInt(hint, "m_bForceCaption", 1);
		NetProps.SetPropInt(hint, "m_bNoOffscreen", 0);
		NetProps.SetPropInt(hint, "m_bStatic", 0);
		NetProps.SetPropInt(hint, "m_iInstanceType", 0);
		NetProps.SetPropInt(hint, "m_iPulseOption", 0);
		NetProps.SetPropInt(hint, "m_iAlphaOption", 0);
		NetProps.SetPropInt(hint, "m_iShakeOption", 0);

		try
		{
			local values = hints.pop();
			// * use the entity's index for the lesson name.
			// * that way, we can end a specific hint without ending every single one.
			local ent = Entities.FindByName(null, values[0]);
			local lesson = RULE_NAME + "_";
			if(ent != null)
			{
				lesson += (ent.GetClassname() != "info_target") ? ent.GetEntityIndex() : "";
			}
			NetProps.SetPropString(hint, "m_iszName", lesson);

			// dynamic netprop values
			NetProps.SetPropString(hint, "m_iszHintTargetEntity", values[0]);
			NetProps.SetPropString(hint, "m_iszCaption", values[1]);
			NetProps.SetPropString(hint, "m_iszIcon_Onscreen", values[2]);
			NetProps.SetPropString(hint, "m_iszIcon_Offscreen", values[2]);
			NetProps.SetPropInt(hint, "m_iTimeout", values[3]);
			NetProps.SetPropFloat(hint, "m_fRange", values[4]);
			// 16777215 = 255 | (255 << 8) | (255 << 16)
			// hint_activator_caption doesn't exist in l4d2
			local color = values[5][0].tointeger() | (values[5][1].tointeger() << 8) | (values[5][2].tointeger() << 16);
			NetProps.SetPropInt(hint, "m_Color", color);

			NetProps.SetPropInt(hint, "m_bSuppressRest", values[6]);
		}
		catch(e) {}
	}
}
// include localization
IncludeScript("interneted_hintmarker/localization", ::Interneted_HintMarker);

// parse config file
::Interneted_HintMarker.ParseConfigFile();

// look_cmd
if(::Interneted_HintMarker.Settings.Convars.look_cmd > 0)
{ ::Interneted_ResponseHook["HintMarker"] <- function(query) { ::Interneted_HintMarker.RunFunction(query); } }


// chat_cmd
if(::Interneted_HintMarker.Settings.Convars.chat_cmd > 0)
{
	::Interneted_HintMarker.OnGameEvent_player_say <- function(params)
	{
		if("userid" in params && "text" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			local text = params.text.tolower();
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && !survivor.IsDying() && !survivor.IsDead() && !IsPlayerABot(survivor))
			{
				if(text == "!mark" || text == "/mark")
				{
					this.HintMarker(survivor);
				}
			}
		}
	}
}

// nescius button binder base
// bind g "setinfo nescmd interneted_hintmarker; taunt; nescmd 0"
::Interneted_HintMarker_NBBB <- function(player)
{
	::Interneted_HintMarker.HintMarker(player);
}
try
{
	if(Entities.FindByName(null, "nescius_button_binder") != null)
	{
		g_rr.NesciusButtonBinder.RegisterCommand("interneted_hintmarker", ::Interneted_HintMarker_NBBB);
	}
}
catch(e) { }

// register game events
__CollectEventCallbacks(::Interneted_HintMarker, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);