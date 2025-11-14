mysql = exports["mysql"]

function onStart()
	for _, theVehicle in pairs(getElementsByType("vehicle")) do
		if doesVehicleHaveMaintenance(theVehicle) then
			loadVehicleMaintenance(theVehicle)
		end
	end
	
	local db = exports.mysql:getConn('mta_owl')
	
	local query = dbQuery(db, "DESCRIBE vehicles")
	local result = dbPoll(query, -1)

	local hasMaintenance = false

	for _, row in ipairs(result) do
		if row.Field == "maintenance" then
			hasMaintenance = true
		end
	end

	if not hasMaintenance then
		dbExec(db, "ALTER TABLE vehicles ADD COLUMN maintenance TEXT")
		
		outputDebugString("[TM_VEH_MAINTENANCE] Created 'maintenance' column in 'vehicles' MySQL Table.")
	end
end
addEventHandler("onResourceStart", resourceRoot, onStart)

function loadVehicleMaintenance(theVehicle)
	if theVehicle and isElement(theVehicle) then
		local dbid = getElementData(theVehicle, "dbid")
		
		if dbid and dbid > 0 then
			local query = mysql:query_fetch_assoc("SELECT maintenance FROM vehicles WHERE id='" .. mysql:escape_string(dbid) .. "' LIMIT 1")
			local maintenanceSQL = query["maintenance"]
			if maintenanceSQL then
				local loadedMaintenanceTable = maintenanceSQL ~= mysql_null() and fromJSON(maintenanceSQL)
				local year = getElementData(theVehicle, "year")
				local defaultMaintenance = createDefaultMaintenanceTable(theVehicle, year)
				local currentMaintenance = loadedMaintenanceTable or defaultMaintenance
				
				if currentMaintenance then
					if not compareTables(defaultMaintenance, currentMaintenance) then
						addMissingParts(defaultMaintenance, currentMaintenance)
						removeMissingParts(defaultMaintenance, currentMaintenance)
					end
					
					setElementData(theVehicle, "vehicle:maintenance", currentMaintenance, true)
				end
			end
		end
	end
end

function saveVehicleMaintenance(theVehicle)
	if theVehicle then
		local maintenanceStats = getElementData(theVehicle, "vehicle:maintenance")
		if maintenanceStats then
			local dbid = getElementData(theVehicle, "dbid")
			if dbid and tonumber(dbid) and tonumber(dbid) > 0 then
				local result = mysql:query_free("UPDATE vehicles SET maintenance= '"..toJSON(maintenanceStats).."' WHERE id='" .. mysql:escape_string(dbid) .. "'")
				if result then
					--outputDebugString("Saved #"..dbid.." maintenance.")
				end
			end
		end
	end
end

function vehicleMaintenanceTimer()
	for _, theVehicle in pairs(getElementsByType("vehicle")) do
		if doesVehicleHaveMaintenance(theVehicle) and getVehicleOccupant(theVehicle) and getVehicleEngineState(theVehicle) then
			rollVehicleMaintenance(theVehicle)
		end
	end
end
setTimer(vehicleMaintenanceTimer, 5000, 0)

function rollVehicleMaintenance(theVehicle)
	local maintenance = getElementData(theVehicle, "vehicle:maintenance")
	
	if maintenance then
		local part = getRandomPartFromTable(maintenance)
		
		if part then
			local speed = exports["global"]:getVehicleVelocity(theVehicle) -- i should grab tihs function instead of exporting for it
			if speed < 1 and maintenance[part].category == maintenanceCategories[2] then return end -- don't degrade suspension if not moving
			
			local currentHealth = maintenance[part].health
			
			local takeAmount = ((tonumber("0.0"..math.random(1, 9).."")*(speed > 0 and speed/10 or 1))*(maintenanceRateVariable*1000))
			--print(takeAmount)
			local newHealth = currentHealth - takeAmount
		
			if newHealth < 0 then
				newHealth = 0
			end
			
			maintenance[part].health = newHealth
			
			--[[iprint(maintenance[part])
			iprint(takeAmount)]]
		end
		
		setElementData(theVehicle, "vehicle:maintenance", maintenance, true)
	end
end

function inspectVehiclePart(thePlayer, theVehicle, partID)
	if thePlayer and theVehicle then
		local vehicleType = getVehicleType(theVehicle)
		local maintenanceStats = getElementData(theVehicle, "vehicle:maintenance")
		
		if maintenanceStats then
			if maintenanceStats[tonumber(partID)] then
				local partName = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].name
				local toolIDs = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].toolIDs
				local repairID = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].repairID
				local replaceID = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].replaceID			
				
				triggerEvent('sendAme', thePlayer, string.format(inspectMeText, partName))
				
				local x,y,z 	= getElementPosition(thePlayer)
				local vx,vy,vz 	= getElementPosition(theVehicle)
				
				setElementRotation(thePlayer, 0, 0, findRotation(x, y, vx, vy))
				
				setPedAnimation(thePlayer, "CAR_CHAT", "car_talkm_loop", (mechanicTime*1000)/2, true, false, false, false, 500, true)
				setElementData(thePlayer, "injuriedanimation", 1) -- has better support for injuriedanimation and forcedanimation lol that's great, welcome 2 owl
				setElementData(thePlayer, "inspecting:part", true, true)
				
				setTimer(function(thePlayer, maintenanceStats, vehicleType, theVehicle, partID)
					if thePlayer and isElement(thePlayer) then
						--local conditionText = math.percentProgress(math.floor(maintenanceStats[tonumber(partID)].health), defaultMaintenanceTablesING[vehicleType][tonumber(partID)].health)
						iprint(defaultMaintenanceTablesING[vehicleType][tonumber(partID)])
						print("Server: "..maintenanceStats[tonumber(partID)].health.." of "..defaultMaintenanceTablesING[vehicleType][tonumber(partID)].health)
						local conditionText = math.percentProgress(math.round(maintenanceStats[tonumber(partID)].health, 2), defaultMaintenanceTablesING[vehicleType][tonumber(partID)].health, 0)
						
						local r, g, b = getGradientColor(tonumber(conditionText))
						outputChatBox(string.format(inspectedItemText, partName, math.floor(conditionText)), thePlayer, r, g, b)
						
						if repairID then
							local repairPartName = repairParts[repairID].name or "?"
							outputChatBox(string.format(inspectRepairItemText, repairPartName), thePlayer, 255, 255, 255)
						end
						
						if replaceID then
							local replacePartName = replacementParts[replaceID].name or "?"
							outputChatBox(string.format(inspectReplaceItemText, replacePartName), thePlayer, 255, 255, 255)
						end
						
						if toolIDs then
							local toolNames = {}
							
							for k, v in ipairs(toolIDs) do
								local toolName = exports["item-system"]:getItemName(toolItemID, v)
								
								if exports["item-system"]:hasItem(thePlayer, toolItemID, tonumber(v)) then
									toolName = "#00FF00"..toolName
								else
									toolName = "#FF0000"..toolName
								end
								
								toolNames[#toolNames+1] = toolName
							end
							
							outputChatBox(string.format(inspectToolItemText, table.concat(toolNames, ", ")), thePlayer, 255, 255, 255, true)
						end
						
						triggerClientEvent(thePlayer, "successfulInspectedVehiclePartEvent", thePlayer, theVehicle, partID)
					
						setPedAnimation(thePlayer)
						setElementData(thePlayer, "injuriedanimation", false)
						
						setElementData(thePlayer, "inspecting:part", false, true)
					end
				end, (mechanicTime*1000)/2, 1, thePlayer, maintenanceStats, vehicleType, theVehicle, partID)
			end
		end
	end
end
addEvent("inspectVehiclePartEvent", true)
addEventHandler("inspectVehiclePartEvent", root, inspectVehiclePart)

function repairVehiclePart(thePlayer, theVehicle, partID)
	if thePlayer and theVehicle then
		local vehicleType = getVehicleType(theVehicle)
		local maintenanceStats = getElementData(theVehicle, "vehicle:maintenance")
		
		if maintenanceStats then
			if maintenanceStats[tonumber(partID)] then
				local partName = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].name
				local toolIDs = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].toolIDs
				local repairID = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].repairID	
				
				if not exports["item-system"]:hasItem(thePlayer, repairPartItemID, repairID) then
					outputChatBox(needRequiredRepairPartText, thePlayer, 255, 0, 0)
					return
				end
				
				local gotTool = true
				for k, v in pairs(toolIDs) do
					if not exports["item-system"]:hasItem(thePlayer, toolItemID, v) then
						gotTool = false
						break
					end
				end
				
				if not gotTool then
					outputChatBox(needRequiredToolsText, thePlayer, 255, 0, 0)
					return
				end
				
				triggerEvent('sendAme', thePlayer, string.format(repairOrReplacePartMeTexts[math.random(1, #repairOrReplacePartMeTexts)][1], repairingText, partName))
				
				local x,y,z = getElementPosition(thePlayer)
				local vx,vy,vz = getElementPosition(theVehicle)
				
				setElementRotation(thePlayer, 0, 0, findRotation(x, y, vx, vy)-180)
				
				setPedAnimation(thePlayer, "COP_AMBIENT", "Copbrowse_loop", (mechanicTime*1000), true, false, false, false, 500, true)
				setElementData(thePlayer, "injuriedanimation", 1)
				setElementData(thePlayer, "inspecting:part", true, true)
				
				exports["item-system"]:takeItem(thePlayer, repairPartItemID, repairID)
				
				triggerClientEvent("playMaintenanceSoundEvent", thePlayer, thePlayer)
				
				setTimer(function(thePlayer, maintenanceStats, vehicleType, theVehicle, partID)
					if thePlayer and isElement(thePlayer) then
						triggerClientEvent("killMaintenanceSoundEvent", thePlayer, thePlayer)
						
						outputChatBox(string.format(successfulRepairText, partName), thePlayer, 0, 255, 0)
						
						setPedAnimation(thePlayer)
						setElementData(thePlayer, "injuriedanimation", false)
						maintenanceStats[tonumber(partID)].health = defaultMaintenanceTablesING[vehicleType][partID].health
						
						setElementData(theVehicle, "vehicle:maintenance", maintenanceStats, true)
						
						setElementData(thePlayer, "inspecting:part", false, true)
					end
				end, (mechanicTime*1000), 1, thePlayer, maintenanceStats, vehicleType, theVehicle, partID)
			end
		end
	end
end
addEvent("repairVehiclePartEvent", true)
addEventHandler("repairVehiclePartEvent", root, repairVehiclePart)

function replaceVehiclePart(thePlayer, theVehicle, partID)
	if thePlayer and theVehicle then
		local vehicleType = getVehicleType(theVehicle)
		local maintenanceStats = getElementData(theVehicle, "vehicle:maintenance")
		
		if maintenanceStats then
			if maintenanceStats[tonumber(partID)] then
				local partName = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].name
				local toolIDs = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].toolIDs
				local replaceID = defaultMaintenanceTablesING[vehicleType][tonumber(partID)].replaceID	
				
				if not exports["item-system"]:hasItem(thePlayer, replacePartItemID, replaceID) then
					outputChatBox(needRequiredReplacePartText, thePlayer, 255, 0, 0)
					return
				end
				
				local gotTool = true
				for k, v in pairs(toolIDs) do
					if not exports["item-system"]:hasItem(thePlayer, toolItemID, v) then
						gotTool = false
						break
					end
				end
				
				if not gotTool then
					outputChatBox(needRequiredToolsText, thePlayer, 255, 0, 0)
					return
				end
				
				triggerEvent('sendAme', thePlayer, string.format(repairOrReplacePartMeTexts[math.random(1, #repairOrReplacePartMeTexts)][1], replacingText, partName))
				
				local x,y,z = getElementPosition(thePlayer)
				local vx,vy,vz = getElementPosition(theVehicle)
				
				setElementRotation(thePlayer, 0, 0, findRotation(x, y, vx, vy)-180)
				
				setPedAnimation(thePlayer, "CAR", "Fixn_Car_Loop", (mechanicTime*1000), true, false, false, false, 500, true)
				setElementData(thePlayer, "injuriedanimation", 1)
				setElementData(thePlayer, "inspecting:part", true, true)
				
				exports["item-system"]:takeItem(thePlayer, replacePartItemID, replaceID)
				
				triggerClientEvent("playMaintenanceSoundEvent", thePlayer, thePlayer)
				
				setTimer(function(thePlayer, maintenanceStats, vehicleType, theVehicle, partID)
					if thePlayer and isElement(thePlayer) then
						triggerClientEvent("killMaintenanceSoundEvent", thePlayer, thePlayer)
						
						outputChatBox(string.format(successfulReplaceText, partName), thePlayer, 0, 255, 0)
						
						setPedAnimation(thePlayer)
						setElementData(thePlayer, "injuriedanimation", false)
						maintenanceStats[tonumber(partID)].health = defaultMaintenanceTablesING[vehicleType][partID].health
						
						setElementData(theVehicle, "vehicle:maintenance", maintenanceStats, true)
						
						setElementData(thePlayer, "inspecting:part", false, true)
					end
				end, (mechanicTime*1000), 1, thePlayer, maintenanceStats, vehicleType, theVehicle, partID)
			end
		end
	end
end
addEvent("replaceVehiclePartEvent", true)
addEventHandler("replaceVehiclePartEvent", root, replaceVehiclePart)

function resetVehicleMaintenance(thePlayer, commandName, target)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) or exports.integration:isPlayerHeadVMT(thePlayer)) then
		if not (target) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Partial Player Nick]", thePlayer, 255, 194, 14)
		else
			local username = getPlayerName(thePlayer)
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged==0) then
					outputChatBox("Player is not logged in.", thePlayer, 255, 0, 0)
				else
					local veh = getPedOccupiedVehicle(targetPlayer)
					if (veh) then
						exports.logs:dbLog(thePlayer, 6, {targetPlayer, veh}, "RESETMAINT")

						exports["vehicle_manager"]:addVehicleLogs(getElementData(veh,"dbid"), commandName, thePlayer)
						
						local defaultMaintenance = createDefaultMaintenanceTable(veh)
						
						setElementData(veh, "vehicle:maintenance", defaultMaintenance, true)
						
						saveVehicleMaintenance(veh)

						if thePlayer == targetPlayer then
							outputChatBox("You reset your vehicle mainteanance.", thePlayer, 100, 255, 100)
						else
							outputChatBox("You reset "..targetPlayerName.."'s vehicle maintenance.", thePlayer, 100, 255, 100)
							outputChatBox("Your vehicle maintenance was reset by admin "..username:gsub("_", " ")..".", targetPlayer, 100, 255, 100)
						end
					else
						outputChatBox("That player is not in a vehicle.", thePlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("resetmaintenance", resetVehicleMaintenance, false, false)
addCommandHandler("resetmaint", resetVehicleMaintenance, false, false)

--[[addCommandHandler("gentab", function(thePlayer, cmd)
	local theVehicle = getPedOccupiedVehicle(thePlayer)
	local year = getElementData(theVehicle, "year")
	
	iprint(createDefaultMaintenanceTable(theVehicle, year))
end)]]