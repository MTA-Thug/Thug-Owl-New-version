dirtyVehicles = {}

dirtTextures = {
	[0] = {tex="files/0.png"},
	[1] = {tex="files/1.png"},
	[2] = {tex="files/2.png"},
	[3] = {tex="files/3.png"},
	[4] = {tex="files/4.png"},
	[5] = {tex="files/5.png"},
}

function setVehicleDirtLevel(theVehicle)
	if theVehicle then
		if dirtyVehicles[theVehicle] then
			destroyElement(dirtyVehicles[theVehicle].shader)
			dirtyVehicles[theVehicle].shader = nil
			
			if isElement(dirtyVehicles[theVehicle].tex) then
				destroyElement(dirtyVehicles[theVehicle].tex)
				dirtyVehicles[theVehicle].tex = nil
			end

			dirtyVehicles[theVehicle] = nil
		end
			
		local polished = getElementData(theVehicle, "polished")
		local dirtLevel = getElementData(theVehicle, "vehicle:dirt")
		if polished and tonumber(polished) > 0 then
			dirtyVehicles[theVehicle] = {}
			dirtyVehicles[theVehicle].shader = dxCreateShader("files/car_polish.fx")
			
			for k, v in pairs(replaceTextures) do
				engineApplyShaderToWorldTexture(dirtyVehicles[theVehicle].shader, v[1], theVehicle)
			end
			
			timer = setTimer( function()
				if dirtyVehicles[theVehicle] and dirtyVehicles[theVehicle].shader then
					local r,g,b,a = getWaterColor()
					dxSetShaderValue(dirtyVehicles[theVehicle].shader, "gVehicleColor", r/255, g/255, b/255, a/255);
				end
			end, 5000, 0)
		elseif dirtLevel then
			local dirtLevel = tonumber(dirtLevel)
			dirtyVehicles[theVehicle] = {}
			dirtyVehicles[theVehicle].shader = dxCreateShader("files/texoverlay.fx", 0, 0, false, "vehicle")
			dirtyVehicles[theVehicle].tex = dxCreateTexture(dirtTextures[dirtLevel].tex)

			dxSetShaderValue(dirtyVehicles[theVehicle].shader, "overlayTexture", dirtyVehicles[theVehicle].tex)
			
			for k, v in pairs(replaceTextures) do
				if (v.noWhite and dirtLevel ~= 0) or not v.noWhite then
					engineApplyShaderToWorldTexture(dirtyVehicles[theVehicle].shader, v[1], theVehicle)
				end
			end
		end
	end
end

addEventHandler("onClientElementStreamIn", root, function()
	if getElementType(source) == "vehicle" then
		if not dirtyVehicles[source] or dirtyVehicles[source] == nil then
			setVehicleDirtLevel(source)
		end
	end
end)

addEventHandler("onClientElementStreamOut", root, function()
	if getElementType(source) == "vehicle" then
		if dirtyVehicles[source] then
			destroyElement(dirtyVehicles[source].shader)
			dirtyVehicles[source].shader = nil
			
			if isElement(dirtyVehicles[source].tex) then
				destroyElement(dirtyVehicles[source].tex)
				dirtyVehicles[source].tex = nil
			end
			
			dirtyVehicles[source] = nil
		end
	end
end)

addEventHandler("onClientResourceStart", root, function(startedRes)
	if getResourceName(startedRes) == "tm_jetwash" then
		local x, y, z = getElementPosition(localPlayer)
		local vehs = getElementsWithinRange(x, y, z, 100, "vehicle")
		for _, veh in pairs( vehs) do
			setVehicleDirtLevel(veh)
		end			
	end
end)

addEventHandler("onClientElementDataChange", root, function(theKey, oldValue, newValue)
	if (getElementType(source) == "vehicle") and (theKey == "vehicle:dirt" or theKey == "polished") then
		if newValue and tonumber(newValue) then
			setVehicleDirtLevel(source)
		end
	end
end)

---------------------------------------------------------------------------------------------

function getSurfaceVehicleIsOn(vehicle)
    if isElement(vehicle) and (isVehicleOnGround(vehicle) or isElementInWater(vehicle)) then -- Is an element and is touching any surface?
        local cx, cy, cz = getElementPosition(vehicle) -- Get the position of the vehicle
		local x, y, z = getPositionFromElementOffset(localPlayer, 0, 5, 0)
        local gz = getGroundPosition(x, y, z) -- Get the Z position of the ground the vehicle is on (-0.001 because of processLineOfSight)
        local hit, _, _, _, _, _, _, _, surface = processLineOfSight(x, y, z, x, y, gz - 10) -- This will get the material of the thing the car is standing on
        if hit then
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
currentMaterial = nil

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

function getDrivingMaterial()
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	
	if theVehicle then
		if getVehicleType(theVehicle) ~= "Boat" and getVehicleType(theVehicle) ~= "Helicopter" and getVehicleType(theVehicle) ~= "Plane" then
			local surface = getSurfaceVehicleIsOn(theVehicle)
			if currentMaterial == nil or offroadMaterials[surface] then
				currentMaterial = surface
				
				if offroadMaterials[surface] and getElementSpeed(theVehicle) > 1 then
					currentState = "offroad"
					
					triggerLatentServerEvent("updateVehDirtLevel", root, theVehicle)
				end
				
			end
		end
	else
		currentState = nil
	end
end
setTimer(getDrivingMaterial, 5000, 0)