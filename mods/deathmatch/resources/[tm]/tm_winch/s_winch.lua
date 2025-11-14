winchObjs = {}

function addWinchToVehicle(vehicle)
	if vehicle then
		if not winchObjs[vehicle] then
			winchObjs[vehicle] = createObject(1337, 0, 0, 0, 0, 0, 180)
			setElementData(winchObjs[vehicle], "objectID", winchNewmodelsID, true)
			
			local offsets = winchOffsets[getElementModel(vehicle)]
			attachElements(winchObjs[vehicle], vehicle, offsets[1], offsets[2], offsets[3], offsets[4], offsets[5], offsets[6])
			
			setElementData(vehicle, "winchbumper", winchObjs[vehicle], true)
			setElementData(vehicle, "objectID", winchNewmodelsID, true)
		end
	end
end
addEvent("addWinchToVehicleEv", true)
addEventHandler("addWinchToVehicleEv", root, addWinchToVehicle)

function destroyWinch()
	if winchObjs[source] and isElement(winchObjs[source]) then
		destroyElement(winchObjs[source])
		winchObjs[source] = nil
	end
end
addEventHandler("onElementDestroy", root, destroyWinch)

function removeWinchDeets()
	for k, v in pairs(getElementsByType("vehicle")) do
		if getElementData(v, "winching") then
			setElementData(v, "winching", false, true)
			setElementData(v, "controlling:player", false, true)
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, removeWinchDeets)

function winchVehicleSyncerCheck(theWincher, theVehicle, newpos)
	if theWincher and theVehicle then
		local syncer = getElementSyncer(theVehicle) 
		if syncer ~= theWincher then -- wiincher is not syncer?
			setElementSyncer(theVehicle, theWincher) -- set the syncer as the wincher
			ods("Set syncer of winch vehicle")
		end
		
		local x, y, z  = getElementPosition(theVehicle)
		if x ~= newpos[1] or y ~= newpos[2] or z ~= newpos[3] then
			setElementPosition(theVehicle, newpos[1], newpos[2], newpos[3])
			setElementRotation(theVehicle, newpos[4], newpos[5], newpos[6])
		end
	end
end
addEvent("winchVehicleSyncerCheckEv", true)
addEventHandler("winchVehicleSyncerCheckEv", root, winchVehicleSyncerCheck)