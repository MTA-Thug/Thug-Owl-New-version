function outputDebugString(message)
	return
end

dealerPedsSpawned = {}
dealerPedsDespawnTimers = {}
dealerPedsRespawnTimers = {}

local randomFuckOffDealerMessages = {
	"Espera, no te he visto por aquí antes...?",
	"Espera, ¿quién eres? ¿Cómo puedo confiar en ti?",
	"¿Eres un maldito policía o algo así?",
	"¡Sal de aquí, ratón!",
}

function talkToDealer(thePlayer, thePed, theType)
	if thePlayer and thePed and theType then
		triggerClientEvent(thePlayer, "openDealerGUI", thePlayer, thePed, theType)
	end
end
addEvent("talkToDealerPed", true)
addEventHandler("talkToDealerPed", root, talkToDealer)

function doDealerStuffToPedOnSpawn(thePed, dealerType, dbid)
	if isElement(thePed) then
		local randomseed = math.randomseed(getTickCount())
		local randomChanceNoSpawn = math.random(1, 10)
		
		if randomChanceNoSpawn >= 5 then
			destroyElement(thePed)
		end
	else
		return 
	end
	
	if isElement(thePed) then
		local listItems = getRandomItemList(dealerType)
		setElementData(thePed, "dealer:items", listItems, true)
		
		dealerPedsSpawned[thePed] = thePed

		dealerPedsDespawnTimers[thePed] = setTimer(function()
			removeDealerPed(thePed)
			
			outputDebugString("Eliminó al dealer de manera natural")
		end, 1000 * 60 * math.random(10, 60), 1)
	else
		dealerPedsRespawnTimers[dbid] = setTimer(function()
			loadOnePed(dbid)
		end, 1000 * 60 * math.random(10, 60), 1)
	end
end

function removeDealerPed(thePed)
	if isElement(thePed) then
		if isTimer(dealerPedsDespawnTimers[thePed]) then
			killTimer(dealerPedsDespawnTimers[thePed])
		end
		
		dealerPedsDespawnTimers[thePed] = nil
		
		local dbid = tonumber(getElementData(thePed, "dbid"))
		
		--local dontLoad = false
		if dealerPedsSpawned[thePed] then
			if isElement(thePed) then
				--dontLoad = true
				destroyElement(thePed)
			end
			dealerPedsSpawned[thePed] = nil
		end
		
		dealerPedsRespawnTimers[dbid] = setTimer(function()
			loadOnePed(dbid)
		end, 1000 * 60 * math.random(10, 60), 1)
	end
end

function playTalkDealerAnimation(thePlayer, weaponDealer)
	if thePlayer and weaponDealer then
		local x,y,z 	= getElementPosition(thePlayer)
		local vx,vy,vz 	= getElementPosition(weaponDealer)
		
		setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))

		triggerEvent("sendAme", thePlayer, "Habla con el dealer ilegal.")
		
		exports["global"]:applyAnimation(thePlayer, "GANGS", drugSellerAnimations[math.random(1, #drugSellerAnimations)], 1500, true, false, false, true, 500, true)
	end
end
addEvent("playTalkDealerAnimation", true)
addEventHandler("playTalkDealerAnimation", root, playTalkDealerAnimation)

function buyItemFromDealerPedFunction(thePlayer, thePed, itemIndex)
	if thePlayer and thePed and itemIndex then
		local dealerItems = getElementData(thePed, "dealer:items")
		if dealerItems then
			if dealerItems[itemIndex] then
				dealerItem = dealerItems[itemIndex]
				
				local itemPrice = dealerItem.price
				local itemID = tonumber(dealerItem.itemID)
				local itemValue = dealerItem.itemValue
				
				if exports["global"]:hasMoney(thePlayer, itemPrice) then					
					if itemID == 115 then -- it's a weapon
						local ID1 = tonumber(getElementData(thePlayer, "account:character:id"))
						local ID2 = tonumber(getElementData(thePlayer, "account:character:id"))
						local mySerial = exports.global:createWeaponSerial(1, ID1, ID2)
						
						local metadata = dealerItem.metadata
					
						give, error = exports["item-system"]:giveItem(thePlayer, itemID, itemValue..":"..mySerial..":"..dealerItem.name..":0", false, false, metadata)
						
						if not give then
							outputChatBox(error, thePlayer, 255, 0, 0)
							return
						end
					elseif itemID == 116 then -- it's ammo
						local itemExploded = explode(":", itemValue )
						if itemExploded[1] and itemExploded[2] then
							local given, ammo, why = exports.weapon:givePlayerAmmo( thePlayer, thePlayer, tonumber(itemExploded[1]), nil, tonumber(itemExploded[2]) )
							if not given then
								outputChatBox(why, thePlayer, 255, 0, 0)
								return
							end
						end
					else -- it's something else
						give, error = exports.global:giveItem(thePlayer, itemID, itemValue)
						
						if not give then
							outputChatBox(error, thePlayer, 255, 0, 0)
							return
						end
					end
					
					dealerItems[itemIndex] = {}
					setElementData(thePed, "dealer:items", dealerItems, true)
					
					triggerEvent("sendAme", thePlayer, "Compra un artículo al dealer ilegal.")
					
					exports["global"]:takeMoney(thePlayer, itemPrice)
				else
					outputChatBox("No tienes suficiente dinero para este artículo.", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addEvent("buyItemFromDealerPed", true)
addEventHandler("buyItemFromDealerPed", root, buyItemFromDealerPedFunction)