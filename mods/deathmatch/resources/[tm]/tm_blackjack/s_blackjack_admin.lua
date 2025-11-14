blackjackTables = {}

local mysql = exports.mysql

function SmallestID()
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM bjtables AS e1 LEFT JOIN bjtables AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

function createBlackjackTable(posX, posY, posZ, rotZ, interior, dimension, id, creator, level)
	-- CREATE THE TABLE
	local posZ = posZ
	bjTable = createObject(2188, posX, posY, posZ, 0, 0, rotZ)
	setElementData(bjTable, "blackjacktable", true, true)
	setElementData(bjTable, "creator", creator, true)
	setElementData(bjTable, "dbid", id, true)
	setElementData(bjTable, "blackjack:level", level, true)
	setElementInterior(bjTable, interior)
	setElementDimension(bjTable, dimension)
	-- END CREATION
	
	-- set the table up
	blackjackTables[id] = {
		id = id,
		obj = bjTable,
		players = {[1] = false, [2] = false, [3] = false}, -- the players
		playerscards = {}, -- the players cards
		playersstates = {}, -- the players cards
		playersbets = {}, -- the players cards
		chairs = {}, -- seats
		deck = {}, -- deck
		pot = 0, -- the pot on the table
		dealer = false, -- dealer ped
		dealercards = {}, -- the dealers cards
		col = false, -- the collision
		startTimer = false, -- start game time, if false then game is not starting
		inProgress = false, -- game in progress, false = no, true = yes
	}
	
	-- dealer ped
	local x, y, z = getPositionFromElementOffset(bjTable, 0, 0.3, 0)
	blackjackTables[id].dealer = createPed(189, x, y, z, rotZ-180)
	setElementFrozen(blackjackTables[id].dealer, true)
	setElementInterior(blackjackTables[id].dealer, interior)
	setElementDimension(blackjackTables[id].dealer, dimension)
	setElementData(blackjackTables[id].dealer, "name", "Crupier", true)
	setElementParent(blackjackTables[id]["dealer"], bjTable)
	
	local x, y, z = getPositionFromElementOffset(bjTable, 1, -1.3, -0.6)
	blackjackTables[id]["chairs"][1] = createObject(2125, x, y, z, 0, 0, rotZ-235) -- right
	setElementInterior(blackjackTables[id]["chairs"][1], interior)
	setElementDimension(blackjackTables[id]["chairs"][1], dimension)
	setElementData(blackjackTables[id]["chairs"][1], "bj:id", id, true)
	setElementData(blackjackTables[id]["chairs"][1], "bj:chair", 1, true)
	setElementData(blackjackTables[id]["chairs"][1], "blackjack:level", level, true)
	
	local x, y, z = getPositionFromElementOffset(bjTable, 0, -1.7, -0.6)
	blackjackTables[id]["chairs"][2] = createObject(2125, x, y, z, 0, 0, rotZ+90) -- middle
	setElementInterior(blackjackTables[id]["chairs"][2], interior)
	setElementDimension(blackjackTables[id]["chairs"][2], dimension)
	setElementData(blackjackTables[id]["chairs"][2], "bj:id", id, true)
	setElementData(blackjackTables[id]["chairs"][2], "bj:chair", 2, true)
	setElementData(blackjackTables[id]["chairs"][2], "blackjack:level", level, true)
	
	local x, y, z = getPositionFromElementOffset(bjTable, -1, -1.3, -0.6)
	blackjackTables[id]["chairs"][3] = createObject(2125, x, y, z, 0, 0, rotZ+55) -- left
	setElementInterior(blackjackTables[id]["chairs"][3], interior)
	setElementDimension(blackjackTables[id]["chairs"][3], dimension)
	setElementData(blackjackTables[id]["chairs"][3], "bj:id", id, true)
	setElementData(blackjackTables[id]["chairs"][3], "bj:chair", 3, true)
	setElementData(blackjackTables[id]["chairs"][3], "blackjack:level", level, true)
	
	blackjackTables[id]["col"] = createColSphere(posX, posY, posZ, 2.75)
	setElementData(blackjackTables[id]["col"], "id", id, true)
	setElementInterior(blackjackTables[id]["col"], interior)
	setElementDimension(blackjackTables[id]["col"], dimension)
	setElementParent(blackjackTables[id]["col"], bjTable)
	setElementData(blackjackTables[id]["col"], "bj:id", id, true)
	
	return blackjackTables[id]
end

function onServerStart()
	local sqlHandler = mysql:query("SELECT * FROM bjtables")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc(sqlHandler)
			if not row then break end
			
			createBlackjackTable(tonumber(row["posX"]), tonumber(row["posY"]), tonumber(row["posZ"]), tonumber(row["rotZ"]), tonumber(row["interior"]), tonumber(row["dimension"]), tonumber(row["id"]), row["creator"], tonumber(row["level"]))
		end
		
	end
	mysql:free_result(sqlHandler)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), onServerStart)

function insertBlackjackTable(p, cmd, level)
	if exports[globalOrIntegration]:isPlayerTrialAdmin(p) then
		if not level or not tonumber(level) or not blackjackTableLevels[tonumber(level)] then
			outputChatBox("SYNTAX: /" .. cmd .. " [Blackjack Table Level]", thePlayer, 255, 194, 14)
			for k, v in ipairs(blackjackTableLevels) do
				outputChatBox("- Level "..k.." - "..v.tableName.."", p, 0, 255, 0)
			end
			return
		end
		
		local x, y, z = getElementPosition(p)
		local rx = 0
		local ry = 0
		local rz = getPedRotation(p) - 180
		local id = SmallestID()
		local creator = getElementData(p, "account:username")
		
		local query = mysql:query_free("INSERT INTO bjtables SET id='"..tonumber(id).."', posX='" .. x .. "', posY='" .. y .. "', posZ='" .. z .. "', rotZ='" .. rz .. "', interior='" .. getElementInterior(p) .. "', dimension='" .. getElementDimension(p) .. "', level='"..tonumber(level).."', creator='"..creator.."'")
		if query then
			outputChatBox("[ADMIN] Blackjack Table successfully created with ID # "..id..".", p)
			createBlackjackTable(x, y, z, rz, getElementInterior(p), getElementDimension(p), id, creator, tonumber(level))
			
			local newX, newY, newZ = getPositionFromElementOffset(p, 0, 2, 0)
			setElementPosition(p, newX, newY, newZ)
		end
	end
end
addCommandHandler("addbjtable", insertBlackjackTable)

function getNearbyBlackjackTables(p)
	if exports[globalOrIntegration]:isPlayerTrialAdmin(p) then
		local px, py, pz = getElementPosition(p)
		local dimension = getElementDimension(p)
		local count = 0
		
		outputChatBox("Nearby Blackjack Tables:", p, 0, 255, 0, false)
		
		for i,v in ipairs(getElementsByType ("object")) do
			if getElementData(v, "blackjacktable") and getElementDimension (v) == dimension then
				local x, y, z = getElementPosition (v)
				local distance = getDistanceBetweenPoints3D (px, py, pz, x, y, z)
				
				if distance < 10 then
					local dbid = getElementData(v, "dbid")
					local creator = getElementData(v, "creator")
					local level = getElementData(v, "blackjack:level")
					
					outputChatBox (" ID " .. dbid .. " - Creator: "..creator.." - Level "..level.." - "..blackjackTableLevels[tonumber(level)].tableName.."", p, 255, 126, 0, false)
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox("   None.", p, 255, 126, 0, false)
		end
	end
end
addCommandHandler("nearbybjtables", getNearbyBlackjackTables)

function gotoBlackjackTable(p, commandName, target)
    if exports[globalOrIntegration]:isPlayerTrialAdmin(p) then
	if not target then
			outputChatBox("SYNTAX: /" .. commandName .. " [Blackjack Table ID]", thePlayer, 255, 194, 14)
		else
			for i,v in ipairs(getElementsByType("object" )) do
				if getElementData(v, "blackjacktable") then
					local dbid = getElementData(v, "dbid")
					if (tonumber(target) == tonumber(dbid)) then
						local x, y, z = getElementPosition(v)
						local int = getElementInterior(v)
						local dim = getElementDimension(v)
							
						setElementPosition(p, x, y+3, z)
						setElementInterior(p, int)
						setElementDimension(p, dim)
						
						outputChatBox("Teleported to Blackjack Table ID " .. dbid .. ".", p, 255, 126, 0, false)
					end
				end
			end
		end
	end
end
addCommandHandler("gotobjtable", gotoBlackjackTable)

function deleteBlackjackTable( p, cmd, id )
	if exports[globalOrIntegration]:isPlayerTrialAdmin(p) then
		if not tonumber(id) then
			outputChatBox("SYNTAX: /" .. cmd .. " [Blackjack Table ID]", p, 255, 194, 14)
		else
			local query = mysql:query_free ("DELETE FROM bjtables WHERE id = " .. id)
			
			if query then
				local deleter = string.gsub(getPlayerName (p), "_", " ")
					
				if blackjackTables[tonumber(id)] then
					destroyElement(blackjackTables[tonumber(id)].obj)

					destroyElement(blackjackTables[tonumber(id)]["chairs"][1])
					destroyElement(blackjackTables[tonumber(id)]["chairs"][2])
					destroyElement(blackjackTables[tonumber(id)]["chairs"][3])
					blackjackTables[tonumber(id)] = nil
					
					outputChatBox("Deleted Blackjack Table with ID " .. id ..".", p, 255, 0, 0, false)
					exports.global:sendMessageToAdmins("" .. deleter .. " deleted a Blackjack Table with ID " .. id)
					return
				else
					outputChatBox("Invalid Blackjack Table ID specified.", p, 255, 0, 0, false)
				end
			else
				outputChatBox("Invalid Blackjack Table ID specified.", p, 255, 0, 0, false)
			end
		end
	end
end
addCommandHandler("delbjtable", deleteBlackjackTable)