local dieselSmokeDensity = 0.8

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

function getVehicleRPM(vehicle)
    local vehicleRPM = 0
    if (vehicle) then
        if (getVehicleEngineState(vehicle) == true) then
            if getVehicleCurrentGear(vehicle) > 0 then
                vehicleRPM = math.floor(((getElementSpeed(vehicle, "km/h") / getVehicleCurrentGear(vehicle)) * 160) + 0.5)
                if (vehicleRPM < 650) then
                    vehicleRPM = math.random(650, 750)
                elseif (vehicleRPM >= 9000) then
                    vehicleRPM = math.random(9000, 9900)
                end
            else
                vehicleRPM = math.floor((getElementSpeed(vehicle, "km/h") * 160) + 0.5)
                if (vehicleRPM < 650) then
                    vehicleRPM = math.random(650, 750)
                elseif (vehicleRPM >= 9000) then
                    vehicleRPM = math.random(9000, 9900)
                end
            end
        else
            vehicleRPM = 0
        end

        return tonumber(vehicleRPM)
    else
        return 0
    end
end

local effectElements = {}
local attachedEffects = {}

-- Taken from https://wiki.multitheftauto.com/wiki/GetElementMatrix example
function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z  -- Return the transformed point
end

function attachEffect(effect, element, pos)
	attachedEffects[effect] = { effect = effect, element = element, pos = pos }
	addEventHandler("onClientElementDestroy", effect, function() attachedEffects[effect] = nil end)
	addEventHandler("onClientElementDestroy", element, function() attachedEffects[effect] = nil end)
	return true
end

addEventHandler("onClientPreRender", root, 	
	function()
		for fx, info in pairs(attachedEffects) do
			if info and info.element then
				local x, y, z = getPositionFromElementOffset(info.element, info.pos.x, info.pos.y, info.pos.z)
				setElementPosition(fx, x, y, z)
				
				local RPM = getVehicleRPM(info.element)
				local handling = getVehicleHandling(info.element)
				local nm = handling.maxVelocity
				local newDensity = (RPM/45000)*(getVehicleCurrentGear(info.element) or 1)
				local newDensity = ((RPM/nm)/650) * getVehicleCurrentGear(info.element)

				if newDensity > 0.8 then
					newDensity = 1.2
				--elseif newDensity < 0.3 then
					--newDensity = 0
				end
				
				newDensity = newDensity * dieselSmokeDensity
				
				setEffectDensity(fx, newDensity)
			end
		end
	end
)

local checkVehicles = {}

function onMaintenanceResourceStart()
	local vehicles = getElementsByType("vehicle")
	for k, v in pairs(vehicles) do
		if isElementStreamedIn(v) then
			checkVehicles[v] = v
		end
	end
	
	setTimer(function()
		processVehicleDieselEffects()
	end, 1000, 0)
end
addEventHandler("onClientResourceStart", resourceRoot, onMaintenanceResourceStart)

addEventHandler( "onClientElementStreamIn", root, 
    function ()
        if getElementType(source) == "vehicle" then
			checkVehicles[source] = source
        end
    end
)

addEventHandler( "onClientElementStreamOut", root, 
    function ()
        if getElementType(source) == "vehicle" and checkVehicles[source] then
			checkVehicles[source] = nil
			removeVehicleDieselEffect(source)
        end
    end
)

function processVehicleDieselEffects()
	for k, v in pairs(checkVehicles) do
		if v and isElement(v) then
			if getVehicleHandling(v)["engineType"] == "diesel" then
				if exports["item-system"]:hasItem(v, 302) then
					addVehicleDieselEffect(v)
				end
			end
		end
	end
end

function addVehicleDieselEffect(theVehicle)
	local x, y, z = getVehicleDummyPosition(theVehicle, "exhaust")
	effectElements[theVehicle] = createEffect("riot_smoke", theVehicle.position)
	attachEffect(effectElements[theVehicle], theVehicle, Vector3(x, y, z))
	
	local obj = effectElements[theVehicle]
	setTimer(function(obj)
		if obj and isElement(obj) then
			destroyElement(obj)
		end
	end, 5000, 1, obj)
end

function removeVehicleDieselEffect(theVehicle)
	if effectElements[theVehicle] then
		if isElement(effectElements[theVehicle]) then destroyElement(effectElements[theVehicle]) end
		effectElements[theVehicle] = nil
	end
end