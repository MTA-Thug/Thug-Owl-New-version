function quitPlayer(quitReason, reason)
	if not (getElementData(source, "reconx")) then
		if (quitReason == "Timed out") or (quitReason == "Bad Connection") then
			exports.global:sendLocalText(source, "(( "..getPlayerName(source):gsub("_", " ").." disconnected (".. quitReason .."). ))", nil, nil, nil, 10)
		elseif (quitReason == "Kicked" and reason == "Away From Keyboard") then
			exports.global:sendLocalText(source, "(( "..getPlayerName(source):gsub("_", " ").." disconnected (AFK Kick). ))", nil, nil, nil, 10)
		end
	end
end
addEventHandler("onPlayerQuit",root, quitPlayer)

--   December 2017
function notInVehNoMore()
	exports.anticheat:changeProtectedElementDataEx(source, "realinvehicle", 0, false)
end
addEvent("notInVehNoMore", true)
addEventHandler("notInVehNoMore", getRootElement(), notInVehNoMore)


local noSpam, noSpamDelay = {}, 250

-- Portside: simplified this function
-- local noBelt = { [431] = true, [437] = true } --bus & coach

function seatbelt(thePlayer)

	if noSpam[thePlayer] then return end

	local theVehicle = getPedOccupiedVehicle(thePlayer)
	if theVehicle then

		local realInVeh = getElementData(thePlayer, "realinvehicle")
		local seat = getPedOccupiedVehicleSeat(thePlayer)
		if not (theVehicle and realInVeh==1) then return end

		-- if noBelt[getElementModel(theVehicle)] then
		-- 	return triggerClientEvent(thePlayer, "displayMesaage", thePlayer, "There's no seatbelt in this vehicle.", "error")
		-- end

		if getElementData(thePlayer, "voice:toggled") then return end

		noSpam[thePlayer] = setTimer(function() noSpam[thePlayer] = nil end, noSpamDelay, 1)

		local vt = getVehicleType(theVehicle)
		if vt == "BMX" or vt == "Bike" or vt == "Quad" then

			local helmets = {90, 171, 172}

			for k, helmet in pairs(helmets) do
				local hasItem, slot = exports.global:hasItem(thePlayer, helmet)
				if hasItem and slot then
					triggerEvent("useItem", thePlayer, slot)
					break
				end
			end
		else
			if getElementData(thePlayer, "seatbelt") then
				exports.anticheat:changeProtectedElementDataEx(thePlayer, "seatbelt", false, true)
				--outputChatBox("You unbuckled your seatbelt.", thePlayer, 255, 0, 0)
				triggerEvent('sendAme',  thePlayer, "unbuckles their seatbelt." )
				-- exports.global:sendLocalMeAction(thePlayer, "unbuckles their seatbelt.")
			else
				exports.anticheat:changeProtectedElementDataEx(thePlayer, "seatbelt", true, true)
				triggerEvent('sendAme',  thePlayer, "buckles in their seatbelt." )
				-- exports.global:sendLocalMeAction(thePlayer, "buckles in their seatbelt.")
			end
		end
	end
end
addCommandHandler("seatbelt", seatbelt)
addCommandHandler("belt", seatbelt)
addEvent('realism:seatbelt:toggle', true)
addEventHandler('realism:seatbelt:toggle', root, seatbelt)

function removeSeatbelt(thePlayer, seat, jacked)
	if not isElement(thePlayer) then return end
--  December 2017

	setTimer(function()

		if getElementData(thePlayer, "seatbelt") then
			exports.anticheat:changeProtectedElementDataEx(thePlayer, "seatbelt", false, true)
			-- exports.global:sendLocalMeAction(thePlayer, "unbuckles their seatbelt.")
			triggerEvent('sendAme',  thePlayer, "unbuckles their seatbelt." )

		elseif not getElementData(thePlayer, "justfelloff") then

			-- local helmets = {90, 171, 172}

			-- for k, helmet in pairs(helmets) do
			-- 	local hasItem, slot = exports.global:hasItem(thePlayer, helmet)
			-- 	if hasItem and slot and getElementData(thePlayer, helmet) then
			-- 		triggerEvent("useItem", thePlayer, slot)
			-- 		break
			-- 	end
			-- end

		end

	end, 100,1)

end
addEventHandler("onVehicleStartExit", getRootElement(), removeSeatbelt)

function seatbeltFix()
	local counter = 0
	for _, thePlayer in ipairs(getElementsByType("player")) do
		exports.anticheat:changeProtectedElementDataEx(thePlayer, "seatbelt", false, true)
		counter = counter + 1
	end
	--outputDebugString("Fixed for " .. counter .. " players")
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), seatbeltFix)
--addCommandHandler("fixbelts", seatbeltFix, false, false)