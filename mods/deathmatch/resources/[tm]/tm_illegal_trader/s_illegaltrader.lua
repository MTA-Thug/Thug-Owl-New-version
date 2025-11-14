local illegalTraderLocations = {
	-- id, {x, y, z, rot}, int, dim, name, skin
	[1] = {{2443.0205078125, -1981.37109375, 13.546875, 340}, 0, 0, "Big Worm", 296},
	[2] = {{1110.1943359375, -1184.138671875, 18.33229637146, 160}, 0, 0, "Big Worm", 296},
}

local illegalTraderSpawnInterval = 120 -- minutes
local illegalTraderMaxItems = 8 -- max items they can carry

local illegalTraderItems = {
	-- [index] = {itemID, itemValue, price},
	-- keep these in a order, 1, 2, 3, 4, 5 etc.
	
	[1] = {325, 1, 1000},
	[2] = {38, 7, 50},
	[3] = {38, 14, 100},
	[4] = {38, 28, 175},
	[5] = {299, 1, 1750},
	[6] = {286, 1, 500},
	[7] = {288, 1, 1000},
	[8] = {26, 1, 750},
	[9] = {44, 1, 700},
	[10] = {37, 7, 300},
	[11] = {37, 14, 500},
	[12] = {298, 1, 1750},
}

local illegalTraderPedEnabled = true -- set to false to turn him off

local illegalTraderPed = false
local illegalTraderCarriedItems = false
local currentLocation = false

function startIllegalTraderResource()
	if not illegalTraderPedEnabled then return end
	
	createIllegalTrader()
	
	setTimer(createIllegalTrader, 60 * 1000 * illegalTraderSpawnInterval, 0)
end
addEventHandler("onResourceStart", resourceRoot, startIllegalTraderResource)

function createIllegalTrader()
	if illegalTraderPed and isElement(illegalTraderPed) then destroyElement(illegalTraderPed) end
	
	local randomLocationNumber = math.random(1, #illegalTraderLocations)
	
	--[[ check its not the current location, if not change it to the one before or after. cheap dirty fix rather than running another loop. IN ZI NAME OF PERFORMANCE.]]--
	if randomLocationNumber == currentLocation then
		if illegalTraderLocations[randomLocationNumber+1] then
			randomLocationNumber = randomLocationNumber + 1
		elseif illegalTraderLocations[randomLocationNumber-1] then
			randomLocationNumber = randomLocationNumber - 1
		end
	end
	
	local randomLocation = illegalTraderLocations[randomLocationNumber]
	
	if randomLocation then
		illegalTraderCarriedItems = {}
		
		illegalTraderPed = createPed(randomLocation[5], randomLocation[1][1], randomLocation[1][2], randomLocation[1][3])
		setElementInterior(illegalTraderPed, randomLocation[2])
		setElementDimension(illegalTraderPed, randomLocation[3])
		setElementRotation(illegalTraderPed, 0, 0, randomLocation[1][4])
		
		currentLocation = randomLocationNumber
		
		setElementData(illegalTraderPed, "name", randomLocation[4], true)
		setElementData(illegalTraderPed, "rpp.npc.name", randomLocation[4], true)
		setElementData(illegalTraderPed, "rpp.npc.type", "illegaltrader", true)
		
		setElementFrozen(illegalTraderPed, true)
		
		for i=1, illegalTraderMaxItems do
			math.randomseed(math.random(1, 10000000))
			
			local randomItemIndex = math.random(1, #illegalTraderItems)
			local randomItem = illegalTraderItems[randomItemIndex]
			illegalTraderCarriedItems[#illegalTraderCarriedItems+1] = {randomItem[1], randomItem[2], randomItem[3], randomItemIndex}
		end
	end
end

function openIllegalTrader(thePlayer)
	if thePlayer and isElement(thePlayer) then
		triggerEvent('sendAme', thePlayer, talkTraderText)
		
		triggerClientEvent(thePlayer, "illegaltrader:talk", thePlayer, illegalTraderPed, illegalTraderCarriedItems)
	end
end
addEvent("illegaltrader:view", true)
addEventHandler("illegaltrader:view", root, openIllegalTrader)

function buyItemFromTrader(thePlayer, itemKey)
	if thePlayer and tonumber(itemKey) then
		local itemKey = tonumber(itemKey)
		if not illegalTraderCarriedItems[itemKey] then
			exports.hud:sendBottomNotification(thePlayer, illegalTraderTitle, missingItemText)
			return
		end
		
		local itemID, itemValue, price = illegalTraderCarriedItems[itemKey][1], illegalTraderCarriedItems[itemKey][2], illegalTraderCarriedItems[itemKey][3]
		
		if exports["global"]:hasMoney(thePlayer, price) then
			if exports["item-system"]:hasSpaceForItem(thePlayer, itemID, itemValue) then
				exports["global"]:takeMoney(thePlayer, price)
				exports["item-system"]:giveItem(thePlayer, itemID, itemValue)
				
				illegalTraderCarriedItems[itemKey] = nil
				
				setPedAnimation(illegalTraderPed, "dealer", "dealer_deal", 3250, false, false, false, false, 500, true)
				setPedAnimation(thePlayer, "dealer", "dealer_deal", 3250, false, false, false, false, 500, true)
				
				triggerEvent('sendAme', thePlayer, buysItemText)
				
				triggerClientEvent("refreshIllegalTrader", illegalTraderPed, illegalTraderCarriedItems)
				-- now refresh all players...
			else
				exports.hud:sendBottomNotification(thePlayer, illegalTraderTitle, noSpaceText)
				return
			end
		else
			exports.hud:sendBottomNotification(thePlayer, illegalTraderTitle, noMoneyText)
			return
		end
	end
end
addEvent("illegaltrader:buy", true)
addEventHandler("illegaltrader:buy", root, buyItemFromTrader)