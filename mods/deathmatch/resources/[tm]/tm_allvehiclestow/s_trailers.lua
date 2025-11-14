local trailerOffsets = {
	[400] = {0, 0.45, -0.2},
	[578] = {0, -2.85, -0.6},
	[490] = {0, -0.6, -0.2},
	[573] = {0, -1.1, -0.45},
}

local spawnedUtilities = {}

function attachInvisUtility(theVehicle)
	if theVehicle then
		if trailerOffsets[vehModel] then
			local vehUpgrades = getElementData(theVehicle, "custom:upgrades")
			
			if vehUpgrades and vehUpgrades["towhitch"] then
				local attachedElements = getAttachedElements(theVehicle)
				local foundPart = nil
				for k, v in pairs(attachedElements) do 
					if getElementData(v, "custom:upgrades:slot") == "towhitch" then 
						foundPart = v
						break
					end
				end
				
				if foundPart then
					--outputDebugString("got the part")
					local x, y, z = getElementPosition(theVehicle)
					local rx, ry, rz = getElementRotation(theVehicle)
					
					spawnedUtilities[theVehicle] = createVehicle(552, x, y, z)
					setElementAlpha(spawnedUtilities[theVehicle], 0)
					
					local x, y, z, rx, ry, rz = getElementAttachedOffsets(foundPart)
					attachElements(spawnedUtilities[theVehicle], theVehicle, x, y+2.8, z+0.35)
					setElementCollisionsEnabled(spawnedUtilities[theVehicle], false)
					setVehicleFuelTankExplodable(spawnedUtilities[theVehicle], false)
					setVehicleDamageProof(spawnedUtilities[theVehicle], true)
					setElementData(spawnedUtilities[theVehicle], "parent:vehicle", theVehicle, true)
					setElementData(spawnedUtilities[theVehicle], "dbid", -1, true)
					
					--outputDebugString("Created invisible utility truck")
					
					return spawnedUtilities[theVehicle]
				end
			end
		end
	end
end

function playerTryEnterUtilTruck()
	if getElementAlpha(source) == 0 and getElementModel(source) == 552 then
		--outputDebugString("Tried to enter a util truck")
		cancelEvent()
	end
end
addEventHandler("onVehicleStartEnter", root, playerTryEnterUtilTruck)

function playerEnterTowingVehicle(thePlayer, seat)
	if thePlayer and seat == 0 then
		if spawnedUtilities[source] then
			--outputDebugString("one already spawned")
			return
		end
		
		local vehicleID = getElementData(source, "vehicleID")
		if vehicleID and tonumber(vehicleID) > 0 then
			vehModel = tonumber(vehicleID)
		else
			vehModel = getElementModel(source)
		end
		
		local invisUtil = attachInvisUtility(source)
		if invisUtil then
			setElementSyncer(invisUtil, thePlayer)
			
			local towing = getElementData(invisUtil, "towing")
			if towing then
				setElementSyncer(towing, thePlayer)
			end
		end
	end
end
addEventHandler("onVehicleEnter", root, playerEnterTowingVehicle)

local massDifference = 500
local turnMassDifference = 1200
local accelDifference = 1.5

function attachTrailer(theTruck)
	if theTruck then
		setElementData(source, "towed:by", theTruck)
		setElementData(theTruck, "towing", source)
		triggerEvent("saveVehicle", source, source)
		
		local parentVehicle = getElementData(theTruck, "parent:vehicle")
		if parentVehicle then
			local occupants = getVehicleOccupants(parentVehicle)
			
			if occupants and occupants[0] then
				setElementSyncer(theTruck, occupants[0])
				setElementSyncer(source, occupants[0])
			end
			
			--[[local handling = getVehicleHandling(parentVehicle)

			setVehicleHandling(parentVehicle, "engineAcceleration", handling["engineAcceleration"]/accelDifference)
			
			setVehicleHandling(parentVehicle, "mass", handling["mass"]+massDifference)
			setVehicleHandling(parentVehicle, "turnMass", handling["turnMass"]+turnMassDifference)
			
			outputDebugString("Attached trailer, handling modified")]]
		end
	end
end
addEventHandler("onTrailerAttach", getRootElement(), attachTrailer)

function detachTrailer(theTruck)
	setElementData(source, "towed:by", false)
	setElementData(theTruck, "towing", false)
	triggerEvent("saveVehicle", source, source)
	
	local parentVehicle = getElementData(theTruck, "parent:vehicle")
	if parentVehicle then
		--[[local handling = getVehicleHandling(parentVehicle)

		setVehicleHandling(parentVehicle, "engineAcceleration", handling["engineAcceleration"]*accelDifference)
		
		setVehicleHandling(parentVehicle, "mass", handling["mass"]-massDifference)
		setVehicleHandling(parentVehicle, "turnMass", handling["turnMass"]-turnMassDifference)
		
		outputDebugString("Detached trailer, handling modified")]]
	end
end
addEventHandler("onTrailerDetach", getRootElement(), detachTrailer)

addEventHandler("onElementDestroy", getRootElement(), function ()
	if getElementType(source) == "vehicle" then
		local attachedElements = getAttachedElements(source)
		if attachedElements then
			for k, v in pairs(attachedElements) do
				if isElement(v) and getElementModel(v) == 552 and getElementAlpha(v) == 0 then
					destroyElement(v)
				end
			end
		end
	end
end)

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

function detachTrailerFromTowVehicle(thePlayer, theTrailer)
	if thePlayer and theTrailer then
		local towVehicle = getElementData(theTrailer, "towed:by")
		
		if towVehicle then
			triggerEvent('sendAme', thePlayer, "desengancha el remolque del enganche.")
			
			detachTrailerFromVehicle(towVehicle, theTrailer)
			local x, y, z = getPositionFromElementOffset(theTrailer, 0, -0.5, 0)
			setElementPosition(theTrailer, x, y, z)
		end
	end
end
addEvent("detachTrailerFromTowVehicleEvent", true)
addEventHandler("detachTrailerFromTowVehicleEvent", root, detachTrailerFromTowVehicle)