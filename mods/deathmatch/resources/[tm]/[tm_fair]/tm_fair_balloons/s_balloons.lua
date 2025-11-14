function givePlayerBalloon(thePlayer, balloonColour)
	if thePlayer and isElement(thePlayer) and balloonColour and balloonColours[balloonColour] then
		if not exports["global"]:takeMoney(thePlayer, balloonSingleCost) then
			outputChatBox(cantAffordBalloonText, thePlayer, 255, 0, 0)
			return
		end
		
		if fairFactionID then
			exports.bank:giveBankMoney(exports.factions:getFactionFromID(fairFactionID), balloonSingleCost)
			exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -fairFactionID, balloonSingleCost, 2, balloonName)
		end
		
		local balloonsCreated = getElementData(thePlayer, "fair:balloons") or {}
		local balloonSlot = getFreeBalloonSlot(thePlayer)
		
		if not balloonSlot then
			outputChatBox(holdNoMoreText, thePlayer, 255, 0, 0)
			return
		end
		
		balloonsCreated[balloonSlot] = balloonColour
		
		outputChatBox(string.format(balloonPurchaseText, balloonColour, balloonSingleCost), thePlayer, 0, 255, 0)
		outputChatBox(string.format(letGoCommandText, balloonSlot), thePlayer, 0, 255, 0)
		
		setElementData(thePlayer, "fair:balloons", balloonsCreated, true)
	end
end
addEvent("givePlayerBalloonServer", true)
addEventHandler("givePlayerBalloonServer", root, givePlayerBalloon)

function removePlayerBalloon(thePlayer, balloonSlot)
	local balloonsCreated = getElementData(thePlayer, "fair:balloons")
	
	if balloonsCreated and balloonsCreated[tonumber(balloonSlot)] then
		local colour = balloonsCreated[tonumber(balloonSlot)]
		
		outputChatBox(string.format(letGoText, colour), thePlayer, 255, 0, 0)
		
		balloonsCreated[tonumber(balloonSlot)] = nil
		
		setElementData(thePlayer, "fair:balloons", countBalloons(thePlayer) == 0 and false or balloonsCreated, true)
	end
end
addEvent("removePlayerBalloonServer", true)
addEventHandler("removePlayerBalloonServer", root, removePlayerBalloon)

function getFreeBalloonSlot(player)
	local balloonsCreated = getElementData(player, "fair:balloons")
	
	if not balloonsCreated then
		return 1
	else
		for i=1, 3 do
			if not balloonsCreated[i] then
				return i 
			end
		end
	end
	
	return false
end

function countBalloons(player)
	local balloonsCreated = getElementData(player, "fair:balloons")
	
	local balloonCount = 0
	
	if balloonsCreated then
		for k, v in pairs(balloonsCreated) do
			balloonCount = balloonCount + 1
		end
	end
	
	return balloonCount
end

function letGoBalloon(thePlayer, command, slot)
	removePlayerBalloon(thePlayer, slot)
end
addCommandHandler("soltarglobo", letGoBalloon)

function letGoBalloon(thePlayer, command, slot)
	removePlayerBalloon(thePlayer, 1)
	removePlayerBalloon(thePlayer, 2)
	removePlayerBalloon(thePlayer, 3)
end
addCommandHandler("soltarglobos", letGoBalloon)

function removeAllPlayerBalloons()
	setElementData(source, "fair:balloons", false, true)
end
addEventHandler("account:character:select", root, removeAllPlayerBalloons)
addEventHandler("onPlayerQuit", root, removeAllPlayerBalloons)

function resStop()
	for k, v in pairs(getElementsByType("player")) do
		setElementData(v, "fair:balloons", false, true)
	end
end
addEventHandler("onResourceStop", resourceRoot, resStop)