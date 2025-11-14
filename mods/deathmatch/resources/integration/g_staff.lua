-- default table
default_staff_levels = {
	admin = 0,
	supporter = 0,
	fmt = 0,
	vmt = 0,
	map = 0,
	scripter = 0,
}

function table.copy(tab, recursive)
    assert(type(tab) == "table", "Bad argument @ 'table.copy' [Expected table at argument 1, got "..(type(tab)).."]")
    local ret = {}
    for key, value in pairs(tab) do
        if (type(value) == "table") and (recursive == true) then
            ret[key] = table.copy(value)
        else
            ret[key] = value
        end
    end
    return ret
end

function getDefaultStaffLevels()
	return table.copy(default_staff_levels, true)
end

-- staff level names
staff_levels_names = {
	["admin"] = {
		[1] = "Trial Admin",
		[2] = "Full Admin",
		[3] = "Senior Admin",
		[4] = "Lead Admin",
		[5] = "Head Admin",
		[6] = "Owner",
	},
	
	["supporter"] = {
		[1] = "Trial Supporter",
		[2] = "Full Supporter",
		[3] = "Head Supporter",
	},
	
	["fmt"] = {
		[1] = "Trial FMT",
		[2] = "Full FMT",
		[3] = "Head FMT",
	},
	
	["vmt"] = {
		[1] = "Trial VMT",
		[2] = "Full VMT",
		[3] = "Head VMT",
	},
	
	["map"] = {
		[1] = "Trial Mapper",
		[2] = "Full Mapper",
		[3] = "Head Mapper",
	},
	
	["scripter"] = {
		[1] = "Trial Scripter",
		[2] = "Full Scripter",
		[3] = "Lead Scripter",
	},
}

-- function to get staff position name
function getStaffTitle(staffType, level)
	if staff_levels_names[staffType] and staff_levels_names[staffType][tonumber(level)] then
		return staff_levels_names[staffType][tonumber(level)]
	end
	
	return "Player"
end

function getAdminLevel(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local admin_level = staff_levels.admin or 0
	
	return admin_level
end

function isPlayerTrialAdmin(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local admin_level = staff_levels.admin or 0
	
	return (admin_level >= 1)
end

function isPlayerAdmin(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local admin_level = staff_levels.admin or 0
	
	return (admin_level >= 2)
end

function isPlayerSeniorAdmin(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local admin_level = staff_levels.admin or 0
	
	return (admin_level >= 3)
end

function isPlayerLeadAdmin(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local admin_level = staff_levels.admin or 0
	
	return (admin_level >= 4)
end

function isPlayerHeadAdmin(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local admin_level = staff_levels.admin or 0
	
	return (admin_level >= 5)
end

function getScripterLevel(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local scripter_level = staff_levels.scripter or 0
	
	return scripter_level
end

function isPlayerTrialScripter(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local scripter_level = staff_levels.scripter or 0
	
	return (scripter_level >= 1)
end

function isPlayerScripter(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local scripter_level = staff_levels.scripter or 0
	
	return (scripter_level >= 2)
end

function isPlayerHeadScripter(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local scripter_level = staff_levels.scripter or 0
	
	return (scripter_level >= 3)
end

function isPlayerTrialSupporter(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local supporter_level = staff_levels.supporter or 0
	
	return (supporter_level >= 1)
end

function isPlayerSupporter(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local supporter_level = staff_levels.supporter or 0
	
	return (supporter_level >= 2)
end

function isPlayerHeadSupporter(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local supporter_level = staff_levels.supporter or 0
	
	return (supporter_level >= 3)
end

function isPlayerTrialMapper(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local mapper_level = staff_levels.mapper or 0
	
	return (mapper_level >= 1)
end

function isPlayerMapper(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local mapper_level = staff_levels.mapper or 0
	
	return (mapper_level >= 2)
end

function isPlayerMapperLeader(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local mapper_level = staff_levels.mapper or 0
	
	return (mapper_level >= 3)
end

function isPlayerTrialFMT(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local fmt_level = staff_levels.fmt or 0
	
	return (fmt_level >= 1)
end

function isPlayerFMT(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local fmt_level = staff_levels.fmt or 0
	
	return (fmt_level >= 2)
end

function isPlayerHeadFMT(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local fmt_level = staff_levels.fmt or 0
	
	return (fmt_level >= 3)
end

function isPlayerTrialVMT(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local vmt_level = staff_levels.vmt or 0
	
	return (vmt_level >= 1)
end

function isPlayerVMT(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local vmt_level = staff_levels.vmt or 0
	
	return (vmt_level >= 2)
end

function isPlayerHeadVMT(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	local staff_levels = getElementData(player, "staff_levels") or default_staff_levels
	local vmt_level = staff_levels.vmt or 0
	
	return (vmt_level >= 3)
end

function isPlayerStaff(player)
	if not player or not isElement(player) or not getElementType(player) == "player" then
		return false
	end
	
	return 	isPlayerTrialAdmin(player)
	or 		isPlayerTrialScripter(player)
	or 		isPlayerTrialVMT(player)
	or 		isPlayerTrialMapper(player)
	or      isPlayerTrialFMT(player)
end

function getAdminTitles()
	return staff_levels_names["admin"]
end

function getStaffTitles()
	return staff_levels_names
end