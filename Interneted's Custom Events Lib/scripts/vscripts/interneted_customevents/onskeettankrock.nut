/**
 * parameters = {
 * survivorid = short,
 * rockidx = short,
 * extra = params
 * }
 */
if(!("ICEL_OnSkeetTankRock" in getroottable()))
{
    ::ICEL_OnSkeetTankRock <- {}
}

/**
 * I wasn't going to do this, but apparently OnGameEvent_tank_rock_killed
 * can be triggered multiple times when hitting the rock sometimes.
 * Most notably with shotguns and melees.
 */

::ICEL_OnSkeetTankRock_main <-
{
    function OnGameEvent_tank_rock_killed(params)
    {
        if(!("userid" in params)) { return; }

        local survivor = GetPlayerFromUserID(params.userid);
        if(survivor == null) { return; }
        if(!survivor.IsValid()) { return; }
        if(!survivor.IsSurvivor() || survivor.GetZombieType() != 9) { return; }

        // Rocks that has been destroyed has health below 0.
        for(local rock; rock = Entities.FindByClassname(rock, "tank_rock");)
        {
            if(!rock.IsValid()) { continue; }
            if(rock.ValidateScriptScope())
            {
                local scope = rock.GetScriptScope();
                if(!("icel_ostr_skeeted" in scope))
                {
                    if(rock.GetHealth() < 0)
                    {
                        scope.icel_ostr_skeeted <- true;
                        /**
                         * @main
                         */
                        local parameters =
                        {
                            survivorid = params.userid,
                            rockidx = rock.GetEntityIndex(),
                        }
                        local p = clone params;
                        p.event <- "tank_rock_killed";
                        foreach(func in ::ICEL_OnSkeetTankRock) { func(parameters, p); }
                    }
                }
            }
        }
    }
}

__CollectEventCallbacks(::ICEL_OnSkeetTankRock_main, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);