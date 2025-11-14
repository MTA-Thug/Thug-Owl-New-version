local mysql = exports.mysql

function SmallestID ( )
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM gymmachines AS e1 LEFT JOIN gymmachines AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

--FUEL PUMP CREATION
function createGymMachine(posX, posY, posZ, rotX, rotY, rotZ, id, creator, gymType, int, dim)
	spawnedEquipment[id] = createObject(equipmentTypes[gymType].model, posX, posY, posZ + equipmentTypes[gymType].zOffset, 0, 0, equipmentTypes[gymType].defaultRot + rotZ)
	setElementInterior(spawnedEquipment[id], int)
	setElementDimension(spawnedEquipment[id], dim)
	
	if spawnedEquipment[id] and isElement(spawnedEquipment[id]) then
		setElementData(spawnedEquipment[id], "creator", creator, true)
		setElementData(spawnedEquipment[id], "gymequipment", true, true)
		setElementData(spawnedEquipment[id], "dbid", id, true)
		setElementData(spawnedEquipment[id], "gym:type", gymType, true)
		
		ods("Loaded gym equipment ID# "..id.."")
	end
	
	return spawnedEquipment[id]
end

function onServerStart()
	local sqlHandler = mysql:query("SELECT * FROM gymmachines")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc( sqlHandler )
			if not row then break end
			
			createGymMachine(tonumber(row["x"]), tonumber(row["y"]), tonumber(row["z"]), tonumber(row["rx"]), tonumber(row["ry"]), tonumber(row["rz"]), tonumber(row["id"]), row["creator"], row["type"], tonumber(row["interior"]), tonumber(row["dimension"]))
		end
		
	end
	mysql:free_result(sqlHandler)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), onServerStart)

function insertGymMachine(p, cmd, gymType)
	if exports[globalOrIntegration]:isPlayerAdmin(p) then
		if not gymType or not equipmentTypes[gymType] then
			outputChatBox("SYNTAX: /" .. cmd .. " [Type]", p, 255, 194, 14)
			outputChatBox("- Types: bike, bench, treadmill", p, 255, 255, 255)
			
			return
		end
		
		local x, y, z = getElementPosition(p)
		local int = getElementInterior(p)
		local dim = getElementDimension(p)
		local z = z
		local rx = 0
		local ry = 0
		local rz = getPedRotation(p)-180
		local id = SmallestID()
		
		local query = mysql:query_free ( "INSERT INTO gymmachines SET id='"..tonumber(id).."', interior='"..tonumber(int).."', dimension='"..tonumber(dim).."', type='"..gymType.."', x='" .. x .. "', y='" .. y .. "', z='" .. z .. "', rx='" .. rx .. "', ry='" .. ry .. "', rz='" .. rz .. "', creator='"..getElementData(p, "account:username").."'" )
		if query then
			outputChatBox("[ADMIN] Gym Machine successfully created with ID # "..id..".", p, 0, 255, 0)
			createGymMachine(x, y, z, rx, ry, rz, id, getElementData(p, "account:username"), gymType, int, dim)
			
			local newX, newY, newZ = getPositionFromElementOffset(p, 1, 0, 0)
			setElementPosition(p, newX, newY, newZ)
		end
	end
end
addCommandHandler("addgymmachine", insertGymMachine)
addCommandHandler("addgm", insertGymMachine)

function getNearbyGymMachines(p)
	if exports[globalOrIntegration]:isPlayerAdmin(p) then
		local px, py, pz = getElementPosition ( p )
		local dimension = getElementDimension ( p )
		local count = 0
		
		outputChatBox ( "Nearby Gym Machines:", p, 0, 255, 0, false )
		
		for i,v in ipairs ( getElementsByType ( "object" ) ) do
			if getElementData ( v, "gymequipment" ) and getElementDimension ( v ) == dimension then
				local x, y, z = getElementPosition ( v )
				local distance = getDistanceBetweenPoints3D ( px, py, pz, x, y, z )
				
				if distance < 10 then
					local dbid = getElementData ( v, "dbid" )
					local creator = getElementData ( v, "creator" )
					local gtype = getElementData ( v, "gym:type" )
					
					outputChatBox ( " ID " .. dbid .. " - Creator: "..creator.." - Type: "..gtype.."", p, 255, 126, 0, false )
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox ( "   None.", p, 255, 126, 0, false )
		end
	end
end
addCommandHandler("nearbygm", getNearbyGymMachines)
addCommandHandler("nearbygymmachines", getNearbyGymMachines)

function deleteGymMachine( p, cmd, id )
	if exports[globalOrIntegration]:isPlayerAdmin(p) then
		if not tonumber(id) then
			outputChatBox("SYNTAX: /" .. cmd .. " [Gym Machine ID]", p, 255, 194, 14)
		else
			local query = mysql:query_free ( "DELETE FROM gymmachines WHERE id = " .. id )
			
			if query then
				local deleter = string.gsub ( getPlayerName ( p ), "_", " " )
					
				local destroyed = false
				for i,v in pairs ( getElementsByType ( "object" ) ) do
					if isElement ( v ) and getElementData ( v, "gymequipment" ) and getElementData ( v, "dbid" ) == tonumber ( id ) then
						destroyElement ( v )
						
						destroyed = true
					end
				end
				
				if destroyed then
					outputChatBox ( "Deleted Gym Machine with ID " .. id ..".", p, 255, 0, 0, false )
					exports.global:sendMessageToAdmins ( "AdmWarn: " .. deleter .. " deleted a Gym Machine with ID " .. id )
				else
					outputChatBox ( "Gym Machine with ID " .. id .." does not exist.", p, 255, 0, 0, false )
				end
			else
				outputChatBox ( "Invalid Gym Machine ID specified.", p, 255, 0, 0, false )
			end
		end
	end
end
addCommandHandler("delgm", deleteGymMachine)
addCommandHandler("delgymachine", deleteGymMachine)