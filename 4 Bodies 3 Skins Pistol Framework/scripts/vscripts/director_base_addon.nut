if("JJJ_randompistols_run_once" in getroottable())
{
	delete ::JJJ_randompistols_run_once;
	::JJJ_randompistols_run_once2 <- 0;
}
else if("JJJ_randompistols_run_once2" in getroottable())
{
	delete ::JJJ_randompistols_run_once2;
	// From this part it will fire the second execution of director_base_addon
	if(Director.IsSessionStartMap())
	{
		SaveTable("JJJ_randompistols_original", {});
		SaveTable("JJJ_randompistols", {});
	}
}
IncludeScript("JJJ_randompistols", getroottable());

/**
 * MAP
 */
IncludeScript("JJJ_randompistols_map", getroottable());

local gamemode = Director.GetGameModeBase();
if(!("JJJ_randompistols_lost" in getroottable()))
{
	::JJJ_randompistols_lost <- 0;
}