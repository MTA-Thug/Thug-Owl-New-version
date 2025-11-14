ropingPlayers = {}
ropeDummies = {}
timers = {}

function checkFastRoping(thePlayer)
	if thePlayer then
		if ropingPlayers[thePlayer] then
			outputChatBox("Ya estás descendiendo en rappel.", thePlayer, 255, 0, 0)
			return
		end
		
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		if theVehicle then
			outputChatBox("¡No puedes descender en rappel mientras estás en un vehículo!", thePlayer, 255, 0, 0)
			return
		end
		
		local dimension = getElementDimension(thePlayer) 
		if dimension ~= 0 then
			outputChatBox("¡No puedes descender en rappel mientras estás en interiores!", thePlayer, 255, 0, 0)
			return
		end
		
		local speedx, speedy, speedz = getElementVelocity(thePlayer)
		if speedx == 0 and speedy == 0 and speedz == 0 then
			triggerClientEvent(thePlayer, "checkAbseilSpace", thePlayer, thePlayer)
		else
			outputChatBox("¡No puedes descender en rappel mientras estás en movimiento!", thePlayer, 255, 0, 0)
			return
		end
	end
end
addEvent("checkAbseil", true)
addEventHandler("checkAbseil", root, checkFastRoping)

function startFastRoping(thePlayer)
	if thePlayer then
		setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
		triggerEvent("sendAme", thePlayer, "comienza a anclar un kit de rappel.")
		
		setTimer(function()
			setElementData(thePlayer, "current:wep:slot", getPedWeaponSlot(thePlayer))
			startAbseil(thePlayer)
			setPedAnimation(thePlayer, "ped", "abseil", -1, false, true, false, true)
			setElementData(thePlayer, "swatroping", true, true) -- player is roping
		end, 1000 * fastRopeSetupTime, 1)
	end
end
addEvent("startAbseil", true)
addEventHandler("startAbseil", root, startFastRoping)

function stopOnStart()
	for k, v in pairs(getElementsByType("player")) do
		setElementData(v, "swatrope", nil, true) -- player is roping
		setElementData(v, "swatroping", false, true) -- player is roping
	end
end
addEventHandler("onResourceStart", root, stopOnStart)

function startAbseil(thePlayer)
	if thePlayer then
		table.insert(ropingPlayers, getElementData(thePlayer, "dbid"), thePlayer)
		local x, y, z = getElementPosition(thePlayer) 
		
		local r = getPedRotation(thePlayer) 

		x2 = x - math.sin ( math.rad ( r ) ) * 2
		y2 = y + math.cos ( math.rad ( r ) ) * 2

		dummy = createObject(1271, x2, y2, z-2, 0, 0, r)
		setElementAlpha(dummy, 0)
		setElementCollisionsEnabled(dummy, false)
		attachElements(thePlayer, dummy, 0, 0, 0)
		table.insert(ropeDummies, getElementData(thePlayer, "dbid"), dummy)
		
		setPedAnimation(thePlayer, "ped", "abseil", -1, false, true, false, true) -- set players animation
		
		exports["item-system"]:takeItem(thePlayer, abseilItemID)
		
		moveRopeDummy(thePlayer)
	end
end

function moveRopeDummy(thePlayer)
	if thePlayer then
		local ropeDummy = ropeDummies[getElementData(thePlayer, "dbid")]
		if ropeDummy then
			local x, y, z = getElementPosition(thePlayer)
			local ox, oy, oz = getElementPosition(ropeDummy)
			local gz = getElementData(thePlayer, "swatrope")
			
			if not gz then print("Hubo un problema con el rappel.") return end
			
			local totalLength = z - gz[7]
			
			local moveDummy = moveObject(ropeDummy, totalLength * 300, ox, oy, gz[7]+1, 0, 0, 0, "InQuad")
			
			if moveDummy then
				timers[thePlayer] = nil
				timers[thePlayer] = setTimer(function()
					table.remove(ropingPlayers, getElementData(thePlayer, "dbid"), thePlayer)
					destroyElement(ropeDummy)
					setPedAnimation(thePlayer)
					setElementData(thePlayer, "swatrope", nil, true)
					setElementData(thePlayer, "swatroping", false, true)
					local oldSlot = getElementData(thePlayer, "current:wep:slot")
					
					setPedWeaponSlot(thePlayer, tonumber(oldSlot) or 0)
				end, totalLength * 300, 1)
			end
		end
	end
end
