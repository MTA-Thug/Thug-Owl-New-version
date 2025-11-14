local theftCache = {
	atmtheft = {},
}

function addUsernameToCache(thePlayer, cacheType, hours)
	if thePlayer then
		local username = getElementData(thePlayer, "account:username")
		
		if not theftCache[cacheType][username] then
			theftCache[cacheType][username] = hours
			
			exports.global:sendMessageToAdmins("" .. getPlayerName(thePlayer):gsub("_", " ") .. "(("..username..")) added to "..cacheType.." for "..hours.." hours.")
			
			return true
		else
			return false
		end
	end
end

function isUsernameInCache(thePlayer, cacheType)
	if thePlayer then
		local username = getElementData(thePlayer, "account:username")
		
		if theftCache[cacheType][username] then
			return true, theftCache[cacheType][username]
		else
			return false
		end
	end
	return false
end

function runCache()
	for k, v in pairs(theftCache) do
		for t, amount in pairs(v) do
			if (amount - 1) <= 0 then
				--outputDebugString("Removing "..t.." from "..k.." cache")
				theftCache[k][t] = nil
			else
				--outputDebugString("-1 for "..t.." from "..k.." cache")
				theftCache[k][t] = amount - 1
			end
		end
	end
	
	return true
end
addEventHandler("payday:run", root, runCache)

--[[
function testputincache(thePlayer, cmd, thetype, hours)
	theftCache[thetype][getElementData(thePlayer, "account:username")] = tonumber(hours)
end
addCommandHandler("testcache", testputincache)

function checkcache(thePlayer)
	outputDebugString(inspect(theftCache))
end
addCommandHandler("checkcache", checkcache)

function runcache2(thePlayer)
	runCache()
end
addCommandHandler("runcache", runcache2)]]