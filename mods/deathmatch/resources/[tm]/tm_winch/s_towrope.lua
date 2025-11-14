function grabWinchCable(thePlayer)
	local theVehicle = getElementData(thePlayer, "placing:winch:veh")
	if theVehicle and getElementType(theVehicle) == "vehicle" then		
		triggerEvent("sendAme", thePlayer, grabWinchText)
		
		setPedAnimation(thePlayer, "BOMBER", "bom_plant", 1500, false, false, false, false, 100, true)
		
		setElementData(thePlayer, "controlling:vehicle", theVehicle, true)
		setElementData(theVehicle, "controlling:player", thePlayer, true)
	end
end
addEvent("grabWinchCable", true)
addEventHandler("grabWinchCable", root, grabWinchCable)

function addWinchDetailsToVehicle(thePlayer, pos1)
	local theVehicle = getElementData(thePlayer, "placing:winch:veh")
	if theVehicle and getElementType(theVehicle) == "vehicle" then		
		setElementSyncer(theVehicle, thePlayer)
		local winch = getElementData(theVehicle, "winchbumper")
		if winch then
			if pos1 and isElement(pos1) and getElementType(pos1) == "vehicle" then -- we are connecting the winch to a vehicle
				--ods("Syncer of "..getElementData(pos1, "dbid").." was "..getPlayerName(getElementSyncer(pos1)).."")
				if setElementSyncer(pos1, thePlayer) then
					--ods("Set "..getPlayerName(thePlayer).." as a syncer of "..getElementData(pos1, "dbid").."")
				end
					
				local winchVehicle = pos1
				local winchPoint = createObject(1271, 0, 0, 0)
				
				local offset = 0 
				if getVehicleType(winchVehicle) == "Bike" or getVehicleType(winchVehicle) == "BMX" or getVehicleType(winchVehicle) == "Quad" then
					offset = 2
				else
					offset = 3 -- if it's a vehit puts it further out
				end
				
				triggerEvent("sendAme", thePlayer, hookCableText)
				setPedAnimation(thePlayer, "BOMBER", "bom_plant", 1500, false, false, false, false, 100, true)
				
				setElementSyncer(winchVehicle, thePlayer)
				attachElements(winchPoint, winchVehicle, 0, offset, 0, 0)
				--setElementCollisionsEnabled(winchPoint, false)
				setElementAlpha(winchPoint, 0)
				
				setElementData(winchPoint, "winch:vehicle", winchVehicle, true)
				setElementData(theVehicle, "winch:point", winchPoint, true)
				
				setElementData(theVehicle, "controlling:player", thePlayer, true)
				setElementData(thePlayer, "controlling:vehicle", theVehicle, true)
				setElementData(theVehicle, "winching", true, true)
				setElementData(winch, "winching", true, true)
				
				setElementData(thePlayer, "placing:winch:veh", false, true)
			end
		end
	end
end
addEvent("addWinchCable", true)
addEventHandler("addWinchCable", root, addWinchDetailsToVehicle)

function putWinchCableBack(qType, reason, element, theVehicle)
	local thePlayer = source
	
	if theVehicle then
		-- remove some eles
		setElementData(theVehicle, "winching", false, true)
		setElementData(thePlayer, "placing:winch:veh", false, true)
				
		removeElementData(thePlayer, "controlling:vehicle")
		removeElementData(theVehicle, "controlling:player")
		
		-- remove the data from the winch, i can't remember why we use this?
		local winch = false
		local attached = getAttachedElements(theVehicle)
		if attached then
			for k, v in pairs(attached) do
				if getElementModel(v) == winchObjectID then
					winch = v
					break
				end
			end
		end
		
		if winch then
			setElementData(winch, "winching", false, true)
			
			-- destroy the winch point(the dummy object where it pulls to)
			local winchPoint = getElementData(theVehicle, "winch:point")
			if winchPoint and isElement(winchPoint) then
				destroyElement(winchPoint)
			end
			
			if getElementData(thePlayer, "loggedin") == 1 then -- need to add check to stop this appearing on char screen
				exports.hud:sendBottomNotification(thePlayer, "Winch", winchCableRetractText)
			end
			
			-- do actions
			triggerEvent("sendAme", thePlayer, reelCableText)
			if not getPedOccupiedVehicle(thePlayer) then
				setPedAnimation(thePlayer, "BOMBER", "bom_plant", 1500, false, false, false, false, 100, true)
			end
		end
		
		-- remove it all on client
		triggerClientEvent(thePlayer, "disableWinchingQuit", thePlayer)
	end
end
addEvent("putWinchCableBack", true)
addEventHandler("putWinchCableBack", root, putWinchCableBack)
addEventHandler("onPlayerQuit", root, putWinchCableBack)
addEventHandler("accounts:characters:change", root, putWinchCableBack)