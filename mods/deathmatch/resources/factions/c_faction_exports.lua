function getPlayersInFaction(factionID, leaderOnly)
	users = {}
	local factionID = tonumber(factionID)
	for k,v in ipairs(getElementsByType("player")) do
		local f = getElementData(v, "faction") or {}
		if f[factionID] then
			f = f[factionID]
			if leaderOnly and f.leader then 
				table.insert(users, v)
			elseif not leaderOnly then
				table.insert(users, v)
			end
		end
	end

	return users
end

function getFactionNameShort(factionID)
	local theTeam = getFactionFromID(factionID)
	if theTeam then
		local name = getTeamName(theTeam)
		if name then
			name = tostring(name)
			-- join all first letters of words in the name
			local shortName = ""
			for word in string.gmatch(name, "%a+") do
				shortName = shortName .. string.sub(word, 1, 1)
			end
			return shortName
		end
	end
	return "Unknown"
end