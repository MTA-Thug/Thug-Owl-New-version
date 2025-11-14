local mysql = exports["mysql"]

local dronePeds = {}
local droneRemotes = {}
local dronesSpawned = {}

function onResourceStartReset()
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "piloting:drone") == true then
			setCameraTarget(v, v)
			setElementData(v, "piloting:drone", false, true)
			setElementAlpha(v, 255)
		end
	end		
end
addEventHandler("onResourceStart", resourceRoot, onResourceStartReset)

function startUsingDrone(thePlayer, batteryAmount)
	if thePlayer then		
		local playerSkin = getElementModel(thePlayer)
		local playerRotation = getPedRotation(thePlayer)
		local playerX, playerY, playerZ = getElementPosition(thePlayer)
		
		dronePeds[thePlayer] = createPed(playerSkin, playerX, playerY, playerZ, playerRotation)
		setElementData(dronePeds[thePlayer], "name", getPlayerName(thePlayer):gsub("_", " "), true)
		setElementData(dronePeds[thePlayer], "drone", true, true)
		
		droneRemotes[thePlayer] = createObject(1337, 0, 0, 0)
		setElementData(droneRemotes[thePlayer], "objectID", 50008)
		setObjectScale(droneRemotes[thePlayer], 1.35)
		exports.pAttach:attach(droneRemotes[thePlayer], dronePeds[thePlayer], "weapon", 0.11, 0.085, 0.02, 15, -20, -80)
		
		setElementAlpha(thePlayer, 0)
		
		local droneX, droneY, droneZ = getPositionFromElementOffset(dronePeds[thePlayer], 0, 1, 0)
		dronesSpawned[thePlayer] = createVehicle(501, droneX, droneY, droneZ, 0, 0, playerRotation)
		
		setElementData(dronesSpawned[thePlayer], "engine", 1)
		setElementData(dronesSpawned[thePlayer], "fuel", 100)
		setElementData(dronesSpawned[thePlayer], "drone:battery", batteryAmount or 100, true)
		
		warpPedIntoVehicle(thePlayer, dronesSpawned[thePlayer])

		setElementData(thePlayer, "piloting:drone", true, true)
	end
end
addEvent("startUsingDrone", true)
addEventHandler("startUsingDrone", root, startUsingDrone)

function stopUsingDrone(thePlayer, giveback, groundz)
	if thePlayer then
		if dronePeds[thePlayer] and isElement(dronePeds[thePlayer]) and dronesSpawned[thePlayer] and isElement(dronesSpawned[thePlayer]) then
			setElementData(thePlayer, "piloting:drone", false, true)
			local battery = getElementData(dronesSpawned[thePlayer], "drone:battery")
			
			local x, y, z = getElementPosition(dronePeds[thePlayer])
			local rotation = getPedRotation(dronePeds[thePlayer])
			
			removePedFromVehicle(thePlayer)
			
			if not giveback then
				setTimer(function()
					local _, _, rz = getElementRotation(dronesSpawned[thePlayer])
					setElementRotation(dronesSpawned[thePlayer], 0, 0, rz)
					local _, _, rz = getElementRotation(dronesSpawned[thePlayer])
					local dx, dy, dz = getElementPosition(dronesSpawned[thePlayer])
					
					local insert = mysql:query_free("INSERT INTO worlditems SET itemid='"..droneItemID.."', itemvalue='" .. mysql:escape_string(battery) .. "', creationdate = NOW(), x = " .. dx .. ", y = " .. dy .. ", z= " .. groundz .. ", dimension = 0, interior = 0, rz = " .. rz .. ", creator=" .. getElementData(thePlayer, "dbid"))
					if insert then
						local id = mysql:insert_id()
						
						local rx, ry, rz2, zoffset = exports["item-system"]:getItemRotInfo(itemID)
						local obj = exports['item-world']:createItem(id, droneItemID, battery, exports["item-system"]:getItemModel(droneItemID, 100), dx, dy, groundz + zoffset, rx, ry, rz+rz2)
						exports.pool:allocateElement(obj)
						
						exports['anticheat']:changeProtectedElementDataEx(obj, "creator", getElementData(thePlayer, "dbid"), false)
						
						local permissions = { use = 1, move = 1, pickup = 1, useData = {}, moveData = {}, pickupData = {} }
						exports['anticheat']:changeProtectedElementDataEx(obj, "worlditem.permissions", permissions)
					end

					destroyElement(dronesSpawned[thePlayer])
				end, 5000, 1)
			else
				exports["global"]:giveItem(thePlayer, droneItemID, battery)
				destroyElement(dronesSpawned[thePlayer])
			end
			
			if dronePeds[thePlayer] and isElement(dronePeds[thePlayer]) then destroyElement(dronePeds[thePlayer]) end
			if droneRemotes[thePlayer] and isElement(droneRemotes[thePlayer]) then destroyElement(droneRemotes[thePlayer]) end
			
			if isElement(thePlayer) then
				setElementPosition(thePlayer, x, y, z)
				setPedRotation(thePlayer, rotation)
				
				setElementAlpha(thePlayer, 255)
			end
		end
	end
end
addEvent("stopUsingDrone", true)
addEventHandler("stopUsingDrone", root, stopUsingDrone)

function disconnectPlayerFromDrone(thePlayer, dcType, gz)
	if thePlayer and dcType then
		if dcType == "disconnect" then
			--outputDebugString("It dc'd")
		elseif dcType == "battery" then
			--outputDebugString("It dc'd")
		elseif dcType == "broken" then
			--outputDebugString("It broke")
		end
		
		stopUsingDrone(thePlayer, false, gz)
	end
end
addEvent("disconnectPlayerFromDrone", true)
addEventHandler("disconnectPlayerFromDrone", root, disconnectPlayerFromDrone)

function cancelDroneOnDisconnect()
	if source then
		if dronePeds[source] then
			stopUsingDrone(source, true, nil)
		end
	end
end
addEventHandler("onElementDestroy", root, cancelDroneOnDisconnect)
addEventHandler("onPlayerQuit", root, cancelDroneOnDisconnect)
addEventHandler("account:character:select", root, cancelDroneOnDisconnect)