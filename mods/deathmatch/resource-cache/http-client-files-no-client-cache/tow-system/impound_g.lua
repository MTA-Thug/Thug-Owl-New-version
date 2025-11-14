function getPlayerNameFirstLast(player)
	local name = exports.global:getPlayerName(player)
	local parts = exports.global:explode(" ", name)
	return parts[1], parts[#parts]
end

--					 LANE TYPE CONSTS
-- regular cars
LANE_TYPE_CAR = "car"
-- bikes
LANE_TYPE_BIKE = "bike"
-- boats
LANE_TYPE_BOAT = "boat"
-- helis and planes
LANE_TYPE_AIR = "air"
-- larger vehicles
LANE_TYPE_TRUCK = "truck"

function getVehicleLaneType(vehType)
	if vehType == "Automobile" then
		return LANE_TYPE_CAR
	elseif vehType == "Bike" or vehType == "Quad" then
		return LANE_TYPE_BIKE
	elseif vehType == "Boat" then
		return LANE_TYPE_BOAT
	elseif vehType == "Helicopter" or vehType == "Plane" then
		return LANE_TYPE_AIR
	elseif vehType == "Trailer" or vehType == "Truck" or vehType == "Monster Truck" then
		return LANE_TYPE_TRUCK
	else
		return false
	end
end

TOWING_NAME = "MT"
POLICE_NAME = "LSPD"

impName = "Metro Towing Impound"

-- gov pays towing
impoundServiceFee = 250

-- release fees
costPerDay = 30
costOneDay = 325

pdID = 1
fdID = 2
govID = 3
towingID = 4

releasePositions = {
	{ 1768.0712890625, -2060.43359375, 13.540551185608, 0, 0, 270, 0, 0},
	{ 1768.0712890625, -2055.43359375, 13.540551185608, 0, 0, 270, 0, 0},
	{ 1768.0712890625, -2050.43359375, 13.540551185608, 0, 0, 270, 0, 0},
	{ 1768.0712890625, -2045.43359375, 13.540551185608, 0, 0, 270, 0, 0},
	{ 1768.0712890625, -2040.43359375, 13.540551185608, 0, 0, 270, 0, 0},
}


function formatDays(days)
	days = tonumber(days)
	if days == 0 then
		return "Today"
	elseif days == 1 then
		return "Yesterday"
	else
		return days.." days ago"
	end
end