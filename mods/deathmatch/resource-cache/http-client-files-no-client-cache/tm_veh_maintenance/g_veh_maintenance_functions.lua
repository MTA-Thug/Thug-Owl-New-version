function doesVehicleHaveMaintenance(theVehicle)
	return defaultMaintenanceTablesING[getVehicleType(theVehicle)]
end

-- functions
function compareTables(table1, table2)
    -- Get the keys from each table
    local keys1 = {}
    local keys2 = {}

    for key, _ in pairs(table1) do
        table.insert(keys1, key)
    end

    for key, _ in pairs(table2) do
        table.insert(keys2, key)
    end

    -- Sort the key lists
    table.sort(keys1)
    table.sort(keys2)

    -- Check if the sorted key lists are the same
    if #keys1 == #keys2 then
        for i, key in ipairs(keys1) do
            if key ~= keys2[i] then
                return false -- Tables have different keys
            end
        end
        return true -- Tables have the same keys
    else
        return false -- Tables have different key counts
    end
end

function getRandomPartFromTable(inputTable)
    local keys = {}
    for key, _ in pairs(inputTable) do
        table.insert(keys, key)
    end

    local randomIndex = math.random(1, #keys)
    return keys[randomIndex]
end

function addMissingParts(table1, table2)
    for key, value in pairs(table1) do
        if not table2[key] then
			--print("Add "..table1[key].name)
			
            table2[key] = value
        end
    end
	
	return table2
end

function removeMissingParts(table1, table2)
    for key, _ in pairs(table2) do
        if not table1[key] then
			--print("Removed "..table2[key].name)
						
            table2[key] = nil
        end
    end
	
	return table2
end

function isVehicleOnRamp(theVehicle)
	if theVehicle then
		local x, y, z = getElementPosition(theVehicle)
		local nearbyObjects = getElementsWithinRange(x, y, z, 5, "object")
		if nearbyObjects then
			local vehicleType = getVehicleType(theVehicle)
			for k, v in pairs(nearbyObjects) do
				if vehicleType == "Automobile" then
					if getElementModel(v) == 2053 then
						if getElementDimension(v) == getElementDimension(theVehicle) then
							local rx, ry, rz = getElementPosition(v)
							if getDistanceBetweenPoints2D(x, y, rx, ry) < 3 then
								return true
							end
						end
					end
				elseif vehicleType == "Bike" then
					return true
				elseif vehicleType == "Quad" then
					return true
				else
					return false
				end
			end
		end
	end
end

function stopEngineStart(theVehicle)
	local maintenanceStats = getElementData(theVehicle, "vehicle:maintenance")
	local vehicleType = getVehicleType(theVehicle)
	
	-- check if something is broken
	local brokenPart = false
	if maintenanceStats then
		for k, v in pairs(maintenanceStats) do
			if v.health and tonumber(v.health) < 1 and defaultMaintenanceTablesING[vehicleType][k].majorPart then
				brokenPart = true
				break
			end
		end
	end
	
	-- check if something is somewhat
	local somewhatBrokenPart = false
	if maintenanceStats then
		for k, v in pairs(maintenanceStats) do
			if v.health and tonumber(v.health) < 25 and defaultMaintenanceTablesING[vehicleType][k].majorPart then
				somewhatBrokenPart = true
				break
			end
		end
	end
	
	if brokenPart then
		return true, majorBrokenPartText
	end
	
	if somewhatBrokenPart then
		if math.random(1, 20) < 10 then
			return true, somewhatBrokenPartText
		end
	end

	return false
end

function willItBreak()
	local randomChance = math.random(1, 10)
	
	if randomChance == 5 then
		return true
	end
	
	return false
end

function math.round(num, decimals)
    decimals = math.pow(10, decimals or 0)
    num = num * decimals
    if num >= 0 then num = math.floor(num + 0.5) else num = math.ceil(num - 0.5) end
    return num / decimals
end

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

function math.percentProgress(currentFish, maxFish)
    -- Ensure maxFish is not zero to avoid division by zero
    if maxFish == 0 then
        return 0
    end

    -- Calculate the percentage
    local percentage = (currentFish / maxFish) * 100

    -- Ensure the result is within the range [0, 100]
    percentage = math.min(100, math.max(0, percentage))

    return percentage
end

function getGradientColor(value)
    value = math.max(0, math.min(100, value))

    local r = math.floor(255 * (1 - value / 100))
    local g = math.floor(255 * (value / 100))
    local b = 0

    return r, g, b
end

function table.copy(tab, recursive)
    local ret = {}
    for key, value in pairs(tab) do
        if (type(value) == "table") and recursive then ret[key] = table.copy(value)
        else ret[key] = value end
    end
    return ret
end

function createDefaultMaintenanceTable(theVehicle, vehicleYear)
	local vehicleType = getVehicleType(theVehicle)
	local defaultMaintenance = {}
	
	if defaultMaintenanceTablesING[vehicleType] then
		local vehShopID = getElementData(theVehicle, "vehicle_shop_id") -- needs to be shop id
		
		for k, v in pairs(table.copy(defaultMaintenanceTablesING[vehicleType], true)) do
			if tonumber(k) then
				if not v.shopIDs or v.shopIDs and v.shopIDs[tonumber(vehShopID)] then
					defaultMaintenance[k] = v
					defaultMaintenance[k].partID = k
					
					if vehicleYear and tonumber(vehicleYear) < 1900+getRealTime().year then
						defaultMaintenance[k].health = defaultMaintenance[k].health - (math.random(1, (1900+getRealTime().year)-vehicleYear) * (defaultMaintenance[k].health/1000))
					end
				end
			end
		end
		
		return defaultMaintenance
	end
	
	return false
end

function sortTableAlphabetically(originalTable)
    -- Extract keys from the original table
    local keys = {}
    for key, _ in pairs(originalTable) do
        table.insert(keys, key)
    end

    -- Sort keys alphabetically
    table.sort(keys)

    -- Create a new table with sorted key-value pairs
    local sortedTable = {}
    for _, key in ipairs(keys) do
        sortedTable[key] = originalTable[key]
    end

    return sortedTable
end