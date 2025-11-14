function vehicleCrash(collider, damageImpulseMag)
	if source == getPedOccupiedVehicle(localPlayer) then
		if damageImpulseMag > 1000 then
			if not getElementData(localPlayer, "seatbelt") then
				triggerServerEvent("crashThroughWindow", localPlayer, localPlayer, damageImpulseMag)
			end
		end
	end
end
addEventHandler("onClientVehicleCollision", root, vehicleCrash)

-- realistic bike reversing
function isVehicleReversing(theVehicle)
	if not theVehicle or not isElement (theVehicle) or not getVehicleOccupant ( theVehicle, 0 ) then--or not getPedControlState(localPlayer, "brake_reverse")
		return false
	end
	if getElementSpeed(theVehicle, "km/h") <= 4 then
		return false
	end

	local getMatrix = getElementMatrix (theVehicle)
	local getVelocity = Vector3 (getElementVelocity(theVehicle))
	local getVectorDirection = (getVelocity.x * getMatrix[2][1]) + (getVelocity.y * getMatrix[2][2]) + (getVelocity.z * getMatrix[2][3])
	if (getVectorDirection >= 0) then
		return false
	end
	return true
end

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

function setElementSpeed(element, unit, speed)
	if (unit == nil) then unit = 0 end
	if (speed == nil) then speed = 0 end
	speed = tonumber(speed)
	local acSpeed = getElementSpeed(element, unit)
	if (acSpeed~=false) then
		local diff = speed/acSpeed
		local x,y,z = getElementVelocity(element)
		setElementVelocity(element,x*diff,y*diff,z*diff)
		return true
	else
		return false
	end
end

function monitoring()
	local x,y,z = getElementPosition(localPlayer)
	local veh = getPedOccupiedVehicle(localPlayer)
	if (veh) and getVehicleController(veh) == localPlayer then
		if getVehicleType(veh) == "Bike" then
			if isVehicleReversing(veh) then
				if getPedControlState(localPlayer, "brake_reverse") and isVehicleOnGround(veh) then
					local speed = getElementSpeed(veh, "km/h")
					if speed > bikeReverseSpeed then
						setElementSpeed(veh, "km/h", speed*0.8)
					end
				end
			end
		end
	end
end
addEventHandler("onClientRender",root,monitoring)