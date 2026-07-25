printl("==========================================================");
printl("Executing Incendiary Ammo Triggers Car Alarm by Interneted");
printl("==========================================================");

Interneted_IATCA <-
{
    Settings = { allowBots = false }

	function ParseConfigFile()
	{
		local tData;
		local function SerializeSettings()
		{
			local sData = "{";
			foreach (key, val in Settings)
			{
				sData = sData + "\n\t" + key + " = " + val;
			}
			sData = sData + "\n}";
			StringToFile("interneted_iatca/settings.cfg", sData)
		}

		if (tData = FileToString("interneted_iatca/settings.cfg"))
		{
			try
            {
				tData = compilestring("return " + tData);
				local hasMissingKey = false;
				foreach (key, val in Settings)
				{
					if (key in tData)
					{ Settings[key] = tData[key]; }
					else if (!hasMissingKey)
					{ hasMissingKey = true; }
				}
				if (hasMissingKey)
				{ SerializeSettings(); }
			}
			catch (error) { SerializeSettings(); }
		}
		else
		{ SerializeSettings(); }

        foreach(key, value in Settings)
        {
            if(typeof(value) != "bool") { Settings[key] = false; }
        }
        SerializeSettings();
    }

    // Credits: Left 4 Bots.
    function IsCarAlarmTriggered(alarmcar)
    {
        if (!alarmcar || !alarmcar.IsValid())
            return false;

        if (NetProps.GetPropInt(alarmcar, "m_bDisabled"))
            return true;

        local ambient_generic = null;
        while (ambient_generic = Entities.FindByClassname(ambient_generic, "ambient_generic"))
        {
            if (NetProps.GetPropString(ambient_generic, "m_sSourceEntName") == alarmcar.GetName() && NetProps.GetPropString(ambient_generic, "m_iszSound") == "Car.Alarm" && NetProps.GetPropInt(ambient_generic, "m_fActive"))
                return true;
        }
        return false;
    }

    // Credits: Left 4 Bots.
    function TriggerTheCarAlarm(survivor, alarmcar)
    {
		DoEntFire("!self", "SurvivorStandingOnCar", "", 0, survivor, alarmcar);
    }

    function IATCA(survivor, alarmcar)
    {
        if(!Settings.allowBots){ if(IsPlayerABot(survivor)) { return; } }
        if((survivor.GetOrigin() - alarmcar.GetOrigin()).Length() > Convars.GetFloat("car_alarm_distance")) { return; } // car_alarm_distance convar.
        if(NetProps.GetPropInt(survivor, "m_usingMountedWeapon") == 1) { return; } // not using mounted gun.

        if(IsCarAlarmTriggered(alarmcar)) { return; }
        TriggerTheCarAlarm(survivor, alarmcar);
    }

    function OnGameEvent_weapon_fire(params)
    {
        if("userid" in params)
        {
            local survivor = GetPlayerFromUserID(params.userid);
            if(survivor == null) { return; }
            if(!survivor.IsValid()) { return; }
            if(!survivor.IsSurvivor()) { return; }

            if(survivor.ValidateScriptScope())
            {
                local scope = survivor.GetScriptScope();

                local weapon = survivor.GetActiveWeapon();
                if(weapon == null) { scope.interneted_iatca <- false; return; }
                local upgrades = NetProps.GetPropIntArray(weapon, "m_upgradeBitVec", 0);
                if(upgrades == 1 || upgrades == 5) // Fire ammo.
                {
                    scope.interneted_iatca <- true;
                    for(local car; car = Entities.FindByClassname(car, "prop_car_alarm");)
                    {
                        if(car.IsValid())
                        {
                            if(IsCarAlarmTriggered(car)) { continue; }
                            if(car.ValidateScriptScope())
                            {
                                local scope1 = car.GetScriptScope();
                                if("interneted_iatca" in scope1) { continue; }
                                scope1.interneted_iatca <- function(ent = null)
                                {
                                    local surv = ent ? ent : activator;
                                    if(surv == null) { return; }
                                    if(!survivor.IsSurvivor()) { return; }
                                    if(!surv.ValidateScriptScope()) { return; }
                                    local scope2 = surv.GetScriptScope();
                                    if("interneted_iatca" in scope2)
                                    {
                                        if(scope2.interneted_iatca)
                                        { Interneted_IATCA.IATCA(surv, self); } // *
                                    }
                                }
                                car.ConnectOutput("OnTakeDamage", "interneted_iatca");
                            }
                        }
                    }
                    for(local glass; glass = Entities.FindByClassname(glass, "prop_car_glass");)
                    {
                        if(glass.IsValid())
                        {
                            if(glass.ValidateScriptScope())
                            {
                                local scope1 = glass.GetScriptScope();
                                if("interneted_iatca" in scope1) { continue; }
                                scope1.interneted_iatca <- function()
                                {
                                    local car = self.GetMoveParent();
                                    if(car == null) { return; }
                                    if(car.GetClassname() == "prop_car_alarm")
                                    { 
										local scope2 = car.GetScriptScope();
										if("interneted_iatca" in scope2)
										{ car.GetScriptScope().interneted_iatca(activator); } // *
									} 
                                }
                                glass.ConnectOutput("OnTakeDamage", "interneted_iatca");
                            }
                        }
                    }
                }
                else { scope.interneted_iatca <- false; }
            }
        }
    }

    function OnGameEvent_entity_shoved(params)
    {
        if("attacker" in params)
        {
            local survivor = GetPlayerFromUserID(params.attacker);
            if(survivor == null) { return; }
            if(!survivor.IsValid()) { return; }
            if(survivor.IsSurvivor() && survivor.ValidateScriptScope())
            { survivor.GetScriptScope().interneted_iatca <- false; }
        }
    }
}

Interneted_IATCA.ParseConfigFile();

__CollectEventCallbacks(Interneted_IATCA, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);