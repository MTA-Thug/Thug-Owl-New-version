function enterBmxCOL(thePlayer, matchingDimension)
	if entryMessageEnabled then
        if getElementType ( thePlayer ) == "player" then
			exports.hud:sendBottomNotification(thePlayer, "Skatepark - Reglas", entryMessage)
        end
	end
end
addEventHandler("onColShapeHit", bmxCol, enterBmxCOL)

--[[function setBmxGravity()
	checkTimer =  setTimer(function()
		for _, player in pairs(getElementsByType("player")) do
			local theVehicle = getPedOccupiedVehicle(player)
			if isElementWithinColShape(player, bmxCol) and theVehicle and (getElementModel(theVehicle) == 481 or getElementModel(theVehicle) == 510) then
				setPedGravity(player, 0.0077)
				setPedStat(player, 230, 1000)
			else
				setPedGravity(player, 0.008)
				setPedStat(player, 230, 0)
			end
		end
	end, 5000, 0)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), setBmxGravity)]]

function setPedBikeStat(ped, state)
	if ped then
		if state then
			setPedStat(ped, 230, 1000)
		else
			setPedStat(ped, 230, 0)
		end
	end
end
addEvent("setPedBikeStatEv", true)
addEventHandler("setPedBikeStatEv", root, setPedBikeStat)