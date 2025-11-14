hydroPeds = {}
hydroRemotes = {}

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

function startHydraulics(thePlayer)
	if thePlayer then
		if hydroPeds[thePlayer] then
			stopHydraulics(thePlayer)
		end
		
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		if theVehicle and getPedOccupiedVehicleSeat(thePlayer) == 0 and getVehicleUpgradeOnSlot(theVehicle, 9) then
			if not lowriderModels[getElementModel(theVehicle)] then
				outputChatBox(vehicleNoSupportText, thePlayer, 255, 0, 0)
				return false
			end
				
			if getElementData(thePlayer, "realinvehicle") == 1 then
				local inUse = getElementData(theVehicle, "hydros:inuse")
				if inUse then
					if isElement(inUse) then
						outputChatBox(string.format(hydrosInUseText, getPlayerName(inUse):gsub("_", " ")), thePlayer, 255, 0, 0)
						return
					end
				end
				
				setElementData(theVehicle, "hydros:inuse", thePlayer)
				
				hydroRemotes[thePlayer] = createObject(1337, 0, 0, 0)
				setElementData(hydroRemotes[thePlayer], "objectID", 50018)
				setObjectScale(hydroRemotes[thePlayer], 1.35)
				exports.pAttach:attach(hydroRemotes[thePlayer], thePlayer, "weapon", 0.11, 0.085, 0.02, 15, -20, -80)
				setElementData(thePlayer, "player:lowrider", theVehicle, true)
				
				hydroPeds[thePlayer] = createPed(0, 0, 0, 0)
				setElementData(hydroPeds[thePlayer], "hydro:player", thePlayer, true)
				setPedGravity(hydroPeds[thePlayer], 0.0035)
				setElementAlpha(hydroPeds[thePlayer], 0)
				setElementDimension(hydroPeds[thePlayer], 6969)
				
				local x, y, z = getElementPosition(theVehicle)
				removePedFromVehicle(thePlayer)
				local newX, newY, newZ = getPositionFromElementOffset(theVehicle, -2, 0, 0)
				setElementPosition(thePlayer, newX, newY, newZ)
				
				setElementInterior(hydroPeds[thePlayer], getElementInterior(theVehicle))
				setElementDimension(hydroPeds[thePlayer], getElementDimension(theVehicle))
				setElementPosition(hydroPeds[thePlayer], x,y,z)
				warpPedIntoVehicle(hydroPeds[thePlayer], theVehicle)
				
				setTimer(function()
					triggerClientEvent(thePlayer, "startLowriderControls", thePlayer, hydroPeds[thePlayer])
				end, 100, 1)
				
				setElementSyncer(hydroPeds[thePlayer], thePlayer)
				
				triggerEvent('sendAme', thePlayer, startUseHydrosAmeText)
				
				return true
			end
		end
	end
end

function stopHydraulics(thePlayer)
	if thePlayer and hydroPeds[thePlayer] then
		destroyElement(hydroPeds[thePlayer])
		hydroPeds[thePlayer] = nil
		
		destroyElement(hydroRemotes[thePlayer])
		hydroRemotes[thePlayer] = nil
		
		local theVehicle = getElementData(thePlayer, "player:lowrider")
		setElementData(thePlayer, "player:lowrider", false, true)
		setElementData(theVehicle, "hydros:inuse", false)
		
		triggerClientEvent(thePlayer, "startLowriderControls", thePlayer)
		
		triggerEvent('sendAme', thePlayer, stopUseHydrosAmeText)
	end
end
addEvent("stopHydraulics", true)
addEventHandler("stopHydraulics", root, stopHydraulics)

function syncControlStateLowrider(thePlayer, control, state)
	if thePlayer and control then
		if hydroPeds[thePlayer] then
			local x, y, z = getElementPosition(hydroPeds[thePlayer])
			nearbyPlayers = getElementsWithinRange(x, y, z, 30, "player")
			
			for k, v in pairs(nearbyPlayers) do
				triggerLatentClientEvent(v, "sendBackLowriderControl", v, hydroPeds[thePlayer], control, state)
			end
		end
	end
end
addEvent("syncControlStateLowrider", true)
addEventHandler("syncControlStateLowrider", root, syncControlStateLowrider)

function cancelHydraulicsOnEnter(player, seat, jacked)
	if jacked and getElementType(jacked) == "ped" then
		for k, v in pairs(hydroPeds) do
			if v == jacked then
				local rootPlayer = getElementData(v, "hydro:player")
				if rootPlayer then
					stopHydraulics(rootPlayer)
				else
					stopHydraulics(rootPlayer)
					
					destroyElement(jacked)
				end
			end
		end
	end
end
addEventHandler("onVehicleStartEnter", root, cancelHydraulicsOnEnter)

function cancelHydraulicsOnDisconnect()
	if source then
		if hydroPeds[source] then
			stopHydraulics(source)
		end
	end
end
addEvent("cancelHydraulics", true)
addEventHandler("cancelHydraulics", root, cancelHydraulicsOnDisconnect)
addEventHandler("onPlayerQuit", root, cancelHydraulicsOnDisconnect)
addEventHandler("account:character:select", root, cancelHydraulicsOnDisconnect)

function onResourceStartReset()
	for k, v in pairs(getElementsByType("vehicle")) do
		if getElementData(v, "hydros:inuse") then
			setElementData(v, "hydros:inuse", false)
		end
	end
	
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "player:lowrider") then
			setElementData(v, "player:lowrider", false)
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, onResourceStartReset)