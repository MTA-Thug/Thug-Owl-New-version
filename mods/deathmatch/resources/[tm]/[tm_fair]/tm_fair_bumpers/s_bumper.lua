local bumperCarsSpawned = {}
local bumperCarsTimers = {}
local sparkTimers = {}

bumperArena = createObject(bumperArenaModelID, bumperArenaInfo.x, bumperArenaInfo.y, bumperArenaInfo.z, 0, 0, bumperArenaInfo.rot)
setElementInterior(bumperArena, bumperArenaInfo.int)
setElementDimension(bumperArena, bumperArenaInfo.dim)

local arenaElement = createElement("bumper-arena")
setElementData(arenaElement, "obj", bumperArena, true)

local randomBumperColours = {
	{64, 137, 255},
	{147, 255, 5},
	{0, 255, 128},
	{255, 191, 0},
	{255, 38, 0},
	{157, 0, 255},
	{255, 0, 238},
	{255, 255, 255},
	{20, 20, 20},
}

function createBumperCars()
	if maxBumperCount < 1 then
		maxBumperCount = 1 
	elseif maxBumperCount > 11 then
		maxBumperCount = 11 
	end
	
	for i=1, maxBumperCount do
		if i ~= 6 then
			if not bumperCarsSpawned[i] then
				local spawnStartX, spawnStartY, spawnStartZ = getPositionFromElementOffset(bumperArena, -6, 14.5 - (i*2.4), 1)
				
				local veh = createVehicle(457, spawnStartX, spawnStartY, spawnStartZ, 0, 0, bumperArenaInfo.rot-90)
				
				if veh then
					local randomColour = randomBumperColours[math.random(1, #randomBumperColours)]
					local randomColour2 = randomBumperColours[math.random(1, #randomBumperColours)]
					
					setVehicleColor(veh, randomColour[1], randomColour[2], randomColour[3], randomColour2[1], randomColour2[2], randomColour2[3])
					
					setElementData(veh, "fuel", 100, true)
					setElementData(veh, "engine", 1, true)
					setElementData(veh, "dbid", -6000-i, true)
					
					setVehicleHandling(veh, "engineInertia", 3)
					setVehicleHandling(veh, "engineAcceleration", 8)
					setVehicleHandling(veh, "maxVelocity", 50)
					setVehicleHandling(veh, "steeringLock", 60)
					setVehicleHandling(veh, "driveType", "awd")
					setVehicleDamageProof(veh, true)
						
					bumperCarsSpawned[i] = veh
				end
			end
		end
		i = i + 1
	end
end
addEventHandler("onResourceStart", resourceRoot, createBumperCars)

function movePlayerFromBumpersSecurity()
	if client then
		if not getPedOccupiedVehicle(client) then
			local randomY = math.random(2069.0290527344, 2080.8322753906)
			setElementPosition(client, 371.0788269043, -randomY, 9.9686107635498)
			setElementRotation(client, 0, 0, 0)
			
			outputChatBox(securityLine1, client)
			outputChatBox(securityLine2, client, 255, 255, 255)
		end
	end
end
addEvent("movePlayerFromBumpersSecurity", true)
addEventHandler("movePlayerFromBumpersSecurity", root, movePlayerFromBumpersSecurity)

function movePlayerFromBumpers(thePlayer, stopType)
	if not getPedOccupiedVehicle(thePlayer) then
		local randomY = math.random(2069.0290527344, 2080.8322753906)
			setElementPosition(thePlayer, 371.0788269043, -randomY, 9.9686107635498)
			setElementRotation(thePlayer, 0, 0, 0)
		
		outputChatBox(hopOutText, thePlayer)
		if stopType == 1 then
			exports['global']:sendLocalText(thePlayer, timeUpText, 255, 255, 255, 20)
		else
			exports['global']:sendLocalText(thePlayer, earlyExitText, 255, 255, 255, 20)
		end
	end
end
addEvent("movePlayerFromBumpers", true)
addEventHandler("movePlayerFromBumpers", root, movePlayerFromBumpers)

function putPlayerInsideBumper(thePlayer, freeBumpers)
	if thePlayer then
		if exports["global"]:hasMoney(thePlayer, bumperCost) then
			if freeBumpers then
				for k, v in pairs(freeBumpers) do 
					local warp = warpPedIntoVehicle(thePlayer, v)
					
					if warp then
						outputChatBox(enterBumperText1, thePlayer)
						outputChatBox(string.format(enterBumperText2, bumperMinutes), thePlayer)
						
						exports["global"]:takeMoney(thePlayer, bumperCost)
						
						if fairFactionID then
							exports.bank:giveBankMoney(exports.factions:getFactionFromID(fairFactionID), bumperCost)
							exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -fairFactionID, bumperCost, 2, "Bumper Car Ticket")
						end
						
						setElementHealth(v, 1000)
						setElementFrozen(v, false)
						setVehicleEngineState(v, true)
						
						sparkTimers[thePlayer] = setTimer(function()
							if isElement(thePlayer) then
								local nearbyPlayers = getElementsWithinRange(Vector3(getElementPosition(thePlayer)), 25, "player")
								if nearbyPlayers then
									for k, p in pairs(nearbyPlayers) do
										triggerClientEvent(p, "doSparkEffectBumper", p, v)
									end
								end
							end
						end, 1000 * math.random(2, 5), 0)
						
						bumperCarsTimers[thePlayer] = setTimer(function()
							if isElement(thePlayer) then
								--outputDebugString("Timer 2")
								if getPedOccupiedVehicle(thePlayer) and getElementModel(getPedOccupiedVehicle(thePlayer)) == 457 then
									removePedFromVehicle(thePlayer)
									
									movePlayerFromBumpers(thePlayer, 1)
									
									bumperCarsTimers[thePlayer] = nil
									if sparkTimers[thePlayer] and isTimer(sparkTimers[thePlayer]) then killTimer(sparkTimers[thePlayer]) sparkTimers[thePlayer] = nil end
								else
									return
								end
							end
						end, 1000 * 60 * bumperMinutes, 1)
						
						break
					end
				end
			end
		end
	end
end
addEvent("putPlayerInsideBumper", true)
addEventHandler("putPlayerInsideBumper", root, putPlayerInsideBumper)

function tryEnterBumper(thePlayer, seat, jacked) 
	if isElementWithinColShape(source, bumperInsideCol) and getElementModel(source) == 457 then
		cancelEvent()
	end
end
addEventHandler("onVehicleStartEnter", root, tryEnterBumper)

function exitBumper(thePlayer, seat, jacked) 
	if isElementWithinColShape(thePlayer, bumperInsideCol) and getPedOccupiedVehicle(thePlayer) and getElementModel(getPedOccupiedVehicle(thePlayer)) == 457 then
		removePedFromVehicle(thePlayer)
								
		movePlayerFromBumpers(thePlayer, 2)
		
		if bumperCarsTimers[thePlayer] and isTimer(bumperCarsTimers[thePlayer]) then killTimer(bumperCarsTimers[thePlayer]) bumperCarsTimers[thePlayer] = nil end
		if sparkTimers[thePlayer] and isTimer(sparkTimers[thePlayer]) then killTimer(sparkTimers[thePlayer]) sparkTimers[thePlayer] = nil end
		
		cancelEvent()
	end
end
addEventHandler("onVehicleStartExit", root, exitBumper)

-- COL -- if changing this, make sure to use EXACT SAME SCRIPT ON CLIENT AND ON SERVER AND REPLACE IT IN S_BUMPER.LUA TOO

-- this is the inside of the bumper arena, used to kick players out, no need to touch this, it's calculated automatically
-- we run it a second late becuase we need the arena to be loaded to get it's position etc.
setTimer(function()
	local arena = getElementsByType("bumper-arena")
	
	if arena and arena[1] then
		local arena = getElementData(arena[1], "obj")
		
		if arena then
			local neCornerX, neCornerY, _ = getPositionFromElementOffset(arena, 8, -13.5, 0)
			local seCornerX, seCornerY, _ = getPositionFromElementOffset(arena, -8, -13.5, 0)
			local nwCornerX, nwCornerY, _ = getPositionFromElementOffset(arena, 8, 13.5, 0)
			local swCornerX, swCornerY, _ = getPositionFromElementOffset(arena, -8, 13.5, 0)
			
			bumperInsideCol = createColPolygon(bumperArenaInfo.x, bumperArenaInfo.y, neCornerX, neCornerY, seCornerX, seCornerY, swCornerX, swCornerY, nwCornerX, nwCornerY)
			setColPolygonHeight(bumperInsideCol, bumperArenaInfo.z, bumperArenaInfo.z+10)
		end
	end
end, 1000, 1)