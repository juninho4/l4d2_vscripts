if(Director.GetGameModeBase() != "survival") { return; }

printl("==================================================");
printl("Executing Damage report for Survival by Interneted");
printl("==================================================");

::Interneted_DamageReportSurvival <-
{
	started = false,
	total_specials = 0,

	function OnGameEvent_survival_round_start(params)
	{
		started = true;
		total_specials = 0;

		for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
		{
			if(survivor.IsValid() && survivor.IsSurvivor() && survivor.ValidateScriptScope())
			{
				local scope = survivor.GetScriptScope()
				scope.inter_drs_tankdamage <- NetProps.GetPropInt(survivor, "m_checkpointDamageToTank");
				scope.inter_drs_commonkills <- NetProps.GetPropInt(survivor, "m_checkpointZombieKills");

				scope.inter_drs_specialkills <- 0;
			}
		}
	}

	function OnGameEvent_player_spawn(params)
	{
		if(!started) { return; }
		if("userid" in params)
		{
			local survivor = GetPlayerFromUserID(params.userid);
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
			if(survivor.IsSurvivor()) { return; }
			total_specials += 1;
		}
	}

	function OnGameEvent_player_death(params)
	{
		if(!started) { return; }
		if("userid" in params && "attacker" in params)
		{
			local survivor = GetPlayerFromUserID(params.attacker);
			local special = GetPlayerFromUserID(params.userid);
			if(survivor == null || special == null) { return; }
			if(!survivor.IsValid() || !special.IsValid()) { return; }
			if(!survivor.IsSurvivor() || special.IsSurvivor()) { return; }
			if(survivor.ValidateScriptScope())
			{
				local scope = survivor.GetScriptScope();
				if(!("inter_drs_specialkills" in scope)) { scope.inter_drs_specialkills <- 0; }
				scope.inter_drs_specialkills += 1;
			}
		}
	}

	function NormalizeAndRound(value, total)
	{
		if(total == 0) { return 0; }
		local percentage = value * 100.0 / total;
		return floor(percentage + 0.5);
	}

	function OnGameEvent_round_end(params)
	{
		if("reason" in params && "time" in params && "message" in params)
		{
			if(params.reason != 14) { return; }
			if(params.message != "#L4D_Scenario_Restart") { return; }

			// declare necessary information
			local specials_killed = 0;
			local tank_damage = 0;
			local commons_killed = 0;
			local survivor_info = {};

			for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
			{
				if(survivor.IsValid() && survivor.IsSurvivor() && survivor.ValidateScriptScope())
				{
					local scope = survivor.GetScriptScope();

					local specialkills = "inter_drs_specialkills" in scope ? scope.inter_drs_specialkills : 0;
					local tankdamage = "inter_drs_tankdamage" in scope ? NetProps.GetPropInt(survivor, "m_checkpointDamageToTank") - scope.inter_drs_tankdamage : 0;
					local commonkills = "inter_drs_commonkills" in scope ? NetProps.GetPropInt(survivor, "m_checkpointZombieKills") - scope.inter_drs_commonkills : 0;

					survivor_info[survivor] <- [specialkills, tankdamage, commonkills];

					specials_killed += specialkills;
					tank_damage += tankdamage;
					commons_killed += commonkills;

					scope.inter_drs_specialkills <- 0;
					scope.inter_drs_tankdamage <- 0;
					scope.inter_drs_commonkills <- 0;
				}
			}

			// print out rate of SIs and total si kills
			local minutes = params.time / 60.0;
			local rate = started ? total_specials / minutes : 0;
			ClientPrint(null, 3, "Damage report [" + rate + " SI/min - " + specials_killed + " killed]:");

			// print stats of each survivor
			foreach(survivor, data in survivor_info)
			{
				ClientPrint(null, 3, "\x04" + survivor.GetPlayerName() + ": " + "\x05" + NormalizeAndRound(data[0], specials_killed) + "% "
				+ "\x01" + "(S), " + "\x05" + NormalizeAndRound(data[1], tank_damage) + "% " + "\x01" + "(T), " +
				"\x05" + NormalizeAndRound(data[2], commons_killed) + "% " + "\x01" + "(C)");
			}
		}
		started = false;
	}
}

__CollectEventCallbacks(::Interneted_DamageReportSurvival, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);