local gHandlingFlags =  
{ 
    _1G_BOOST = 0x1, 
    _2G_BOOST = 0x2, 
    NPC_ANTI_ROLL = 0x4, 
    NPC_NEUTRAL_HANDL = 0x8, 
    NO_HANDBRAKE = 0x10, 
    STEER_REARWHEELS = 0x20, 
    HB_REARWHEEL_STEER = 0x40, 
    ALT_STEER_OPT = 0x80, 
    WHEEL_F_NARROW2 = 0x100, 
    WHEEL_F_NARROW = 0x200, 
    WHEEL_F_WIDE = 0x400, 
    WHEEL_F_WIDE2 = 0x800, 
    WHEEL_R_NARROW2 = 0x1000, 
    WHEEL_R_NARROW = 0x2000, 
    WHEEL_R_WIDE = 0x4000, 
    WHEEL_R_WIDE2 = 0x8000, 
    HYDRAULIC_GEOM = 0x10000, 
    HYDRAULIC_INST = 0x20000, 
    HYDRAULIC_NONE = 0x40000, 
    NOS_INST = 0x80000, 
    OFFROAD_ABILITY = 0x100000, 
    OFFROAD_ABILITY2 = 0x200000, 
    HALOGEN_LIGHTS = 0x400000, 
    PROC_REARWHEEL_1ST = 0x800000, 
    USE_MAXSP_LIMIT = 0x1000000, 
    LOW_RIDER = 0x2000000, 
    STREET_RACER = 0x4000000, 
    --UNDEFINED = 0x8000000, 
    SWINGING_CHASSIS = 0x10000000 
}; 
  
function isFlagSet( val, flag ) 
    return (bitAnd( val, flag ) == flag) 
end 
  
function getVehicleHandlingFlags( vehicle ) 
    local retFlags = { }; 
    local flags = getVehicleHandling( vehicle )["handlingFlags"]; 
    for name, flag in pairs( gHandlingFlags ) do 
        if isFlagSet( flags, flag ) then 
            retFlags[ name ] = true; 
        end 
    end 
    return retFlags; 
end

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

function getSurfaceVehicleIsOn(vehicle)
    --if isElement(vehicle) and (isVehicleOnGround(vehicle) or isElementInWater(vehicle)) then -- Is an element and is touching any surface?
    if isElement(vehicle) then -- Is an element and is touching any surface?
        local cx, cy, cz = getElementPosition(vehicle) -- Get the position of the vehicle
		local x, y, z = getPositionFromElementOffset(localPlayer, 0, 5, 5)
		
        local hit, _, _, _, hit2, _, _, _, surface = processLineOfSight(x, y, z, x, y, z-15, true, false, false, true) -- This will get the material of the thing the car is standing on
        if hit or hit2 then
            return surface -- If everything is correct, stop executing this function and return the surface type
        end
    end
	
    return false -- If something isn't correct, return false
end

offroadMaterials = { 
	[9] = true,
	[10] = true,
	[11] = true,
	[12] = true,
	[13] = true, 
	[14] = true, 
	[15] = true,
	[16] = true, 
	[17] = true, 
	[20] = true,
	[80] = true, 
	[81] = true, 
	[82] = true, 
	[115] = true, 
	[116] = true,
	[117] = true, 
	[118] = true, 
	[119] = true, 
	[120] = true, 
	[121] = true, 
	[122] = true, 
	[125] = true, 
	[146] = true, 
	[147] = true, 
	[148] = true, 
	[149] = true, 
	[150] = true, 
	[151] = true, 
	[152] = true,
	[153] = true, 
	[160] = true,
	[19] = true, 
	[21] = true,
	[22] = true, 
	[24] = true,
	[25] = true, 
	[26] = true, 
	[27] = true, 
	[40] = true, 
	[83] = true, 
	[84] = true,
	[87] = true, 
	[88] = true, 
	[100] = true,
	[110] = true,
	[123] = true,
	[124] = true, 
	[126] = true, 
	[128] = true, 
	[129] = true, 
	[130] = true,
	[132] = true, 
	[133] = true,
	[141] = true,
	[142] = true, 
	[145] = true,
	[155] = true, 
	[156] = true, 
	[28] = true, 
	[29] = true, 
	[30] = true, 
	[31] = true, 
	[32] = true, 
	[33] = true, 
	[74] = true, 
	[75] = true, 
	[76] = true, 
	[77] = true,
	[78] = true, 
	[79] = true, 
	[86] = true, 
	[96] = true, 
	[97] = true, 
	[98] = true, 
	[99] = true, 
	[131] = true, 
	[143] = true,
	[157] = true,
 }
currentState = nil
currentMaterial = false

function getDrivingMaterial()
	if not fuckHandlingUp then
		return
	end
	
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	if theVehicle then
		local surface = getSurfaceVehicleIsOn(theVehicle)
		if not currentMaterial or surface ~= currentMaterial then
			local weatherID = getWeather()
			local rain = false
			if rainWeathers[weatherID] then
				rain = true
			end
			
			if getElementDimension(theVehicle) == 0 then
				if offroadMaterials[surface] then
					currentState = "offroad"
					--outputDebugString(currentState)
					
					triggerServerEvent("setOffroadHandling", root, theVehicle, currentState, false, rain)
				elseif not offroadMaterials[surface] then
					currentState = "onroad"
					
					triggerServerEvent("setOffroadHandling", root, theVehicle, currentState, false, rain)
				else
					currentState = "onroad"
				end
				
				currentMaterial = surface
			end
		end
	else
		currentState = false
	end
end
setTimer(getDrivingMaterial, 3500, 0)

---------------------- BIKE STUFF ---------------------------------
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
				if getVehicleType(theVehicle) == "Bike" then
					local speedms, speedkmh, speedmph = getElementSpeed(theVehicle), getElementSpeed(theVehicle, 1), getElementSpeed(theVehicle, 2)
					local roundedSpeedms, roundedSpeedkmh, roundedSpeedmph = math.floor(speedms) == speedms and speedms or string.format(speedms, "%.1f"), math.floor(speedkmh) == speedkmh and speedkmh or string.format(speedkmh, "%.1f"), math.floor(speedmph) == speedmph and speedmph or string.format(speedmph, "%.1f")
					
					if leaningForward == false then
						if getPedControlState("accelerate") and speedmph > leanForwardSpeed then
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
end
addEventHandler("onClientKey", root, playerPressedKey)