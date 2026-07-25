printl("=======================");
printl("Executing Aimbot by ???");
printl("=======================");

::Interneted_Aimbot <-
{
	// made this for someone
	// and i thought, i should make a good use of it as well
	function VectorToQAngle(v)
	{
		local angles = QAngle(0.0, 0.0, 0.0);
		// not sure where to snap when your eyes are literally on the object
		if(v.x == 0.0 && v.y == 0.0 && v.z == 0.0) { return angles; }
		// I want to consider the case where the denominator is 0.
		// but squirrel doesn't scream at you when using 0.0 on atan2.

		local l = sqrt(v.x * v.x + v.y * v.y); // pow function for losers.

		// bruh valve, stop using degrees, radians is better.
		angles.x = atan2(l, v.z) * 180.0 / PI - 90.0;
		angles.y = atan2((-1.0 * v.y), (-1.0 * v.x)) * 180.0 / PI - 180.0;

		return angles;
	}

	WEAPON = ["rifle_m60", "pumpshotgun", "shotgun_chrome", "autoshotgun", "shotgun_spas",
		"sniper_military", "hunting_rifle", "sniper_scout", "sniper_awp",
		"rifle_desert", "rifle", "rifle_ak47", "rifle_sg552",
		"smg_mp5", "smg", "smg_silenced", "pistol", "pistol"],

	function OnGameEvent_player_say(params)
	{
		if("userid" in params && "text" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			local text = params.text.tolower();
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && !IsPlayerABot(survivor) && survivor.ValidateScriptScope())
			{
				local scope = survivor.GetScriptScope();
				if(text == "!aimbot" || text == "/aimbot")
				{
					if("interneted_aimbot" in scope)
					{
						ClientPrint(survivor, 3, "1890 10 am, i want mrbeast to fund the steel ball run, CHILL");
						delete scope.interneted_aimbot;
					}
					else
					{
						ClientPrint(survivor, 3, "haha aim go swrr swrr zoom skkrrt, bullet go swoosh wooosh boom 68 radians noscope brrrrttt gg");
						scope.interneted_aimbot <- 0;
					}
				}
			}
		}
	}

	function OnGameEvent_weapon_fire(params)
	{
		if("userid" in params && "weapon" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor() && WEAPON.find(params.weapon) != null && !IsPlayerABot(survivor) && survivor.ValidateScriptScope())
			{
				if("interneted_aimbot" in survivor.GetScriptScope())
				{
					Aimbot(survivor);
				}
			}
		}
	}

	function IsVisibleTo(player, ent)
	{
		local eye_pos = player.EyePosition();
		// too lazy to do CBaseAnimating checks
		local center = ent.GetCenter();

		local trace_table = { start = eye_pos, end = center, ignore = player, mask = 1174421507 }
		TraceLine(trace_table);

		if(trace_table.hit) // if it does not hit, let it pass, some entities don't have their center inside their collision mesh for some reason.
		{
			if(("enthit" in trace_table) && ("pos" in trace_table))
			{
				if(trace_table.enthit == ent)
				{
					return trace_table.pos;
				}
			}
			return null;
		}
		return center;
	}

	function Aimbot(survivor)
	{
		local eye_pos = survivor.EyePosition();
		local target = null;
		local dist = -1;

		local function check(ent)
		{
			if(!ent.IsValid() || NetProps.GetPropInt(ent, "m_lifeState") != 0) { return; }
			local pos = IsVisibleTo(survivor, ent);
			if(pos != null)
			{
				local distance = (eye_pos - pos).Length();
				if(dist == -1 || distance <= dist)
				{
					target = ent;
					dist = distance;
				}
			}
		}

		for(local infected; infected = Entities.FindByClassname(infected, "infected");)
		{
			check(infected);
		}
		for(local special; special = Entities.FindByClassname(special, "player");)
		{
			if(special.IsValid() && !special.IsSurvivor())
			{
				check(special);
			}
		}
		for(local witch; witch = Entities.FindByClassname(witch, "witch");)
		{
			check(witch);
		}

		if(target != null)
		{
			local v = target.GetCenter() - eye_pos;
			local ang = VectorToQAngle(v);
			survivor.SnapEyeAngles(ang);
		}
	}
}

__CollectEventCallbacks(::Interneted_Aimbot, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);