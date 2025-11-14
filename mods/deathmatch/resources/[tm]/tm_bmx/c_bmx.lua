-- RULES GUI ETC
bmxRulesGUI = nil

loadstring(exports.dgs:dgsImportFunction())()-- load functions

function bmxRules()
	if ( bmxRulesGUI == nil ) then		
		local xmlBMXRules = xmlLoadFile("bmxrules.xml")
		
		local width, height = 375, 600
		local scrWidth, scrHeight = dgsGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		bmxRulesGUI = dgsCreateWindow(x, y, width, height, "Skatepark Roleplay - Reglas", false)
		dgsWindowSetCloseButtonEnabled(bmxRulesGUI, false)
		
		local memoRules = dgsCreateMemo ( 0, 0.03, 1, 0.8, xmlNodeGetValue( xmlBMXRules ), true, bmxRulesGUI )
		dgsMemoSetReadOnly(memoRules, true)
		dgsMemoSetWordWrapState(memoRules, 2)
		
		close = dgsCreateButton(0.1, 0.85, 0.75, 0.1, "Cerrar", true, bmxRulesGUI)
		addEventHandler("onDgsMouseClickDown", close, closeRules)
		
		showCursor( true )
	end
end

function closeRules()
	if (source == close) then
		destroyElement(bmxRulesGUI)
		bmxRulesGUI = nil
		showCursor(false)
	end
end

markerLocations = {
	[1] = {1863.9013671875, -1391.4072265625, 13.484829902649},
	[2] = {1897.8330078125, -1353.4970703125, 13.482772827148},
	[3] = {1955.759765625, -1448.4755859375, 13.478991508484},
	[4] = {584.3681640625, -1846.716796875, 5.5533819198608},
}

function createSpMarkers()
	for i=1, #markerLocations do
		local pickup = createPickup(markerLocations[i][1], markerLocations[i][2], markerLocations[i][3], 3, 1239)
		setElementData(pickup, "sppickup", true)
	end
end
addEventHandler("onClientResourceStart", root, createSpMarkers)

function hitSpPickup(thePlayer, matchingDimension)
	if thePlayer == localPlayer then
		if getElementData(source, "sppickup") then
			local theVehicle = getPedOccupiedVehicle(thePlayer)
			if theVehicle then
				if isABMX(theVehicle) then
					bmxRules()
				end
			else
				bmxRules()
			end
		end
	end
end
addEventHandler("onClientPickupHit", root, hitSpPickup)

--BMX STUFF

local controlsActive = false
local minus = false
local plus  = false
local left  = false
local right  = false
local forwardKey = false
local backKey = false

function startBMXControls()
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	if theVehicle and not isVehicleOnGround(theVehicle) and isABMX(theVehicle) and (isElementWithinColShape(theVehicle, bmxCol) or isElementWithinColShape(theVehicle, beachBmxCol)) then
		if isControlEnabled("vehicle_look_left") then
			toggleControl("vehicle_look_left", false)
		end
		if isControlEnabled("vehicle_look_right") then
			toggleControl("vehicle_look_right", false)
		end
		
		local rx, ry, rz  = getElementRotation( theVehicle )
		if getKeyState( forwardKey ) == true or getKeyState( backKey ) == true then -- is doing a flip, pulling back or leaning forward
			if getKeyState(backKey) then
				setElementRotation( theVehicle, rx + 1.5, 0, rz )
			else
				setElementRotation( theVehicle, rx - 1.5, 0, rz )
			end
		end
		
		if getKeyState("q") or getKeyState("e") then
			if getKeyState("q") then
				setElementAngularVelocity(theVehicle, 0, 0, 0.075)
			else
				setElementAngularVelocity(theVehicle, 0, 0, -0.075)
			end
		end
	end
end

addEventHandler("onClientColShapeHit", resourceRoot, function(thePlayer)
	if source == bmxCol or source == beachBmxCol then
		if thePlayer == localPlayer then
			if not controlsActive then
				addEventHandler("onClientRender", root, startBMXControls)
				controlsActive = true
			
				local forwardKeys = getBoundKeys ("steer_forward")
				local backKeys = getBoundKeys ("steer_back")
					
				setPedCanBeKnockedOffBike(localPlayer, false) -- probably not the best way to do it, but the only way atm. No events etc for cancelling bunnyhop as it goes too high when ped stat is 1000
				
				triggerServerEvent("setPedBikeStatEv", localPlayer, localPlayer, true)
				
				for keyName, state in pairs(forwardKeys) do
					forwardKey = keyName
					break
				end
				
				for keyName, state in pairs(backKeys) do
					backKey = keyName
					break
				end
			end
		end
	end
end)

addEventHandler("onClientColShapeLeave", resourceRoot, function(thePlayer)
	if source == bmxCol or source == beachBmxCol then
		if thePlayer == localPlayer then
			if controlsActive then
				removeEventHandler("onClientRender", root, startBMXControls)
				controlsActive = false
				
				setPedCanBeKnockedOffBike(localPlayer, true) -- probably not the best way to do it, but the only way atm. No events etc for cancelling bunnyhop as it goes too high when ped stat is 1000
				
				triggerServerEvent("setPedBikeStatEv", localPlayer, localPlayer, false)
				
				toggleControl("vehicle_look_left", true)
				toggleControl("vehicle_look_right", true)

				forwardKey = false
				backKey = false
			end
		end
	end
end)