local mysql = exports["mysql"]

local minerDeliverCol = createColSphere(90.048828125, -304.7578125, 1.578125, 12)
addEventHandler("onColShapeHit", minerDeliverCol, function(hitElement, matchingDimension)
	if getElementType(hitElement) == "vehicle" then
		local job = getElementData(hitElement, "job")
		
		if job and job == 8 then
			local driver = getVehicleOccupants(hitElement)[0]
			
			if driver then
				local minerData = getElementData(driver, "miner:working")
				
				if minerData and minerData.payload then
					processPlayerPayload(driver, hitElement)
				end
			end
		end
	end
end, false)

local payloadProcessTimers = {}

function processPlayerPayload(thePlayer, theVehicle)
	if thePlayer and isElement(thePlayer) and theVehicle and isElement(theVehicle) then
		outputChatBox("¡Bienvenido a Red County Aggregates! Vamos a procesar tu carga...", thePlayer, 0, 255, 0)
		outputChatBox("¡Esto puede tardar un momento!", thePlayer, 0, 255, 0)
		
		toggleAllControls(thePlayer, false)
		setElementFrozen(thePlayer, true)
		
		payloadProcessTimers[thePlayer] = setTimer(function(thePlayer, theVehicle)
			toggleAllControls(thePlayer, true)
			setElementFrozen(thePlayer, false)
			
			local minerData = getElementData(thePlayer, "miner:working")
			local currentPayload = minerData.payload
			
			if currentPayload <= minimumPayload then -- not enough
				outputChatBox("Lo siento, ¡eso no es suficiente roca para nosotros! Por favor, mina más y vuelve.", thePlayer, 255, 0, 0)
			else
				local money = calculatePayment(currentPayload, maximumPayload, maximumPayout)
				local giveBonus = false
				if currentPayload == maximumPayload then
					money = money + maximumBonus
					giveBonus = true
				end
				
				exports["global"]:giveMoney(thePlayer, money)
				
				minerData.payload = 0
				setElementData(thePlayer, "miner:working", minerData, true)
				
				outputChatBox("¡Eso está genial, gracias! Has recibido $"..exports["global"]:formatMoney(money)..".", thePlayer, 0, 255, 0)
				
				if giveBonus then
					outputChatBox("Por entregar la carga máxima, has recibido un bono de $"..exports["global"]:formatMoney(maximumBonus)..".", thePlayer, 0, 255, 0)
				end
			end
			
			payloadProcessTimers[thePlayer] = nil
		end, math.random(3000, 6000), 1, thePlayer, theVehicle)
	end
end


local minerEmployeeCarpark = createColPolygon(0, 0,
664.2451171875, 885.19921875,
686.03125, 874.919921875,
700.6376953125, 862.1767578125,
702.3310546875, 881.3193359375,
702.224609375, 894.1103515625,
698.7314453125, 903.748046875,
693.1826171875, 911.8994140625,
688.6630859375, 921.3896484375,
662.9677734375, 905.328125)

local minerWorkCarpark = createColPolygon(0, 0,
586.5927734375, 942.1328125,
591.0869140625, 933.8515625,
589.5908203125, 924.5205078125,
579.376953125, 916.974609375,
565.7734375, 912.9091796875,
561.3974609375, 911.755859375,
541.5087890625, 911.509765625,
528.236328125, 915.20703125,
530.3779296875, 926.2138671875,
542.1796875, 932.5458984375, 
570.2099609375, 938.447265625
)

local minerStartPed = createPed(260, 669.8583984375, 925.8779296875, -40.851329803467, 133)
setElementData(minerStartPed, "rpp.npc.type", "miner.foreman")
setElementData(minerStartPed, "name", "Jerry Maldonado")

minerRockSpawnPositions = {
	-- 30 spawns so far
	{539.9521484375, 833.25, -40.387092590332},
	{500.8994140625, 856.6162109375, -30.429237365723},
	{514.2646484375, 969.5205078125, -24.139505386353},
	{728.251953125, 919.4140625, -19.329504013062},
	{785.18359375, 819.3974609375, 5.4454107284546},
	{494.6455078125, 804.6328125, -21.95560836792},
	{501.60546875, 781.986328125, -21.452960968018},
	{459.42578125, 889.611328125, -27.546491622925},
	{470.751953125, 869.39453125, -28.783658981323},
	{596.275390625, 807.126953125, -31.341732025146},
	{596.916015625, 812.861328125, -31.57474899292},
	{728.17578125, 761.869140625, -7.4366760253906},
	{745.45703125, 776.6943359375, -7.4528312683105},
	{769.123046875, 873.5908203125, -1.8968424797058},
	{760.814453125, 904.2001953125, -1.7119131088257},
	{748.201171875, 932.4501953125, -7.4524116516113},
	{739.4599609375, 950.603515625, -7.4493179321289},
	{668.2041015625, 960.0771484375, -12.60703086853},
	{671.2666015625, 977.9853515625, -12.703125},
	{693.2783203125, 969.1357421875, -13.2121925354},
	{727.181640625, 873.060546875, -26.769561767578},
	{720.337890625, 894.8671875, -26.957887649536},
	{695.640625, 820.853515625, -30.036350250244},
	{690.7265625, 836.638671875, -30.165557861328},
	{542.8974609375, 825.0234375, -29.022134780884},
	{549.8173828125, 826.2275390625, -29.874114990234},
	{536.859375, 944.2783203125, -24.122501373291},
	{530.861328125, 980.58203125, -8.9946899414062},
	{519.3974609375, 998.2578125, -9.7329158782959},
	{732.61328125, 962.755859375, 5.8885221481323},
	{657.58984375, 737.107421875, -10.557460784912},
	{465.6640625, 818.76171875, -8.9498662948608},
	{508.994140625, 817.841796875, -9.6847858428955},
	{459.123046875, 819.6767578125, -0.54084557294846},
	{461.1455078125, 840.8359375, -2.3233623504639},
	{459.44140625, 916.3896484375, -18.497367858887},
	{481.982421875, 958.3759765625, 5.4562520980835},
	{461.4921875, 971.32421875, 5.5711879730225},
	{673.6435546875, 1009.2607421875, 5.8001327514648},
	{765.0693359375, 829.3916015625, -7.3687558174133},
	{637.53515625, 807.30859375, -42.946960449219},
	{667.8466796875, 817.2607421875, -42.947441101074},
	{598.0009765625, 834.5615234375, -42.896480560303},
	{527.626953125, 911.423828125, -42.953125},
	{499.08203125, 964.7548828125, -14.545252799988},
	{513.4306640625, 956.857421875, -14.270906448364},
	{478.97265625, 858.7822265625, -16.849901199341},
	{561.2783203125, 797.201171875, -28.003160476685},
}

minerRocksCreated = {}
miningPlayerActions = {}

function onMinerResourceStart()
	--
	local db = exports.mysql:getConn('mta_owl')
		
	local query = dbQuery(db, "DESCRIBE characters")
	local result = dbPoll(query, -1)

	local hasMinerInfo = false

	for _, row in ipairs(result) do
		if row.Field == "minerinfo" then
			hasMinerInfo = true
		end
	end

	if not hasMinerInfo then
		dbExec(db, "ALTER TABLE characters ADD COLUMN minerinfo TEXT")
		
		outputDebugString("[Reload.Lv Miner Job] Created 'minerinfo' column in 'characters' MySQL Table.")
	end
	--
	
	local mins = getRealTime().minute
	local minutes = 60 - mins
	
	setTimer(checkEmployeeCarPark, 60000*minutes, 1, false)
	checkEmployeeCarPark()
	
	cycleRockSpawns(true)
	setTimer(cycleRockSpawns, (1000*60)*rockRespawnMinutesInterval, 1, false)
end
addEventHandler("onResourceStart", resourceRoot, onMinerResourceStart)

function cycleRockSpawns(forceSpawnAll)
	for k, pos in pairs(minerRockSpawnPositions) do
		if not minerRocksCreated[k] then
			local chanceOfSpawn = math.random(chanceIn10RockRespawn, 10)
			
			if forceSpawnAll or chanceOfSpawn >= chanceIn10RockRespawn then 
				minerRocksCreated[k] = {}
				
				-- add info stuff here, create the rock etc.
				local randomRockType = getRandomRockType()
				
				if randomRockType then
					minerRocksCreated[k].object = createObject(randomRockType.model, pos[1], pos[2], pos[3]-1)
					minerRocksCreated[k].weight = math.random(randomRockType.minWeight, randomRockType.maxWeight)
					
					setElementData(minerRocksCreated[k].object, "miner:rockid", k, true)
					setElementData(minerRocksCreated[k].object, "miner:weight", minerRocksCreated[k].weight, true)
					setElementFrozen(minerRocksCreated[k].object, true)
					setElementRotation(minerRocksCreated[k].object, 0, 0, math.random(1, 360))
				end
			end
		end
	end
end

function checkEmployeeCarPark()	
	local vehicles = getElementsWithinColShape(minerEmployeeCarpark, "vehicle")
	
	if vehicles then
		for k, vehicle in pairs(vehicles) do
			-- check em for a owner, not temp veh etc
			local dbid = getElementData(vehicle, "dbid")
			local owner = getElementData(vehicle, "owner")
			
			if dbid and dbid > 0 and owner and owner > 0 then
				local carOwner = exports.pool:getElement("playerByDbid", tonumber(owner))
				if carOwner then
					exports["bank"]:takeBankMoney(carOwner, parkingFeePerHour)
					exports["bank"]:addBankTransactionLog(owner, false, parkingFeePerHour, 6, "Miner Parking")
				else
					mysql:query_free("UPDATE `characters` SET `bankmoney` = GREATEST(bankmoney - " .. parkingFeePerHour .. ", 0) WHERE `id` = '"..owner.."'") 
					exports["bank"]:addBankTransactionLog(owner, false, parkingFeePerHour, 6, "Miner Parking")
				end
			end
		end
	end
end

function getAFreeMinerTruck(thePlayer)
	local vehicles = getElementsWithinColShape(minerWorkCarpark, "vehicle")
	
	if vehicles then
		for k, vehicle in pairs(vehicles) do
			if not getElementData(vehicle, "miner:assigned") and getElementData(vehicle, "job") == minerJobID then
				setElementData(vehicle, "miner:assigned", thePlayer, true)
				
				return getElementData(vehicle, "dbid"), vehicle
			end
		end
	end
	
	return false
end

function startMinerWorking(thePlayer)
	if thePlayer and isElement(thePlayer) and not getElementData(thePlayer, "miner:working") then
		local minerTruckID, minerTruck = getAFreeMinerTruck()
		
		if not minerTruckID then
			showMinerNoTrucks(thePlayer)
			
			return
		end
		
		if not exports["item-system"]:hasItem(thePlayer, pickaxeItemID) then
			exports.global:giveItem( thePlayer, 337, 1 )
			
			return
		end
		
		local minerData = {}
		minerData.vehID = minerTruckID
		minerData.veh = minerTruck
		minerData.payload = 0
		
		setElementData(thePlayer, "miner:working", minerData, true)
		
		showMinerStartWorking(thePlayer)
		exports.global:giveItem( thePlayer, 337, 1 )
		
		triggerEvent("sendAme", thePlayer, "marca su entrada.")
	end
end
addEvent("startMinerWorkingEvent", true)
addEventHandler("startMinerWorkingEvent", root, startMinerWorking)

function stopMinerWorking(thePlayer, force)
	if thePlayer and isElement(thePlayer) then
		local workData = getElementData(thePlayer, "miner:working")
		
		if workData then
			showMinerStopWorking(thePlayer)
			
			-- remove miner truck
			local vehicle = exports.pool:getElement("vehicle", tonumber(workData.vehID))
			if vehicle then
				setElementData(vehicle, "miner:assigned", false, true)
				
				if not isElementWithinColShape(vehicle, minerWorkCarpark) then
					outputChatBox("Has recibido una multa de $"..exports["global"]:formatMoney(nonReturnFineAmount).." por no devolver el camión.", thePlayer, 255, 0, 0)
					
					exports["bank"]:takeBankMoney(thePlayer, nonReturnFineAmount)
					
					respawnVehicle(vehicle)
				end
			end
			
			setElementData(thePlayer, "miner:working", false, true)
			
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].timer and isTimer(miningPlayerActions[thePlayer].timer) then killTimer(miningPlayerActions[thePlayer].timer) end
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].pick and isElement(miningPlayerActions[thePlayer].pick) then destroyElement(miningPlayerActions[thePlayer].pick) end
			miningPlayerActions[thePlayer] = nil
			
			if not force then
				triggerEvent("sendAme", thePlayer, "marca la salida del trabajo.")
				exports.global:takeItem( thePlayer, 337, 1 )

			end
		end
	end
end
addEvent("stopMinerWorkingEvent", true)
addEventHandler("stopMinerWorkingEvent", root, stopMinerWorking)

function mineARock(thePlayer, theRock)
	if thePlayer and isElement(thePlayer) and theRock and isElement(theRock) then
		setElementFrozen(thePlayer, true)
		
		setPedAnimation(thePlayer, "baseball", "Bat_4", -1, true, false, false, false, 250, false)
		setPedAnimationSpeed(thePlayer, "Bat_4", 0.01)
		
		miningPlayerActions[thePlayer] = {}
		miningPlayerActions[thePlayer].pick = createObject(1337, 0, 0, 0)
		setElementData(miningPlayerActions[thePlayer].pick, "objectID", pickaxeObjectID, true)
		exports.pAttach:attach(miningPlayerActions[thePlayer].pick, thePlayer, "weapon")
		
		setElementData(theRock, "miner:beingmined", true, true)
		
		local x, y, z = getElementPosition(thePlayer)
		local rx, ry, rz = getElementPosition(theRock)
		local rotation = findRotation(x, y, rx, ry)
		setElementRotation(thePlayer, 0, 0, rotation)
		
		miningPlayerActions[thePlayer].timer = setTimer(function(thePlayer)
			setElementFrozen(thePlayer, false)
			setPedAnimation(thePlayer)
			
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].pick and isElement(miningPlayerActions[thePlayer].pick) then destroyElement(miningPlayerActions[thePlayer].pick) end
			miningPlayerActions[thePlayer] = nil
			
			local rockID = getElementData(theRock, "miner:rockid")
			local rockWeight = getElementData(theRock, "miner:weight")
			if rockWeight and rockID and minerRocksCreated[rockID] and minerRocksCreated[rockID].object then
				triggerEvent("sendAme", thePlayer, "mina una roca de "..rockWeight.."kg y la pone en su camión.")
				
				if isElement(minerRocksCreated[rockID].object) then
					destroyElement(minerRocksCreated[rockID].object) 
				end
				
				minerRocksCreated[rockID] = nil
				
				local currentMinerData = getElementData(thePlayer, "miner:working")
				
				if currentMinerData and currentMinerData.payload then
					currentMinerData.payload = currentMinerData.payload + rockWeight
					
					--currentMinerData.payload = currentMinerData.payload + 500
					
					if currentMinerData.payload > maximumPayload then
						currentMinerData.payload = maximumPayload
					end
					
					setElementData(thePlayer, "miner:working", currentMinerData, true)
				end
				
				-- add chance of getting random gems or something
				
				showMinerStats(thePlayer)
			end
		end, math.random(5000, 10000), 1, thePlayer)
	end
end
addEvent("mineARockEvent", true)
addEventHandler("mineARockEvent", root, mineARock)


function showMinerStartWorking(thePlayer)
	if thePlayer then
		local minerData = getElementData(thePlayer, "miner:working")
		
		if minerData then
			local isOverlayDisabled = getElementData(thePlayer, "hud:isOverlayDisabled")
			local info = {}
			
			if isOverlayDisabled then
				outputChatBox(" Trabajo Iniciado ", thePlayer)
				outputChatBox("", thePlayer)
				outputChatBox(" - ¡Hora de comenzar a trabajar!", thePlayer)
				outputChatBox(" - Se te ha asignado el Camión ID "..minerData.vehID, thePlayer)
			else
				table.insert(info, {" Trabajo Iniciado"})
				table.insert(info, {""})
				table.insert(info, {" - ¡Hora de comenzar a trabajar!"})
				table.insert(info, {" - Se te ha asignado el Camión ID "..minerData.vehID.."."})
			end
			
			if not isOverlayDisabled then
				triggerClientEvent(thePlayer, "hudOverlay:drawOverlayTopRight", thePlayer, info) 
			end
		end
	end
end

function showMinerStopWorking(thePlayer)
	if thePlayer then
		local minerData = getElementData(thePlayer, "miner:working")
		
		if minerData then
			local isOverlayDisabled = getElementData(thePlayer, "hud:isOverlayDisabled")
			local info = {}
			
			if isOverlayDisabled then
				outputChatBox(" Trabajo Detenido ", thePlayer)
				outputChatBox("", thePlayer)
				outputChatBox(" - ¡Hasta mañana!", thePlayer)
				outputChatBox(" - Tu progreso de trabajo ha sido borrado.", thePlayer)
			else
				table.insert(info, {" Trabajo Detenido"})
				table.insert(info, {""})
				table.insert(info, {" - ¡Hasta mañana!"})
				table.insert(info, {" - Tu progreso de trabajo ha sido borrado."})
			end
			
			if not isOverlayDisabled then
				triggerClientEvent(thePlayer, "hudOverlay:drawOverlayTopRight", thePlayer, info) 
			end
		end
	end
end

function showMinerNoTrucks(thePlayer)
	if thePlayer then
		local isOverlayDisabled = getElementData(thePlayer, "hud:isOverlayDisabled")
		local info = {}
		
		if isOverlayDisabled then
			outputChatBox(" No Hay Trabajo Disponible ", thePlayer)
			outputChatBox("", thePlayer)
			outputChatBox(" - ¡Lo siento, no hay trabajo disponible en este momento!", thePlayer)
			outputChatBox(" - Vuelve más tarde.", thePlayer)
		else
			table.insert(info, {"  No Hay Trabajo Disponible"})
			table.insert(info, {""})
			table.insert(info, {" - ¡Lo siento, no hay trabajo disponible en este momento!"})
			table.insert(info, {" - Vuelve más tarde."})
		end
		
		if not isOverlayDisabled then
			triggerClientEvent(thePlayer, "hudOverlay:drawOverlayTopRight", thePlayer, info) 
		end
	end
end

function showMinerRequirePick(thePlayer)
	if thePlayer then
		local isOverlayDisabled = getElementData(thePlayer, "hud:isOverlayDisabled")
		local info = {}
		
		if isOverlayDisabled then
			outputChatBox(" ¡Necesitas una Pala! ", thePlayer)
			outputChatBox("", thePlayer)
			outputChatBox(" - ¡Parece que te falta una pala!", thePlayer)
			outputChatBox(" - Visita una tienda y compra una, luego vuelve a trabajar.", thePlayer)
		else
			table.insert(info, {"  ¡Necesitas una Pala!"})
			table.insert(info, {""})
			table.insert(info, {" - ¡Parece que te falta una pala!"})
			table.insert(info, {" - Visita una tienda y compra una, luego vuelve a trabajar."})
		end
		
		if not isOverlayDisabled then
			triggerClientEvent(thePlayer, "hudOverlay:drawOverlayTopRight", thePlayer, info) 
		end
	end
end

function showMinerStats(thePlayer)
	if thePlayer then
		local minerData = getElementData(thePlayer, "miner:working")
		
		if minerData then
			local isOverlayDisabled = getElementData(thePlayer, "hud:isOverlayDisabled")
			local info = {}
			
			if isOverlayDisabled then
				outputChatBox(" Estadísticas del Minero: ", thePlayer)
				outputChatBox("   - Camión ID: "..minerData.vehID, thePlayer)
				outputChatBox("   - Carga: "..minerData.payload.."/"..maximumPayload.."kg", thePlayer)
				outputChatBox("", thePlayer)
				
				if minerData.payload >= minimumPayload then
					outputChatBox("   ¡Eres elegible para entregar tu carga!", thePlayer)
				else
					outputChatBox("   No eres elegible para entregar tu carga en este momento.", thePlayer)
				end
			else
				table.insert(info, {" Estadísticas del Minero: "})
				table.insert(info, {"   - Camión ID: "..minerData.vehID})
				table.insert(info, {"   - Carga: "..minerData.payload.."/"..maximumPayload.."kg"})
				table.insert(info, {""})
				
				if minerData.payload >= minimumPayload then
					table.insert(info, {"   ¡Eres elegible para entregar tu carga!"})
				else
					table.insert(info, {"   No eres elegible para entregar tu carga en este momento."})
				end
			end
			
			if not isOverlayDisabled then
				triggerClientEvent(thePlayer, "hudOverlay:drawOverlayTopRight", thePlayer, info) 
			end
		end
	end
end
addCommandHandler("minero", showMinerStats)


local crashedPlayers = {}

function onPlayerQuitMining(quitType, reason)
	local thePlayer = source
	local workData = getElementData(thePlayer, "miner:working")
	
	if workData then
		if quitType == "Unknown" or quitType == "Bad Connection" or quitType == "Timed out" then -- player crashed or timed out
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].timer and isTimer(miningPlayerActions[thePlayer].timer) then killTimer(miningPlayerActions[thePlayer].timer) end
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].pick and isElement(miningPlayerActions[thePlayer].pick) then destroyElement(miningPlayerActions[thePlayer].pick) end
			miningPlayerActions[thePlayer] = nil
			
			local charName = getPlayerName(thePlayer)
			crashedPlayers[charName] = {}
			crashedPlayers[charName].data = table.copy(workData)
			crashedPlayers[charName].timer = setTimer(function(charName) -- timer to remove them if they don't come back
				if crashedPlayers[charName] then
					local vehicle = exports.pool:getElement("vehicle", tonumber(crashedPlayers[charName].data.vehID))
					if vehicle then
						setElementData(vehicle, "miner:assigned", false, true)
						respawnVehicle(vehicle)
					end
					
					crashedPlayers[charName] = nil
				end
			end, (1000*60)*crashRecoveryMinutes, 1, charName)
			
			setElementData(thePlayer, "miner:working", false, true)
		else -- shit to do if player didn't possibly timeout
			local vehicle = exports.pool:getElement("vehicle", tonumber(workData.vehID))
			if vehicle then
				setElementData(vehicle, "miner:assigned", false, true)
				respawnVehicle(vehicle)
			end
			
			setElementData(thePlayer, "miner:working", false, true)
		
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].timer and isTimer(miningPlayerActions[thePlayer].timer) then killTimer(miningPlayerActions[thePlayer].timer) end
			if miningPlayerActions[thePlayer] and miningPlayerActions[thePlayer].pick and isElement(miningPlayerActions[thePlayer].pick) then destroyElement(miningPlayerActions[thePlayer].pick) end
			miningPlayerActions[thePlayer] = nil
		end
	end
end
addEventHandler("onPlayerQuit", root, onPlayerQuitMining)
addEventHandler("accounts:characters:change", root, onPlayerQuitMining)

function checkForMinerData()
	-- Vamos a retrasarlo 2 segundos para asegurarnos de que todo esté configurado, como el dbid, etc.
	local thePlayer = source
	
	setTimer(function(thePlayer)
		local dbid = getElementData(thePlayer, "dbid")
		local loggedin = getElementData(thePlayer, "loggedin")
		
		if dbid and loggedin and loggedin == 1 then
			local charName = getPlayerName(thePlayer)
			
			if crashedPlayers[charName] then
				setElementData(thePlayer, "miner:working", table.copy(crashedPlayers[charName].data), true)
				
				if crashedPlayers[charName].timer and isTimer(crashedPlayers[charName].timer) then killTimer(crashedPlayers[charName].timer) end
				
				outputChatBox("¡Tus datos de trabajo de minería han sido restaurados!", thePlayer, 0, 255, 0)
				
				showMinerStats(thePlayer)
			end
		end
	end, 2000, 1, thePlayer)
end
addEventHandler("onPlayerSpawn", root, checkForMinerData)
