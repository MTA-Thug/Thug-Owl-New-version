function receiveBanOrKickFromClient(ban, reason)
	if not client or source ~= client then return end
	if not reason or type(reason) ~= "string" then return end
	local username = getElementData(client, "account:username")
	local serial = getPlayerSerial(client)
	local ip = getPlayerIP(client)
	
	if not ban then
		kickPlayer(client, "[AC-KICK] ".. reason)
	else
		kickPlayer(client, "[AC-BAN] ".. reason)
		
		exports["bans"]:addToBan(username, serial, ip, false, reason, 0)
	end
	
	exports.global:sendMessageToAdmins("ADM-WARN: Account '" .. (username or "Unknown") .. "' was "..(ban and "Banned" or "Kicked").." by Anti-Cheat.")
	exports.global:sendMessageToAdmins("          Reason: " .. reason)
end
addEvent("anticheat:receiveBanOrKickFromClient", true)
addEventHandler("anticheat:receiveBanOrKickFromClient", root, receiveBanOrKickFromClient)

function checkPlayerWeapons()
	local players = getElementsByType("player")
	for k, v in pairs(players) do
		local weapons = exports["weapon"]:getPlayersCurrentWeapons(v)
		
		local currentSlot = getPedWeaponSlot(v)
		
		if currentSlot and currentSlot ~= 0 then
			local usingJetwash = getElementData(v, "player:jetwash")
			
			if (weapons and not weapons[currentSlot] and not usingJetwash) then
				local username = getElementData(v, "account:username")
				local serial = getPlayerSerial(v)
				local ip = getPlayerIP(v)
				local reason = "WEAPON HACK"
	
				kickPlayer(v, "[AC-KICK] ".. reason)

			--	exports["bans"]:addToBan(username, serial, ip, false, reason, 0)
				
				exports.global:sendMessageToAdmins("ADM-WARN: Account '" .. (username or "Unknown") .. "' was Banned by Anti-Cheat.")
				exports.global:sendMessageToAdmins("          Reason: " .. reason)
			end
		end
	end
end
setTimer(checkPlayerWeapons, 2000, 0)