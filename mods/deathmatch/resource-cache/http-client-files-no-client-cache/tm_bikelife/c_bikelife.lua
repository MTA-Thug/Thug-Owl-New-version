local wheelieCheckRendering = false
local doingWheelieTrick = false
local doingWheelieTrickCancelling = false

local wheelieIFPs = {
	{"files/wheelie1.ifp", "kneeknocker"},
	{"files/wheelie2.ifp", "feetonbars"},
	{"files/wheelie3.ifp", "footonbars"},
	{"files/wheelie4.ifp", "nohands"},
	{"files/wheelie5.ifp", "bikekneeknocker"},
}

function loadCustomWheelieIFPS()
	local allLoaded = true
	
	for k, v in pairs(wheelieIFPs) do
		if not v.loaded then
			if engineLoadIFP(v[1], v[2]) then
				wheelieIFPs[k].loaded = true
				print("[TM_BIKELIFE] "..v[1].." Loaded")
			else
				allLoaded = false
			end
		end
	end
	
	setTimer(function()
		loadCustomWheelieIFPS()
	end, 250, 1)
end
addEventHandler("onClientResourceStart", resourceRoot, loadCustomWheelieIFPS)

function replaceBikelifeMods()
	if useBikelifeMods then
		engineImportTXD(engineLoadTXD("files/sanchez.txd"), 468)
		engineReplaceModel(engineLoadDFF("files/sanchez.dff"), 468, true)
		
		engineImportTXD(engineLoadTXD("files/quadbike.txd"), 471)
		engineReplaceModel(engineLoadDFF("files/quadbike.dff"), 471, true)
	end
end
addEventHandler("onClientResourceStart", resourceRoot, replaceBikelifeMods)

local blControlFade = false

addEventHandler("onClientVehicleEnter", root, function(thePlayer, seat)
	if thePlayer == localPlayer and seat == 0 and isAWheelieBike(source) then
		if (bikeLifeRequireAccess and getElementData(localPlayer, "bikelife:access") == 1) or not bikeLifeRequireAccess then
			if usingTMControls then
				if not exports["tm_controls"]:areControlsImported("bike-life") then
					exports["tm_controls"]:importControlPack("bike-life", controlsTable, "tm_bikelife")
				end
				
				exports["tm_controls"]:showControlPack("bike-life")
				
				if fadeControlsAfterTime then
					if blControlFade and isTimer(blControlFade) then killTimer(blControlFade) end
					
					blControlFade = setTimer(function()
						exports["tm_controls"]:removeControlPack("bike-life")
						
						blControlFade = false
					end, 5000, 1)
				end
			end
	
			if not wheelieCheckRendering then
				wheelieCheckRendering = true
				
				addEventHandler("onClientRender", root, checkWheeliesMang)
			end
		end
	end
end)

addEventHandler("onClientVehicleExit", root, function(thePlayer, seat)
	if thePlayer == localPlayer and seat == 0 then
		if wheelieCheckRendering then
			wheelieCheckRendering = false
			doingWheelieTrickCancelling = false
			doingWheelieTrick = false
			
			removeEventHandler("onClientRender", root, checkWheeliesMang)
			
			if usingTMControls then
				if blControlFade and isTimer(blControlFade) then killTimer(blControlFade) end
				
				exports["tm_controls"]:removeControlPack("bike-life")
			end
		end
	end
end)

local doingWheelie = false
function onClientPlayerStuntStart(stuntType)
    if stuntType == "wheelie" then
		doingWheelie = true
	end
end
addEventHandler("onClientPlayerStuntStart", localPlayer, onClientPlayerStuntStart)

function onClientPlayerStuntFinish(stuntType, stuntTime, stuntDistance)
    if stuntType == "wheelie" then
		doingWheelie = false
	end
end
addEventHandler("onClientPlayerStuntFinish", localPlayer, onClientPlayerStuntFinish)

function isPlayerDoingAWheelie()
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	if theVehicle and isAWheelieBike(theVehicle) then
		return doingWheelie
	end

	return false
end

function checkWheeliesMang()
	if getPedOccupiedVehicle(localPlayer) and isAWheelieBike(getPedOccupiedVehicle(localPlayer)) then
		if not isPlayerDoingAWheelie(localPlayer) then
			if doingWheelieTrick then
				if not doingWheelieTrickCancelling then
					doingWheelieTrickCancelling = true
					doingWheelieTrick = false
					
					triggerServerEvent("cancelWheelieTrick", localPlayer, localPlayer)
				end
			end
		end
	end
end

function sendBackTrickCancellation(thePlayer)
	setPedAnimation(thePlayer, "bikeh", "bikeh_ride", 1000, false,  false, false, false, 1000, false)
	
	if thePlayer == localPlayer then
		doingWheelieTrickCancelling = false
	end
end
addEvent("sendBackTrickCancellation", true)
addEventHandler("sendBackTrickCancellation", root, sendBackTrickCancellation)

function setPlayerWheelieAnimation(thePlayer, block, anim, time, loop, updatepos, interrupt, freeze, blend)
	if thePlayer and block and anim then	
		setPedAnimation(thePlayer, block, anim, -1, false, false, false, true, 250, false)
		
		if thePlayer == localPlayer then
			doingWheelieTrickCancelling = false
			doingWheelieTrick = true
		end
	end
end
addEvent("setPlayerWheelieAnimation", true)
addEventHandler("setPlayerWheelieAnimation", root, setPlayerWheelieAnimation)

function playerPressedKey(button, press)
	if wheelieCheckRendering then
		if (press) and keyBinds[tostring(button)] then
			if isPlayerDoingAWheelie() then
				triggerServerEvent("doWheelieAnimationServer", localPlayer, localPlayer, keyBinds[tostring(button)])
			end
		end
	end
end
addEventHandler("onClientKey", root, playerPressedKey)

---------------------- TUCK IN ---------------------------------
local leaningForward = false

function bikeSpeed(theVehicle)
    if getPedOccupiedVehicle(localPlayer) then
		if getVehicleType(theVehicle) == "Bike" then
            if getPedControlState("accelerate") then
				toggleControl("steer_forward", false)
			else
                toggleControl("steer_forward", true)
				setAnalogControlState( "steer_forward", 0 )
				leaningForward = false
			end
			setTimer(bikeSpeed, 50, 1, theVehicle)
		else
			toggleControl("steer_forward", true)
			setAnalogControlState( "steer_forward", 0 )
			leaningForward = false
		end
	else
		toggleControl("steer_forward", true)
    end
end
addEventHandler("onClientPlayerVehicleEnter", localPlayer, bikeSpeed)

function getElementSpeed(theElement, unit)
    -- Check arguments for errors
    assert(isElement(theElement), "Bad argument 1 @ getElementSpeed (element expected, got " .. type(theElement) .. ")")
    local elementType = getElementType(theElement)
    assert(elementType == "player" or elementType == "ped" or elementType == "object" or elementType == "vehicle" or elementType == "projectile", "Invalid element type @ getElementSpeed (player/ped/object/vehicle/projectile expected, got " .. elementType .. ")")
    assert((unit == nil or type(unit) == "string" or type(unit) == "number") and (unit == nil or (tonumber(unit) and (tonumber(unit) == 0 or tonumber(unit) == 1 or tonumber(unit) == 2)) or unit == "m/s" or unit == "km/h" or unit == "mph"), "Bad argument 2 @ getElementSpeed (invalid speed unit)")
    -- Default to m/s if no unit specified and 'ignore' argument type if the string contains a number
    unit = unit == nil and 0 or ((not tonumber(unit)) and unit or tonumber(unit))
    -- Setup our multiplier to convert the velocity to the specified unit
    local mult = (unit == 0 or unit == "m/s") and 50 or ((unit == 1 or unit == "km/h") and 180 or 111.84681456)
    -- Return the speed by calculating the length of the velocity vector, after converting the velocity to the specified unit
    return (Vector3(getElementVelocity(theElement)) * mult).length
end

function playerPressedKey(button, press)
	local boundKeys = getBoundKeys ("steer_forward")
	if boundKeys[tostring(button)] then
		if (press) then
			local theVehicle = getPedOccupiedVehicle(localPlayer)
			if theVehicle then
				local speedms, speedkmh, speedmph = getElementSpeed(theVehicle), getElementSpeed(theVehicle, 1), getElementSpeed(theVehicle, 2)
				local roundedSpeedms, roundedSpeedkmh, roundedSpeedmph = math.floor(speedms) == speedms and speedms or string.format(speedms, "%.1f"), math.floor(speedkmh) == speedkmh and speedkmh or string.format(speedkmh, "%.1f"), math.floor(speedmph) == speedmph and speedmph or string.format(speedmph, "%.1f")
				
				if leaningForward == false then
					if getPedControlState("accelerate") and speedmph > 80 then
						leaningForward = true
						setAnalogControlState( "steer_forward", 0.5 )
					else
						return
					end
				else
					leaningForward = false
					setAnalogControlState( "steer_forward", 0 )
				end
			end
		end
	end
end
addEventHandler("onClientKey", root, playerPressedKey)