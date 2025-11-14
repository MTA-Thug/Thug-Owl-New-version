deliveryCompanyName = "RS Haul"

TRUCK_LEVELS = {
	[1] = {model=440, max_deliveries=5, level=1},--Rumpo
	[2] = {model=482, max_deliveries=10, level=5},--Burrito
	[3] = {model=498, max_deliveries=20, level=10},--Boxville 1
	[4] = {model=414, max_deliveries=25, level=15},--Mule
}

function canUseTruck(thePlayer, vehicle)
	local model = getElementData(vehicle, "vehicleBaseID") or getElementModel(vehicle)
	local myLevel = exports["job-system-xp"]:getPlayerJobLevel(thePlayer, 1)
	for level, data in ipairs(TRUCK_LEVELS) do
		if model == data.model then
			if myLevel >= data.level then
				return true
			end
		end
	end
	return false
end

function getVehicleMaxDeliveries(vehicle)
	local model = getElementData(vehicle, "vehicleBaseID") or getElementModel(vehicle)
	for level, data in ipairs(TRUCK_LEVELS) do
		if model == data.model then
			return data.max_deliveries
		end
	end
	return false
end

function isPackageVehicle(theVehicle, thePlayer)
	if theVehicle and thePlayer then
		if getElementData(thePlayer, "job") == 1 and getElementData(theVehicle, "job") == 1 and canUseTruck(thePlayer, theVehicle) then
			return true, "job"
		end
	end
	return false
end

function isEventHandlerAdded( sEventName, pElementAttachedTo, func )
    if type( sEventName ) == 'string' and isElement( pElementAttachedTo ) and type( func ) == 'function' then
        local aAttachedFunctions = getEventHandlers( sEventName, pElementAttachedTo )
        if type( aAttachedFunctions ) == 'table' and #aAttachedFunctions > 0 then
            for i, v in ipairs( aAttachedFunctions ) do
                if v == func then
                    return true
                end
            end
        end
    end
    return false
end