mysql = exports.mysql

freshWaterFishing = {
	-- this are simple colspheres, more detailed shapes are done with createcolpolygon
	{name="LSIA Pond", 1242.1015625, -2381.3720703125, 3.7960407733917, 45},
	{name="Glen Park", 1968.4658203125, -1197.6953125, 20.466375350952, 45},
	{name="Rodeo Park", 732.7763671875, -1261.970703125, 15.084814071655, 60},
	{name="Flint Swamp 1", -758.78125, -1965.5458984375, 4.6339178085327, 130},
	{name="Flint Swamp 2", -580.32421875, -1893.5380859375, 11.824242591858, 130},
}

noFishing = {
	-- this are simple colspheres, more detailed shapes are done with createcolpolygon
	{name="Random Pond SF", -2021.9375, -860.5537109375, 32.171875, 130},
	{name="Golf Pond SF", -2450.2744140625, -275.8525390625, 52.052127838135, 100},
	{name="Highway Pond SF", -2719.3994140625, -460.0595703125, 6.1736040115356, 100},
	{name="Park Pond SF 1", -2818.7509765625, 1077.0537109375, 27.7421875, 100},
	{name="Park Pond SF 2", -2806.087890625, 1162.0498046875, 20.3125, 100},
	{name="LV Casinos 1", 1957.9677734375, 1616.59765625, 22.7734375, 220},
	{name="LV Casinos 2", 2134.7763671875, 1288.4853515625, 7.8718404769897, 100},
	{name="LV Casinos 3", 2143.025390625, 1135.662109375, 13.504304885864, 100},
	{name="LV Motel", 2530.1181640625, 1568.328125, 8.4170799255371, 100},
	{name="LV Casino 4", 2099.5078125, 1918.1162109375, 10.049788475037, 70},
	{name="LV Motel 2", 1765.9404296875, 2809.525390625, 11.678007125854, 70},
	{name="Random LS Park Pond Thing", 2310.208984375, -1414.2900390625, 24.984937667847, 35},
}

local hookedFish = {}
local baitedHooks = {}

function createFishingCol()
	local fishingZones = #freshWaterFishing
	
	for k, value in ipairs(freshWaterFishing) do
		local col = createColSphere(value[1], value[2], value[3], value[4])
		setElementData(col, "fishing:id", k, true)
	end
	
	for k, value in ipairs(noFishing) do
		local col = createColSphere(value[1], value[2], value[3], value[4])
		setElementData(col, "fishing:no", true, true)
	end
	
	local fishingZones = fishingZones + 1
	local col = createColPolygon(0, 0, 
		113.45391082764, -1034.2491455078,
		176.05972290039, -901.69775390625,
		128.10482788086, -852.02807617188,
		-62.464599609375, -825.14825439453,
		-28.141513824463, -699.31170654297,
		138.91038513184, -506.19213867188,
		390.78570556641, -348.68209838867,
		523.33392333984, -310.72360229492,
		842.73150634766, -212.23196411133,
		1086.7805175781, -173.10890197754,
		1190.2204589844, -184.15927124023,
		1276.2844238281, -312.65869140625,
		1311.7661132812, -333.67440795898,
		1424.5474853516, -313.77755737305,
		1528.2810058594, -281.09759521484,
		1656.2243652344, -223.93226623535,
		1603.98046875, 38.443462371826,
		1534.7915039062, -35.897632598877,
		1492.6636962891, -162.88542175293,
		1351.7711181641, -182.30281066895,
		1243.3293457031, -111.37815093994,
		1171.6522216797, -48.190998077393,
		1063.4088134766, -37.406551361084,
		833.21246337891, -83.486381530762,
		505.51940917969, -197.69244384766,
		358.92797851562, -249.49905395508,
		218.64167785645, -338.64163208008,
		-65.362670898438, -448.5325012207,
		-243.50465393066, -275.97988891602,
		-523.67736816406, -245.37829589844,
		-862.16748046875, -238.23231506348,
		-952.3564453125, -249.72010803223,
		-982.38171386719, -433.04931640625,
		-564.73852539062, -402.52105712891,
		-436.07434082031, -461.67065429688,
		-381.76452636719, -681.27075195312,
		-316.27026367188, -784.05920410156,
		-234.45704650879, -875.18255615234,
		-138.32672119141, -944.2373046875,
		0.73874616622925, -999.17266845703,
		-11.162793159485, -1053.5203857422,
		-2.1330173015594, -1142.2100830078,
		-26.39467048645, -1279.3833007812,
		-5.0263609886169, -1372.4205322266,
		113.89694213867, -1292.1945800781,
		191.38793945312, -1134.6947021484
	)
	setElementData(col, "fishing:id", fishingZones, true)
	
	for k, v in pairs(getElementsByType("player")) do 
		if getElementData(v, "equipped") == "fishingrod" then
			triggerEvent("artifacts:toggle", v, v, "rod")
			setElementData(v, "equipped", nil)
			setElementData(v, "fishing:state", nil)
			setElementData(v, "fishing:reel:progress", nil)
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, createFishingCol)

local spawnedFishingRods = {}
function toggleFishingRod(thePlayer)
	if thePlayer then
		if spawnedFishingRods[thePlayer] then
			triggerEvent("artifacts:toggle", thePlayer, thePlayer, "rod")
			spawnedFishingRods[thePlayer] = nil
			setElementData(thePlayer, "equipped", nil)
		else
			if getPedWeapon(thePlayer) ~= 0 then
				outputChatBox("¡Tus manos deben estar vacías para equipar esto!", thePlayer, 255, 0, 0)
				return
			end
			
			triggerEvent("artifacts:toggle", thePlayer, thePlayer, "rod")
			spawnedFishingRods[thePlayer] = thePlayer
			setElementData(thePlayer, "equipped", "fishingrod")
			setElementData(thePlayer, "fishing:state", 0, true)
		end
	end
end

function baitTheHook(thePlayer)
	if not baitedHooks[thePlayer] then
		baitedHooks[thePlayer] = true
		outputChatBox("Pones cebo en el anzuelo.", thePlayer, 0, 255, 0)
		triggerEvent("sendAme", thePlayer, "pone cebo en su anzuelo.")
		return true
	else
		return false
	end
end

--Fishing Controls Start
function castRod(thePlayer, b, s, watercheck, onBoat)
	if not baitedHooks[thePlayer] then
		outputChatBox("¡No tienes cebo en el anzuelo!", thePlayer, 255, 0, 0)
		return
	end
	
	if getPedOccupiedVehicle(thePlayer) then
		outputChatBox("¡No puedes pescar mientras estás en un vehículo!", thePlayer, 255, 0, 0)
		return
	end
	
	local castState = getElementData(thePlayer, "fishing:state")
	
	if watercheck == "yes" then
	
	elseif watercheck == "no" then
		outputChatBox("Debes lanzar tu línea hacia el agua.", thePlayer, 255, 0, 0)
	elseif watercheck == "block" then
		outputChatBox("Debes tener un camino despejado para lanzar tu caña.", thePlayer, 255, 0, 0)
	else
		triggerClientEvent(thePlayer, "checkForWaterFishing", thePlayer)
		return
	end
	
	if watercheck == "yes" then
		if castState and (castState == 2) then
			-- STOP FISHING
			setElementData(thePlayer, "fishing:state", 1, true)
			triggerEvent("sendAme", thePlayer, "enrolla su línea.")
			--setElementData(thePlayer, "fishing:state", 0, true) -- 0 NOT FISHING
			
			setTimer(function()
				setElementData(thePlayer, "fishing:state", 0, true) -- 0 NOT FISHING
				
				setPedAnimation(thePlayer, false)
				
				if onBoat then
					--outputDebugString("on boat")
					executeCommandHandler("glue", thePlayer)
				else
					--outputDebugString("not on boat")
					setElementFrozen(thePlayer, false)
				end
			end,3050,1)
		else
			if castState == 1 then return end
			if castState == 3 then return end
			if castState == 4 then return end
			
			setElementData(thePlayer, "fishing:state", 1, true) -- 1 CASTING OR REELING
			triggerEvent("sendAme", thePlayer, "lanza su cebo.")
			if onBoat then
				--outputDebugString("on boat")
				executeCommandHandler("glue", thePlayer)
			else
				--outputDebugString("not on boat")
				setElementFrozen(thePlayer, true)
			end
			
			local hi = setPedAnimation(thePlayer, "SWORD", "sword_3", 150, false)
			if hi then
				setTimer(function() 
					setPedAnimationSpeed(thePlayer, "sword_3", 0.2 )
				end,50,1)
				
				setTimer(function()
					setElementData(thePlayer, "fishing:state", 2, true) -- 3 IDLE HOLD ROD
					setPedAnimation(thePlayer, "SWORD", "sword_IDLE", -1, true, false, false, true, 250, false)
				end,3000,1)
			end
			triggerClientEvent(thePlayer, "castRodClient", thePlayer)
		end
	end
end
addEvent("castFishingRod", true)
addEventHandler("castFishingRod", root, castRod)

function setFishingControls(theKey, oldValue, newValue)
    if (getElementType(source) == "player") and (theKey == "equipped") then
        if newValue == "fishingrod" then
			bindKey(source, "c", "down", castRod)
			
			triggerEvent("sendAme", source, "extiende su caña telescópica.")
			baitedHooks[source] = false
		elseif oldValue and oldValue == "fishingrod" then
			unbindKey(source, "c", "down", castRod)
			
			if getElementData(source, "fishing:state") and getElementData(source, "fishing:state") > 0 then
				setElementData(source, "fishing:state", nil, true)
				
				setPedAnimation(source, false)
				setElementFrozen(source, false)
			end
			
			triggerEvent("sendAme", source, "colapsa su caña telescópica.")
			baitedHooks[source] = false
		end
    end
end
addEventHandler("onElementDataChange", root, setFishingControls)

function fishOnLine()
	local thePlayer = source
	
	-- we add the item check here, so it happens before anything else
	math.randomseed(getTickCount());
	local chanceOfGettingItem = math.random(1, 10)
	if chanceOfGettingItem == 5 then -- 1/10 chance of receiving a item
		local itemName, fishItemID, itemValue, itemID = getRandomFishItem(thePlayer)
		hookedFish[thePlayer] = {name=itemName, id=fishItemID, weight=itemValue, itemID=itemID, isItem=true}
		setElementData(thePlayer, "currentfishweight", itemValue, true)

		setElementData(thePlayer, "fishing:state", 3, true) -- 3 SET HOOK
		
		setTimer(function()
			setElementData(thePlayer, "fishing:state", 4, true) -- 4 REELING
		end, 1500, 1)
		
		triggerEvent("sendAme", thePlayer, "la caña de pescar comienza a tirar.")
		outputChatBox("¡Crees que tienes una mordida!", thePlayer, 0, 255, 0)
		return
	end
	
	local fishName, fishType, fishID, fishWeight, fishItemID = getRandomFish(thePlayer)
	hookedFish[thePlayer] = {name=fishName, type=fishType, id=fishID, weight=fishWeight, itemID=fishItemID}
	setElementData(thePlayer, "currentfishweight", fishWeight, true)
	
	if fishType == "seaWaterTrophy" or fishType == "freshWaterTrophy" then -- is it a trophy fish we got from getRandomFish?
		setElementData(thePlayer, "trophyfishon", true, true)
	end
	
	setElementData(thePlayer, "fishing:state", 3, true) -- 3 SET HOOK
	
	setTimer(function()
		setElementData(thePlayer, "fishing:state", 4, true) -- 4 REELING
	end, 1500, 1)
	
	triggerEvent("sendAme", thePlayer, "la caña de pescar comienza a tirar.")
	outputChatBox("¡Tienes una mordida!", thePlayer, 0, 255, 0)
end
addEvent("fishOnLine", true)
addEventHandler("fishOnLine", getRootElement(), fishOnLine)

function pickFishUp(thePlayer)
	local theFish = hookedFish[thePlayer]
	if theFish then
		setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
		triggerEvent("sendAme", thePlayer, "se agacha y recoge un "..theFish.name.." del agua.")
		
		triggerClientEvent(thePlayer, "showCatchGUI", thePlayer, hookedFish[thePlayer])
	end
end
addEvent("pickFishUp", true)
addEventHandler("pickFishUp", root, pickFishUp)

function throwFishBack(thePlayer)		
	local theFish = hookedFish[thePlayer]
	if theFish then
		baitedHooks[thePlayer] = false -- remove bait
		
		outputChatBox("Pones el "..theFish.name.." que pesa "..theFish.weight.."lb(s) de vuelta.", thePlayer, 0, 255, 0)
		triggerEvent("sendAme", thePlayer, "se agacha y pone el "..theFish.name.." de vuelta en el agua.")
		
		hookedFish[thePlayer] = nil
		setElementData(thePlayer, "currentfishweight", nil, true)
		setElementData(thePlayer, "trophyfishon", false, true)
		setElementData(thePlayer, "fishing:state", 0, true)
		
		setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
		setTimer(function()
			setPedAnimation(thePlayer, false)
			setElementFrozen(thePlayer, false)
		end,3050,1)
	end
end
addEvent("throwFishBack", true)
addEventHandler("throwFishBack", root, throwFishBack)


function takeFish(thePlayer)		
	local theFish = hookedFish[thePlayer]
	if theFish then
		baitedHooks[thePlayer] = false -- remove bait

		triggerEvent("sendAme", thePlayer, "se queda con el "..theFish.name..".")
		
		local metadata = {}
		if theFish.isItem then
			metadata = {
			['item_name'] = theFish.name, 
			['model'] = 1271, 
			['scale'] = 1 }
		end
		
		local give, reason = exports.global:giveItem(thePlayer, theFish.itemID, theFish.weight, metadata)
		if not give then
			-- v1.1
			createDroppedFish(thePlayer, theFish)
			
			outputChatBox("¡Tu inventario está lleno!", thePlayer, 255, 0, 0)
		end
		
		hookedFish[thePlayer] = nil
		setElementData(thePlayer, "currentfishweight", nil, true)
		setElementData(thePlayer, "trophyfishon", false, true)
		
		setElementData(thePlayer, "fishing:state", 0, true)
		setPedAnimation(thePlayer, false)
		setElementFrozen(thePlayer, false)
	end
end
addEvent("takeFish", true)
addEventHandler("takeFish", root, takeFish)

function lostFish(thePlayer)
	local theFish = hookedFish[thePlayer]
	if theFish then
		local chanceOfBaitLoss = math.random(1, 4)
		if chanceOfBaitLoss == 2 then
			baitedHooks[thePlayer] = false -- remove bait
			outputChatBox("¡Tu captura se soltó del anzuelo y perdiste tu cebo!", thePlayer, 0, 255, 0)
		else
			outputChatBox("¡Tu captura se soltó del anzuelo!", thePlayer, 0, 255, 0)
		end
		triggerEvent("sendAme", thePlayer, "la línea de pesca se afloja.")
		
		hookedFish[thePlayer] = nil
		setElementData(thePlayer, "currentfishweight", nil, true)
		setElementData(thePlayer, "trophyfishon", false, true)
		
		setElementData(thePlayer, "fishing:state", 0, true)
		setPedAnimation(thePlayer, false)
		setElementFrozen(thePlayer, false)
	end
end
addEvent("lostFishRod", true)
addEventHandler("lostFishRod", root, lostFish)

function cancelFishingOnSwitch()
	if getElementData(source, "fishing:state") and getElementData(source, "fishing:state") > 0 then
		setElementData(source, "fishing:state", 0, true)
		triggerEvent("artifacts:toggle", source, source, "rod")
		setElementData(source, "equipped", nil)
		
		baitedHooks[source] = false
		hookedFish[source] = false
		setElementData(source, "currentfishweight", nil, true)
		setElementData(source, "trophyfishon", false, true)
	end
end
addEventHandler("onPlayerChangeCharacter", root, cancelFishingOnSwitch)

function createDroppedFish(thePlayer, theFish)
	local itemID = theFish.itemID
	local itemValue = theFish.weight
	local x, y, z = getElementPosition(thePlayer)
	local dimension = getElementDimension(thePlayer)
	local interior = getElementInterior(thePlayer)
	local rz2 = -1
	local z = z-0.5
	local creator = getElementData(thePlayer, "dbid")
	local protected = 0
	local modelid = exports['item-system']:getItemModel(itemID, itemValue)
	local rx, ry, rz, zoffset = exports['item-system']:getItemRotInfo(itemID)
	local insert = mysql:query_insert_free("INSERT INTO `worlditems` SET `itemid`='"..tostring(itemID).."',`itemvalue`='"..tostring(itemValue):gsub("'","''").."', `x`='"..tostring(x).."', `y`='"..tostring(y).."', `z`='"..tostring(z).."', `dimension`='"..tostring(dimension).."', `interior`='"..tostring(interior).."', `rz`='"..tostring(rz2).."', `creator`='"..tostring(creator).."' ") or false

	if insert then
		exports["item-world"]:loadOneWorldItemFromID(insert)
	end
end
