printl("========================================================");
printl("Executing Give N Take - Interneted Version by Interneted");
printl("========================================================");

if(!("Interneted_FastestThinkFunctions" in getroottable()))
{
    Interneted_FastestThinkFunctions <- {};
}

// VALVE, MAKE ENTITIES FIRE INPUTS IN VSCRIPT INSTANTLY PLEASE.
Interneted_GNT2_cfg <-
{
    Settings =
    {
        switchToItem = false,
        enablePlayerExchange = false,
        takeAndExchangeIdlePlayerItems = true,
        takeandExchangeIncapPlayerItems = false,
		alwaysWalk = false,
    }

	function ParseConfigFile()
	{
		local tData;

		local function SerializeSettings()
		{
			local sData = "{\n"
			foreach (key, val in Settings)
			{
				sData = sData + "\t" + key + " = " + val + "\n";
			}
			sData = sData + "}\t" // yeah
			StringToFile("interneted_gnt2/settings.cfg", sData)
		}

		if (tData = FileToString("interneted_gnt2/settings.cfg"))
		{
			try {
				tData = compilestring("return " + tData)();
				local hasMissingKey = false;
                local hasInvalidType = false;
				foreach (key, val in Settings)
				{
					if (key in tData)
					{
						Settings[key] = tData[key];
                        if(typeof(Settings[key]) != "bool") { Settings[key] = false; hasInvalidType = true; }
					}
					else if (!hasMissingKey)
					{ hasMissingKey = true; }
				}
				if (hasMissingKey || hasInvalidType)
				{ SerializeSettings(); }
			}
			catch (error) { SerializeSettings(); }
		}
		else { SerializeSettings(); }
	}
}

// Parse config file.
Interneted_GNT2_cfg.ParseConfigFile();

Interneted_GNT2 <-
{
    SLOT2 = ["weapon_molotov", "weapon_pipe_bomb", "weapon_vomitjar"]
    SLOT3 = ["weapon_first_aid_kit", "weapon_defibrillator", "weapon_upgradepack_explosive", "weapon_upgradepack_incendiary"]
    SLOT4 = ["weapon_pain_pills", "weapon_adrenaline"]
    QUEST = ["weapon_fireworkcrate", "weapon_gascan", "weapon_oxygentank", "weapon_propanetank", "weapon_cola_bottles", "weapon_gnome"]

    function ValidatePlayer(player)
    {
        if(player != null)
        {
            if(player.IsValid())
            { return player.IsSurvivor(); }
        }
        return false;
    }

    // Returns the survivor's active slot, null if it's a primary, secondary weapon, or other.
    function GetActiveSlot(survivor)
    {
        local player_activeitem = survivor.GetActiveWeapon();
        if(player_activeitem == null) { return null; }
        local className = player_activeitem.GetClassname();
        if(SLOT2.find(className) != null) { return 2; }
        else if(SLOT3.find(className) != null) { return 3; }
        else if(SLOT4.find(className) != null) { return 4; }
        return null;
    }

    // Return the survivor's weapon from slot.
    function GetWeaponFromSlot(player, slotInt)
    {
        local invTable = {}; GetInvTable(player, invTable);
        local slot = "slot" + slotInt.tostring();
        if(slot in invTable) { return invTable[slot]; }
        return null;
    }

    // Returns true if the survivor is holding the walking bind.
    function IsWalking(survivor)
    { return (survivor.GetButtonMask() & (1 << 17)) > 0; }

    // Take the bot's items.
    function TakeBotItem(taker, bot) // bot no longer a bot, yeah, it's confusing.
    {
        if(!IsPlayerABot(bot)) // Is player
        {
            if(Interneted_GNT2_cfg.Settings.takeandExchangeIncapPlayerItems) // def: false.
            { if(!bot.IsIncapacitated()) { return; } } else { return; }
        }
        else // Is bot
        {
            if(!Interneted_GNT2_cfg.Settings.takeAndExchangeIdlePlayerItems) // def: true.
            { if(NetProps.GetPropInt(bot, "m_humanSpectatorUserID") > 0 && NetProps.GetPropInt(bot, "m_humanSpectatorEntIndex") > 0) { return; } }
        }

        bot.SetContextNum("speaking", 1.0, 0.4); bot.SetContextNum("PickedUpItem", 1.0, 0.4);
		taker.SetContextNum("speaking", 1.0, 0.4);taker.SetContextNum("PickedUpItem", 1.0, 0.4);

        local takerInv = {}; GetInvTable(taker, takerInv);
        local botInv = {}; GetInvTable(bot, botInv);
        local executed = false;
        foreach(botSlot, botWeapon in botInv)
        {
            if(botSlot != "slot0" && botSlot != "slot1" && botSlot != "slot5" && botSlot != "Held" && !(botSlot in takerInv))
            {
                // Fix throw dupe.
                local botItem = botWeapon.GetClassname();
                if(SLOT2.find(botItem) != null)
                { if(NetProps.GetPropInt(botWeapon, "m_bRedraw") > 0) { continue; } }

                executed = true; ToggleBlockUse(true);
                // Fix received temporary health lines triggered.
                if(SLOT4.find(botItem) != null)
                { NetProps.SetPropEntity(botWeapon, "m_hOwner", null); }
                // I am not gonna apply the insta-shove fix here, since it is extremely rare to drop an item while shoving using that item
                // in the process of taking. And it's not gonna affect much anyway.
                bot.DropItem(botItem);
                try { DoEntFire("!self", "Use", "", 0.0, taker, botWeapon); }
                catch(err) { DoEntFire("!self", "RunScriptCode", "Interneted_GNT2.ToggleBlockUse(false);", 0.0, null, Entities.First()); }
            }
        }
        if(executed) { DoEntFire("!self", "RunScriptCode", "Interneted_GNT2.ToggleBlockUse(false);", 0.0, null, Entities.First()); }
    }

    // Take incap surv item.
    function OnGameEvent_revive_begin(params)
    {
        if(!("userid" in params && "subject" in params)) { return; }

        if(blocked) { return; }
        local taker = GetPlayerFromUserID(params.userid);
        local bot = GetPlayerFromUserID(params.subject);

        if(!ValidatePlayer(taker) || !ValidatePlayer(bot)) { return; }

        if(IsWalking(taker)) // Next function will be checking if you can take items from incap players.
        { if(!IsPlayerABot(taker)) { TakeBotItem(taker, bot); } }
    }

    // Take surv item.
    function OnGameEvent_player_shoved(params)
    {
        if(!("userid" in params && "attacker" in params)) { return; }

        if(blocked) { return; }
        local taker = GetPlayerFromUserID(params.attacker);
        local bot = GetPlayerFromUserID(params.userid);

        if(!ValidatePlayer(taker) || !ValidatePlayer(bot)) { return; }

        if(IsWalking(taker))
        { if(!IsPlayerABot(taker) && IsPlayerABot(bot)) { TakeBotItem(taker, bot); } }
    }

    // heal_begin - Run GiveNTake2_main.
    function OnGameEvent_heal_begin(params)
    {
        if(!("userid" in params && "subject" in params)) { return; }

        if(blocked) { return; }
        local giver = GetPlayerFromUserID(params.userid);
        local taker = GetPlayerFromUserID(params.subject);

        if(!ValidatePlayer(giver) || !ValidatePlayer(taker)) { return; }
        local medkit = giver.GetActiveWeapon();
        GiveNTake2_main(giver, taker, true);
    }

    // Sound and responses func.
    function SpeakResponseAndEmitSound(giver, taker)
    {
        DoEntFire("!self", "SpeakResponseConcept", "PlayerAlertGiveItem", 0.0, null, giver);
        if(!taker.IsIncapacitated() && !taker.IsDominatedBySpecialInfected() && !taker.IsStaggering() && !taker.IsHangingFromLedge())
        { DoEntFire("!self", "SpeakResponseConcept", "PlayerGivenItem", 0.0, null, taker); } // 1.8 for PlayerThanks
        EmitSoundOnClient("Hint.BigReward", giver); EmitSoundOnClient("Hint.LittleReward", taker);

        for(local survivors; survivors = Entities.FindByClassname(survivors, "player");)
        {
            if(ValidatePlayer(survivors))
            {
                if(survivors != giver && survivors != taker) { EmitSoundOnClient("Hint.LittleReward", survivors); }
            }
        }
    }

    blocked = false,
    // I wasn't going to do dis if DoEntFire fires instantly.
    // Enable or disable the +use button
    function ToggleBlockUse(toggle)
    {
        // * This function now does nothing as of /2025
        /*
        blocked = toggle;
        for(local survivor; survivor = Entities.FindByClassname(survivor, "player");)
        {
            if(ValidatePlayer(survivor))
            {
                local buttons = NetProps.GetPropInt(survivor, "m_afButtonDisabled");
                NetProps.SetPropInt(survivor, "m_afButtonDisabled", toggle ? (buttons | 32) : (buttons & ~32));
            }
        }
        */
    }

    // So..., when you shove with an item and immediately drop the item, picking the item again and switching causes you to insta-shove.
    // ok.
    // I spend weeks trying to fix this single issue. ;.;
    function InstaShoveFix(surv, item)
    {
        local invTable = {}; GetInvTable(surv, invTable);
        local slot = "t";
        local weapon = null;
        foreach(s, wep in invTable)
        {
            if(wep != item && s < slot)
            {
                slot = s;
                weapon = wep;
            }
        }
        if(weapon != null)
        {
            surv.SwitchToItem(weapon.GetClassname());
            surv.SwitchToItem(item.GetClassname());
        }
    }

    // Give item func.
    function GiveTheItem(giver, taker, heal = false)
    {
        local giver_item = giver.GetActiveWeapon();
        local className = giver_item.GetClassname();

        // Fix throw dupe
        if(SLOT2.find(className) != null)
        { if(NetProps.GetPropInt(giver_item, "m_bRedraw") > 0) { return; } }
        // Disable when performing action.
        if(SLOT3.find(className) != null && !heal)
        { if(NetProps.GetPropInt(giver_item, "m_bPerformingAction") > 0) { return; } }

        try // Who knows the entities is killed from another script in the middle of DoEntFire, right?
        {
            ToggleBlockUse(true);
            giver.SetContextNum("speaking", 1.0, 0.04); giver.SetContextNum("PickedUpItem", 1.0, 0.04);
		    taker.SetContextNum("speaking", 1.0, 0.04); taker.SetContextNum("PickedUpItem", 1.0, 0.04);
            // Fix received temporary health lines triggered.
            if(SLOT4.find(className) != null)
            { NetProps.SetPropEntity(giver_item, "m_hOwner", null); }
            // Fix insta-shove when switching to the received item.
            InstaShoveFix(giver, giver_item);
            giver.DropItem(className); // ***
            // Fix insta-shove with temporary health items.
            local active = giver.GetActiveWeapon(); if(active != null)
            { NetProps.SetPropInt(active, "m_releasedAltFireButton", 0); }

            DoEntFire("!self", "Use", "", 0.0, taker, giver_item); // ***

            if(Interneted_GNT2_cfg.Settings.switchToItem)
            {
                local weapon = taker.GetActiveWeapon();
                if(weapon != null)
                {
                    weapon = weapon.GetClassname();
                    if(QUEST.find(weapon) == null)
                    { DoEntFire("!self", "RunScriptCode", "self.SwitchToItem(\"" + className + "\");", 0.0, null, taker); }
                }
                // else
                // taker.DropItem(weapon);
                // taker.SwitchToItem(giver_item.GetClassname());
            }
            SpeakResponseAndEmitSound(giver, taker);
            DoEntFire("!self", "RunScriptCode", "Interneted_GNT2.ToggleBlockUse(false);", 0.0, null, Entities.First());
        }
        catch(err) // entities have been killed.
        { ToggleBlockUse(false); }
    }

    // Exc item func.
    function ExchangeItems(giver, taker, heal = false)
    {
        local giver_item = giver.GetActiveWeapon(); local giver_active_slot = GetActiveSlot(giver);
        local taker_item = GetWeaponFromSlot(taker, giver_active_slot);
        local giver_class = giver_item.GetClassname();
        local taker_class = taker_item.GetClassname();

        // Fix throw dupe
        if(SLOT2.find(giver_class) != null)
        {
            if(NetProps.GetPropInt(giver_item, "m_bRedraw") > 0) { return; }
            if(NetProps.GetPropInt(taker_item, "m_bRedraw") > 0) { return; }
        }
        // Disable when performing action.
        if(SLOT3.find(giver_class) != null && !heal)
        { if(NetProps.GetPropInt(giver_item, "m_bPerformingAction") > 0) { return; } }

        try // Who knows the entities is killed from another script in the middle of DoEntFire, right?
        {
            ToggleBlockUse(true);
            giver.SetContextNum("speaking", 1.0, 0.04); giver.SetContextNum("PickedUpItem", 1.0, 0.04);
		    taker.SetContextNum("speaking", 1.0, 0.04); taker.SetContextNum("PickedUpItem", 1.0, 0.04);
            // Fix received temporary health lines triggered.
            if(SLOT4.find(taker_class) != null)
            {
                NetProps.SetPropEntity(giver_item, "m_hOwner", null);
                NetProps.SetPropEntity(taker_item, "m_hOwner", null);
            }
            // Fix insta-shove when switching to the received item.
            InstaShoveFix(giver, giver_item);
            giver.DropItem(giver_class); taker.DropItem(taker_class); // ***
            // Fix insta-shove with temporary health items.
            local active = giver.GetActiveWeapon(); if(active != null)
            { NetProps.SetPropInt(active, "m_releasedAltFireButton", 0); }

            DoEntFire("!self", "Use", "", 0.0, giver, taker_item); DoEntFire("!self", "Use", "", 0.0, taker, giver_item); // ***

            if(Interneted_GNT2_cfg.Settings.switchToItem)
            {
                local weapon = taker.GetActiveWeapon();
                if(weapon != null)
                {
                    weapon = weapon.GetClassname();
                    if(QUEST.find(weapon) == null)
                    { DoEntFire("!self", "RunScriptCode", "self.SwitchToItem(\"" + giver_class + "\");", 0.0, null, taker); }
                }
                // else
                // taker.DropItem(weapon);
                // taker.SwitchToItem(giver_item.GetClassname());
            }
            SpeakResponseAndEmitSound(giver, taker);
            DoEntFire("!self", "RunScriptCode", "Interneted_GNT2.ToggleBlockUse(false);", 0.0, null, Entities.First());
        }
        catch(err) // entities have been killed.
        { ToggleBlockUse(false); }
    }

    function GiveNTake2_main(giver, taker, heal = false)
    {
        if(IsPlayerABot(giver)) { return; } // A bot.
		if(Interneted_GNT2_cfg.Settings.alwaysWalk && !IsWalking(giver)) { return; } // alwaysWalk

        local weapon = giver.GetActiveWeapon().GetClassname(); // Holding quest items, return.
        if(QUEST.find(weapon) != null) { return; }

        if(NetProps.GetPropInt(giver, "m_usingMountedWeapon") == 1) { return; } // On a mounted gun.
        if(GetActiveSlot(giver) == null) { return; } // Is holding primary or secondary weapons, holding nothing has been checked.

        // Fix throw dupe.
        if(SLOT2.find(weapon) != null)
        { if(NetProps.GetPropInt(giver.GetActiveWeapon(), "m_bRedraw") > 0) { return; } }
        else if(weapon == "weapon_first_aid_kit") { if(!IsWalking(giver)) { return; } } // Medkit and must walk.

        // * FIRE
        local takerWeaponFromSlot = GetWeaponFromSlot(taker, GetActiveSlot(giver));
        if(takerWeaponFromSlot == null) // * Give
        { GiveTheItem(giver, taker, heal); }
        else if(weapon != takerWeaponFromSlot.GetClassname()) // Exchange, not the same item.
        {
            if(!Interneted_GNT2_cfg.Settings.enablePlayerExchange) // cannot exchange with players.
            {
                if(!IsPlayerABot(taker)) // Is player
                {
                    if(Interneted_GNT2_cfg.Settings.takeandExchangeIncapPlayerItems) // def: false.
                    { if(!taker.IsIncapacitated()) { return; } } else { return; }
                }
                else // Is bot
                {
                    if(!Interneted_GNT2_cfg.Settings.takeAndExchangeIdlePlayerItems) // def: true.
                    { if(NetProps.GetPropInt(taker, "m_humanSpectatorUserID") > 0 && NetProps.GetPropInt(taker, "m_humanSpectatorEntIndex") > 0) { return; } }
                }
                ExchangeItems(giver, taker, heal); // * Exchange
            }
            else if(!IsPlayerABot(taker)) // It's a player, then more checks, assuming the setting is enabled.
            {
                if(taker.IsIncapacitated() || taker.IsDominatedBySpecialInfected() || taker.IsHangingFromLedge() || taker.IsGettingUp()) { return; }

                if(GetActiveSlot(giver) == GetActiveSlot(taker)) // On the same slot, but different items (has been checked).
                {
                    if(takerWeaponFromSlot.GetClassname() == "weapon_first_aid_kit") // taker holding medkit and must walk.
                    { if(!IsWalking(taker)) { return; } }
                    else if(SLOT2.find(takerWeaponFromSlot.GetClassname()) != null) // Fix throw dupe.
                    { if(NetProps.GetPropInt(takerWeaponFromSlot, "m_bRedraw") > 0) { return; } }

                    local giver2 = GetFocusedEntity(taker, 255);
                    if(giver2 == giver && (NetProps.GetPropInt(taker, "m_Local.m_nOldButtons") & 2048) > 0) // Make sure taker is facing the giver and shoving.
                    {
						if(Interneted_GNT2_cfg.Settings.alwaysWalk && !IsWalking(taker)) { return; } // alwaysWalk
						ExchangeItems(giver, taker, heal); // * Exchange
					}
                }
            }
        }
    }

    // THINK!
    function ThinkerFunction()
    {
        function Interneted_FastestThinkFunctions::GiveNTake2()
        {
            for(local survivors; survivors = Entities.FindByClassname(survivors, "player");)
            {
                if(survivors.IsValid())
                {
                    if(survivors.GetZombieType() == 9)
                    {
                        if(!survivors.IsDying() && !survivors.IsDead() && !survivors.IsDominatedBySpecialInfected() && !survivors.IsGettingUp()
                            && survivors.GetActiveWeapon() != null) // not holding any weapon, like getting up, or immobilized.
                        { Interneted_GNT2.GiveNTake2(survivors); }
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

    // Get the focused entity, will only return a survivor, otherwise null.
	function GetFocusedEntity(survivor, distance)
    {
		if(survivor.IsValid())
        {
			if (!("EyeAngles" in survivor)) return null;

			local startPt = survivor.EyePosition();
			local endPt = startPt + survivor.EyeAngles().Forward().Scale(distance); // distance param here!

			local m_trace = { start = startPt, end = endPt, ignore = survivor, mask = 33579137 };
			TraceLine(m_trace);

			if (!m_trace.hit || m_trace.enthit == null || m_trace.enthit == survivor) return null;

			if (m_trace.enthit.GetClassname() == "worldspawn" || !m_trace.enthit.IsValid()) return null;

            if(m_trace.enthit.GetClassname() == "player") { return m_trace.enthit; }
            else { return null; }
		} else { return null; }
	}

    // Function for THINK!
    function GiveNTake2(survivor)
    {
        if(blocked) { return; }
        // Give and exchange.
        // Goodbye GetButtonMask() and m_afButtonPressed, I began to suspect that GetButtonMask() is just a wrapper for m_nButtons.
        if((NetProps.GetPropInt(survivor, "m_Local.m_nOldButtons") & 2048) > 0)
        {
            local giver = survivor;
            local taker = GetFocusedEntity(survivor, 255);

            if(ValidatePlayer(taker))
            {
                if(!taker.IsDying() && !taker.IsDead())
                { GiveNTake2_main(giver, taker); }
            }
        }

        if((survivor.GetButtonMask() & (1 << 11)) > 0 && IsWalking(survivor))
        {
            local taker = survivor;
            local bot = GetFocusedEntity(survivor, 78);
            if(!ValidatePlayer(bot)) { return; }
            if( bot.IsDying() ||
                bot.IsDead() ||
                bot.IsDominatedBySpecialInfected() ||
                bot.IsIncapacitated() ||
                bot.IsHangingFromLedge()
            ) { return; }

            if(!IsPlayerABot(bot)) { return; }

            local weapon = taker.GetActiveWeapon();
            if(weapon == null) { return; }
            weapon = weapon.GetClassname();

            if(QUEST.find(weapon) != null) { return; }
            if(NetProps.GetPropInt(taker, "m_usingMountedWeapon") == 1) { return; }

            if(bot.IsInCombat() || bot.IsImmobilized())    // Bot is in combat or immobilized.
            {
                if(GetActiveSlot(taker) == null || taker.GetActiveWeapon().GetClassname() == GetWeaponFromSlot(bot, GetActiveSlot(taker)).GetClassname())
                { TakeBotItem(taker, bot); }
            }
        }
    }
}

Interneted_GNT2.ThinkerFunction();
__CollectEventCallbacks(Interneted_GNT2, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);