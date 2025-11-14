local bouncingVehicles = {}
local bounceTimer = false

function doVehicleBounce()
	if bouncingVehicles then
		for k, v in pairs(bouncingVehicles) do
			if k and isElement(k) then
				if v.state == "up" then -- vehicle gotta go up
					setVehicleHandling(k, "suspensionLowerLimit", v.originalLowerLimit + bounceAmount)
					
					bouncingVehicles[k].state = "down"
				else -- vehicle gotta go down
					setVehicleHandling(k, "suspensionLowerLimit", v.originalLowerLimit)
					
					bouncingVehicles[k].state = "up"
				end
			else
				bouncingVehicles[k] = nil
			end
		end
	end
end

function addVehicleToBounce(theVehicle)
	if theVehicle and getElementType(theVehicle) == "vehicle" and not bouncingVehicles[theVehicle] then	
		bouncingVehicles[theVehicle] = {}
		bouncingVehicles[theVehicle].state = "up"
		
		local handling = getVehicleHandling(theVehicle)
		bouncingVehicles[theVehicle].originalLowerLimit = handling["suspensionLowerLimit"]
		
		if not bounceTimer then
			bounceTimer = setTimer(function()
				doVehicleBounce()
			end, bounceRate, 0)
		end
	end
end

function removeVehicleFromBounce(theVehicle)
	if bouncingVehicles[theVehicle] then
		setVehicleHandling(theVehicle, "suspensionLowerLimit",  bouncingVehicles[theVehicle].originalLowerLimit)
		
		bouncingVehicles[theVehicle] = nil
		
		-- add something to count how many bouncing vehicles, if 0, stop it ofc
		local bounceCount = 0
		
		for k, v in pairs(bouncingVehicles) do
			if v then
				bounceCount = bounceCount + 1
			end
		end
		
		if bounceCount == 0 then
			if bounceTimer and isTimer(bounceTimer) then
				killTimer(bounceTimer)
			end
		end
	end
end

function bounceMe(thePlayer)
	local theVehicle = getPedOccupiedVehicle(thePlayer)
	
	if theVehicle then
		local vehicleName = exports["global"]:getVehicleName(theVehicle)
		
		if not string.find(string.lower(vehicleName), "maybach") then
			return
		end
		
		if not bouncingVehicles[theVehicle] then
			addVehicleToBounce(theVehicle)
		else
			removeVehicleFromBounce(theVehicle)
		end
	end
end
addCommandHandler("bcmode", bounceMe)