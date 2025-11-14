function getAdminTitles()
	return exports.integration:getAdminTitles()
end

function getAdmins()
	local players = exports.pool:getPoolElementsByType("player")

	local admins = { }

	for key, value in ipairs(players) do
		if exports.integration:isPlayerTrialAdmin(value) and getElementData(value, "loggedin") == 1 then
			table.insert(admins,value)
		end
	end
	return admins
end

function getPlayerAdminLevel(thePlayer)
	return (isElement( thePlayer ) and exports["integration"]:getAdminLevel(thePlayer)) or 0
end

function getPlayerAdminTitle(thePlayer)
	if isElement(thePlayer) then
		if exports.integration:isPlayerTrialAdmin(thePlayer) then
			local adminTitles = getAdminTitles()
			local text = adminTitles[getPlayerAdminLevel(thePlayer)] or "Jugador"

			local hiddenAdmin = getElementData(thePlayer, "hiddenadmin") or 0
			if (hiddenAdmin==1) then
				text = text .. " (Oculto)"
			end

			return text
		elseif exports.integration:isPlayerHeadScripter(thePlayer) then
			return "Scripter"
		elseif exports.integration:isPlayerScripter(thePlayer) then
			return "Trial Scripter"
		elseif exports.integration:isPlayerFMT(thePlayer) then
			return "Faction Management Team Member"
		elseif exports.integration:isPlayerHeadFMT(thePlayer) then
			return "Faction Management Team Leader"
		elseif exports.integration:isPlayerVMT(thePlayer) then
			return "Vehicle Consultation Member"
		elseif exports.integration:isPlayerHeadVMT(thePlayer) then
			return "Vehicle Consultation Leader"
		elseif exports.integration:isPlayerMapper(thePlayer) then
			return "Mapper"
		else
			return "Jugador"
		end
	end
end

local scripters = {
}

local lvl2scripters = {

}

local internalaffairs = {

}

function isPlayerLvl2Scripter(thePlayer)
	return lvl2scripters[thePlayer] or lvl2scripters[ getElementData(thePlayer, "account:username") or "nobody" ] or false
end

function isPlayerScripter(thePlayer)
	return exports["integration"]:isPlayerScripter(thePlayer)
end

function getAdminTitle1(thePlayer)
	local adminTitles = getAdminTitles()
	local title = adminTitles[getPlayerAdminLevel(thePlayer)] or false
	local username = getElementData(thePlayer, "account:username")
	if not title then
		return "Jugador "..username
	end
	if getElementData(thePlayer, "hiddenadmin") == 1 then
		return "Admin Oculto"
	else
		return title.." "..username
	end
end

function isStaffOnDuty(thePlayer)
	return isAdminOnDuty(thePlayer)
end

function isStaff(thePlayer)
	if thePlayer and isElement(thePlayer) and getElementType(thePlayer) == "player" then
		return exports.integration:isPlayerTrialAdmin(thePlayer) 
	else
		return false
	end
end

function isAdminOnDuty(thePlayer)
	if thePlayer and isElement(thePlayer) and getElementType(thePlayer) == "player" then
		return exports.integration:isPlayerTrialAdmin(thePlayer) and (getElementData(thePlayer, "duty_admin") == 1)
	else
		return false
	end
end