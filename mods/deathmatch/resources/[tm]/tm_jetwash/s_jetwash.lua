jetWashingPlayers = {}
jetWashMachines = {}
jetWashGuns = {}
jetWashInUse = {}

function onStart()
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "player:jetwash") then
			setElementData(v, "player:jetwash", false)
			setElementData(v, "player:jetwashmachine", theJetWash, false)
			
			takeWeapon(v, 42)
		end
	end
	
	ensureVehicleColumnsExist()
	ensureJetWashTableExists()
end
addEventHandler("onResourceStart", resourceRoot, onStart)

function doesPlayerHaveAExtinguisher(thePlayer)
	local items = exports["item-system"]:getItems(thePlayer)
	
	if items then
		for k, v in pairs(items) do
			if tonumber(v[1]) == 115 then
				local explodedValue = exports["global"]:explode(":", v[2])
				
				if explodedValue and tonumber(explodedValue[1]) == 42 then
					return true
				end
			end
		end
	end
	
	return false
end

function startJetWash(thePlayer, theJetWash)
	if thePlayer and theJetWash then
		if jetWashingPlayers[thePlayer] then
			triggerEvent('sendAme', thePlayer, putBackMeText)

			jetWashingPlayers[thePlayer] = nil
			
			setElementData(thePlayer, "player:jetwash", nil)
			setElementData(thePlayer, "player:jetwashmachine", nil)
			
			if isElement(jetWashGuns[thePlayer]) then
				destroyElement(jetWashGuns[thePlayer])
				jetWashGuns[thePlayer] = nil
			end
			
			jetWashInUse[theJetWash] = nil
			
			setElementData(thePlayer, "exclusiveGUI", false, true)
			
			-- check if player has a fire extinguisher item
			-- if they do have one, then only set the slot to fist or something
			-- if they don't have one then take it away
			if doesPlayerHaveAExtinguisher(thePlayer) then
				setPedWeaponSlot(thePlayer, 0)
				toggleControl(thePlayer, "next_weapon", true)
				toggleControl(thePlayer, "previous_weapon", true)
			else
				takeWeapon(thePlayer, 42)
			end
			
			return
		else
			if jetWashInUse[theJetWash] then
				outputChatBox(inUseText, thePlayer)
				return
			end
			
			local takeDollars = exports["global"]:takeMoney(thePlayer, jetwashPrice)
			
			if takeDollars then
				if giveOwnerMoney then
					giveJetwashOwnerMoney(theJetWash)
				end
				
				triggerEvent('sendAme', thePlayer, takeGunMeText)
				
				triggerClientEvent(thePlayer, "loadJetWashRender", thePlayer)
				jetWashingPlayers[thePlayer] = thePlayer
				setElementData(thePlayer, "player:jetwash", true)
				setElementData(thePlayer, "player:jetwashmachine", theJetWash, true)
				
				jetWashInUse[theJetWash] = true
				
				jetWashGuns[thePlayer] = createObject(1337, 0, 0, 0)
				setElementData(jetWashGuns[thePlayer], "jetwashgun", true)
				setObjectScale(jetWashGuns[thePlayer], 1)
				exports.pAttach:attach(jetWashGuns[thePlayer], thePlayer, "weapon", 0, 0.03, -0.18, -30, 0, 90)
				setElementData(jetWashGuns[thePlayer], "objectID", jetwashGunID, true)
				
				giveWeapon(thePlayer, 42, 999999, true)
				
				setElementData(thePlayer, "exclusiveGUI", true, true)
			else
				outputChatBox(noMoneyText, thePlayer, 255, 0, 0)
			end
		end
	end
end
addEvent("startJetWash", true)
addEventHandler("startJetWash", root, startJetWash)

function setJetWashAnim(thePlayer, state)
	if state == true then
		setElementData(thePlayer, "player:jetwash:spraying", true)
	else
		setElementData(thePlayer, "player:jetwash:spraying", nil)
	end
end
addEvent("setJetWashAnim", true)
addEventHandler("setJetWashAnim", root, setJetWashAnim)

function disconnectPlayerJetwash(quitType)
	if jetWashingPlayers[source] then
		local theJetWash = getElementData(source, "player:jetwashmachine")
		if jetWashInUse[theJetWash] then
			jetWashInUse[theJetWash] = nil
		end
		
		jetWashingPlayers[source] = nil
		
		if isElement(jetWashGuns[source]) then
			destroyElement(jetWashGuns[source])
			jetWashGuns[source] = nil
		end
	end
end
addEventHandler("onPlayerQuit", root, disconnectPlayerJetwash)

-- ADMIN STUFF

local mysql = exports.mysql

function SmallestID()
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM jetwash AS e1 LEFT JOIN jetwash AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

--FUEL PUMP CREATION
function createJetWash(posX, posY, posZ, rotX, rotY, rotZ, id, creator, owner)
	local posZ = posZ - 1.25
	newJetWash = createObject(1337, posX, posY, posZ)
	setElementData(newJetWash, "objectID", jetwashMachineID, true)
	
	setElementRotation(newJetWash, rotX, rotY, rotZ)
	setElementFrozen(newJetWash, true)
	exports['anticheat']:changeProtectedElementDataEx(newJetWash, "jetwasher", true, true)
	exports['anticheat']:changeProtectedElementDataEx(newJetWash, "creator", creator, true)
	exports['anticheat']:changeProtectedElementDataEx(newJetWash, "owner", owner, true)
	exports['anticheat']:changeProtectedElementDataEx(newJetWash, "dbid", id, true)
	
	jetWashMachines[tonumber(id)] = newJetWash
	
	return newJetWash
end

function onServerStart()
	local sqlHandler = mysql:query("SELECT * FROM jetwash")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc(sqlHandler)
			if not row then break end
			
			createJetWash(tonumber(row["posX"]), tonumber(row["posY"]), tonumber(row["posZ"]), tonumber(row["rotX"]), tonumber(row["rotY"]), tonumber(row["rotZ"]), tonumber(row["id"]), row["creator"], row["owner"])
		end
		
	end
	mysql:free_result(sqlHandler)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), onServerStart)

function insertJetWash(thePlayer, cmd)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		local x, y, z = getElementPosition(thePlayer)
		local z = z + 0.2
		local rx = 0
		local ry = 0
		local rz = getPedRotation(thePlayer) - 90 -- Adjustment for the rotation of it
		local id = SmallestID()
		
		local query = mysql:query_free("INSERT INTO jetwash SET id='"..tonumber(id).."', posX='"..x.."', posY='"..y.."', posZ='"..z.."', rotX='"..rx.."', rotY='"..ry.."', rotZ='"..rz.."', creator='"..getElementData(thePlayer, "account:username").."'")
		if query then
			outputChatBox("[ADMIN] Jet Wash successfully created with ID # "..id..".", thePlayer)
			
			createJetWash(x, y, z, rx, ry, rz, id)
			
			local newX, newY, newZ = getPositionFromElementOffset(thePlayer, 0, 2, 0)
			setElementPosition(thePlayer, newX, newY, newZ)
		end
	end
end
addCommandHandler("addjetwash", insertJetWash)

function getNearbyJetWash(thePlayer)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		local px, py, pz = getElementPosition(thePlayer)
		local dimension = getElementDimension(thePlayer)
		local count = 0
		
		outputChatBox("Nearby Jet Washs:", thePlayer, 0, 255, 0, false)
		
		for i,v in pairs(jetWashMachines) do
			if getElementData(v, "jetwasher") and getElementDimension(v) == dimension then
				local x, y, z = getElementPosition(v)
				local distance = getDistanceBetweenPoints3D(px, py, pz, x, y, z)
				
				if distance < 10 then
					local dbid = getElementData(v, "dbid")
					local creator = getElementData(v, "creator")
					local owner = getElementData(v, "owner")
					
					outputChatBox(" ID "..dbid.." - Creator: "..creator.."", thePlayer, 255, 126, 0, false)
					outputChatBox(" Owner: "..exports["cache"]:getCharacterNameFromID(owner).."", thePlayer, 255, 126, 0, false)
					
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox("   None.", thePlayer, 255, 126, 0, false)
		end
	end
end
addCommandHandler("nearbyjetwash", getNearbyJetWash)

function gotoJetWash(thePlayer, commandName, target)
    if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
	if not target then
			outputChatBox("SYNTAX: /"..commandName.." [Jet Wash ID]", thePlayer, 255, 194, 14)
		else
			local jetWashMachine = jetWashMachines[tonumber(target)]
			
			if jetWashMachine and isElement(jetWashMachine) then
				local dbid = getElementData(v, "dbid")
				local x, y, z = getElementPosition(v)
				local int = getElementInterior(v)
				local dim = getElementDimension(v)
					
				setElementPosition(thePlayer, x, y+3, z)
				setElementInterior(thePlayer, int)
				setElementDimension(thePlayer, dim)
				
				outputChatBox("Teleported to Jet Wash ID "..dbid..".", thePlayer, 255, 126, 0, false)
			else
				outputChatBox("Invalid Jet Wash ID specified.", thePlayer, 255, 0, 0, false)
			end
		end
	end
end
addCommandHandler("gotojetwash", gotoJetWash)

function deleteJetWash(thePlayer, cmd, id)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		if not tonumber(id) then
			outputChatBox("SYNTAX: /"..cmd.." [Jet Wash ID]", thePlayer, 255, 194, 14)
		else
			local deleter = string.gsub(getPlayerName(thePlayer), "_", " ")
			local jetWashMachine = jetWashMachines[tonumber(id)]
			
			if jetWashMachine and isElement(jetWashMachine) then
				if getElementData(jetWashMachine, "jetwasher") and getElementData(jetWashMachine, "dbid") == tonumber (id) then
					destroyElement(jetWashMachine)
					
					jetWashMachines[tonumber(id)] = nil
					
					outputChatBox("Deleted Jet Wash with ID "..id..".", thePlayer, 255, 0, 0, false)
					
					local query = mysql:query_free("DELETE FROM jetwash WHERE id = "..id)
				end
			else
				outputChatBox("Invalid Jet Wash ID specified.", thePlayer, 255, 0, 0, false)
			end
		end
	end
end
addCommandHandler("deljetwash", deleteJetWash)

function dirtyPlayerVehicle(thePlayer, commandName, target)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		if not (target) then
			outputChatBox("SYNTAX: /"..commandName.." [Partial Player Nick]", thePlayer, 255, 194, 14)
		else
			local username = getElementData(thePlayer, "account:username")
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged==0) then
					outputChatBox("Player is not logged in.", thePlayer, 255, 0, 0)
				else
					local veh = getPedOccupiedVehicle(targetPlayer)
					if (veh) then						
						outputChatBox("You dirtied "..targetPlayerName.."'s vehicle.", thePlayer, 0, 255, 0)
						outputChatBox("Your vehicle was dirtied by Admin "..username..".", targetPlayer, 0, 255, 0)
						
						setElementData(veh, "vehicle:dirt", 5, true)
						setElementData(veh, "polished", 0, true)
						setElementData(veh, "vehicle:dirt:sub", 0, true)
					else
						outputChatBox("That player is not in a vehicle.", thePlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("dirtyveh", dirtyPlayerVehicle, false, false)

function washPlayerVehicle(thePlayer, commandName, target)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		if not (target) then
			outputChatBox("SYNTAX: /"..commandName.." [Partial Player Nick]", thePlayer, 255, 194, 14)
		else
			local username = getElementData(thePlayer, "account:username")
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged==0) then
					outputChatBox("Player is not logged in.", thePlayer, 255, 0, 0)
				else
					local veh = getPedOccupiedVehicle(targetPlayer)
					if (veh) then
						outputChatBox("You washed "..targetPlayerName.."'s vehicle.", thePlayer, 0, 255, 0)
						
						outputChatBox("Your vehicle was washed by Admin "..username..".", targetPlayer, 0, 255, 0)
						
						setElementData(veh, "vehicle:dirt", 0, true)
						setElementData(veh, "vehicle:dirt:sub", 0, true)
					else
						outputChatBox("That player is not in a vehicle.", thePlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("washveh", washPlayerVehicle, false, false)

function polishPlayerVehicle(thePlayer, commandName, target)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		if not (target) then
			outputChatBox("SYNTAX: /"..commandName.." [Partial Player Nick]", thePlayer, 255, 194, 14)
		else
			local username = getElementData(thePlayer, "account:username")
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged==0) then
					outputChatBox("Player is not logged in.", thePlayer, 255, 0, 0)
				else
					local veh = getPedOccupiedVehicle(targetPlayer)
					if (veh) then
						outputChatBox("You polished "..targetPlayerName.."'s vehicle.", thePlayer, 0, 255, 0)
						
						outputChatBox("Your vehicle was polished by Admin "..username..".", targetPlayer, 0, 255, 0)
						
						setElementData(veh, "vehicle:dirt", 0, true)
						setElementData(veh, "polished", 1, true)
						setElementData(veh, "vehicle:dirt:sub", 0, true)
					else
						outputChatBox("That player is not in a vehicle.", thePlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("polishveh", polishPlayerVehicle, false, false)

-- jetwash owner payments --
if giveOwnerMoney then
	local connection = exports.mysql:getConn('mta_owl')
	
	function setJetwashOwnerCommand(thePlayer, cmd, jetwashID, targetPlayer)
		if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
			if not jetwashID or not (targetPlayer) then
				outputChatBox("SYNTAX: /" .. cmd .. " [Jetwash ID] [Target Player]", thePlayer, 255, 194, 14)
			else
				local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
				
				if targetPlayer then
					local logged = getElementData(targetPlayer, "loggedin")

					if (logged==0) then
						outputChatBox("Player is not logged in.", thePlayer, 255, 0, 0)
					else
						local jetWashMachine = jetWashMachines[tonumber(jetwashID)]
						
						if jetWashMachine and isElement(jetWashMachine) then
							local newOwnerDBID = getElementData(targetPlayer, "dbid")
							
							if dbExec(connection, "UPDATE jetwash SET owner=? WHERE id=?", newOwnerDBID, jetwashID) then
								exports['anticheat']:changeProtectedElementDataEx(jetWashMachine, "owner", newOwnerDBID, true)
							
								outputChatBox("You have set Jet Wash ID "..jetwashID.." to be owned by "..getPlayerName(targetPlayer):gsub("_", " ")..".", thePlayer, 0, 255, 0)
								outputChatBox("You now own Jet Wash ID "..jetwashID..", set by "..getPlayerName(thePlayer):gsub("_", " ")..".", targetPlayer, 0, 255, 0)
							end
						else
							outputChatBox("Invalid Jet Wash ID specified.", thePlayer, 255, 0, 0, false)
							return
						end
					end
				end
			end
		end
	end
	addCommandHandler("setjetwashowner", setJetwashOwnerCommand)

	local jetwashPayments = {} -- cleared and processed every 24 hours

	function giveJetwashOwnerMoney(theJetWash)
		local owner = getElementData(theJetWash, "owner") and tonumber(getElementData(theJetWash, "owner")) or 0
		
		if owner and owner > 0 then
			if not jetwashPayments[owner] then
				jetwashPayments[owner] = 0
			end
			
			jetwashPayments[owner] = jetwashPayments[owner] + 1
		end
	end
	
	function checkToMakePayments()
		local currentTime = getRealTime()
		
		if currentTime.hour == 0 then
			local paymentsMade = 0
			
			for k, v in pairs(jetwashPayments) do
				local amountOfMoney = v*jetwashPrice
				
				if dbExec(connection, "UPDATE characters SET bankmoney=bankmoney+? WHERE id=?", amountOfMoney, k) then
					exports["bank"]:addBankTransactionLog(false, k, amountOfMoney, 13, "Jetwash Payments")
				
					paymentsMade = paymentsMade + 1
				end
			end
			
			outputDebugString("[TM_JETWASH] Made "..paymentsMade.." Jetwash payments.")
			
			jetwashPayments = {}
		end
	end
	
	setTimer(checkToMakePayments, 1000 * 60 * 60, 0)
	
end