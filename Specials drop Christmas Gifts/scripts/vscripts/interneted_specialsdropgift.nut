printl("=====================================================");
printl("Executing Specials drop Christmas Gifts by Interneted");
printl("=====================================================");

if(!IsSoundPrecached("ui/gift_pickup.wav")) { PrecacheSound("ui/gift_pickup.wav"); }

// Killing all gifts drop by this script upon map restart.
for (local gift; gift = Entities.FindByClassname(gift, "holiday_gift");)
{
    if(gift.IsValid())
    {
        if(gift.ValidateScriptScope())
        {
            if("interneted_specialsdropgift" in gift.GetScriptScope()){ gift.Kill(); }
        }
    }
}

Interneted_SpecialsDropGifts <-
{
    last_drop = -1.0 / 0.0, // squirrel is epic.

    items = ["adrenaline", "defibrillator", "molotov", "pain_pills", "pipe_bomb", "vomitjar", "upgradepack_explosive", "upgradepack_incendiary", "first_aid_kit"],

	Settings =
    {
        dropCooldown = 16.0,
        dropChance = 30.0,
        glowType = 0,
        glowR = 60,
        glowG = 0,
        glowB = 255,
        glowFlashing = 0,
        glowMinRange = 0,
        glowMaxRange = 0,
    }

	function ParseConfigFile()
	{
		local tData;
		local function Clamp(n, min, max) { return n <= min ? min : (n >= max ? max : n); }

        // thanks tomaz.
        local key_order = ["dropCooldown", "dropChance", "glowType", "glowR", "glowG", "glowB", "glowFlashing", "glowMinRange", "glowMaxRange"];
		local function SerializeSettings()
		{
            local sData = "{";
			foreach (i, val in key_order)
			{
                if(val in Settings)
                {
                    sData = sData + "\n\t" + val + " = " + Settings[val];
                }
			}
			sData = sData + "\n}\t";
			StringToFile("interneted_specialsdropgifts/settings.cfg", sData);
		}

        // Take the user's input and update the Settings table.
		if(tData = FileToString("interneted_specialsdropgifts/settings.cfg"))
		{
			try
            {
				tData = compilestring("return " + tData)();
				local invalid = false;

				foreach (key, val in Settings)
				{
					if (key in tData)
					{
                        local type = typeof(tData[key])
                        if(type == "float" || type == "integer")
                        {
                            Settings[key] = (key != "dropCooldown") ? tData[key].tointeger() : tData[key];
                        }
                        else { invalid = true; }
					}
					else if (!invalid) { invalid = true; }
				}
				if(invalid) { SerializeSettings(); }

                Settings.dropChance = Clamp(Settings.dropChance, 0, 100);
                Settings.glowType = Clamp(Settings.glowType, 0, 3);
                Settings.glowR = Clamp(Settings.glowR, 0, 255);
                Settings.glowG = Clamp(Settings.glowG, 0, 255);
                Settings.glowB = Clamp(Settings.glowB, 0, 255);
                Settings.glowFlashing = Clamp(Settings.glowFlashing, 0, 1);
                SerializeSettings();
			}
			catch (error) { SerializeSettings(); }
		} else { SerializeSettings(); }
	}

    function SpawnGift(ori, survivor)
    {
        if(Time() - last_drop >= Settings.dropCooldown && RandomInt(1, 100) <= Settings.dropChance)
        {
            local t =
            {
                classname = "holiday_gift",
                origin = ori,
                angles = QAngle(0.0, 0.0, 0.0),
                rendercolor = RandomInt(0, 255).tostring() + " " + RandomInt(0, 255).tostring() + " " + RandomInt(0, 255).tostring(),
                spawnflags = 8448, // angel number <3
            }
            local gift = g_ModeScript.CreateSingleSimpleEntityFromTable(t);
            // Glow
            if(Settings.glowType != 0)
            {
                NetProps.SetPropInt(gift, "m_Glow.m_iGlowType", Settings.glowType);
                NetProps.SetPropInt(gift, "m_Glow.m_glowColorOverride", Settings.glowR | (Settings.glowG << 8) | (Settings.glowB << 16));
                NetProps.SetPropInt(gift, "m_Glow.m_bFlashing", Settings.glowFlashing);
                NetProps.SetPropInt(gift, "m_Glow.m_nGlowRangeMin", Settings.glowMinRange);
                NetProps.SetPropInt(gift, "m_Glow.m_nGlowRange", Settings.glowMaxRange);
            }

            if(gift.ValidateScriptScope())
            {
                gift.GetScriptScope().interneted_specialsdropgift <- survivor;
            }

            last_drop = Time();
            return gift;
        }
        return null;
    }

    // could've used player_death for dis, but whatever.
    function OnGameEvent_witch_killed(params)
    {
        if(!("userid" in params && "witchid" in params)) { return; }
        local survivor = GetPlayerFromUserID(params.userid);
        local witch = EntIndexToHScript(params.witchid);
        if(survivor == null || witch == null) { return; }
        if(!survivor.IsValid() || !witch.IsValid()) { return; }
        if(survivor.IsSurvivor() && witch.GetClassname() == "witch")
        {
            SpawnGift(witch.GetOrigin(), survivor);
        }
    }

    function OnGameEvent_player_death(params)
    {
        if(!("userid" in params && "attacker" in params && "victim_x" in params && "victim_y" in params && "victim_z" in params)) { return; }
        local survivor = GetPlayerFromUserID(params.attacker);
        local special = GetPlayerFromUserID(params.userid);
        if(survivor == null || special == null) { return; }
        if(!survivor.IsValid() || !special.IsValid()) { return; }
        if(survivor.IsSurvivor() && !special.IsSurvivor())
        {
            SpawnGift(Vector(params.victim_x, params.victim_y, params.victim_z), survivor);
        }
    }

    function OnGameEvent_player_use(params)
    {
        if(!("userid" in params && "targetid" in params)) { return; }
        local survivor = GetPlayerFromUserID(params.userid);
        local gift = EntIndexToHScript(params.targetid);
        if(survivor == null || gift == null) { return; }
        if(!survivor.IsValid() || !gift.IsValid()) { return; }
        if(survivor.IsSurvivor() && gift.GetClassname() == "holiday_gift")
        {
            if(gift.ValidateScriptScope())
            {
                if("interneted_specialsdropgift" in gift.GetScriptScope())
                {
                    // local t =
                    // {
                        // origin = gift.GetOrigin() + Vector(0.0, 0.0, 10.0),
                        // angles = Vector(0.0, 0.0, 90.0),
                        // ammo = 999999,
                        // count = 1,
                        // spawnflags = 1,
                    // }
                    // SpawnEntityFromTable("weapon_" + items[RandomInt(0, items.len() - 1)] + "_spawn", t);
                    SpawnEntityFromTable("weapon_" + items[RandomInt(0, items.len() - 1)], { origin = gift.GetOrigin() + Vector(0.0, 0.0, 10.0), angles = gift.GetAngles() });
                    EmitSoundOn("ui/gift_pickup.wav", gift);
                }
            }
            gift.Kill();
        }
    }
}

::Interneted_SpecialsDropGifts.ParseConfigFile();
// juninho, you stoopid, just use the wrapper function, idot.
__CollectEventCallbacks(::Interneted_SpecialsDropGifts, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);