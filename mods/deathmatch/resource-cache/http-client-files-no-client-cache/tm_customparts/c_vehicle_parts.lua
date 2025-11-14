loadstring(exports.dgs:dgsImportFunction())()

partsGUI = {
    button = {},
    window = {},
    scrollbar = {},
    label = {}
}

local xOffset = 0
local rxOffset = 0
local yOffset = 0
local ryOffset = 0
local zOffset = 0
local rzOffset = 0
local scaleOffset = 0

local theVehicle = nil
local dummyPart = nil
local thePartID = nil

function fitPartWindow(vehicle, partID)
	if tonumber(partID) and customVehicleParts[tonumber(partID)] then
		thePart = customVehicleParts[tonumber(partID)]
		thePartID = tonumber(partID)
		
		if not canVehicleAcceptPart(vehicle, thePart.partType) then
			exports.hud:sendBottomNotification(localPlayer, "Parte Vehiculo", "Ya hay una pieza en esta ranura.")
			return
		end
		
		if thePart.fits then
			local fittingModels = thePart.fits
			local vehModel = getElementModel(vehicle)
			local vehNewModel = tonumber(getElementData(vehicle, "vehicleID"))
			
			--[[outputDebugString(vehModel.." - GTA")
			outputDebugString(vehNewModel.." - CUSTOM")]]
			
			if (vehNewModel and vehNewModel > 0 and fittingModels[vehNewModel]) or fittingModels[vehModel] then
				--outputDebugString(vehNewModel.." - new")
			else
				exports.hud:sendBottomNotification(localPlayer, "Parte Vehiculo", "Esta pieza del vehículo no se adapta a este vehículo.")
				return
			end
		end
		
		if customPartSlots[thePart.partType] then
			showChat(false)
			
			theVehicle = vehicle
			if not isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
			createVehiclePart(vehicle, thePart)
			
			menuY = 3
			
			partsGUI.window[1] = dgsCreateWindow(11, 22, 320, 350, "Pieza de vehículo compatible: "..thePart.name.."", false)
			dgsWindowSetMovable(partsGUI.window[1], false)
			dgsWindowSetSizable(partsGUI.window[1], false)

			partsGUI.label["x"] = dgsCreateLabel(10, menuY, 300, 26, "X Position:", false, partsGUI.window[1])
			partsGUI.scrollbar["x"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
			dgsScrollBarSetScrollPosition(partsGUI.scrollbar["x"], 50.0)
			addEventHandler("onDgsElementScroll", partsGUI.scrollbar["x"], moveBumper, false)
			menuY = menuY + 64
			
			partsGUI.label["y"] = dgsCreateLabel(10, menuY, 300, 26, "Y Position:", false, partsGUI.window[1])
			partsGUI.scrollbar["y"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
			dgsScrollBarSetScrollPosition(partsGUI.scrollbar["y"], 50.0)
			addEventHandler("onDgsElementScroll", partsGUI.scrollbar["y"], moveBumper, false)
			menuY = menuY + 64
			
			partsGUI.label["z"] = dgsCreateLabel(10, menuY, 300, 26, "Z Position:", false, partsGUI.window[1])
			partsGUI.scrollbar["z"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
			dgsScrollBarSetScrollPosition(partsGUI.scrollbar["z"], 50.0)
			addEventHandler("onDgsElementScroll", partsGUI.scrollbar["z"], moveBumper, false)
			menuY = menuY + 64
			
			if thePart.allowRotations then
				partsGUI.label["rx"] = dgsCreateLabel(10, menuY, 300, 26, "RX Position:", false, partsGUI.window[1])
				partsGUI.scrollbar["rx"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
				dgsScrollBarSetScrollPosition(partsGUI.scrollbar["rx"], 50.0)
				addEventHandler("onDgsElementScroll", partsGUI.scrollbar["rx"], moveBumper, false)
				menuY = menuY + 64
				
				partsGUI.label["ry"] = dgsCreateLabel(10, menuY, 300, 26, "RY Position:", false, partsGUI.window[1])
				partsGUI.scrollbar["ry"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
				dgsScrollBarSetScrollPosition(partsGUI.scrollbar["ry"], 50.0)
				addEventHandler("onDgsElementScroll", partsGUI.scrollbar["ry"], moveBumper, false)
				menuY = menuY + 64
				
				partsGUI.label["rz"] = dgsCreateLabel(10, menuY, 300, 26, "RZ Position:", false, partsGUI.window[1])
				partsGUI.scrollbar["rz"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
				dgsScrollBarSetScrollPosition(partsGUI.scrollbar["rz"], 50.0)
				addEventHandler("onDgsElementScroll", partsGUI.scrollbar["rz"], moveBumper, false)
				menuY = menuY + 64
				
				dgsSetSize(partsGUI.window[1], 320, 350+64+64+64, false)
			end
			
			partsGUI.label["scale"] = dgsCreateLabel(10, menuY, 300, 26, "Scale:", false, partsGUI.window[1])
			partsGUI.scrollbar["scale"] = dgsCreateScrollBar(10, menuY + 26, 300, 28, true, false, partsGUI.window[1])
			dgsScrollBarSetScrollPosition(partsGUI.scrollbar["scale"], 50.0)
			addEventHandler("onDgsElementScroll", partsGUI.scrollbar["scale"], moveBumper, false)
			menuY = menuY + 64
			
			partsGUI.button[1] = dgsCreateButton(13, menuY, 148, 43, "Cancel", false, partsGUI.window[1])
			addEventHandler("onDgsMouseClickDown", partsGUI.button[1], function()
				if source == partsGUI.button[1] then
					dgsCloseWindow(partsGUI.window[1])
				end
			end)
			
			partsGUI.button[2] = dgsCreateButton(161, menuY, 148, 43, "Pieza de ajuste", false, partsGUI.window[1])
			addEventHandler("onDgsMouseClickDown", partsGUI.button[2], function()
				if source == partsGUI.button[2] then
					--outputDebugString("c_vp: "..rxOffset.." - "..ryOffset.." "..rzOffset.."")
					--setElementData(localPlayer, "custompartfitting", {id=thePartID, ox=xOffset, oy=yOffset, oz=zOffset, orx=rxOffset, ory=ryOffset, orz=rzOffset, scale=scaleOffset}, true)
					--triggerServerEvent("startVehicleMechanic", localPlayer, localPlayer, theVehicle, "fitvehiclepart")
					triggerServerEvent("fitPartToVehicle", localPlayer, localPlayer, theVehicle, thePartID, xOffset, yOffset, zOffset, rxOffset, ryOffset, rzOffset, scaleOffset)
					dgsCloseWindow(partsGUI.window[1])
				end
			end)
			
			addEventHandler("onDgsWindowClose", partsGUI.window[1], function()
				if source == partsGUI.window[1] then
					if isElement(dummyPart) then
						destroyElement(dummyPart)
					end
					dummyPart = nil
					vehicle = nil
					thePartID = nil
					xOffset = 0
					yOffset = 0
					zOffset = 0
					scaleOffset = 0
					if isCursorShowing() then
						executeCommandHandler("togglecursor")
					end
					
					showChat(true)
				end
			end)
		end
	end
end
addEvent("fitVehiclePartGUI", true)
addEventHandler("fitVehiclePartGUI", root, fitPartWindow)

function moveBumper()
	local xOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["x"])
	local xOffsetPos = xOffsetPos - 50
	xOffset = xOffsetPos / 10
	
	local yOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["y"])
	local yOffsetPos = yOffsetPos - 50
	yOffset = yOffsetPos / 10
	
	local zOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["z"])
	local zOffsetPos = zOffsetPos - 50
	zOffset = zOffsetPos / 20
	
	if isElement(partsGUI.scrollbar["rx"]) then
		local rxOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["rx"])
		local rxOffsetPos = rxOffsetPos - 50
		rxOffset = rxOffsetPos * 3.6
		
		local ryOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["ry"])
		local ryOffsetPos = ryOffsetPos - 50
		ryOffset = ryOffsetPos * 3.6
		
		local rzOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["rz"])
		local rzOffsetPos = rzOffsetPos - 50
		rzOffset = rzOffsetPos * 3.6
	end
	
	local scaleOffsetPos = dgsScrollBarGetScrollPosition(partsGUI.scrollbar["scale"])
	local scaleOffsetPos = scaleOffsetPos - 50
	scaleOffset = 0.75 + scaleOffsetPos / 150
	
	setObjectScale(dummyPart, scaleOffset)
	
	attachElements(dummyPart, theVehicle, xOffset, yOffset, zOffset, rxOffset, ryOffset, rzOffset)
end

function createVehiclePart(theVehicle, part)
	if theVehicle and part then
		local x, y, z = getVehicleComponentPosition(theVehicle, "chassis_dummy")
		local vx, vy, vz = getElementPosition(theVehicle)
		
		dummyPart = createObject(1337, vx + x, vy + y, vz + z, 0, 0, 0)
		setElementCollisionsEnabled(dummyPart, false)
		
		if exports.newmodels:isCustomModID(tonumber(part.modelID)) then
			setElementData(dummyPart, "objectID", part.modelID)
		else
			setElementModel(dummyPart, part.modelID)
		end
		
		setElementInterior(dummyPart, getElementInterior(localPlayer))
		setElementDimension(dummyPart, getElementDimension(localPlayer))
		
		attachElements(dummyPart, theVehicle, xOffset, yOffset, zOffset, 0, 0, 0)
		setObjectScale(dummyPart, 0.8)
	end
end

--[[function fitPart(cmd, partID)
	if tonumber(partID) then
		local theVehicle = getPedOccupiedVehicle(localPlayer)
		if theVehicle then
			fitPartWindow(theVehicle, tonumber(partID))
		end
	end
end
addCommandHandler("fitpart", fitPart)]]

function fixCollisionOnEnter(thePlayer)
	if thePlayer == localPlayer then
		local attachedElements = getAttachedElements(source)
		for k, v in pairs(attachedElements) do
			local winchbumper = getElementData(v, "winch")
			if not winchbumper then
				setElementCollisionsEnabled(v, false)
			end
		end
	end
end
addEventHandler("onClientVehicleEnter", root, fixCollisionOnEnter)