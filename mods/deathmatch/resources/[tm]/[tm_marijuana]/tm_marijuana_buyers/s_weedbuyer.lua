local weedBuyerPedEnabled = true -- set to false to turn him off

local weedBuyerPed = false
local currentLocation = false

function startWeedBuyerResource()
	if not weedBuyerPedEnabled then return end
	
	createWeedBuyer()
	
	setTimer(createWeedBuyer, 60 * 1000 * weedBuyerSpawnInterval, 0)
end
addEventHandler("onResourceStart", resourceRoot, startWeedBuyerResource)

function createWeedBuyer()
	if weedBuyerPed and isElement(weedBuyerPed) then destroyElement(weedBuyerPed) end
	
	local randomLocationNumber = math.random(1, #weedBuyerLocations)
	
	--[[ check its not the current location, if not change it to the one before or after. cheap dirty fix rather than running another loop. IN ZI NAME OF PERFORMANCE.]]--
	if randomLocationNumber == currentLocation then
		if weedBuyerLocations[randomLocationNumber+1] then
			randomLocationNumber = randomLocationNumber + 1
		elseif weedBuyerLocations[randomLocationNumber-1] then
			randomLocationNumber = randomLocationNumber - 1
		end
	end
	
	local randomLocation = weedBuyerLocations[randomLocationNumber]
	
	if randomLocation then
		weedBuyerPed = createPed(randomLocation[5], randomLocation[1][1], randomLocation[1][2], randomLocation[1][3])
		setElementInterior(weedBuyerPed, randomLocation[2])
		setElementDimension(weedBuyerPed, randomLocation[3])
		setElementRotation(weedBuyerPed, 0, 0, randomLocation[1][4])
		
		currentLocation = randomLocationNumber
		
		setElementData(weedBuyerPed, "name", randomLocation[4], true)
		setElementData(weedBuyerPed, "rpp.npc.name", randomLocation[4], true)
		setElementData(weedBuyerPed, "rpp.npc.type", "weedbuyer", true)
		
		setElementFrozen(weedBuyerPed, true)
	end
end

function sellWeedToBuyer(thePlayer, amount)
	if thePlayer and tonumber(amount) then
		exports["item-system"]:loadItems(thePlayer)
		
		if exports["item-system"]:hasItem(thePlayer, weedItemID, tonumber(amount)) and exports["item-system"]:takeItem(thePlayer, weedItemID, tonumber(amount)) then
			setPedAnimation(weedBuyerPed)
			setPedAnimation(thePlayer)
			
			exports["global"]:giveItem(thePlayer, 326, tonumber(amount) * perGramPrice)
			
			outputChatBox(string.format(soldWeedText, tonumber(amount), exports["global"]:formatMoney(tonumber(amount) * perGramPrice)), thePlayer, 0, 255, 0)
			
			setPedAnimation(weedBuyerPed, "dealer", "dealer_deal", 3250, false, false, false, false, 500, true)
			setPedAnimation(thePlayer, "dealer", "dealer_deal", 3250, false, false, false, false, 500, true)
			
			triggerEvent('sendAme', thePlayer, "sells weed to the buyer.")
		else
			exports.hud:sendBottomNotification(thePlayer, "Weed Buyer", maybeLaterText)
		end
	end
end
addEvent("weedbuyer:sell", true)
addEventHandler("weedbuyer:sell", root, sellWeedToBuyer)