function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z  -- Return the transformed point
end

mysql = exports.mysql

rampCols = {}

rampObjects = {}

function SmallestID()
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM ramps AS e1 LEFT JOIN ramps AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

function ramp_init()
    local result = mysql:query("SELECT * FROM ramps")
    
    if result then
       while true do
            local row = mysql:fetch_assoc(result)
            if not row then break end
            
            ramp_load(row.id)
        end
        
        mysql:free_result(result)
    else
        --exports.global:sendMessageToAdmins("SvWarn: Failed to select ramps from MySQL Database, please panic.")
    end
end
addEventHandler("onResourceStart", resourceRoot, ramp_init)

local frameObjectID = 50010
local rampObjectID = 50009

function ramp_load(id)
    local row = mysql:query_fetch_assoc("SELECT * FROM ramps WHERE id = " .. id)
    
    if row then
        for k, v in pairs(row) do
            if v == null then
                row[k] = nil
            else
                row[k] = tonumber(v) or v
            end
        end
        
        local x, y, z = unpack(fromJSON(row.position))
        local rz = row.rotation
		local int = row.interior
		local dim = row.dimension
		local state = row.state
		
		rampObjects[tonumber(id)] = {}
        
        rampObjects[tonumber(id)]["frame"] = createObject(1337, x, y, z, 0, 0, rz)
		setElementData(rampObjects[tonumber(id)]["frame"], "objectID", frameObjectID, true)
		
		local maxHeightRampCanGo = 2.3
		
		if state then
			realZ = z
		end
		
		local heightDifference = ((z+maxHeightRampCanGo)-realZ) / 100
		
        rampObjects[tonumber(id)]["ramp"] = createObject(1337, x, y, z, 0, 0, rz)
		setElementData(rampObjects[tonumber(id)]["ramp"], "objectID", rampObjectID, true)
		setElementData(rampObjects[tonumber(id)]["ramp"], "maxHeight", realZ + maxHeightRampCanGo)
        setElementData(rampObjects[tonumber(id)]["ramp"], "lowHeight", realZ)
		
		local z = z + (tonumber(state)*heightDifference)
		
		setElementDimension(rampObjects[tonumber(id)]["frame"], dim)
		setElementInterior(rampObjects[tonumber(id)]["frame"], int)
		
		setElementData(rampObjects[tonumber(id)]["frame"], "garageramp", true )
        setElementData(rampObjects[tonumber(id)]["frame"], "dbid", tonumber(id))
        setElementData(rampObjects[tonumber(id)]["frame"], "creator", row.creator)
		
		setElementInterior(rampObjects[tonumber(id)]["ramp"], int)
		setElementDimension(rampObjects[tonumber(id)]["ramp"], dim)
        setElementPosition(rampObjects[tonumber(id)]["ramp"], x, y, z)
        
        setElementData(rampObjects[tonumber(id)]["ramp"], "dbid", tonumber(id))
		
		if not useVGItem then
			local x, y, z = getPositionFromElementOffset(rampObjects[tonumber(id)]["frame"], -3, -2, 1)
			
			rampObjects[tonumber(id)]["col"] = createColSphere(x, y, z, 1)
			setElementDimension(rampObjects[tonumber(id)]["col"], dim)
			setElementInterior(rampObjects[tonumber(id)]["col"], dim)
			setElementData(rampObjects[tonumber(id)]["col"], "vehicleramp", true)
			setElementData(rampObjects[tonumber(id)]["col"], "vehiclerampID", id)
		end
    end
end

function getNearbyRamps ( p )
	if exports.integration:isPlayerTrialAdmin(p) then
		local px, py, pz = getElementPosition(p)
		local dimension = getElementDimension(p)
		local count = 0
		
		outputChatBox("Nearby Ramps:", p, 255, 126, 0, false)
		
		for i,v in pairs ( getElementsByType ( "object" ) ) do
			if getElementData ( v, "garageramp" ) and getElementDimension ( v ) == dimension then
				local x, y, z = getElementPosition ( v )
				local distance = getDistanceBetweenPoints3D ( px, py, pz, x, y, z )
				
				if distance < 11 then
					local dbid = getElementData ( v, "dbid" )
					local creator = getElementData ( v, "creator" )
					
					outputChatBox ( " ID " .. dbid .. " | Creator: " .. creator, p, 255, 126, 0, false )
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox ( "   None.", p, 255, 126, 0, false )
		end
	end
end
addCommandHandler("nearbyramps", getNearbyRamps)

function gotoRamp(p, commandName, target)
    if exports.integration:isPlayerTrialAdmin(p) then
		if not target then
			outputChatBox("SYNTAX: /" .. commandName .. " [Ramp ID]", thePlayer, 255, 194, 14)
		else
			for i,v in pairs(getElementsByType("object" )) do
				if getElementData(v, "garageramp") then
					local dbid = getElementData(v, "dbid")
					
					if (tonumber(target) == tonumber(dbid)) then
						local x, y, z = getElementPosition(v)
						local int = getElementInterior(v)
						local dim = getElementDimension(v)
							
						setElementPosition(p, x, y, z)
						setElementInterior(p, int)
						setElementDimension(p, dim)
						
						outputChatBox("Teleported to Ramp ID " .. dbid .. ".", p, 255, 126, 0, false)
					end
				end
			end
		end
	end
end
addCommandHandler("gotoramp", gotoRamp)