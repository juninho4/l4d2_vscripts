local WORLD = ["models/w_models/weapons/w_pistol_B.mdl", "models/w_models/weapons/w_pistol_A.mdl", "models/w_models/weapons/w_pistol_A_dual.mdl"];

if(!("JJJ_randompistols_rspn" in getroottable()))
{
	local map_table = {};
	RestoreTable("JJJ_randompistols_map", map_table);

	// * hard rain
	local c4_table = {};
	local c4_maps_2 = ["c4m3_sugarmill_b", "c4m4_milltown_b", "c4m5_milltown_escape"];
	RestoreTable("JJJ_randompistols_c4", c4_table);

	// * transition
	local trans_table = {};
	RestoreTable("JJJ_randompistols_trans", trans_table);
	local landmark = null;
	while(landmark = Entities.FindByClassname(landmark, "info_landmark"))
	{
		if((landmark.GetName() + "_") in trans_table) { break; }
	}

	local function RestoringModel(pistol)
	{
		if(pistol.ValidateScriptScope())
		{
			local scope = pistol.GetScriptScope();
			local pos = pistol.GetOrigin().ToKVString();
			if(pos in map_table)
			{
				local values = map_table[pos];;

				scope.JJJ_randompistols <- ::JJJ_RandomPistols.TableToArray(values);
				if(WORLD.find(pistol.GetModelName()) != null)
				{
					local classname = pistol.GetClassname();
					local spawn = (classname == "weapon_pistol_spawn" || classname == "weapon_spawn") ? true : false;
					::JJJ_RandomPistols_Map.PreChangeModel(pistol, (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1), spawn);
				}
			}
			// pistol appearing out of nowhere after restart?
			else
			{
				local classname = pistol.GetClassname();
				::JJJ_RandomPistols_Map[classname](pistol, map_table);

				// * hard rain.
				local c4_maps_1 = ["c4m1_milltown_a", "c4m2_sugarmill_a"]
				if(c4_maps_1.find(Director.GetMapName()) != null)
				{
					if("JJJ_randompistols" in scope)
					{
						c4_table[pos] <- ::JJJ_RandomPistols.SetVariables(pistol, (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1));
					}
				}
			}
		}
	}

	local classnames = ["weapon_pistol_spawn", "weapon_spawn", "weapon_pistol"];



	foreach(j, c in classnames)
	{
		for(local pistol; pistol = Entities.FindByClassname(pistol, c);)
		{
			if(!pistol.IsValid()) { continue; }
			if(NetProps.GetPropEntity(pistol, "m_hOwner") == null)
			{
				// * hard rain
				local pos = pistol.GetOrigin();
				if(c4_maps_2.find(Director.GetMapName()) != null)
				{
					local origin = pos.ToKVString();
					// ! epic pistol at the end of c4m2
					if(origin == "-1674.093750 -13733.312500 183.093750")
					{
						origin = "-1674.093750 -13733.312500 183.343750";
					}

					if(origin in c4_table && pistol.ValidateScriptScope())
					{
						local scope = pistol.GetScriptScope();
						local values = c4_table[origin];

						scope.JJJ_randompistols <- ::JJJ_RandomPistols.TableToArray(values);
						if(WORLD.find(pistol.GetModelName()) != null)
						{
							local classname = pistol.GetClassname();
							local spawn = (classname == "weapon_pistol_spawn" || classname == "weapon_spawn") ? true : false;
							::JJJ_RandomPistols_Map.PreChangeModel(pistol, (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1), spawn);
						}
						continue;
					}
				}
				if(landmark != null)
				{
					local origin = (pos - landmark.GetOrigin()).ToKVString();
					if(origin in trans_table && pistol.ValidateScriptScope())
					{
						local scope = pistol.GetScriptScope();
						local values = trans_table[origin];

						scope.JJJ_randompistols <- ::JJJ_RandomPistols.TableToArray(values);
						if(WORLD.find(pistol.GetModelName()) != null)
						{
							local classname = pistol.GetClassname();
							local spawn = (classname == "weapon_pistol_spawn" || classname == "weapon_spawn") ? true : false;
							::JJJ_RandomPistols_Map.PreChangeModel(pistol, (NetProps.GetPropInt(pistol, "m_isDualWielding") == 1), spawn);
						}
						continue;
					}
				}
				RestoringModel(pistol);
			}
		}
	}
	SaveTable("JJJ_randompistols_map", map_table);

	// * hard rain
	SaveTable("JJJ_randompistols_c4", c4_table);

	// * transition
	SaveTable("JJJ_randompistols_trans", trans_table);
}