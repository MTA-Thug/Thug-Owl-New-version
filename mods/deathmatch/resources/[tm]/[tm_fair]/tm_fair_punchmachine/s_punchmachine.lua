punchMachines = {}
punchBags = {}
punchPlayers = {}

function ensurePunchMachineTableExists()
	local db = exports.mysql:getConn('mta_owl')
	
    local query = dbQuery(db, "SHOW TABLES LIKE 'punchmachines'")
    local result = dbPoll(query, -1)

    if #result == 0 then
        -- Table doesn't exist, create it
        dbExec(db, "CREATE TABLE punchmachines (id INT AUTO_INCREMENT, x FLOAT, y FLOAT, z FLOAT, interior INT, dimension INT, rotation FLOAT, creator TEXT, PRIMARY KEY (id))")
		
		outputDebugString("[TM_PIER] Created 'punchmachines' MySQL table.")
    end
end

function getCharacterInitials(name)
	if name then
		name = tostring(name)
		-- join all first letters of words in the name
		local shortName = ""
		for word in string.gmatch(name, "%a+") do
			shortName = shortName .. string.sub(word, 1, 1)
		end
		return shortName
	end
end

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

function loadPunchMachine(id, x, y, z, rotation, int, dim, creator)
	local id = tonumber(id)
	punchMachines[tonumber(id)] = createObject(1337, x, y, z - 1, 0, 0, rotation - 90)
	setElementInterior(punchMachines[id], int)
	setElementDimension(punchMachines[id], dim)
	
	setElementData(punchMachines[id], "objectID", punchmachineIDNewModels, true)
	
	setElementData(punchMachines[id], "punchmachine:resetting", false, true)
	setElementData(punchMachines[id], "punchmachine:score", 0, true)
	setElementData(punchMachines[id], "punchmachine:inuse", false, true)
	setElementData(punchMachines[id], "punchmachine", true, true)
	setElementData(punchMachines[id], "punchmachine:id", id, true)
	setElementData(punchMachines[id], "punchmachine:creator", creator, true)
	
	local px, py, pz = getPositionFromElementOffset(punchMachines[id], -0.7, 0, 2.1)
	punchBags[id] = createObject(1337, px, py, pz, 0, 0, rotation)
	setElementInterior(punchBags[id], int)
	setElementDimension(punchBags[id], dim)

	setElementData(punchBags[id], "objectID", punchmachineBagIDNewModels, true)
end

function setMachineInUse(thePlayer, machine)
	if thePlayer then
		if punchPlayers[machine] then
			outputChatBox(inUseText, thePlayer, 255, 0, 0)
			return
		end
		
		if getElementData(machine, "punchmachine:resetting") then
			outputChatBox(resettingText, thePlayer, 255, 0, 0)
			return
		end
		
		if getPedWeapon(thePlayer) ~= 0 then
			outputChatBox(weaponText, thePlayer, 255, 0, 0)
			return
		end
		
		if exports.global:takeMoney(thePlayer, punchMachinePrice) then
			if fairFactionID then
				exports.bank:giveBankMoney(exports.factions:getFactionFromID(fairFactionID), punchMachinePrice)
				exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -fairFactionID, punchMachinePrice, 2, "Punch Machine Use")
			end
						
			local dbid = getElementData(machine, "punchmachine:id")
			local mx, my, mz = getPositionFromElementOffset(machine, -1.6, 0, 0)
			local x, y, z = getElementPosition(thePlayer)
			local _, _, rz = getElementRotation(machine)
			
			setElementPosition(thePlayer, mx, my, z)
			setElementRotation(thePlayer, 0, 0, rz-90)
			
			setElementData(punchMachines[dbid], "punchmachine:inuse", true, true)
			
			triggerEvent('sendAme', thePlayer, amePlayText)
			
			triggerClientEvent(thePlayer, "playerHasPaid", thePlayer)
			
			punchPlayers[machine] = thePlayer
		else
			outputChatBox(dontHaveMoney, thePlayer, 255, 0, 0)
		end
	end
end
addEvent("setMachineInUse", true)
addEventHandler("setMachineInUse", root, setMachineInUse)

function outputPunchMachine(thePlayer, power, machine)
	if thePlayer and machine and tonumber(power) then
		triggerClientEvent(getElementsWithinRange(Vector3(getElementPosition(machine)), 10, "player", getElementInterior(machine), getElementDimension(machine)), "playPunchMachineSFXClientE", thePlayer, machine, power)

		toggleAllControls(thePlayer, true)
		local dbid = getElementData(machine, "punchmachine:id")
		local _, _, rz = getElementRotation(machine)

		local px, py, pz = getPositionFromElementOffset(machine, -0.7, 0, 2.1)
		moveObject(punchBags[dbid], 500, px, py, pz, -90, 0, 0)
		
		setElementData(punchMachines[dbid], "punchmachine:resetting", true, true)
		setElementData(punchMachines[dbid], "punchmachine:score", -1, true)
		setElementData(punchMachines[dbid], "real:punchmachine:score", power, true)
		
		setTimer ( function()
			setElementData(punchMachines[dbid], "punchmachine:score", tonumber(power), true)
		end, 3000, 1 )
		
		setTimer ( function()
			local px, py, pz = getPositionFromElementOffset(punchMachines[dbid], -0.7, 0, 2.1)
			moveObject(punchBags[dbid], 1000, px, py, pz, 90, 0, 0)
			
			setTimer ( function()
				destroyElement(punchBags[dbid])
				
				local px, py, pz = getPositionFromElementOffset(punchMachines[dbid], -0.7, 0, 2.1)
				punchBags[dbid] = createObject(1337, px, py, pz, 0, 0, rz-270)
				setElementInterior(punchBags[dbid], getElementInterior(machine))
				setElementDimension(punchBags[dbid], getElementDimension(machine))
				--if useNewModels then
					setElementData(punchBags[dbid], "objectID", punchmachineBagIDNewModels, true)
				--end
	
				setElementData(punchMachines[dbid], "punchmachine:resetting", false, true)
				setElementData(punchMachines[dbid], "punchmachine:score", 0, true)
				
				if thePlayer and isElement(thePlayer) then
					if payout999 and power == 999 then
						exports["global"]:giveMoney(thePlayer, payout999)
						
						outputChatBox(maxHitText..""..exports["global"]:formatMoney(payout999).."!", thePlayer, 0, 255, 0)
					end
					
					local hiscore = getElementData(punchMachines[dbid], "punchmachine:highscore")
					if hiscore then
						if hiscore and hiscore.score and power > hiscore.score then
							setElementData(punchMachines[dbid], "punchmachine:highscore", {initials=getCharacterInitials(getPlayerName(thePlayer):gsub("_", " ")), score=power}, true)
						end
					else
						setElementData(punchMachines[dbid], "punchmachine:highscore", {initials=getCharacterInitials(getPlayerName(thePlayer):gsub("_", " ")), score=power}, true)
					end
				end
				
				setElementData(punchMachines[dbid], "punchmachine:inuse", false, true)
				punchPlayers[machine] = nil
			end, 1000, 1)
		end, 5000, 1 )
	end
end
addEvent("outputPunchMachine", true)
addEventHandler("outputPunchMachine", root, outputPunchMachine)

function playerLeavePunchMachine(thePlayer, machine)
	if thePlayer and machine then
		local dbid = getElementData(machine, "punchmachine:id")
		
		punchPlayers[machine] = nil
		
		setElementData(punchMachines[dbid], "punchmachine:resetting", false, true)
		setElementData(punchMachines[dbid], "punchmachine:score", 0, true)
		setElementData(punchMachines[dbid], "punchmachine:inuse", false, true)
		
		toggleAllControls(thePlayer, true)

		triggerClientEvent(thePlayer, "togglePunchMachineHUD", thePlayer)
	end
end
addEvent("playerLeavePunchMachine", true)
addEventHandler("playerLeavePunchMachine", root, playerLeavePunchMachine)

function disconnectPlayerPunchMachine(quitType)
	for k, v in pairs(punchPlayers) do
		if v == source then
			punchPlayers[k] = nil
		end
	end
end
addEventHandler("onPlayerQuit", root, disconnectPlayerPunchMachine)

function resetPunchMachineStartTimer()
	ensurePunchMachineTableExists()
	
	local minutes = getRealTime().minute
	local hours = getRealTime().hour
	
	local hoursTill12 = 24 - hours
	local minutesTillHour = 60 - minutes
	
	--[[outputDebugString(hours.." "..minutes)
	outputDebugString(hoursTill12.." "..minutesTillHour)]]
	
	setTimer(function()
		resetPunchMachines()
	end, hoursTill12 * (60 * 1000 * 60) + minutesTillHour * (60 * 1000), 1)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), resetPunchMachineStartTimer)

function resetPunchMachines()
	for k, v in pairs(punchMachines) do
		setElementData(v, "punchmachine:highscore", false, true)
		setElementData(v, "punchmachine:score", 0, true)
	end
	
	outputDebugString("[TM] Punch Machine High Scores Cleared")
	
	setTimer(function()
		resetPunchMachines()
	end, 24 * 86400000, 1)
end

-- admin commands, loading etc

local mysql = exports.mysql

function SmallestID()
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM punchmachines AS e1 LEFT JOIN punchmachines AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end


function onServerStart()
	local sqlHandler = mysql:query("SELECT * FROM punchmachines")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc(sqlHandler)
			if not row then break end
			
			loadPunchMachine(row.id, row.x, row.y, row.z, row.rotation, row.interior, row.dimension, row.creator)
		end
		
	end
	mysql:free_result(sqlHandler)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), onServerStart)

function insertPunchMachine(p, cmd)
	if exports["integration"]:isPlayerTrialAdmin(p) then		
		local x, y, z = getElementPosition(p)
		local rx = 0
		local ry = 0
		local rz = getPedRotation(p)
		local id = SmallestID()
		local creator = getElementData(p, "account:username")
		
		local query = mysql:query_free("INSERT INTO punchmachines SET id='"..tonumber(id).."', x='"..x.."', y='"..y.."', z='"..z.."', rotation='"..rz.."', interior='"..getElementInterior(p).."', dimension='"..getElementDimension(p).."', creator='"..creator.."'")
		if query then
			outputChatBox("[ADMIN] Punch Machine successfully created with ID # "..id..".", p)
			loadPunchMachine(id, x, y, z, rz, getElementInterior(p), getElementDimension(p), creator)
			
			local newX, newY, newZ = getPositionFromElementOffset(p, 0, 2, 0)
			setElementPosition(p, newX, newY, newZ)
		end
	end
end
addCommandHandler("addpunchmachine", insertPunchMachine)

function getNearbyPunchMachines(p)
	if exports["integration"]:isPlayerTrialAdmin(p) then
		local px, py, pz = getElementPosition(p)
		local dimension = getElementDimension(p)
		local count = 0
		
		outputChatBox("Nearby Punch Machines:", p, 0, 255, 0, false)
		
		for i,v in ipairs(getElementsByType ("object")) do
			if getElementData(v, "punchmachine") and getElementDimension (v) == dimension then
				local x, y, z = getElementPosition (v)
				local distance = getDistanceBetweenPoints3D (px, py, pz, x, y, z)
				
				if distance < 10 then
					local dbid = getElementData(v, "punchmachine:id")
					local creator = getElementData(v, "punchmachine:creator")
					
					outputChatBox (" ID "..dbid.." - Creator: "..creator.."", p, 255, 126, 0, false)
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox("   None.", p, 255, 126, 0, false)
		end
	end
end
addCommandHandler("nearbypunchmachines", getNearbyPunchMachines)

function deletePunchMachine( p, cmd, id )
	if exports["integration"]:isPlayerTrialAdmin(p) then
		if not tonumber(id) then
			outputChatBox("SYNTAX: /"..cmd.." [Punch Machine ID]", p, 255, 194, 14)
		else
			local query = mysql:query_free("DELETE FROM punchmachines WHERE id = "..id)
			
			if query then
				local deleter = string.gsub(getPlayerName (p), "_", " ")
					
				if punchMachines[tonumber(id)] then
					destroyElement(punchMachines[tonumber(id)])
					punchMachines[tonumber(id)] = nil
					
					destroyElement(punchBags[tonumber(id)])
					punchBags[tonumber(id)] = nil
					
					outputChatBox("Deleted Punch Machine with ID "..id..".", p, 255, 0, 0, false)
					exports.global:sendMessageToAdmins(""..deleter.." deleted a Punch Machine with ID "..id)
					return
				else
					outputChatBox("Invalid Punch Machine ID specified.", p, 255, 0, 0, false)
				end
			else
				outputChatBox("Invalid Punch Machine ID specified.", p, 255, 0, 0, false)
			end
		end
	end
end
addCommandHandler("delpunchmachine", deletePunchMachine)