printl("=====================================================");
printl("Executing Charger Carry Mounted Gun Fix by Interneted");
printl("=====================================================");

Interneted_ChargerCarryMinigunFix <-
{
    classes = ["prop_minigun", "prop_minigun_l4d1", "prop_mounted_machine_gun"],

    // ! Event will not fire when charging a survivor that is already next to a wall.
    function OnGameEvent_charger_carry_start(params)
    {
		local s = ValidateVictim(params);
        // stoopid delay.
		if(s != null)
		{
			DoEntFire("!self", "RunScriptCode", "::Interneted_ChargerCarryMinigunFix.BugFix(self);", 0.0, null, s);
		}
    }

	// ! I AM FORCED TO USE THIS EVENT AS WELL GODDAMMIT
    function OnGameEvent_charger_pummel_start(params)
    {
		local s = ValidateVictim(params);
        // stoopid delay.
		if(s != null)
		{
			DoEntFire("!self", "RunScriptCode", "::Interneted_ChargerCarryMinigunFix.BugFix(self);", 0.0, null, s);
		}
    }

	function ValidateVictim(params)
	{
		if(!("victim" in params)) { return null; }
        local survivor = GetPlayerFromUserID(params.victim);
        if(survivor == null) { return null; }
        if(!survivor.IsValid()) { return null; }
        if(!survivor.IsSurvivor()) { return null; }
		return survivor;
	}

    function BugFix(survivor)
    {
        if(survivor == null) { return; }
        if(NetProps.GetPropInt(survivor, "m_usingMountedWeapon") == 1)
        {
            local use_wep = NetProps.GetPropEntity(survivor, "m_hUseEntity");
            if(use_wep != null)
            {
                local wep_class = use_wep.GetClassname();
                if(classes.find(wep_class) != null)
                {
                    DoEntFire("!self", "Use", "", 0.0, survivor, use_wep);
                }
            }
        }
    }
}
// idk why i keep using this instead of the wrapper.
__CollectEventCallbacks(Interneted_ChargerCarryMinigunFix, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);