local resourceName = getResourceName(getThisResource())

function getMDCNameFromID(id)
    local row = nil
    local result = exports.mysql:query("SELECT * FROM mdc_users WHERE `id` = '"..id.."'")
    if exports.mysql:num_rows(result) > 0 then
        row = exports.mysql:fetch_assoc(result)
        exports.mysql:free_result(result)
        return row.user
    else
        return "Desconocido"
    end
end

------------------------------------------
function login(user, pass)
    local account = nil
    if user == nil or pass == nil then
        outputChatBox("USO: /".. command .." [Nombre de usuario] [Contraseña]", source, 155, 155, 255)
    else
        user = exports.mysql:escape_string(user)
        pass = exports.mysql:escape_string(pass)
        
        local accountQuery = exports.mysql:query("SELECT * FROM mdc_users WHERE `user` = '"..user.."' AND `pass` = '"..pass.."'")
        if exports.mysql:num_rows(accountQuery) > 0 then
            account = exports.mysql:fetch_assoc(accountQuery)
			local dbid = getElementData(source, "dbid")
            setElementData(source, "mdc_account", tonumber(account.id))
            setElementData(source, "mdc_username", tostring(account.user))
            setElementData(source, "mdc_faction", tonumber(account.factionID))
            setElementData(source, "mdc_supervisor", tonumber(account.level))
            
            addMDCLogs(account.user, "Inició sesión")
			
			exports.mysql:query_free("UPDATE characters SET last_mdc_acc="..tonumber(account.id).." WHERE id="..dbid)
            
            main()
        else
            exports.hud:sendBottomNotification(source, "[Terminal de Datos Móviles]", "La información que ingresaste es incorrecta.")
        end
    end    
end

function main ()
    triggerClientEvent(source, resourceName .. ":main", root) 
end

function sendBackMDCInfo()
    local warrants = { }
    local apb = { }
    local calls = { }
    local stolenVehs = { }
    local speedingViolations = { }
    local firearmLicenseApps = { }
    local mdtLogs = {}
    local confiscations = {}
    
    local warrantResult = exports.mysql:query("SELECT `character`, `wanted_by`, `wanted_details`, `wanted_faction` FROM `mdc_criminals` WHERE `wanted` = '1'")
    if (warrantResult) then
        local count = 1
        while true do
            row = exports.mysql:fetch_assoc(warrantResult)
            if not row then break end
            warrants[count] = { }
            
            -- Obtener nombre del personaje desde ID
            local char = nil
            local characterResult = exports.mysql:query("SELECT `charactername` FROM `characters` WHERE `id` = '".. exports.mysql:escape_string(row.character) .."'")
            warrants[count][1] = "Desconocido"
            if exports.mysql:num_rows(characterResult) > 0 then
                char = exports.mysql:fetch_assoc(characterResult)
                warrants[count][1] = char.charactername
            end
            
            -- Obtener nombre de cuenta MDC desde ID
            local account = nil
            local accountResult = exports.mysql:query("SELECT `user` FROM mdc_users WHERE `id` = '".. exports.mysql:escape_string(row.wanted_by) .."'")
            if exports.mysql:num_rows(accountResult) > 0 then
                account = exports.mysql:fetch_assoc(accountResult)
                warrants[count][3] = account.user
            else
                warrants[count][3] = "Desconocido"
            end
            
            warrants[count][4] = row.wanted_faction
            warrants[count][2] = row.wanted_details
            count = count + 1
        end
        exports.mysql:free_result(warrantResult)
    end
    
    local apbResult = exports.mysql:query("SELECT * FROM `mdc_apb`")
    if (apbResult) then
        local count = 1
        while true do
            row = exports.mysql:fetch_assoc(apbResult)
            if not row then break end
            apb[count] = { }
            
            apb[count][1] = row.person_involved
            
            -- Obtener nombre de cuenta MDC desde ID
            local account = nil
            local accountResult = exports.mysql:query("SELECT `user` FROM mdc_users WHERE `id` = '".. exports.mysql:escape_string(row.doneby) .."'")
            apb[count][3] = "Desconocido"
            if exports.mysql:num_rows(accountResult) > 0 then
                account = exports.mysql:fetch_assoc(accountResult)
                apb[count][3] = account.user
            end
            
            apb[count][2] = row.description
            apb[count][4] = row.id
            apb[count][5] = row.factionID
            
            count = count + 1
        end
        exports.mysql:free_result(apbResult)
    end
    
    local callsResult = exports.mysql:query("SELECT * FROM `mdc_calls` WHERE `timestamp` > CURDATE() - INTERVAL 3 DAY ORDER BY `id` DESC")
    if (callsResult) then
        local count = 1
        while true do
            row = exports.mysql:fetch_assoc(callsResult)
            if not row then break end
            calls[count] = { }
            
            -- Obtener nombre del personaje desde ID
            local account = nil
            local accountResult = exports.mysql:query("SELECT `charactername` FROM characters WHERE `id` = '".. exports.mysql:escape_string(row.caller) .."'")
            calls[count][2] = "Desconocido"
            if exports.mysql:num_rows(accountResult) > 0 then
                account = exports.mysql:fetch_assoc(accountResult)
                calls[count][2] = account.charactername
            end
            calls[count][1] = row.id
            
            calls[count][3] = row.number
            calls[count][4] = row.description
            calls[count][5] = row.timestamp
            count = count + 1
        end
        exports.mysql:free_result(callsResult)
    end
    
    local impounds = {}
    local lanes = exports['tow-system']:getImpoundLanes()
    for i, lane in pairs(lanes) do
        local oneLane = {}
        oneLane.lane = tonumber(lane.lane)
        oneLane.impounder = tonumber(lane.faction)
        if tonumber(lane.veh) ~= 0 then
            local veh = exports.pool:getElement("vehicle", lane.veh)
            if veh and getElementData(veh, "impounder") == oneLane.impounder and getElementData(veh, "Impounded") ~= 0 then
                oneLane.id = getElementData(veh, "dbid")
                oneLane.vin = getElementData(veh, "show_vin") == 1 and getElementData(veh, "dbid") or "No VIN"
                oneLane.plate = getElementData(veh, "show_plate") == 1 and getElementData(veh, "plate") or "No Plate"
                oneLane.name = exports.global:getVehicleName(veh)
                oneLane.release_date = lane.release_date
                oneLane.fine = tonumber(lane.fine)
            else
                exports.mysql:query_free("UPDATE leo_impound_lot SET veh=0, release_date=NULL, fine=0 WHERE veh="..lane.veh)
            end
        end
        table.insert(impounds, oneLane)
    end
    
	local stolenVehsResult = exports.mysql:query("SELECT * FROM `vehicles` WHERE stolen='1'")
	if (stolenVehsResult) then
		local count = 1
		while true do
			row = exports.mysql:fetch_assoc(stolenVehsResult)
			if not row then break end
			stolenVehs[count] = { }
			
			stolenVehs[count][1] = row.id
			stolenVehs[count][2] = row.plate
			
			local theVehicle = exports.pool:getElement("vehicle", tonumber(row.id))
			if theVehicle then
				local year = getElementData(theVehicle, "year")
                local manufacturer = getElementData(theVehicle, "brand")
                local model = getElementData(theVehicle, "maximemodel")
				
				stolenVehs[count][3] = ""..year.." "..manufacturer.." "..model..""
			else
				stolenVehs[count][3] = "N/A"
			end
			stolenVehs[count][4] = exports["cache"]:getCharacterName(tonumber(row.owner))
			stolenVehs[count][5] = row.stolendate
			stolenVehs[count][6] = row.stolenphone
			count = count + 1
		end
		exports.mysql:free_result(stolenVehsResult)
	end
	
	local speedingViolationsResult = exports.mysql:query("SELECT * FROM `speedingviolations` WHERE `time` > CURDATE() - INTERVAL 3 DAY")
	if speedingViolationsResult then
		local count = 1
		while true do
			row = exports.mysql:fetch_assoc(speedingViolationsResult)
			if not row then break end
			speedingViolations[count] = { }
			
			local theVehicle = exports.pool:getElement("vehicle", tonumber(row.carID))
			if theVehicle then
				local year = getElementData(theVehicle, "year") or ""
                local manufacturer = getElementData(theVehicle, "brand") or ""
                local model = getElementData(theVehicle, "maximemodel") or ""
				
				speedingViolations[count][1] = ""..year.." "..manufacturer.." "..model..""
				speedingViolations[count][2] = row.plate
				speedingViolations[count][3] = row.area
				speedingViolations[count][4] = getElementData(theVehicle, "owner") > 0 and exports["cache"]:getCharacterName(getElementData(theVehicle, "owner")) or "None"
				speedingViolations[count][5] = row.time
				speedingViolations[count][6] = row.speed
				count = count + 1
			else
				speedingViolations[count] = nil
			end
		end
	end
    
    local state = exports.mysql:query("SELECT * FROM `ccw_apps`")
    if state then
        local count = 1
        while true do
            row = exports.mysql:fetch_assoc(state)
            if not row then break end
            firearmLicenseApps[count] = { }
            
            firearmLicenseApps[count][1] = row.id
            
            if tonumber(row.state) == 1 then
                realState = "Pendiente"
            elseif tonumber(row.state) == 3 then
                realState = "Rechazado"
            elseif tonumber(row.state) == 2 then
                realState = "Aceptado"
            elseif tonumber(row.state) == 4 then
                realState = "Emitido"
            end
            
            firearmLicenseApps[count][2] = realState
            
            local cacheName = exports["cache"]:getCharacterName(row.character_id)
            firearmLicenseApps[count][3] = cacheName

            firearmLicenseApps[count][4] = row.reason
            firearmLicenseApps[count][5] = row.phone
            firearmLicenseApps[count][6] = row.property_id
            firearmLicenseApps[count][7] = row.timedate
            firearmLicenseApps[count][8] = row.character_id
            firearmLicenseApps[count][9] = row.response
            
            count = count + 1
        end
    end
    
    local state = exports.mysql:query("SELECT * FROM `mdc_logs` WHERE `timedate` > CURDATE() - INTERVAL 3 DAY ORDER BY `id` DESC")
    if state then
        local count = 1
        while true do
            row = exports.mysql:fetch_assoc(state)
            if not row then break end
            mdtLogs[count] = { }
            
            mdtLogs[count][1] = row.id
            mdtLogs[count][2] = row.user
            mdtLogs[count][3] = row.description
            mdtLogs[count][4] = row.timedate
            
            count = count + 1
        end
    end
    
    triggerClientEvent(source, "receiveMDCInfo", source, warrants, apb, calls, stolenVehs, impounds, speedingViolations, firearmLicenseApps, mdtLogs, confiscations, getRealTime().timestamp) 
end
addEvent("sendBackMDCInfo", true)
addEventHandler("sendBackMDCInfo", root, sendBackMDCInfo)


function closeMDCServer(thePlayer)
    setElementData(thePlayer, "mdc_account", false)
    setElementData(thePlayer, "mdc_faction", false)
end
addEvent("closeMDCServerEvent", true)
addEventHandler("closeMDCServerEvent", root, closeMDCServer)

function search(searchQuery, queryType, dontOutputLog)
    queryType = tonumber(queryType)
    if queryType == 0 then -- Ningún tipo seleccionado.
        triggerClientEvent(source, resourceName .. ":search_error", root)
    elseif queryType == 1 then -- Persona por nombre
        local character = nil
        local criminal = nil
        local wantedUser = nil
        local crimesRow = nil

        local result = exports.mysql:query("SELECT * FROM characters WHERE `charactername` = '".. exports.mysql:escape_string(searchQuery:gsub(" ", "_")) .."'") -- Obtener la información del personaje desde la base de datos.
        if exports.mysql:num_rows(result) > 0 then
            character = exports.mysql:fetch_assoc(result)
            local result2 = exports.mysql:query("SELECT * FROM `mdc_criminals` WHERE `character` = '".. character.id .."'") -- Seleccionar lo que la policía ya sabe sobre este personaje.
            
            if exports.mysql:num_rows(result2) > 0 then -- Este perfil del MDT ha sido visitado antes.
                criminal = exports.mysql:fetch_assoc(result2)
            else -- Nadie ha visitado el MDT de esta persona, así que vamos a crear una plantilla para que agreguen información.
                local query = exports.mysql:query_insert_free("INSERT INTO `mdc_criminals` (`character`) VALUES ('"..character.id.."')")
                local result2 = exports.mysql:query("SELECT * FROM `mdc_criminals` WHERE `character` = '".. character.id .."'") -- Seleccionar lo que la policía ya sabe sobre este personaje.
                if query then
                    if exports.mysql:num_rows(result2) > 0 then -- Este perfil del MDT ha sido visitado antes.
                        criminal = exports.mysql:fetch_assoc(result2)
                    end
                end
            end
            
            if tonumber(criminal.wanted) == 1 then
                local result3 = exports.mysql:query("SELECT `user` FROM mdc_users WHERE `id` = '".. exports.mysql:escape_string(criminal.wanted_by) .."'") -- ¡Necesitamos averiguar el nombre del que lo quiere!
                criminal.wanted_by = "desconocido"
                if exports.mysql:num_rows(result3) > 0 then
                    wantedUser = exports.mysql:fetch_assoc(result3)
                    criminal.wanted_by = wantedUser.user
                end
            end
            
            local vehicles = { }
            local result4 = exports.mysql:query("SELECT `id`, `model`, `plate`, `registered` FROM `vehicles` WHERE `owner` = '".. character.id .."' AND `deleted` = '0'")
            if (result4) then
                local count = 1
                while true do
                    row = exports.mysql:fetch_assoc(result4)
                    if not row then break end
                    if tonumber(row.registered) == 1 then
                        vehicles[count] = { }
                        vehicles[count][1] = row.id
                        vehicles[count][2] = row.model
                        vehicles[count][3] = row.plate
                        vehicles[count][4] = "Desconocido"
                        
                        local theVehicle = exports.pool:getElement("vehicle", tonumber(row.id))
                        if theVehicle then
                            vehicles[count][4] = exports.global:getVehicleName(theVehicle)
                            
                            count = count + 1
                        else
                            vehicles[count] = nil
                        end
                    end
                end
                
                exports.mysql:free_result(result4)
            end

			
local properties = { }
local result5 = exports.mysql:query("SELECT `id`, `name` FROM `interiors` WHERE `owner` = '".. character.id .."'")
if (result5) then
    local count = 1
    while true do
        row = exports.mysql:fetch_assoc(result5)
        if not row then break end
        properties[count] = { }
        properties[count][1] = row.id
        properties[count][2] = row.name
        count = count + 1
    end
    
    exports.mysql:free_result(result5)
end

local crimes = { }
local result6 = exports.mysql:query("SELECT * FROM `mdc_crimes` WHERE `character` = '".. character.id .."' ORDER BY `id` DESC")
if (result6) then
    local count = 1
    while true do
        row = exports.mysql:fetch_assoc(result6)
        if not row then break end
        crimes[count] = { }
        crimes[count][1] = row.id
        crimes[count][2] = row.crime
        crimes[count][3] = row.punishment
        crimes[count][4] = getMDCNameFromID(row.officer)
        crimes[count][5] = row.timestamp
        count = count + 1
    end
    
    exports.mysql:free_result(result6)
end

local pilotEvents = { }
local pilotLicenses = { }
local result7 = exports.mysql:query("SELECT * FROM `mdc_faa_events` WHERE `character` = '".. character.id .."' ORDER BY `id` DESC")
if (result7) then
    local count = 1
    while true do
        row = exports.mysql:fetch_assoc(result7)
        if not row then break end
        pilotEvents[count] = { }
        pilotEvents[count][1] = row.id
        pilotEvents[count][2] = row.crime
        pilotEvents[count][3] = row.punishment
        pilotEvents[count][4] = row.officer --getMDCNameFromID()
        pilotEvents[count][5] = row.timestamp
        count = count + 1
    end

    exports.mysql:free_result(result7)
end

if mdc_faa_licenses then
    local result8 = {}
    for k, v in ipairs(mdc_faa_licenses) do
        if(tonumber(v.character) == tonumber(character.id)) then
            table.insert(result8, v)
        end
    end
    local count = 1
    for k, row in ipairs(result8) do
        if not row then break end
        --outputDebugString(" id="..tostring(row.id).." license="..tostring(row.license).." value="..tostring(row.value).." officer="..tostring(row.officer).." timestamp="..tostring(row.timestamp))
        pilotLicenses[count] = { }
        pilotLicenses[count][1] = row.id
        pilotLicenses[count][2] = row.license
        pilotLicenses[count][3] = row.value
        pilotLicenses[count][4] = row.officer --getMDCNameFromID()
        pilotLicenses[count][5] = row.timestamp
        count = count + 1
    end
else
    local result8 = exports.mysql:query("SELECT * FROM `mdc_faa_licenses` WHERE `character` = '".. character.id .."' ORDER BY `id` ASC")
    if (result8) then
        local count = 1
        while true do
            row = exports.mysql:fetch_assoc(result8)
            if not row then break end
            pilotLicenses[count] = { }
            pilotLicenses[count][1] = row.id
            pilotLicenses[count][2] = row.license
            pilotLicenses[count][3] = row.value
            pilotLicenses[count][4] = row.officer --getMDCNameFromID()
            pilotLicenses[count][5] = row.timestamp
            count = count + 1
        end
        exports.mysql:free_result(result8)
    end
end

		
			triggerClientEvent(source, resourceName .. ":display_person", root, character.charactername, tonumber(character.age), character.date_of_birth, character.weight, character.height, character.gender, character.car_license, character.bike_license, character.boat_license, character.fish_license, character.gun_license, character.gun2_license, character.pdjail, character.skincolor, criminal.phone, criminal.occupation, criminal.address, criminal.photo, criminal.details, criminal.created_by, criminal.wanted, criminal.wanted_by, criminal.wanted_details, character.id, vehicles, properties, crimes, criminal.fingerprint, pilotEvents, criminal.pilot_details, pilotLicenses) 

exports.mysql:free_result(result)

if not dontOutputLog then
    addMDCLogs(getElementData(source, "mdc_username"), "Searched for Person (Name): "..character.charactername)
end
else
    triggerClientEvent(source, resourceName .. ":search_noresult", root)
end
elseif queryType == 2 then -- Person fingerprint
    local character = nil
    local criminal = nil
    local wantedUser = nil
    local crimesRow = nil
    
    local resulty = exports.mysql:query("SELECT * FROM mdc_criminals WHERE `fingerprint` = '".. exports.mysql:escape_string(searchQuery) .."'") -- Fetch the information from the database about our character.
    if exports.mysql:num_rows(resulty) == 0 then
        exports.mysql:free_result(resulty)
        triggerClientEvent(source, resourceName .. ":search_noresult", root)
        return
    end
    theCriminal = exports.mysql:fetch_assoc(resulty)

    local result = exports.mysql:query("SELECT * FROM characters WHERE `id` = '"..theCriminal.character.."'") -- Fetch the information from the database about our character.
    
    if exports.mysql:num_rows(result) > 0 then
        character = exports.mysql:fetch_assoc(result)
        local result2 = exports.mysql:query("SELECT * FROM `mdc_criminals` WHERE `character` = '".. character.id .."'") -- Select what the PD already knows about this character.
        
        if exports.mysql:num_rows(result2) > 0 then -- This MDT profile has been visited before.
            criminal = exports.mysql:fetch_assoc(result2)
        else -- Nobody has gone to this person's MDT, so let's create a template for them to add information to.
            local query = exports.mysql:query_insert_free("INSERT INTO `mdc_criminals` (`character`) VALUES ('"..character.id.."')") 
            local result2 = exports.mysql:query("SELECT * FROM `mdc_criminals` WHERE `character` = '".. character.id .."'") -- Select what the PD already knows about this character.
            if query then
                if exports.mysql:num_rows(result2) > 0 then -- This MDT profile has been visited before.
                    criminal = exports.mysql:fetch_assoc(result2)
                end
            end
        end
        
        if tonumber(criminal.wanted) == 1 then
            local result3 = exports.mysql:query("SELECT `user` FROM mdc_users WHERE `id` = '".. exports.mysql:escape_string(criminal.wanted_by) .."'") -- We need to figure out the wanted by's name!
            criminal.wanted_by = "unknown"
            if exports.mysql:num_rows(result3) > 0 then
                wantedUser = exports.mysql:fetch_assoc(result3)
                criminal.wanted_by = wantedUser.user
            end
        end
        
        local vehicles = { }
        local result4 = exports.mysql:query("SELECT `id`, `model`, `plate`, `registered` FROM `vehicles` WHERE `owner` = '".. character.id .."' AND `deleted` = '0'")
        if (result4) then
            local count = 1
            while true do
                row = exports.mysql:fetch_assoc(result4)
                if not row then break end
                if tonumber(row.registered) == 1 then
                    vehicles[count] = { }
                    vehicles[count][1] = row.id
                    vehicles[count][2] = row.model
                    vehicles[count][3] = row.plate
                    vehicles[count][4] = "Unknown"
                    
                    local theVehicle = exports.pool:getElement("vehicle", tonumber(row.id))
                    if theVehicle then
                        vehicles[count][4] = exports.global:getVehicleName(theVehicle)
                        
                        count = count + 1
                    else
                        vehicles[count] = nil
                    end
                end
            end
            
            exports.mysql:free_result(result4)
        end
        
        local properties = { }
        local result5 = exports.mysql:query("SELECT `id`, `name` FROM `interiors` WHERE `owner` = '".. character.id .."'")
        if (result5) then
            local count = 1
            while true do
                row = exports.mysql:fetch_assoc(result5)
                if not row then break end
                properties[count] = { }
                properties[count][1] = row.id
                properties[count][2] = row.name
                count = count + 1
            end
            
            exports.mysql:free_result(result5)
        end

			
local crimes = { }
local result6 = exports.mysql:query("SELECT * FROM `mdc_crimes` WHERE `character` = '".. character.id .."' ORDER BY `id` DESC")
if (result6) then
    local count = 1
    while true do
        row = exports.mysql:fetch_assoc(result6)
        if not row then break end
        crimes[count] = { }
        crimes[count][1] = row.id
        crimes[count][2] = row.crime
        crimes[count][3] = row.punishment
        crimes[count][4] = getMDCNameFromID(row.officer)
        crimes[count][5] = row.timestamp
        count = count + 1
    end
    
    exports.mysql:free_result(result6)
end

			triggerClientEvent(source, resourceName .. ":display_person", root, character.charactername, tonumber(character.age), tonumber(character.day), tonumber(character.month), character.weight, character.height, character.gender, character.car_license, character.bike_license, character.boat_license, character.fish_license, character.pdjail, character.skincolor, criminal.phone, criminal.occupation, criminal.address, criminal.photo, criminal.details, criminal.created_by, criminal.wanted, criminal.wanted_by, criminal.wanted_details, character.id, vehicles, properties, crimes, criminal.fingerprint) 

if not dontOutputLog then
    addMDCLogs(getElementData(source, "mdc_username"), "Searched for Person (Fingerprint): "..character.charactername)
end

exports.mysql:free_result(result)
else
    triggerClientEvent(source, resourceName .. ":search_noresult", root)
end
elseif queryType == 3 then -- Vehicle by plate
    local vehicle = nil
    
    local result = exports.mysql:query("SELECT * FROM vehicles WHERE plate = '".. exports.mysql:escape_string(searchQuery) .."'") -- Fetch the information from the database 
    if exports.mysql:num_rows(result) > 0 then
        vehicle = exports.mysql:fetch_assoc(result)
        
        local crimes = {}
        local result2 = exports.mysql:query("SELECT * FROM `speedingviolations` WHERE `plate` = '".. searchQuery .."' ORDER BY `id` DESC")
        if (result2) then
            local count = 1
            while true do
                local row = exports.mysql:fetch_assoc(result2)
                if not row then break end
                crimes[count] = {}
                crimes[count][1] = row.time
                crimes[count][2] = row.speed
                crimes[count][3] = row.area
                crimes[count][4] = exports.cache:getCharacterName(row["personVisible"]) or "No visible"
                count = count + 1
            end
            exports.mysql:free_result(result2)
        end

        local jobNames = {
            [1] = "RS Haul Los Santos",
            [2] = "Taxis de Los Santos",
            [3] = "Autobuses Los Santos",
            [4] = "Mantenimientos Los Santos",
            [7] = "JustPizzas Los Santos",
            [8] = "Mina de San Andreas"
        }

        if tonumber(vehicle.job) > 0 then
            -- If the vehicle is a job vehicle, use the jobNames table to get the appropriate name
            vehicle.owner = jobNames[tonumber(vehicle.job)] or "Vehículo del estado"
            vehicle.owner_type = 0
        elseif tonumber(vehicle.owner) ~= -1 then
            local owner = nil
            local result3 = exports.mysql:query("SELECT `charactername` FROM `characters` WHERE `id` = '".. exports.mysql:escape_string(vehicle.owner).."'")
            if exports.mysql:num_rows(result3) > 0 then
                owner = exports.mysql:fetch_assoc(result3)
            end
            vehicle.owner = owner.charactername
            vehicle.owner_type = 1
        elseif tonumber(vehicle.faction) ~= -1 then
            local owner = nil
            local result3 = exports.mysql:query("SELECT `name` FROM `factions` WHERE `id` = '".. exports.mysql:escape_string(vehicle.faction).."'")
            if exports.mysql:num_rows(result3) > 0 then
                owner = exports.mysql:fetch_assoc(result3)
            end
            vehicle.owner = owner.name
            vehicle.owner_type = 2
        else
            vehicle.owner = "None"
            vehicle.owner_type = 0
        end
        
        local vehName = "Unknown"
        for _, veh in ipairs(getElementsByType("vehicle")) do
            if tonumber(getElementData(veh, "dbid")) == tonumber(vehicle.id) then
                vehName = exports.global:getVehicleName(veh)
            end
        end
        
        if tonumber(vehicle.registered) == 0 then
            triggerClientEvent(source, resourceName .. ":search_noresult", root)
        else
            triggerClientEvent(source, resourceName .. ":display_vehicle", root, 
                vehicle.id, vehicle.model, vehicle.color1, vehicle.color2, 
                vehicle.color3, vehicle.color4, vehicle.plate, vehicle.faction, 
                vehicle.owner, vehicle.owner_type, vehicle.impounded, crimes, vehName
            )
            
            if not dontOutputLog then
                addMDCLogs(getElementData(source, "mdc_username"), "Buscar vehículo (Matricula): "..vehicle.plate)
            end
        end
    else
        triggerClientEvent(source, resourceName .. ":search_noresult", root)
    end

	elseif queryType == 4 then --Vehicle by VIN
		local vehicle = nil
		
		local result = exports.mysql:query("SELECT * FROM vehicles WHERE `id` = '".. exports.mysql:escape_string(searchQuery) .."'") --Fetch the information from the database 
		if exports.mysql:num_rows(result) > 0 then
			vehicle = exports.mysql:fetch_assoc(result)
			
			local crimes = { }
			local result2 = exports.mysql:query("SELECT * FROM `speedingviolations` WHERE `plate` = '".. vehicle.plate .."' ORDER BY `id` DESC")
			if (result2) then
				local count = 1
				while true do
					row = exports.mysql:fetch_assoc(result2)
					if not row then break end
					crimes[count] = { }
					crimes[count][1] = row.time
					crimes[count][2] = row.speed
					crimes[count][3] = row.area
					crimes[count][4] = exports.cache:getCharacterName(row["personVisible"]) or "No visible"
					count = count + 1
					
				end
				exports.mysql:free_result(result2)
			end
			
			if tonumber(vehicle.owner) ~= -1 then
				local owner = nil
				local result3 = exports.mysql:query("SELECT `charactername` FROM `characters` WHERE `id` = '".. exports.mysql:escape_string(vehicle.owner).."'")
				if exports.mysql:num_rows(result3) > 0 then
					owner = exports.mysql:fetch_assoc(result3)
				end
				vehicle.owner = owner.charactername
				vehicle.owner_type = 1
			elseif tonumber(vehicle.faction) ~= -1 then
				local owner = nil
				local result3 = exports.mysql:query("SELECT `name` FROM `factions` WHERE `id` = '".. exports.mysql:escape_string(vehicle.faction).."'")
				if exports.mysql:num_rows(result3) > 0 then
					owner = exports.mysql:fetch_assoc(result3)
				end
				vehicle.owner = owner.name
				vehicle.owner_type = 2
			else
				vehicle.owner = "None"
				vehicle.owner_type = 0
			end
			
			for _, veh in ipairs(getElementsByType("vehicle")) do
				if tonumber(getElementData(veh, "dbid")) == tonumber(vehicle.id) then
					vehName = exports.global:getVehicleName(veh)
				end
			end
				
			if tonumber(vehicle.registered) == 0 then
				triggerClientEvent(source, resourceName .. ":search_noresult", root)
			else
				triggerClientEvent(source, resourceName .. ":display_vehicle", root, vehicle.id, vehicle.model, vehicle.color1, vehicle.color2, vehicle.color3, vehicle.color4, vehicle.plate, vehicle.faction, vehicle.owner, vehicle.owner_type, vehicle.impounded, crimes, vehName)
				
				if not dontOutputLog then
					addMDCLogs(getElementData(source, "mdc_username"), "Buscó vehículo (VIN): "..vehicle.id)
				end
			end
		else
			triggerClientEvent(source, resourceName .. ":search_noresult", root)
		end
	elseif queryType == 5 then --Property
		local result = exports.mysql:query("SElECT * FROM interiors WHERE `id` = '"..exports.mysql:escape_string(searchQuery).."'")
		if exports.mysql:num_rows(result) > 0 then
			interior = exports.mysql:fetch_assoc(result)
			if tonumber(interior.type) == 0 then
				interior.type = "House"
			elseif tonumber(interior.type) == 1 then
				interior.type = "Business"
			elseif tonumber(interior.type) == 2 then
				interior.type = "Government"
			else
				interior.type = "Apartment"
			end
			local owner = exports.cache:getCharacterName(interior.owner) or "N/A"
			local district = getZoneName (interior.x, interior.y, interior.z, false) .. ", " .. getZoneName (interior.x, interior.y, interior.z, true)
			triggerClientEvent (source, resourceName .. ":display_property", root, interior.id, interior.type, owner, interior.cost, interior.name, district)
			
			if not dontOutputLog then
				addMDCLogs(getElementData(source, "mdc_username"), "Buscó propiedad (ZIP): "..interior.id)
			end
		else
			triggerClientEvent(source, resourceName .. ":search_error", root)
		end
	else --This wasn't called by the client GUI, and therefore do nothing.
		return false
	end
end


function add_crime(charid, charactername, crime, punishment)
    local officer = getElementData(source, "mdc_account")
    local factionID = getElementData(source, "mdc_faction")
    local time = getRealTime()
    local timestamp = time.timestamp

    local query = exports.mysql:query_insert_free("INSERT INTO `mdc_crimes` (`crime`, `punishment`, `character`, `officer`, `factionID`, `timestamp`) VALUES ('"..exports.mysql:escape_string(crime).."','"..exports.mysql:escape_string(punishment).."','"..charid.."','"..officer.."', '"..factionID.."', '"..timestamp.."')")
    
    if query then
        addMDCLogs(getElementData(source, "mdc_username"), "Crimen añadido: "..charactername.." ("..crime..")")
        
        search(charactername, 1, true)
    end
end

	
function add_apb(description, person)
    local officer = getElementData(source, "mdc_account")
    local factionID = getElementData(source, "mdc_faction")
    local time = getRealTime()
    local timestamp = time.timestamp

    local query = exports.mysql:query_insert_free("INSERT INTO `mdc_apb` (`person_involved`, `description`, `doneby`, `factionID`, `time`) VALUES ('"..exports.mysql:escape_string(person).."','"..exports.mysql:escape_string(description).."','"..officer.."', '"..factionID.."', '"..timestamp.."')")
    
    if query then
        addMDCLogs(getElementData(source, "mdc_username"), "Añadido APB: "..person)
        
        main()
    end
end

function remove_crime(charactername, crime_id)
    local query = exports.mysql:query("DELETE FROM `mdc_crimes` WHERE `id` = '"..crime_id.."'")
    
    if query then
        addMDCLogs(getElementData(source, "mdc_username"), "Eliminado Crimen #"..crime_id..": "..charactername)
        
        search(charactername, 1, true)
    end
end

function remove_apb(id)
    local query = exports.mysql:query("DELETE FROM `mdc_apb` WHERE `id` = '"..id.."'")
    if query then
        addMDCLogs(getElementData(source, "mdc_username"), "Eliminado APB: "..id)
        
        triggerEvent(resourceName..":main", client, client)
    end
end

function update_person(charid, charactername, phone, occupation, address, photo)
    if tonumber(photo) >= 1 then
        photo = exports.mysql:escape_string(photo)
    else
        local qSkin = exports.mysql:query("SELECT `skin` FROM `characters` WHERE `id` = '"..exports.mysql:escape_string(charid).."' ")
        if exports.mysql:num_rows(qSkin) > 0 then
            local row = exports.mysql:fetch_assoc(qSkin)
            photo = row.skin
        end
    end
    
    phone = exports.mysql:escape_string(phone)
    occupation = exports.mysql:escape_string(occupation)
    address = exports.mysql:escape_string(address)
    
    local qUpdate = exports.mysql:query("UPDATE `mdc_criminals` SET `phone` = '"..phone.."', `occupation` = '"..occupation.."', `address` = '"..address.."', `photo` = '"..photo.."' WHERE `character` = '"..exports.mysql:escape_string(charid).."' ")
    if qUpdate then
        addMDCLogs(getElementData(source, "mdc_username"), "Actualizado Persona: "..charactername.."")
        
        search(charactername, 1, true)
    end
end


function update_details(charid, charactername, details)
    details = exports.mysql:escape_string(details)
    
    local qUpdate = exports.mysql:query("UPDATE `mdc_criminals` SET `details` = '"..details.."' WHERE `character` = '"..exports.mysql:escape_string(charid).."' ")
    if qUpdate then
        addMDCLogs(getElementData(source, "mdc_username"), "Actualizó Detalles: "..charactername)
        
        search(charactername, 1, true)
    end
end

function update_warrant(charid, charactername, wanted, details)
    details = exports.mysql:escape_string(details)
    local wanted_by = getElementData(source, "mdc_account")
    local factionID = getElementData(source, "mdc_faction")
    
    local qUpdate = exports.mysql:query("UPDATE `mdc_criminals` SET `wanted` = '"..wanted.."', `wanted_by` = '"..wanted_by.."', `wanted_faction` = '"..factionID.."', `wanted_details` = '"..details.."' WHERE `character` = '"..exports.mysql:escape_string(charid).."' ")
    if qUpdate then
        addMDCLogs(getElementData(source, "mdc_username"), "Actualizó Orden de Arresto: "..charactername.." ("..details..")")
        
        search(charactername, 1, true)
    end
end

function system_supervisor()
    local query = exports.mysql:query("SELECT * FROM mdc_users ORDER BY id ASC")
    if (query) then
        local rows = { }
        local count = 1
        
        while true do
            row = exports.mysql:fetch_assoc(query)
            if not row then break end
            rows[count] = { }
            rows[count][1] = row.id
            rows[count][2] = row.user
            rows[count][3] = row.level
            rows[count][4] = row.factionID
            count = count + 1
            
        end
        
        exports.mysql:free_result(query)
        triggerClientEvent(source, resourceName .. ":system_supervisor", root, rows, count)
    end
end

function create_account(user, pass, level, factionID)
    if level == -1 then
        level = 0
    else
        level = 0
    end
    
    local query = "INSERT INTO `mdc_users` (`user`, `pass`, `level`, `factionID`) VALUES ('"..exports.mysql:escape_string(user).."','"..exports.mysql:escape_string(pass).."','"..exports.mysql:escape_string(level).."', '"..exports.mysql:escape_string(factionID).."')"
    if exports.mysql:query(query) then
        addMDCLogs(getElementData(source, "mdc_username"), "Creó Cuenta MDC: "..user)
        
        system_supervisor()
    end
end

function edit_account(id, user, pass, level, factionID)
    local query = "UPDATE `mdc_users` SET `user` = '"..exports.mysql:escape_string(user).."' "
        ..((string.len(pass) > 0) and ", `pass` = '"..exports.mysql:escape_string(pass).."' " or " ")
        ..(", `factionID` = '"..exports.mysql:escape_string(factionID).."'")
        ..(", `level` = '"..exports.mysql:escape_string(level).."'")
        .."WHERE `id` = '"..id.."' "
    
    if exports.mysql:query(query) then
        local clientIsEditor = false
        
        addMDCLogs(getElementData(source, "mdc_username"), "Actualizó Cuenta MDC ID: "..id)
        
        for k, v in pairs(getElementsByType("player")) do
            local mdc_account = getElementData(v, "mdc_account")
            
            if mdc_account and tonumber(mdc_account) == tonumber(id) then
                if v == client then clientIsEditor = true end
                
                -- Cierra su MDC y notifica que fue editado
                exports.hud:sendBottomNotification(v, "[Mobile Data Terminal]", "Tu cuenta MDT fue editada mientras la usabas.")
                
                triggerClientEvent(v, resourceName..":closeMDC", v)
            end
        end
        
        if not clientIsEditor then
            system_supervisor()
        end
    end
end


function edit_self(pass)
    local id = getElementData(source, "mdc_account")
    local query = "UPDATE `mdc_users` SET `pass` = '"..exports.mysql:escape_string(pass).."' WHERE `id` = '"..id.."' "
    
    if exports.mysql:query(query) then
        addMDCLogs(getElementData(source, "mdc_username"), "Cambiado contraseña propia")
        
        triggerClientEvent(source, resourceName .. ":edit_self_success", root)
    end
end

function delete_account(id)
    local query = exports.mysql:query("DELETE FROM `mdc_users` WHERE `id` = '"..id.."'")
    if query then
        local clientIsEditor = false
        
        addMDCLogs(getElementData(source, "mdc_username"), "Eliminada Cuenta MDC ID: "..id)
        
        for k, v in pairs(getElementsByType("player")) do
            local mdc_account = getElementData(v, "mdc_account")
            
            if mdc_account and tonumber(mdc_account) == tonumber(id) then
                if v == client then clientIsEditor = true end
                -- cierra su MDC y notifica que fue eliminada
                exports.hud:sendBottomNotification(v, "[Mobile Data Terminal]", "Tu cuenta MDT fue eliminada mientras la usabas.")
                
                triggerClientEvent(v, resourceName..":closeMDC", v)
            end
        end
        
        if not clientIsEditor then
            system_supervisor()
        end
    end
end

local cachedPilotLicenses = {}
pilotLicenseNames = {
    [1] = "ARC",
    [2] = "Permiso de Conducción en Aeropuerto",
    [3] = "ROT",
    [4] = "SER",
    [5] = "MER",
    [6] = "TER",
    [7] = "Typerating",
    [8] = "CFI",
    [9] = "CPL",
}

function getPlayerPilotLicenses(thePlayer, noCache)
    local licenses = {}
    noCache = true --porque podríamos tener problemas de lo contrario
    --if not noCache and cachedPilotLicenses[thePlayer] then
    --    licenses = cachedPilotLicenses[thePlayer]
    --else
        local charID = tonumber(getElementData(thePlayer, "dbid")) or false
        if charID then
            if mdc_faa_licenses then
                for k, row in ipairs(mdc_faa_licenses) do
                    if tonumber(row.character) == charID then
                        local licenseID = tonumber(row.license) or false
                        if licenseID then
                            local licenseText
                            if licenseID == 7 then --typerating
                                local vehName = getVehicleNameFromModel(tonumber(row.value))
                                if vehName then
                                    licenseText = "Typerating: "..tostring(vehName)
                                end
                            else
                                licenseText = pilotLicenseNames[licenseID]
                            end
                            table.insert(licenses, {licenseID, tonumber(row.value) or false, licenseText or false})
                        end
                    end
                end
                --cachedPilotLicenses[thePlayer] = licenses
            else
                local result8 = exports.mysql:query("SELECT `license`, `value` FROM `mdc_faa_licenses` WHERE `character` = "..charID.." ORDER BY `id` ASC")
                if result8 then
                    local count = 1
                    while true do
                        row = exports.mysql:fetch_assoc(result8)
                        if not row then break end

                        local licenseID = tonumber(row.license) or false
                        if licenseID then
                            local licenseText
                            if licenseID == 7 then --typerating
                                local vehName = getVehicleNameFromModel(tonumber(row.value))
                                if vehName then
                                    licenseText = "Typerating: "..tostring(vehName)
                                end
                            else
                                licenseText = pilotLicenseNames[licenseID]
                            end
                            table.insert(licenses, {licenseID, tonumber(row.value) or false, licenseText or false})
                        end
                    end
                    exports.mysql:free_result(result8)
                    --cachedPilotLicenses[thePlayer] = licenses
                end
            end
        end
    --end
    return licenses
end

function refreshPilotLicensesCache(thePlayer, commandName)
    local faction, rank = exports.factions:IsPlayerInFaction(thePlayer, 47)
    local leader = exports.factions:hasMemberPermissionTo(thePlayer, 47, "add_member")
    if (faction and leader) or exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
        outputChatBox("Actualizando caché de licencias de piloto...", thePlayer, 255, 194, 14)
        local startTime = getTickCount()
        --mdc_faa_licenses
        local result = exports.mysql:query("SELECT * FROM `mdc_faa_licenses`")
        if result then
            local theTable = {}
            while true do
                row = exports.mysql:fetch_assoc(result)
                if not row then break end
                local thisValues = {}
                for key, value in pairs(row) do
                    --outputDebugString("key="..tostring(key).." value="..tostring(value))
                    thisValues[key] = value
                end
                table.insert(theTable, thisValues)
            end
            mdc_faa_licenses = theTable
            exports.mysql:free_result(result)
        else
            outputChatBox("¡ERROR! ¡No se pudo cargar las licencias de piloto!", thePlayer, 255, 0, 0)
            outputDebugString("mdc-system/mdc.lua: ¡No se pudo cargar las licencias de piloto! (/"..tostring(commandName)..")", 2)
            return
        end
        outputChatBox("Cargadas "..tostring(#mdc_faa_licenses).." licencias de piloto en "..tostring(math.ceil(getTickCount() - startTime)).."ms.", thePlayer, 255, 194, 14)
    end
end
addCommandHandler("refreshpilotlicenses", refreshPilotLicensesCache, false, false)


function tolls()
	local locked = { }
	locked [ 1 ] = exports.toll:isTollLocked(1)
	locked [ 2 ] = exports.toll:isTollLocked(3)
	locked [ 3 ] = exports.toll:isTollLocked(5)
	locked [ 4 ] = exports.toll:isTollLocked(6)
	locked [ 5 ] = exports.toll:isTollLocked(7)
	locked [ 6 ] = exports.toll:isTollLocked(9)
	locked [ 7 ] = exports.toll:isTollLocked(10)
	locked [ 8 ] = exports.toll:isTollLocked(11)
	locked [ 9 ] = exports.toll:isTollLocked(12)
	locked [ 10 ] = exports.toll:isTollLocked(13)
	
	triggerClientEvent(source, resourceName..":tolls", root, locked)
end

function toggle_toll(id)
    -- Creamos un sistema aquí para que ambas direcciones se bloqueen a la vez por simplicidad.
    if id == 1 then
        exports.toll:toggleToll(1)
        if exports.toll:isTollLocked(1) ~= exports.toll:isTollLocked(2) then
            exports.toll:toggleToll(2)
        end
    elseif id == 2 then
        exports.toll:toggleToll(3)
        if exports.toll:isTollLocked(3) ~= exports.toll:isTollLocked(4) then
            exports.toll:toggleToll(4)
        end
    elseif id == 3 then
        exports.toll:toggleToll(5)
    elseif id == 4 then
        exports.toll:toggleToll(6)
    elseif id == 5 then
        exports.toll:toggleToll(7)
        if exports.toll:isTollLocked(7) ~= exports.toll:isTollLocked(8) then
            exports.toll:toggleToll(8)
        end
    elseif id == 6 then
        exports.toll:toggleToll(9)
    elseif id == 7 then
        exports.toll:toggleToll(10)
    elseif id == 8 then
        exports.toll:toggleToll(11)
    elseif id == 9 then
        exports.toll:toggleToll(12)
    elseif id == 10 then
        exports.toll:toggleToll(13)
    end
    
    addMDCLogs(getElementData(source, "mdc_username"), "Cambio de peaje ID: "..id)

    tolls()
end

addEvent(resourceName .. ":tolls", true)
addEvent(resourceName .. ":toggle_toll", true)
addEventHandler(resourceName .. ":tolls", root, tolls)
addEventHandler(resourceName .. ":toggle_toll", root, toggle_toll)

function addMDCLogs(user, description)
    local query = exports.mysql:query_insert_free("INSERT INTO `mdc_logs` (`user`, `description`) VALUES ('"..exports.mysql:escape_string(user).."', '"..exports.mysql:escape_string(description).."')")
    
    if query then
        return true
    end
    
    return false
end

function serverMDCLogin(thePlayer)
    local mdcAccess = false
    local fromVehicle = false
    local theVehicle = getPedOccupiedVehicle(thePlayer)
    
    if exports["item-system"]:hasItem(thePlayer, 143) then
        mdcAccess = true
    elseif theVehicle and exports["item-system"]:hasItem(theVehicle, 143) then
        mdcAccess = true
        fromVehicle = true
    end
    
    if mdcAccess then
        triggerEvent('sendAme', thePlayer, fromVehicle and "abre el Terminal de Datos Móviles." or "abre un Terminal de Datos Móviles.")
        
        triggerClientEvent(thePlayer, "openTheMDC", thePlayer)
        
        return true
    else
        return false
    end
end
addEvent(resourceName .. ":serverMDCLogin", true)
addEventHandler(resourceName .. ":serverMDCLogin", root, serverMDCLogin)

function add_pilot_event(charid, charactername, crime, punishment)
    local officer = getElementData(source, "mdc_username")
    local time = getRealTime()
    local timestamp = time.timestamp
    local query = exports.mysql:query_insert_free("INSERT INTO `mdc_faa_events` (`crime`, `punishment`, `character`, `officer`, `timestamp`) VALUES ('"..exports.mysql:escape_string(crime).."','"..exports.mysql:escape_string(punishment).."','"..charid.."','"..exports.mysql:escape_string(officer).."', '"..timestamp.."')")
    if query then
        search(charactername, 1)
    end
end

function add_pilot_license(charid, charactername, license, aircraft)
    local officer = getElementData(source, "mdc_username")
    local time = getRealTime()
    local timestamp = time.timestamp
    if license ~= 7 then
        aircraft = "NULL"
    end
    local query = exports.mysql:query_insert_free("INSERT INTO `mdc_faa_licenses` (`license`, `value`, `character`, `officer`, `timestamp`) VALUES ('"..exports.mysql:escape_string(license).."',"..exports.mysql:escape_string(tostring(aircraft))..",'"..charid.."','"..exports.mysql:escape_string(officer).."', '"..timestamp.."')")
    if query then
        if mdc_faa_licenses then
            local insert = {id = tonumber(query), license = license, value = aircraft, character = charid, officer = officer, timestamp = timestamp}
            table.insert(mdc_faa_licenses, insert)
        end
        search(charactername, 1)
    end
end

function remove_pilot_event(charactername, crime_id)
    local query = exports.mysql:query("DELETE FROM `mdc_faa_events` WHERE `id` = '"..crime_id.."'")
    if query then
        search(charactername, 1)
    end
end

function remove_pilot_license(charid, charactername, license_uid, licensetext)
    local query = exports.mysql:query("DELETE FROM `mdc_faa_licenses` WHERE `id` = '"..exports.mysql:escape_string(tostring(license_uid)).."'")
    if query then
        local match
        if mdc_faa_licenses then
            for k, v in ipairs(mdc_faa_licenses) do
                if tonumber(v.id) == tonumber(license_uid) then
                    match = k
                    break
                end
            end
        end
        if match then
            table.remove(mdc_faa_licenses, match)
        end
        add_pilot_event(charid, charactername, "Licencia Revocada (MDT)", tostring(licensetext))
    end
end

function update_pilot_details(charid, charactername, pilotDetails)
    pilotDetails = exports.mysql:escape_string(pilotDetails)
    local qUpdate = exports.mysql:query("UPDATE `mdc_criminals` SET `pilot_details` = '"..pilotDetails.."' WHERE `character` = '"..exports.mysql:escape_string(charid).."'")
    if qUpdate then
        addMDCLogs(getElementData(source, "mdc_username"), "Detalles de piloto actualizados: "..charactername)
        
        search(charactername, 1)
    end
end


------------------------------------------
addEvent(resourceName .. ":login", true)
addEvent(resourceName .. ":main", true)
addEvent(resourceName .. ":search", true)
addEvent(resourceName .. ":add_crime", true)
addEvent(resourceName .. ":add_apb", true)
addEvent(resourceName .. ":remove_crime", true)
addEvent(resourceName .. ":remove_apb", true)
addEvent(resourceName .. ":update_person", true)
addEvent(resourceName .. ":update_details", true)
addEvent(resourceName .. ":update_warrant", true)
addEvent(resourceName .. ":system_supervisor", true)
addEvent(resourceName .. ":create_account", true)
addEvent(resourceName .. ":edit_account", true)
addEvent(resourceName .. ":edit_self", true)
addEvent(resourceName .. ":delete_account", true)
addEvent( resourceName .. ":remove_pilot_event", true )
addEvent( resourceName .. ":remove_pilot_license", true )
addEvent( resourceName .. ":add_pilot_event", true )
addEvent( resourceName .. ":add_pilot_license", true )
addEvent( resourceName .. ":update_pilot_details", true )
addEventHandler(resourceName .. ":login", root, login)
addEventHandler(resourceName .. ":main", root, main)
addEventHandler(resourceName .. ":search", root, search)
addEventHandler(resourceName .. ":add_crime", root, add_crime)
addEventHandler(resourceName .. ":add_apb", root, add_apb)
addEventHandler(resourceName .. ":remove_crime", root, remove_crime)
addEventHandler(resourceName .. ":remove_apb", root, remove_apb)
addEventHandler(resourceName .. ":update_person", root, update_person)
addEventHandler(resourceName .. ":update_details", root, update_details)
addEventHandler(resourceName .. ":update_warrant", root, update_warrant)
addEventHandler(resourceName .. ":system_supervisor", root, system_supervisor)
addEventHandler(resourceName .. ":create_account", root, create_account)
addEventHandler(resourceName .. ":edit_account", root, edit_account)
addEventHandler(resourceName .. ":edit_self", root, edit_self)
addEventHandler(resourceName .. ":delete_account", root, delete_account)
addEventHandler( resourceName .. ":remove_pilot_event", root, remove_pilot_event )
addEventHandler( resourceName .. ":remove_pilot_license", root, remove_pilot_license )
addEventHandler( resourceName .. ":add_pilot_event", root, add_pilot_event )
addEventHandler( resourceName .. ":add_pilot_license", root, add_pilot_license )
addEventHandler( resourceName .. ":update_pilot_details", root, update_pilot_details )