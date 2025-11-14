function ensureVehicleColumnsExist()
	local db = exports.mysql:getConn('mta_owl')
	
    local query = dbQuery(db, "DESCRIBE vehicles")
    local result = dbPoll(query, -1)

    local hasPolished = false
    local hasDirtLevel = false
    local hasDirtSubLevel = false

    for _, row in ipairs(result) do
        if row.Field == "polished" then
            hasPolished = true
        elseif row.Field == "dirtlevel" then
            hasDirtLevel = true
        elseif row.Field == "dirtsublevel" then
            hasDirtSubLevel = true
        end
    end

    if not hasPolished then
        dbExec(db, "ALTER TABLE vehicles ADD COLUMN polished INT(1) DEFAULT 0")
		
		outputDebugString("[TM_JETWASH] Created 'polished' column in 'vehicles' MySQL Table.")
    end

    if not hasDirtLevel then
        dbExec(db, "ALTER TABLE vehicles ADD COLUMN dirtlevel INT(1) DEFAULT 0")
		
		outputDebugString("[TM_JETWASH] Created 'dirtlevel' column in 'vehicles' MySQL Table.")
    end

    if not hasDirtSubLevel then
        dbExec(db, "ALTER TABLE vehicles ADD COLUMN dirtsublevel INT(1) DEFAULT 0")
		
		outputDebugString("[TM_JETWASH] Created 'dirtsublevel' column in 'vehicles' MySQL Table.")
    end
end

function ensureJetWashTableExists()
	local db = exports.mysql:getConn('mta_owl')
	
    local query = dbQuery(db, "SHOW TABLES LIKE 'jetwash'")
    local result = dbPoll(query, -1)

    if #result == 0 then
        -- Table doesn't exist, create it
        dbExec(db, "CREATE TABLE jetwash (id INT AUTO_INCREMENT, posX FLOAT, posY FLOAT, posZ FLOAT, rotX FLOAT, rotY FLOAT, rotZ FLOAT, creator TEXT, PRIMARY KEY (id), owner INT DEFAULT 0)")
		
		outputDebugString("[TM_JETWASH] Created 'jetwash' MySQL table.")
    end
end

local warnedForRestart = false
function setVehicleDirtStats(theVehicle, stats)
	if theVehicle and isElement(theVehicle) then
		if stats and type(stats) == "table" then
			if stats.polished and stats.dirtlevel and stats.dirtsublevel then
				exports['anticheat']:changeProtectedElementDataEx(theVehicle, "polished", tonumber(stats.polished), true)
				exports['anticheat']:changeProtectedElementDataEx(theVehicle, "vehicle:dirt", tonumber(stats.dirtlevel), true)
				exports['anticheat']:changeProtectedElementDataEx(theVehicle, "vehicle:dirt:sub", tonumber(stats.dirtsublevel), true)
			else
				if not warnedForRestart then
					warnedForRestart = true
					outputDebugString("[TM_JETWASH] Failed to find the MySQL columns required.")
					outputDebugString("[TM_JETWASH] If this is your first time running the resource, restart it to create the necessary columns.")
				end
			end
		else
			if not warnedForRestart then
				warnedForRestart = true
				outputDebugString("[TM_JETWASH] Failed to find the MySQL columns required.")
				outputDebugString("[TM_JETWASH] If this is your first time running the resource, restart it to create the necessary columns.")
			end
		end
	end
end

function lowerVehicleDirtLevel(theVehicle)
	if theVehicle then
		local dirtLevel = getElementData(theVehicle, "vehicle:dirt")
		if dirtLevel then
			local dirtLevel = tonumber(dirtLevel)
			local newDirtLevel = dirtLevel - 1
			
			if newDirtLevel < 0 then
				setElementData(theVehicle, "vehicle:dirt", 0, true)
			else
				setElementData(theVehicle, "vehicle:dirt", newDirtLevel, true)
			end
		end
	end
end
addEvent("lowerVehicleDirtLevel", true)
addEventHandler("lowerVehicleDirtLevel", root, lowerVehicleDirtLevel)

function updateVehDirtLevel(theVehicle)
	if theVehicle then
		local dirtLevel = getElementData(theVehicle, "vehicle:dirt")
		local polished = getElementData(theVehicle, "polished")
		local dirtSubLevel = getElementData(theVehicle, "vehicle:dirt:sub")
		
		if dirtLevel then
			if polished and tonumber(polished) > 0 then
				if tonumber(polished) > polishedSteps then
					setElementData(theVehicle, "polished", 0, true)
					setElementData(theVehicle, "vehicle:dirt", 0, true)
				else
					setElementData(theVehicle, "polished", tonumber(polished) + 1)
				end
				return
			elseif dirtSubLevel then
				if tonumber(dirtSubLevel) > 3 then
					setElementData(theVehicle, "vehicle:dirt:sub", 1, true)
					
					if dirtLevel + 1 > 5 then
						dirtLevel = 4 
					end
					
					setElementData(theVehicle, "vehicle:dirt", dirtLevel + 1, true)
				else
					setElementData(theVehicle, "vehicle:dirt:sub", tonumber(dirtSubLevel) + 1, true)
				end
			else
				setElementData(theVehicle, "vehicle:dirt:sub", 1, true)
			end
		end
	end
end
addEvent("updateVehDirtLevel", true)
addEventHandler("updateVehDirtLevel", root, updateVehDirtLevel)

function vehicleExit(thePlayer, seat)
	if isElement(thePlayer) then
		local connection = exports.mysql:getConn('mta_owl')
		local dbid = getElementData(source, "dbid")
		
		local dirtLevel = getElementData(source, "vehicle:dirt")
		local polished = getElementData(source, "polished")
		local dirtSubLevel = getElementData(source, "vehicle:dirt:sub")
		
		if dbid and dbid > 0 then
			dbExec(connection, "UPDATE vehicles SET dirtlevel=?, dirtsublevel=?, polished=? WHERE id=?", amountOfMoney, dbid)
		end
	end
end
addEventHandler("onVehicleExit", root, vehicleExit)

function polishAVehicle(thePlayer, theVehicle)
	if theVehicle then
		local vehicleName = exports["global"]:getVehicleName(theVehicle) or "vehicle"
		local dirtLevel = getElementData(theVehicle, "vehicle:dirt")
		
		if dirtLevel and tonumber(dirtLevel) > 0 then
			outputChatBox(string.format(vehicleMustBeCleanText, vehicleName), thePlayer, 0, 255, 0)

			return
		else
			setElementData(theVehicle, "polished", 1, true)
			setElementData(theVehicle, "vehicle:dirt:sub", 0, true)
			
			outputChatBox(string.format(polishVehicleText, vehicleName), thePlayer, 0, 255, 0)
			
			local x,y,z = getElementPosition(thePlayer); --get your position
			local vx,vy,vz 	= getElementPosition(theVehicle); --get the players position
	 
			setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))
			exports.global:applyAnimation(thePlayer, "CAR_CHAT", "car_talkm_loop", 3000, true, false, false)
			
			triggerEvent('sendAme', thePlayer, string.format(polishVehicleMeText, vehicleName))
		end
	end
end
addEvent("polishAVehicle", true)
addEventHandler("polishAVehicle", root, polishAVehicle)

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end