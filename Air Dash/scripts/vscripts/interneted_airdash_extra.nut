if(Interneted_AirDash.Settings.dashLimit != 0 && Interneted_AirDash.Settings.maxDashPerChapter != 0)
{
    if("NesciusButtonBinder" in getroottable()              // Nescius' button binder base is installed.
    && Interneted_AirDash.Settings.useNesciusButtonBinder)  // useNesciusButtonBinder is true.
    {
        // * Replace, add, and delete functions from the scope.

        // Insert supporting variables inside the survivor script scope.
        function Interneted_AirDash::ValidateSurvivor(survivor)
        {
            // [0       , 1         , 2   ]
            // [dashLeft, dashAmount, time]
            local steamid = survivor.GetNetworkIDString();
            if(!(steamid in SteamUsers))
            { SteamUsers[steamid] <- [Interneted_AirDash.Settings.dashLimit, Interneted_AirDash.Settings.maxDashPerChapter, (RAND_MAX * -1).tofloat()]; return true; }
            return true;
        }

        // Restore survivor's dashLeft.
        function Interneted_AirDash::OnGameEvent_player_jump(params)
        {
            if(!("userid" in params)) { return; }
            local survivor = GetPlayerFromUserID(params.userid);
            if(survivor == null) { return; }
            if(!survivor.IsValid()) { return; }
            if(survivor.GetZombieType() != 9 || IsPlayerABot(survivor)) { return; }

            if(ValidateSurvivor(survivor))
            {
                SteamUsers[survivor.GetNetworkIDString()][0] = Settings.dashLimit;
            }
        }

        // Delete player_jump_apex, IsJumping().
        delete Interneted_AirDash["OnGameEvent_player_jump_apex"];
        delete Interneted_AirDash["IsJumping"];

        // Execute this with Nescius Button Binder, dash.
        // Apparently all functions fired inside the function starts from root table, very cool bruh.
        function Interneted_AirDash::Dash(survivor)
        {
			if(survivor == null) { return; }
			if(!survivor.IsValid()) { return; }
            if(survivor.GetZombieType() == 9 && !IsPlayerABot(survivor) &&
            !survivor.IsIncapacitated() && !survivor.IsDying() && !survivor.IsDead())
            {
                if(Interneted_AirDash.ValidateSurvivor(survivor))
                {
                    local steamarray = Interneted_AirDash.SteamUsers[survivor.GetNetworkIDString()];
                    if(NetProps.GetPropEntity(survivor, "m_hGroundEntity") == null)
                    {
                        if(steamarray[0] != 0 // Still has dashes,
                           && steamarray[1] != 0 // Still has max dashes,
                           && Time() - steamarray[2] > Interneted_AirDash.Settings.cooldown // cooldown has passed.
                           && survivor.GetHealth() + survivor.GetHealthBuffer() >= Interneted_AirDash.Settings.minHealth) // has enough health.
                        {
                            // * GO GO GO
							local velocity = survivor.EyeAngles().Forward() * Interneted_AirDash.Settings.impulseMultiplier; // bruh moment.
							survivor.SetVelocity(Vector(velocity.x, velocity.y, velocity.z)); // DASH
							steamarray[0] -= 1; // dashLeft.
							if(Interneted_AirDash.Settings.maxDashPerChapter > 0)
							{ steamarray[1] -= 1; } // dashAmount.
                            steamarray[2] = Time() // time.
                        }
                    }
                    else
                    {
                        steamarray[0] = Interneted_AirDash.Settings.dashLimit;
                        if(Interneted_AirDash.Settings.resetCooldownOnGround)
                        { steamarray[2] = (RAND_MAX * -1).tofloat(); }
                    }
                }
			}

        }

        // Replace this thinker function.
        function Interneted_AirDash::AirDash(survivor)
        {
            if(ValidateSurvivor(survivor))
            {   // Restore when touching the ground.
                if(NetProps.GetPropEntity(survivor, "m_hGroundEntity") != null)
                {
                    local steamarray = SteamUsers[survivor.GetNetworkIDString()];
                    steamarray[0] = Interneted_AirDash.Settings.dashLimit;
                    if(Interneted_AirDash.Settings.resetCooldownOnGround)
                    { steamarray[2] = (RAND_MAX * -1).tofloat(); }
                }
            }
        }

        // * Registering
        // NesciusButtonBinder.RegisterCommand("somecommand", myfunction).
        // bind g "setinfo nescmd somecommand; taunt; nescmd 0"
        g_rr.NesciusButtonBinder.RegisterCommand("interneted_airdash", Interneted_AirDash.Dash);
    }
    // Think and register game events.
    Interneted_AirDash.ThinkerFunction();
    __CollectEventCallbacks(Interneted_AirDash, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
}