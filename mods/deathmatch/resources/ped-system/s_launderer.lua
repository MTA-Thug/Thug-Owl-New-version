function swapDirtyMoneyFunction(thePlayer, moneyItemValue)
	if thePlayer and moneyItemValue then
		if exports["item-system"]:takeItem(thePlayer, 326, moneyItemValue) then
			local amount65 = math.floor((moneyItemValue/100) * 65)
			exports["global"]:giveMoney(thePlayer, amount65)
			
			triggerEvent("sendAme", thePlayer, "Entrega algo de dinero sucio al lavador de dinero.")
			
			exports.global:applyAnimation(thePlayer, "GANGS", "DEALER_DEAL", 750, false, false, true)
		else
			exports.global:sendMessageToAdmins("[AC] "..getPlayerName(thePlayer):gsub("_", " ").." Intentó intercambiar un artículo de dinero sucio que no tiene.")
			return
		end
	end
end
addEvent("swapDirtyMoney", true)
addEventHandler("swapDirtyMoney", root, swapDirtyMoneyFunction)

function getPlayerDirtyMoneyFunction(thePlayer)
	if thePlayer then
		local items = exports["item-system"]:getItems(thePlayer)
		local moneyItems = {}
		
		if items then
			for slot, item in ipairs(items) do
				if item then
					if item[1] == 326 then					
						moneyItems[#moneyItems+1] = {itemID=item[1], itemValue=item[2]}
					end
				end
			end
			
			if moneyItems then
				triggerClientEvent(thePlayer, "sendBackMoney", thePlayer, moneyItems)
			end
		end
	end
end
addEvent("getPlayerDirtyMoney", true)
addEventHandler("getPlayerDirtyMoney", root, getPlayerDirtyMoneyFunction)