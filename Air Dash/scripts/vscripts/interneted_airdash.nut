printl("================================");
printl("Executing Air Dash by Interneted");
printl("================================");

if(!("Interneted_FastestThinkFunctions" in getroottable()))
{
    Interneted_FastestThinkFunctions <- {};
}

Interneted_AirDash <-
{
    Settings =
    {
        minHealth = 0.0,
        cooldown = 0.0,
        dashLimit = 2,
        resetCooldownOnGround = false,
        useNesciusButtonBinder = false,
        impulseMultiplier = 600,
        maxDashPerChapter = -1,
    }

    // [0      , 1        , 2       , 3         , 4   ]
    // [jumping, isHolding, dashLeft, dashAmount, time]
    SteamUsers = {}

    // Brand new ParseConfigFile to fix the encoding bug hopefully.
    function ParseConfigFile()
	{
		local tData;
		local function SerializeSettings()
		{
			local sData = "{\n";
			foreach (key, val in Settings)
			{
                sData = sData + "\t" + key + " = " + val + "\n";
			}
            sData = sData + "} " // Add an extra space to fix the encoding bug after multiple tests.
			StringToFile("interneted_airdash/settings.cfg", sData);
		}

		if(tData = FileToString("interneted_airdash/settings.cfg"))
		{
			try
            {
				tData = compilestring("return " + tData)();
				local doSerialize = false;
                // Take the user's input and update the Settings table.
				foreach (key, val in Settings)
				{
					if (key in tData)
					{
                        local userType = typeof(tData[key]);
                        local defType = typeof(Settings[key]);
                        if(defType == "integer")
                        {
                            if(userType == "float") { Settings[key] = tData[key].tointeger(); doSerialize = true; }
                            else if(userType != "integer") { doSerialize = true; }
                            else { Settings[key] = tData[key]; }
                        }
                        else if(defType == "bool")
                        {
                            if(userType != "bool") { doSerialize = true; }
                            else { Settings[key] = tData[key]; }
                        }
                        else if(defType == "float")
                        {
                            if(userType == "integer" || userType == "float")
                            { Settings[key] = tData[key].tofloat(); }
                            else { doSerialize = true; }
                        }
					}
					else if (!doSerialize) { doSerialize = true; }
				}
                // Remove additional keys.
                foreach(key, val in tData)
                {
                    if(!(key in Settings)) { doSerialize = true; break; }
                }
				if(doSerialize) { SerializeSettings(); }
			}
			catch (error) { SerializeSettings(); } // Error in the user's input.
		} else { SerializeSettings(); } // No file can be found.
	}

    // TODO ==========================================================================
    // Add to SteamUsers
    function ValidateSurvivor(survivor)
    {
        local steamid = survivor.GetNetworkIDString();
        if(!(steamid in SteamUsers))
        { SteamUsers[steamid] <- [false, false, Settings.dashLimit, Settings.maxDashPerChapter, (RAND_MAX * -1).tofloat()]; return true; }
        return true;
    }

    // Set the survivor's isHolding to true when jumping to make sure they doesn't dash immediately.
    function OnGameEvent_player_jump(params)
    {
        if(!("userid" in params)) { return; }
        local survivor = GetPlayerFromUserID(params.userid);
        if(survivor == null) { return; }
        if(!survivor.IsValid()) { return; }
        if(survivor.GetZombieType() != 9 || IsPlayerABot(survivor)) { return; }

        if(ValidateSurvivor(survivor))
        {
            local steamarray = SteamUsers[survivor.GetNetworkIDString()];
            steamarray[0] = true; // jumping.
            steamarray[1] = true; // isHolding.
            steamarray[2] = Settings.dashLimit // dashLeft.
        }
    }

    // Set the survivor's isHolding to true when dropping from cliffs without jumping to make sure they doesn't dash immediately.
    function OnGameEvent_player_jump_apex(params)
    {
        if(!("userid" in params)) { return; }
        local survivor = GetPlayerFromUserID(params.userid);
        if(survivor == null) { return; }
        if(!survivor.IsValid()) { return; }
        if(survivor.GetZombieType() != 9 || IsPlayerABot(survivor)) { return; }

        if(ValidateSurvivor(survivor))
        {
            local steamarray = SteamUsers[survivor.GetNetworkIDString()];
            if(!steamarray[0] && IsJumping(survivor))
            {
                steamarray[0] = true; // jumping.
                steamarray[1] = true; // isHolding.
            }
        }
    }

    function IsJumping(survivor) // Walk
    {
        local buttons = NetProps.GetPropInt(survivor, "m_afButtonPressed");
        return (survivor.GetButtonMask() & (1 << 17)) > 0 || buttons == (buttons | (1 << 17));
    }

    function AirDash(survivor)
    {
        if(ValidateSurvivor(survivor))
        {
            local steamarray = SteamUsers[survivor.GetNetworkIDString()];
            if(NetProps.GetPropEntity(survivor, "m_hGroundEntity") == null) // In the air.
            {
                if(!IsJumping(survivor)) { steamarray[1] = false; }
                if(!steamarray[1]              // isHolding is false,
                    && IsJumping(survivor)     // the survivor is pressing walk,
                    && steamarray[2] != 0       // still has dashes,
                    && steamarray[3] != 0      // still has maxdashes,
                    && Time() - steamarray[4] > Settings.cooldown // cooldown has passed,
                    && survivor.GetHealth() + survivor.GetHealthBuffer() >= Settings.minHealth) // has enough health.
                {   // * GO GO GO
					local velocity = survivor.EyeAngles().Forward() * Settings.impulseMultiplier;
					survivor.SetVelocity(Vector(velocity.x, velocity.y, velocity.z)); // DASH

                    steamarray[1] = true; // isHolding.
                    steamarray[2] -= 1;   // dashLeft.
                    steamarray[0] = true; // jumping.
                    steamarray[3] -= 1;   // dashAmount.
                    steamarray[4] = Time() // time.
                }
            }
            else // Not in the air.
            {
                if(IsJumping(survivor)) { steamarray[1] = true; }
                steamarray[2] = Settings.dashLimit; // dashLeft.
                steamarray[0] = false;              // jumping.
                if(Settings.resetCooldownOnGround)
                { steamarray[4] = (RAND_MAX * -1).tofloat(); }
            }
        }
    }

    function AfterDash(steamarray)
    {
        steamarray[1] = true; // isHolding.
        steamarray[2] -= 1;   // dashLeft.
        steamarray[0] = true; // jumping.
        steamarray[3] -= 1;   // dashAmount.
        steamarray[4] = Time() // time.
    }

    // THINK!
    function ThinkerFunction()
    {
        function Interneted_FastestThinkFunctions::AirDash()
        {
            for (local survivor; survivor = Entities.FindByClassname(survivor, "player");)
            {
                if(survivor.IsValid())
                {
                    if(survivor.GetZombieType() == 9 && !IsPlayerABot(survivor) &&
                    !survivor.IsIncapacitated() && !survivor.IsDying() && !survivor.IsDead())
                    {
                        // Double check using m_afButtonPressed and GetButtonMask() for safety.
                        // Still sucks that the game is limited to 30 ticks without sourcemod.
                        Interneted_AirDash.AirDash(survivor);
                    }
                }
            }
        }

        if(Entities.FindByName(null, "interneted_fastestthink")) { return; }

        local interneted_fastestthink = SpawnEntityFromTable("info_target", {targetname = "interneted_fastestthink"});
        if(interneted_fastestthink.ValidateScriptScope())
        {
            interneted_fastestthink.GetScriptScope()["FastestThink"] <- function()
            {
                foreach(func in Interneted_FastestThinkFunctions) { func(); }
                return 0.01;
            }
            AddThinkToEnt(interneted_fastestthink, "FastestThink");
        }
    }
}

Interneted_AirDash.ParseConfigFile();

if(Interneted_AirDash.Settings.maxDashPerChapter < 0)
{
    function Interneted_AirDash::AfterDash(steamarray)
    {
        steamarray[1] = true; // isHolding.
        steamarray[2] -= 1;   // dashLeft.
        steamarray[0] = true; // jumping.
        steamarray[4] = Time() // time.
    }
}

// For Nescius.
const GOTG_IS_MID = "true"; // Facts, deal with it.
// SQUIRREL DOESN'T ALLOW BOOLEAN VALUE AS CONSTANT. ;.;