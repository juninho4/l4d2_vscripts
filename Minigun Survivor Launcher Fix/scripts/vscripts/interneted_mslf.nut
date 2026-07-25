printl("=====================================================");
printl("Executing Minigun Survivor Launcher Fix by Interneted");
printl("=====================================================");

if(!("Interneted_FastestThinkFunctions" in getroottable()))
{
    Interneted_FastestThinkFunctions <- {};
}

Interneted_MSLF <-
{
    // mounted_gun_start only fires for l4d2 minigun...
    function OnGameEvent_mounted_gun_start(params)
    {
        local survivor = GetPlayerFromUserID(params.userid);
        if(survivor == null) { return; }
        if(!survivor.IsValid()) { return; }
        if(survivor.IsSurvivor() && survivor.GetZombieType() == 9) { return; }
        if(survivor.ValidateScriptScope())
        {
            survivor.GetScriptScope().interneted_mslf <- null;
        }
    }

    function Thinker()
    {
        function Interneted_FastestThinkFunctions::MinigunLauncherFix()
        {
            for (local survivor; survivor = Entities.FindByClassname(survivor, "player"); )
            {
                if(!survivor.IsValid()) { continue; }
                if(!survivor.IsSurvivor()) { continue; }
                if(!survivor.ValidateScriptScope()) { continue; }
                local scope = survivor.GetScriptScope();
                local mounted = NetProps.GetPropInt(survivor, "m_usingMountedWeapon");
                if(!("interneted_mslf" in scope))
                {
                    if(mounted == 1)
                    { scope.interneted_mslf <- null; }
                }
                else if(mounted != 1)
                {
                    if(!survivor.IsImmobilized() && !survivor.IsDominatedBySpecialInfected() && !survivor.IsStaggering())
                    { survivor.SetVelocity(Vector(0, 0, 0)); } // Ah, yes.
                    delete scope.interneted_mslf;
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

    // ! when a tank punches the survivor, IsImmobilized() doesn't return true immediately from the think function for some reason.
    function OnGameEvent_player_hurt(params)
    {
        if(!("userid" in params && "weapon" in params)) { return; }
        if(params.weapon != "tank_claw") { return; }
        local survivor = GetPlayerFromUserID(params.userid);
        if(survivor == null) { return; }; if(!survivor.IsValid()) { return; }
        if(!(survivor.IsSurvivor())) { return; }
        if(survivor.ValidateScriptScope())
        {
            local scope = survivor.GetScriptScope();
            if("interneted_mslf" in scope)
            { delete scope.interneted_mslf; }
        }
    }

    // ! same goes for charger impact.
    function OnGameEvent_charger_impact(params)
    {
        if(!("victim" in params)) { return; }
        local survivor = GetPlayerFromUserID(params.victim);
        if(survivor == null) { return; }; if(!survivor.IsValid()) { return; }
        if(!(survivor.IsSurvivor())) { return; }
        if(survivor.ValidateScriptScope())
        {
            local scope = survivor.GetScriptScope();
            if("interneted_mslf" in scope)
            { delete scope.interneted_mslf; }
        }
    }
}

::Interneted_MSLF.Thinker();

__CollectEventCallbacks(Interneted_MSLF, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);