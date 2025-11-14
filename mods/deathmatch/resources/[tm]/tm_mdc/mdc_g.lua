mdcPermissionTypes = {
	["seeapb"] = true,
	["seewarrant"] = true,
	["see911"] = true,
	["seestolenveh"] = true,
	["seespeedingviolations"] = true,
	["seelicenseapps"] = true,
	["seeimpound"] = true,
	["seeconfiscations"] = true,
	-- ["seefinances"] = true, -- one day
	
	["searchvehicle"] = true,
	["searchproperty"] = true,
	["searchcharacter"] = true,
	-- ["searchphone"] = true, -- one day
	
	["controllicenses"] = true,
	["controltolls"] = true,
	
	["addapb"] = true,
	["addwarrant"] = true,
	["addcrime"] = true,
	
	["editpilot"] = true,
	["seepilot"] = true,
}

mdcFactions = {
	-- lspd
	[1] = {permissions = {
			["supervisor"] = {
				["seeapb"] = true,
				["seewarrant"] = true,
				["see911"] = true,
				["seestolenveh"] = true,
				["seespeedingviolations"] = true,
				["seelicenseapps"] = true,
				["seeimpound"] = true,
				["seeconfiscations"] = true,
				-- ["seefinances"] = true, -- one day
				
				["searchvehicle"] = true,
				["searchproperty"] = true,
				["searchcharacter"] = true,
				-- ["searchphone"] = true, -- one day
				
				["controllicenses"] = true,
				["controltolls"] = true,
				
				["addapb"] = true,
				["addwarrant"] = true,
				["addcrime"] = true,
				
				["seepilot"] = true,
				["editpilot"] = true,
			},
			["officer"] = {
				["seeapb"] = true,
				["seewarrant"] = true,
				["see911"] = true,
				["seestolenveh"] = true,
				["seespeedingviolations"] = true,
				["seelicenseapps"] = false,
				["seeconfiscations"] = false,
				-- ["seefinances"] = false, -- one day
				
				["searchvehicle"] = true,
				["searchproperty"] = true,
				["searchcharacter"] = true,
				-- ["searchphone"] = false, -- one day
				
				["controllicenses"] = false,
				["controltolls"] = false,
				
				["addapb"] = true,
				["addwarrant"] = false,
				["addcrime"] = true,
				
				["seepilot"] = false,
				["editpilot"] = false,
			}
		}
	},
	-- gov
	[3] = {permissions = {
			["supervisor"] = {
				["seeapb"] = false,
				["seewarrant"] = false,
				["see911"] = false,
				["seestolenveh"] = false,
				["seespeedingviolations"] = false,
				["seelicenseapps"] = false,
				-- ["seefinances"] = true, -- one day
				
				["searchvehicle"] = true,
				["searchproperty"] = true,
				["searchcharacter"] = true,
				-- ["searchphone"] = true, -- one day
				
				["controllicenses"] = false,
				["controltolls"] = true,
				
				["addapb"] = false,
				["addwarrant"] = false,
				["addcrime"] = false,
				
				["seepilot"] = false,
				["editpilot"] = false,
			},
			["officer"] = {
				["seeapb"] = false,
				["seewarrant"] = false,
				["see911"] = false,
				["seestolenveh"] = false,
				["seespeedingviolations"] = false,
				["seelicenseapps"] = false,
				-- ["seefinances"] = false, -- one day
				
				["searchvehicle"] = true,
				["searchproperty"] = true,
				["searchcharacter"] = true,
				-- ["searchphone"] = false, -- one day
				
				["controllicenses"] = false,
				["controltolls"] = false,
				
				["addapb"] = false,
				["addwarrant"] = false,
				["addcrime"] = false,
				
				["seepilot"] = false,
				["editpilot"] = false,
			}
		}
	},
	-- dcols
	[7] = {permissions = {
			["supervisor"] = {
				["seeapb"] = false,
				["seewarrant"] = true,
				["see911"] = false,
				["seestolenveh"] = false,
				["seespeedingviolations"] = false,
				["seelicenseapps"] = false,
				["seeimpound"] = false,
				["seeconfiscations"] = false,
				-- ["seefinances"] = true, -- one day
				
				["searchvehicle"] = true,
				["searchproperty"] = true,
				["searchcharacter"] = true,
				-- ["searchphone"] = true, -- one day
				
				["controllicenses"] = false,
				["controltolls"] = false,
				
				["addapb"] = false,
				["addwarrant"] = true,
				["addcrime"] = true,
				
				["seepilot"] = true,
				["editpilot"] = false,
			},
			["officer"] = {
				["seeapb"] = false,
				["seewarrant"] = true,
				["see911"] = false,
				["seestolenveh"] = false,
				["seespeedingviolations"] = false,
				["seelicenseapps"] = false,
				["seeconfiscations"] = false,
				-- ["seefinances"] = false, -- one day
				
				["searchvehicle"] = true,
				["searchproperty"] = true,
				["searchcharacter"] = true,
				-- ["searchphone"] = false, -- one day
				
				["controllicenses"] = false,
				["controltolls"] = false,
				
				["addapb"] = false,
				["addwarrant"] = false,
				["addcrime"] = false,
				
				["seepilot"] = false,
				["editpilot"] = false,
			}
		}
	},
}

function hasFactionMDCPermission(factionID, rank, permission)
	if not rank then rank = 0 end
	if not permission then return false end
	if not factionID then return false end
	
	if mdcFactions[tonumber(factionID)] then
		if mdcFactions[tonumber(factionID)]["permissions"] and mdcFactions[tonumber(factionID)]["permissions"] and mdcFactions[tonumber(factionID)]["permissions"][rank > 0 and "supervisor" or "officer"][permission] then
			return true
		end
	end
	
	return false
end

function hasMDCPermissions(theElement)
	if exports["item-system"]:hasItem(theElement, 143) then
		return true
	else
		return false
	end
end