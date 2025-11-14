mysql = exports.mysql

loadedWeedPlants = {}
updatePlantsTimer = false
reloadPlantsTimer = false

function SmallestID()
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM marijuana_plants AS e1 LEFT JOIN marijuana_plants AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

function ensureMarijuanaExists()
	local db = exports.mysql:getConn('mta_owl')
	
    local query = dbQuery(db, "SHOW TABLES LIKE 'marijuana_plants'")
    local result = dbPoll(query, -1)

    if #result == 0 then
        -- Table doesn't exist, create it
        dbExec(db, "CREATE TABLE marijuana_plants (id INT AUTO_INCREMENT, position TEXT, rotation FLOAT, interior INT, harvest INT DEFAULT 0, water INT DEFAULT 0, dimension INT, state INT DEFAULT 0, hours INT DEFAULT 0, dead INT DEFAULT 0, creator TEXT, PRIMARY KEY (id))")
		
		outputDebugString("[TM_MARIJUANA] Created 'marijuana_plants' MySQL table.")
    end
end

function marijuanaInit()
	ensureMarijuanaExists()
	
    local result = mysql:query("SELECT * FROM marijuana_plants")
    
    if result then
       while true do
            local row = mysql:fetch_assoc(result)
            if not row then break end
            
            loadPlant(row.id)
        end
        
        mysql:free_result(result)
    else
        exports.global:sendMessageToAdmins("No se pudieron seleccionar plantas de marihuana de la base de datos MySQL, por favor, póngase en contacto con nosotros.")
    end
end
addEventHandler("onResourceStart", resourceRoot, marijuanaInit)

function loadPlant(id)
	if loadedWeedPlants[tonumber(id)] then
		local pot = loadedWeedPlants[tonumber(id)].pot
		local plant = loadedWeedPlants[tonumber(id)].plant
		if pot and plant then
			destroyElement(pot)
			destroyElement(plant)
			
			loadedWeedPlants[tonumber(id)] = nil
		end
	end

    local row = mysql:query_fetch_assoc("SELECT * FROM marijuana_plants WHERE id = "..id)
	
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
        
        local pot = createObject(1337, 0, 0, 0, 0, 0, rz)
		setElementData(pot, "objectID", potModelID)
        local plant = createObject(1337, 0, 0, 0, 0, 0, rz)
		setElementData(plant, "objectID", plantModelID)
		
		exports['anticheat']:changeProtectedElementDataEx(plant, "dead", row.dead or 0, true)
		exports['anticheat']:changeProtectedElementDataEx(pot, "dead", row.dead or 0, true)
			
		setElementDimension(pot, dim)
		setElementInterior(pot, int)
		
		setElementDimension(plant, dim)
		setElementInterior(plant, int)
        
		local growthScale = (1/maxGrowthStages)*tonumber(row.state)
		setObjectScale(plant, growthScale)
		
        exports['anticheat']:changeProtectedElementDataEx(pot, "marijuana", true)
        exports['anticheat']:changeProtectedElementDataEx(pot, "stage", row.state)
        exports['anticheat']:changeProtectedElementDataEx(pot, "hours", row.hours, true)
        exports['anticheat']:changeProtectedElementDataEx(pot, "harvest", row.harvest)
        exports['anticheat']:changeProtectedElementDataEx(pot, "water", row.water or 0)
		exports['anticheat']:changeProtectedElementDataEx(pot, "plant", plant, true)
		
		setElementPosition(pot, x, y, z-1)
		setElementPosition(plant, x, y, z-1)
		
		if tonumber(row.harvest) > 0 then
			setElementData(plant, "objectID", plantBuddedModelID)
			setObjectScale(plant, 1.1)
		end
		
		setElementRotation(plant, 0, 0, math.random(1, 359))
		
        exports['anticheat']:changeProtectedElementDataEx(pot, "dbid", tonumber(id), true)
        exports['anticheat']:changeProtectedElementDataEx(pot, "creator", tostring(row.creator))
		
		loadedWeedPlants[tonumber(id)] = {}
		loadedWeedPlants[tonumber(id)].pot = pot
		loadedWeedPlants[tonumber(id)].plant = plant
    end
end

function getNearbyPlants(thePlayer)
	if exports.integration:isPlayerAdmin(thePlayer) then
		local px, py, pz = getElementPosition(thePlayer)
		local dimension = getElementDimension(thePlayer)
		local count = 0
		
		outputChatBox("Plantas cercanas:", thePlayer, 255, 126, 0, false)
		
		for i,v in pairs(loadedWeedPlants) do
			local pot = v.pot
			if getElementDimension(pot) == dimension then
				local x, y, z = getElementPosition(pot)
				local distance = getDistanceBetweenPoints3D(px, py, pz, x, y, z)
				
				if distance < 11 then
					local dbid = getElementData(pot, "dbid")
					local creator = getElementData(pot, "creator")
					local stage = getElementData(pot, "stage")
					
					outputChatBox(" ID " .. dbid .. " | Etapa: ".. stage .." | Creador: " .. creator.."", thePlayer, 255, 126, 0, false)
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox("   Nada.", thePlayer, 255, 126, 0, false)
		end
	end
end
addCommandHandler("nearbyplants", getNearbyPlants)

function updateMarijuanaPlants()
	local connection = exports.mysql:getConn("mta_owl")
	
	if plantsUpdating or updatePlantsTimer then
		return
	end 
	
	local totalPlants = {}
	local plantsWithoutLight = {}
	local plantsWithLight = {}
	
	for i, v in pairs(loadedWeedPlants) do
		local pot = v.pot
		
		local water = getElementData(pot, "water")
		local dead = getElementData(pot, "dead")
		totalPlants[#totalPlants+1] = i
		
		if water and water > 0 and dead ~= 1 then
			if isALightNearby(pot) then
				plantsWithLight[#plantsWithLight+1] = i
			else 
				plantsWithoutLight[#plantsWithoutLight+1] = i
			end
		end
	end 
	
	if #plantsWithoutLight > 0 then
		-- Assuming your table name is 'marijuana_plants'
		local idString = table.concat(plantsWithoutLight, ", ")

		-- Update hours and decrease water
		local query1 = string.format("UPDATE marijuana_plants SET hours = CASE WHEN state <= "..maxGrowthStages.." THEN (hours + 1) END, water = CASE WHEN water > 0 THEN water - 1 ELSE water END WHERE id IN (%s);", idString)
		
		-- Update state if hours reset to 0 and state < 6
		local query2 = string.format("UPDATE marijuana_plants SET state = state + 1, hours = 0 WHERE id IN (%s) AND state < "..maxGrowthStages.." AND hours >= 24;", idString)
		
		local query3 = string.format("UPDATE marijuana_plants SET harvest = CASE WHEN state = "..maxGrowthStages.." AND hours > 23 THEN FLOOR(%d + RAND() * %d) ELSE harvest END WHERE id IN (%s);", minHarvest, maxHarvest, idString)
		
		setTimer(function()
			dbExec(connection, query1)
		end, 5000, 1)
		
		setTimer(function()
			dbExec(connection, query2)
		end, 10000, 1)
		
		setTimer(function()
			dbExec(connection, query3)
		end, 15000, 1)
	end
	
	if #plantsWithLight > 0 then
		-- Assuming your table name is 'marijuana_plants'
		local idStringWithLight = table.concat(plantsWithLight, ", ")

		-- Update hours and decrease water
		local query1WithLight = string.format("UPDATE marijuana_plants SET hours = CASE WHEN state <= "..maxGrowthStages.." THEN (hours + 2) END, water = CASE WHEN water > 0 THEN water - 1 ELSE water END WHERE id IN (%s);", idStringWithLight)

		-- Update state if hours reset to 0 and state < 6
		local query2WithLight = string.format("UPDATE marijuana_plants SET state = state + 1, hours = 0 WHERE id IN (%s) AND state < "..maxGrowthStages.." AND hours >= 24;", idStringWithLight)
		
		local query3WithLight = string.format("UPDATE marijuana_plants SET harvest = CASE WHEN state = "..maxGrowthStages.." AND hours > 23 THEN FLOOR(%d + RAND() * %d) ELSE harvest END WHERE id IN (%s);", minHarvest, maxHarvest, idStringWithLight)
		
		setTimer(function()
			dbExec(connection, query1WithLight)
		end, 5000, 1)
		
		setTimer(function()
			dbExec(connection, query2WithLight)
		end, 10000, 1)
		
		setTimer(function()
			dbExec(connection, query3WithLight)
		end, 15000, 1)
	end
	
	print("[TM_MARIJUANA] Plant update beginning...")
	plantsUpdating = true
	
	setTimer(function()
		updatePlantsTimer = setTimer(function(totalPlants)
			local remaining, executesRemaining, timeInterval = getTimerDetails(updatePlantsTimer)
			
			local currentCount = #totalPlants-(executesRemaining-1)
			local plantID = totalPlants[currentCount]
			
			if plantID then
				local dead = getElementData(loadedWeedPlants[plantID].pot, "dead")
				local chanceOfDeath = math.random(1, maxChanceOfDeath)
				if dead == 0 and chanceOfDeath == math.floor(maxChanceOfDeath/2) then
					local query = string.format("UPDATE marijuana_plants SET dead = 1 WHERE id = %d;", plantID)
					
					dbExec(connection, query)
					--print("killed plant "..plantID)
				end
				
				if executesRemaining == 1 then
					print("[TM_MARIJUANA] Plant update finished.")
					
					updatePlantsTimer = false
					
					reloadAllPlants(totalPlants)
				end
			end
		end, 1000, #totalPlants, totalPlants)
	end, 15000, 1)
end
--[[addEvent("updateMarijuanaPlantsEvent", true)
addEventHandler("updateMarijuanaPlantsEvent", root, updateMarijuanaPlants)]]
addEventHandler("payday:run", root, updateMarijuanaPlants)

function harvestPlant(thePlayer, dbid)
	if exports["item-system"]:hasItem(thePlayer, scissorsItemID) then
		local pot = loadedWeedPlants[tonumber(dbid)].pot
		if pot then
			local harvest = getElementData(pot, "harvest") 
			local hours = getElementData(pot, "hours") 
			local stage = getElementData(pot, "stage")
			
			if harvest > 0 then
				if exports["item-system"]:hasSpaceForItem(thePlayer, weedID, harvest) then
					if deletePlant(thePlayer, false, dbid, "HARVESTPLANT", false) then
						setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
						setTimer(function()
							if isElement(thePlayer) then
								setPedAnimation(thePlayer)
							end
						end, 2000, 1)
						
						outputChatBox(""..youHarvestText.." ".. harvest .." "..gramsOfWeedText..".", thePlayer, 0, 255, 0)
						
						exports["item-system"]:giveItem(thePlayer, weedID, harvest)
						exports["item-system"]:giveItem(thePlayer, potID, 0)
						
						triggerEvent('sendAme', thePlayer, ""..harvestMe.."")
						
						local reloadTimer =  setTimer(function()
							loadPlant(dbid)
						end, 100, 1)
					end
				else
					outputChatBox(""..plantHarvestNoSpaceText.."!", thePlayer, 255, 0, 0)
				end
			else
				outputChatBox(""..plantNotReadyText.."!", thePlayer, 255, 0, 0)
			end
		end
	else
		outputChatBox(noScissorsText, thePlayer, 255, 0, 0)
	end
end
addEvent("harvestPlant", true)
addEventHandler("harvestPlant", root, harvestPlant)

function pickupPlantServer(thePlayer, dbid)
	local pot = loadedWeedPlants[tonumber(dbid)].pot
	
	if pot and isElement(pot) then
		id = getElementData(pot, "dbid") 
		harvest1 = getElementData(pot, "harvest") 
		hours1 = getElementData(pot, "hours") 
		stage1 = getElementData(pot, "stage")
		water1 = getElementData(pot, "water")
		
		metadata = {
			hours = hours1,
			stage = stage1,
			water = water1,
			harvest = harvest1,
		}
		
		if exports["item-system"]:hasSpaceForItem(thePlayer, potID, 0, metadata) and deletePlant(thePlayer, false, dbid, false, "PICKEDPLANT") and exports["item-system"]:giveItem(thePlayer, potID, 1, false, false, metadata) then
			setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
			setTimer(function()
				if isElement(thePlayer) then
					setPedAnimation(thePlayer)
				end
			end, 2000, 1)
			
			outputChatBox(""..pickupWeedPlantText.."", thePlayer, 0, 255, 0)
			triggerEvent('sendAme', thePlayer, ""..pickupPlantMe..".")
			
			if marijuanaAdminWarnings then
				exports.global:sendMessageToAdmins( ""..admText.." " .. getPlayerName(thePlayer):gsub("_", " ") .. " "..adminPickUpWeedText.." " .. id )
			end
		else
			outputChatBox(""..noSpaceText..".", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("pickupPlantServer", true)
addEventHandler("pickupPlantServer", root, pickupPlantServer)

function waterPlant(thePlayer, dbid)
	local pot = loadedWeedPlants[tonumber(dbid)].pot
	
	if pot then
		local water = getElementData(pot, "water") 
		local has, slot, value = exports["item-system"]:hasItem(thePlayer, plantFoodItemID, itemValue)
		if has then
			if tonumber(value) and tonumber(value) > 0 then
				
			else
				outputChatBox(""..emptyFoodText.."", thePlayer, 255, 0, 0)
				return
			end
		end
		
		if water and water < 10 then
			if slot then
				setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
				setTimer(function()
					if isElement(thePlayer) then
						setPedAnimation(thePlayer)
					end
				end, 2000, 1)
				
				triggerEvent('sendAme', thePlayer, ""..waterMeText.."")
				
				mysql:query_free("UPDATE marijuana_plants SET water='10' WHERE id=" .. dbid	)
				
				exports["item-system"]:updateItemValue(thePlayer, slot, tonumber(value) - 1)
				
				local reloadTimer =  setTimer(function()
					loadPlant(dbid)
				end, 100, 1)
				
				triggerClientEvent(thePlayer, "marijuanaSpraySound", thePlayer, pot)
			else
				outputChatBox(""..noPlantFoodText.."", thePlayer, 255, 0, 0)
			end
		else
			outputChatBox(""..alreadyHydratedText.."", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("waterPlantEvent", true)
addEventHandler("waterPlantEvent", root, waterPlant)

function createMarijuanaPlant(thePlayer, hours, state, harvest, water)
	local radius = 1
	
	local x, y, z = getElementPosition(thePlayer)
	local _, _, rz = getElementRotation(thePlayer)
	local interior = getElementInterior(thePlayer)
	local dimension = getElementDimension(thePlayer)
	local tx = x + -(radius) * math.sin(math.rad(rz))
	local ty = y + radius * math.cos(math.rad(rz))

	local id = SmallestID()
	local position = toJSON({ tx, ty, z })
	local creator = mysql:escape_string(string.gsub(getPlayerName(thePlayer), "_", " "))
	
	local query = nil
	local newPlant = false
	if hours and state and harvest and water then
		query = mysql:query_free("INSERT INTO marijuana_plants SET id=" .. id .. ", water='"..water.."', hours='"..hours.."', state='"..state.."', harvest='"..harvest.."', position='" .. position .. "',interior='" .. interior .. "',dimension='" .. dimension .. "',rotation=" .. math.ceil(rz) .. ",creator='" .. creator .. "'")
	else
		query = mysql:query_free("INSERT INTO marijuana_plants SET id=" .. id .. ", water='0', hours='0', state='0', harvest='0', position='" .. position .. "',interior='" .. interior .. "',dimension='" .. dimension .. "',rotation=" .. math.ceil(rz) .. ",creator='" .. creator .. "'")
		
		newPlant = true
	end
	
	if query then
		loadPlant(id)
		
		if not newPlant then
			triggerEvent('sendAme', thePlayer, ""..playerPlaceMe.."")
			
			if marijuanaAdminWarnings then
				exports.global:sendMessageToAdmins(""..admText.." " .. creator .. " "..adminPlacedWeedText.." " .. id)
			end
		else
			triggerEvent('sendAme', thePlayer, ""..playerPlantMe.."")

			if marijuanaAdminWarnings then
				exports.global:sendMessageToAdmins(""..admText.." " .. creator .. " "..adminPlantedWeedText.." " .. id)
			end
		end
		
		setPedAnimation(thePlayer, "CARRY", "putdwn", 600, false, false, true, false, 250, true)
		
		return true
	else
		outputChatBox(""..failToPlantText..".", thePlayer, 255, 0, 0)
		return false
	end
end

function clearPlant(thePlayer, dbid)
	if dbid and tonumber(dbid) then
		local query = mysql:query_free("DELETE FROM marijuana_plants WHERE id = " .. dbid)
		if query then
			local pot = loadedWeedPlants[tonumber(dbid)].pot
			local plant = loadedWeedPlants[tonumber(dbid)].plant
			
			triggerEvent('sendAme', thePlayer, ""..clearPlantMeText.."")
			
			setPedAnimation(thePlayer, "CARRY", "putdwn", 600, false, false, true, false, 250, true)
			
			exports["item-system"]:giveItem(thePlayer, potID, 0)
			
			if plant and pot then
				destroyElement(plant)
				destroyElement(pot)
			end
			
			loadedWeedPlants[tonumber(dbid)] = nil
		end
	end
end
addEvent("clearPlantEvent", true)
addEventHandler("clearPlantEvent", root, clearPlant)

function deletePlant(thePlayer, cmd, dbid, harvest, pickedup)
	if harvest and harvest == "HARVESTPLANT" or pickedup and pickedup == "PICKEDPLANT" or exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		if dbid and tonumber(dbid) then
			local deleter = string.gsub(getPlayerName(thePlayer), "_", " ")
			
			if not loadedWeedPlants[tonumber(dbid)] then 
				outputChatBox(""..invalidPlantIDText..".", thePlayer, 255, 0, 0)
				return
			end 
			
			local query = mysql:query_free("DELETE FROM marijuana_plants WHERE id = " .. dbid)
			local pot = loadedWeedPlants[tonumber(dbid)].pot
			local plant = loadedWeedPlants[tonumber(dbid)].plant
			
			if plant and pot then
				destroyElement(plant)
				destroyElement(pot)
				
				loadedWeedPlants[tonumber(dbid)] = nil
			end
			
			if harvest then
				local randomChance = math.random(1, 15)
				if randomChance == 10 then
					exports["item-system"]:giveItem(thePlayer, seedID, 1)
					outputChatBox(""..foundSeed.."", thePlayer, 0, 255, 0)
				end
				
				if marijuanaAdminWarnings then
					exports.global:sendMessageToAdmins(""..admText.." " .. deleter .. " "..playerHarvestAdminText.." " .. dbid)
				end
				
				return true
			else
				if pickedup then
					return true
				else
					if marijuanaAdminWarnings then
						exports.global:sendMessageToAdmins(""..admText.." " .. deleter .. " "..adminDeleteAdminText.." " .. dbid)
					end
				end
			end
		else
			outputChatBox(""..invalidPlantIDText..".", thePlayer, 255, 0, 0)
		end
	end
	
	return false
end
addCommandHandler("delplant", deletePlant)

function forceMarijuanaUpdate(thePlayer)
	if exports["integration"]:isPlayerHeadAdmin(thePlayer) then
		if plantsUpdating or updatePlantsTimer then
			outputChatBox(plantsUpdatingText, thePlayer, 255, 0, 0)
			return
		end
		
		exports.global:sendMessageToAdmins(""..admText.." "..string.format(adminForceUpdateText, getPlayerName(thePlayer):gsub("_", " ")).."")
		
		updateMarijuanaPlants()
	end
end 
addCommandHandler("forceupdateplants", forceMarijuanaUpdate)

function isALightNearby(thePlant)
	local px, py, pz = getElementPosition(thePlant)
	local nearbyObjs = getElementsWithinRange(px, py, pz, growLightDistance, "object", getElementInterior(thePlant), getElementDimension(thePlant))
	if nearbyObjs then
		for k, v in pairs(nearbyObjs) do
			if getElementData(v, "objectID") and getElementData(v, "objectID") == growLightModelID then
				return true
			end
		end
	end
	
	return false
end

function countWeedPlants()
	local weedPlantCount = 0
	
	for k, v in pairs(loadedWeedPlants) do
		if v and isElement(v) then 
			weedPlantCount = weedPlantCount + 1
		end 
	end 
	
	return weedPlantCount
end

function reloadAllPlants(plantsTable)
	local plantCount = #plantsTable
	
	print("[TM_MARIJUANA] Plant reloading started.")
	
	reloadPlantsTimer = setTimer(function(totalPlants)
		local remaining, executesRemaining, timeInterval = getTimerDetails(reloadPlantsTimer)
		
		local currentCount = #totalPlants-(executesRemaining-1)
		local plantID = totalPlants[currentCount]
		
		loadPlant(plantID)
		
		if executesRemaining == 1 then
			print("[TM_MARIJUANA] Plant reloading finished.")
			
			reloadPlantsTimer = false
			
			plantsUpdating = false
		end 
	end, 1000, plantCount, plantsTable)
end

function createPlant(thePlayer, cmd)
	createMarijuanaPlant(thePlayer, 0, 0, 0, 50)
end
addCommandHandler("plant", createPlant)