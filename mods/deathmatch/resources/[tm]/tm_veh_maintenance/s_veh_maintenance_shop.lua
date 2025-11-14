local shopPed = createPed(shopPedPos.skin, shopPedPos.xyz[1], shopPedPos.xyz[2], shopPedPos.xyz[3])
setElementRotation(shopPed, 0, 0, shopPedPos.rot)
setElementInterior(shopPed, shopPedPos.int)
setElementDimension(shopPed, shopPedPos.dim)
setElementData(shopPed, "nametag", true, true)
setElementData(shopPed, "name", shopPedPos.name, true)
setElementData(shopPed, "rpp.npc.name", shopPedPos.name, true)
setElementData(shopPed, "rpp.npc.type", "maintenanceshop", true)
setElementFrozen(shopPed, true)

function buyItemFromMaintenanceShop(thePlayer, itemType, partOrToolID)
	if thePlayer and itemType and partOrToolID then
		local itemID = false
		local itemValue = false
		local price = false
		
		if itemType == "tool" then
			itemID = toolItemID
			itemValue = partOrToolID
			price = toolItems[partOrToolID].cost*easyShopInflationRate
		elseif itemType == "replace" then
			itemID = replacePartItemID
			itemValue = partOrToolID
			price = replacementParts[partOrToolID].cost*easyShopInflationRate
		elseif itemType == "repair" then
			itemID = repairPartItemID
			itemValue = partOrToolID
			price = repairParts[partOrToolID].cost*easyShopInflationRate
		end
		
		if not exports["global"]:hasMoney(thePlayer, price) then
			outputChatBox(noMoneyText, thePlayer, 255, 0, 0)
			return
		end
		
		if not exports["item-system"]:hasSpaceForItem(thePlayer, itemID, itemValue) then
			outputChatBox(noSpaceText, thePlayer, 255, 0, 0)
			return
		end
		
		if exports["global"]:takeMoney(thePlayer, price) then
			local give = exports["item-system"]:giveItem(thePlayer, itemID, itemValue)
			if give then
				local playerName = exports["global"]:getPlayerName(thePlayer)
				local itemName = exports["item-system"]:getItemName(itemID, itemValue)
				
				triggerEvent("sendAme", shopPed, string.format(givePurchaseText, playerName, itemName))
				
				local playerGender = getElementData(thePlayer, "gender")
				local genderText = playerGender == 0 and maleText or femaleText
				
				exports["npc"]:storeKeeperSay(thePlayer, string.format(purchaseText, genderText), shopPedPos.name)
				exports["npc"]:playBuySound(shopPed)
			end
		end
	end
end
addEvent("buyItemFromMaintenanceShopEvent", true)
addEventHandler("buyItemFromMaintenanceShopEvent", root, buyItemFromMaintenanceShop)