function sellFishToMarketFunction(itemID, itemValue, fishValue)
	if client and itemID and itemValue and fishValue then
		--print("Take "..itemID..":"..itemValue)
		
		if exports["item-system"]:takeItem(client, tonumber(itemID), itemValue) then
			exports["global"]:giveMoney(client, fishValue)
			
			triggerEvent('sendAme', client, "le entrega un pez al Pescadero.")
			exports.global:applyAnimation(client, "GANGS", "DEALER_DEAL", 750, false, false, true)
		else
			outputChatBox("Algo salió mal...", client, 255, 0, 0)
			exports.global:sendMessageToAdmins("[AntiCheat] "..getPlayerName(client):gsub("_", " ").." intentó vender un pez al pescadero que no tiene.")
		end
	end
end
addEvent("sellFishToMarket", true)
addEventHandler("sellFishToMarket", root, sellFishToMarketFunction)

function getPlayerFishFunc(thePlayer)
	if thePlayer then
		local items = exports["item-system"]:getItems(thePlayer)
		
		if items then
			triggerClientEvent(thePlayer, "sendBackFish", thePlayer, items)
		end
	end
end
addEvent("getPlayerFish", true)
addEventHandler("getPlayerFish", root, getPlayerFishFunc)
