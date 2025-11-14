loadstring(exports.dgs:dgsG2DLoadHooker())()  --Load G2D Hooker

local bumperTicketPed = createPed(50, 373.5263671875, -2065.048828125, 7.8359375, 180)
setPedAnimation(bumperTicketPed, "dealer", "dealer_idle_03", -1, true, false)
setElementFrozen(bumperTicketPed, true)

function clickBumperTicketPed(button, state, absX, absY, wx, wy, wz, element)
	if button == "right" and state == "down" then
		if element and element == bumperTicketPed then
			local px, py, pz = getElementPosition(localPlayer)
			local ax, ay, az = getElementPosition(element)
			if getDistanceBetweenPoints3D(px, py, pz, ax, ay, az) < 3 then
				if getElementData(localPlayer, "exclusiveGUI") then
					return false
				end
				
				local bumpers, bumperscount = checkFreeBumpers()
				enterBumperWindow(bumpers, bumperscount)
			end
		end
	end
end
addEventHandler("onClientClick", root, clickBumperTicketPed)

freeBumpers = {}

function checkFreeBumpers()
	local bumpersInCol = getElementsWithinColShape(bumperInsideCol)
	local bumperCount = 0
	for k, v in pairs(bumpersInCol) do
		if getElementType(v) == "vehicle" then
			local counter = 0

			for seat, player in pairs(getVehicleOccupants(v)) do
				counter = counter + 1
			end
			
			if counter > 0 then
				if freeBumpers[v] then
					freeBumpers[v] = nil
				end
			else
				freeBumpers[v] = v
				bumperCount = bumperCount + 1
			end
		end
	end
	
	if bumperCount > 0 then
		return true, bumperCount
	else
		return false
	end
end

function enterBumperWindow(freeBumper, bumpersCount)
	if ( bumperWindow == nil ) then		
		local width, height = 300, 130
		local scrWidth, scrHeight = guiGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		bumperWindow = guiCreateWindow(x, y, width, height, bumpersTitleText, false)
		
		if bumpersCount > 0 then
			ticketLabel = guiCreateLabel(10, 30, 280, 100, string.format(freeBumpersText, bumpersCount), false, bumperWindow)
			guiLabelSetHorizontalAlign (ticketLabel, "center", true)
		else
			ticketLabel = guiCreateLabel(10, 30, 280, 100, noFreeBumpersText, false, bumperWindow)
			guiLabelSetHorizontalAlign (ticketLabel, "center", true)
		end
		
		if bumpersCount > 0 then
			closeB = guiCreateButton(10, 90, 100, 30, noThanksText, false, bumperWindow)
			addEventHandler("onClientGUIClick", closeB, function()
				destroyElement(bumperWindow)
				showCursor(false)
				bumperWindow = nil
			end)
			
			yesB = guiCreateButton(190, 90, 100, 30, yesPleaseText, false, bumperWindow)
			addEventHandler("onClientGUIClick", yesB, function()
				destroyElement(bumperWindow)
				showCursor(false)
				bumperWindow = nil
				
				checkFreeBumpers()
				triggerServerEvent("putPlayerInsideBumper", localPlayer, localPlayer, freeBumpers)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end)
		else
			closeB = guiCreateButton(120, 90, 100, 30, noWorriesText, false, bumperWindow)
			addEventHandler("onClientGUIClick", closeB, function()
				destroyElement(bumperWindow)
				showCursor(false)
				bumperWindow = nil
			end)
		end
		
		showCursor(true)
	end
end

setTimer(function()
	addEventHandler("onClientColShapeHit", root,
		function(thePlayer, matchingDimension)
			if source == bumperInsideCol then
				if thePlayer == localPlayer then
					local theVehicle = getPedOccupiedVehicle(localPlayer)
					if not theVehicle or (theVehicle and getElementModel(theVehicle) ~= 457) then
						triggerServerEvent("movePlayerFromBumpersSecurity", localPlayer, localPlayer)
					end
				end
			end
		end
	)
end, 1500, 1)

local attachedEffects = {}

function attachEffect(effect, element, pos)
	attachedEffects[effect] = { effect = effect, element = element, pos = pos }
	addEventHandler("onClientElementDestroy", effect, function() attachedEffects[effect] = nil end)
	addEventHandler("onClientElementDestroy", element, function() attachedEffects[effect] = nil end)
	return true
end

addEventHandler("onClientPreRender", root, 	
	function()
		if attachedEffects then
			for fx, info in pairs(attachedEffects) do
				local x, y, z = getPositionFromElementOffset(info.element, info.pos.x, info.pos.y, info.pos.z)
				setElementPosition(fx, x, y, z)
			end
		end
	end
)

function doSparkEffectBumperFunction(theVehicle)
	if theVehicle then
		local x, y, z = getPositionFromElementOffset(theVehicle, 0, -0.3, 0)
		local _, _, rz = getElementRotation(theVehicle)
		local effect = createEffect ("prt_spark", x, y, z+2, 0, 0, (-rz)-180, 50, true )
		attachEffect(effect, theVehicle, Vector3(0, -1.5, 2.1))
		
		setTimer(function()
			destroyElement(effect)
		end, 500, 1)
	end
end
addEvent("doSparkEffectBumper", true)
addEventHandler("doSparkEffectBumper", root, doSparkEffectBumperFunction)

function replaceBumperMods()
	engineImportTXD(engineLoadTXD("files/bumperarena.txd"), bumperArenaModelID)
	engineReplaceModel(engineLoadDFF("files/bumperarena.dff"), bumperArenaModelID, true)
	col = engineLoadCOL( "files/bumperarena.col" )
	engineReplaceCOL(col, bumperArenaModelID)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceBumperMods)

addEventHandler ( "onClientColShapeHit", root,
	function(element)
		if source == bumperCol and element == localPlayer then
			setModel()
		end
	end
);

addEventHandler( "onClientColShapeLeave", root,
    function(element)
       if source == bumperCol and element == localPlayer then
			engineRestoreModel(457)
		end
    end
);

function setModel()
	bumperTXD = engineLoadTXD("files/bumper.txd")
	engineImportTXD(bumperTXD, 457)
	bumperDFF = engineLoadDFF("files/bumper.dff", 457)
	engineReplaceModel(bumperDFF, 457)
end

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