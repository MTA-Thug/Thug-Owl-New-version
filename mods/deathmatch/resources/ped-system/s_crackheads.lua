crackheadPedsSpawned = {}
crackheadPedsDespawnTimers = {}

crackheadPedsRespawnTimers = {}

function doCrackheadStuffToPedOnSpawn(thePed, theType)
	--selected drug and wanted quantity and set it
	local selectedDrug = nil
	if theType then
		if theType == 2 then
			setElementModel(thePed, edgySkins[math.random(1, #edgySkins)])
			selectedDrug = drugIDs["edgy"][math.random(1, #drugIDs["edgy"])]
			setElementData(thePed, "addictType", "edgy", true)
			setPedAnimation(thePed, "GANGS", drugSellerAnimations[math.random(1, #drugSellerAnimations)], -1)
		end
	else
		setElementModel(thePed, crackheadSkins[math.random(1, #crackheadSkins)])
		selectedDrug = drugIDs["crackhead"][math.random(1, #drugIDs["crackhead"])]
		setElementData(thePed, "addictType", "crackhead", true)
		setPedAnimation(thePed, "CRACK", drugBuyerAnimations[math.random(1, #drugBuyerAnimations)], -1)
	end
	setElementData(thePed, "drugtype", selectedDrug.id, true)
	setElementData(thePed, "drugamount", math.random(selectedDrug.minAmount, selectedDrug.maxAmount), true)
				
	crackheadPedsSpawned[thePed] = thePed
	crackheadPedsDespawnTimers[thePed] = setTimer(function()
		removeCrackheadPed(thePed)
	end, 1000 * 60 * math.random(1, 45), 1)
end

function removeCrackheadPed(thePed)
	if isElement(thePed) then		
		local x, y, z = getElementPosition(thePed)
		local nearbyPlayers = getElementsWithinRange(x, y, z, 10, "player")
		
		if nearbyPlayers and #nearbyPlayers > 0 then -- check for nearby players, if nearby dont respawn them yet, do it in like 5 mins
			crackheadPedsDespawnTimers[thePed] = setTimer(function()
				removeCrackheadPed(thePed)
			end, 1000 * 60 * math.random(1, 5), 1)
		else
			if isTimer(crackheadPedsDespawnTimers[thePed]) then
				killTimer(crackheadPedsDespawnTimers[thePed])
			end
			crackheadPedsDespawnTimers[thePed] = nil
			
			local dbid = tonumber(getElementData(thePed, "dbid"))
			
			if crackheadPedsSpawned[thePed] then
				if isElement(thePed) then
					destroyElement(thePed)
				end
				
				crackheadPedsSpawned[thePed] = nil
			end
			
			crackheadPedsRespawnTimers[dbid] = setTimer(function()
				loadOnePed(dbid)
			end, 1000 * 60 * math.random(10, 45), 1)
		end
		--end, 1000 * math.random(10, 45), 1)
	end
end

--SELLING STUFF
function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

function playTalkCrackheadAnimation(thePlayer, theCrackhead)
	if thePlayer and theCrackhead then
		local x,y,z 	= getElementPosition(thePlayer)
		local vx,vy,vz 	= getElementPosition(theCrackhead)
		
		setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))

		triggerEvent("sendAme", thePlayer, "Habla con el adicto a las drogas")
		
		exports["global"]:applyAnimation(thePlayer, "GANGS", drugSellerAnimations[math.random(1, #drugSellerAnimations)], 1500, true, false, false, true, 500, true)
	end
end
addEvent("playTalkCrackheadAnimation", true)
addEventHandler("playTalkCrackheadAnimation", root, playTalkCrackheadAnimation)

local randomFuckOffMessages = {
	"Espera, no te he visto por aquí antes...?",
	"Espera, ¿quién eres? ¿Cómo puedo confiar en ti?",
}

function sellDrugsToCrackhead(thePlayer, theCrackhead, drugID, drugAmount)
	if thePlayer and theCrackhead then
		local druggyType = getElementData(theCrackhead, "addictType")

		if druggyType and exports["item-system"]:takeItem(thePlayer, drugIDs[druggyType][drugID].itemID, drugAmount) then			
			local x,y,z 	= getElementPosition(thePlayer)
			local vx,vy,vz 	= getElementPosition(theCrackhead)
			
			setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))
			
			triggerEvent("sendAme", thePlayer, "Realiza un intercambio con el adicto a las drogas.")
			
			if drugAmount > 1 then
				gramOrGrams = "grams"
			else
				gramOrGrams = "gram"
			end
			
			exports["global"]:applyAnimation(thePlayer, "DEALER", "DEALER_DEAL", 3000, true, false, false, true, 500, true)
			
			exports["global"]:giveMoney(thePlayer, drugIDs[druggyType][drugID].price * drugAmount)
			
			setElementData(theCrackhead, "gotdrugs", true, true)
		end
	end
end
addEvent("sellDrugsToCrackhead", true)
addEventHandler("sellDrugsToCrackhead", root, sellDrugsToCrackhead)