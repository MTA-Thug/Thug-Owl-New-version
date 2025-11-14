armoredCars = { [427]=true, [528]=true, [432]=true, [601]=true, [428]=true } -- Enforcer, FBI Truck, Rhino, SWAT Tank, Securicar

local btrdiscountratio = 1.2

-- Servicio Completo
function serviceVehicle(veh)
    if (veh) then
        local mechcost = 40
        if (getElementData(source,"faction")[4]) then
            mechcost = mechcost / btrdiscountratio
        end
        if not (exports.global:hasMoney(source, mechcost)) then
            outputChatBox("No tienes suficiente dinero para el servicio de este vehículo.", source, 255, 0, 0)
        else
    -- Toma el dinero del jugador
    exports.global:takeMoney(source, mechcost)
    
    -- Obtén el nombre del jugador y el ID de la facción
    local playerName = getPlayerName(source)
    local factionID = 9
    local faction = exports.factions:getFactionFromID(factionID)
    
    -- Da el dinero a la facción
    exports.global:giveMoney(faction, mechcost)
    
    -- Registra la transacción bancaria
    local teamName = "Gitanos Motorshop"
    --exports.bank:addBankTransactionLog(source, getTeamFromName(teamName), mechcost, 2,"Mejora de vehículo", playerName, teamName)
	exports["bank"]:addBankTransactionLog(getElementData(source,"dbid"), -9, mechcost, 5, "Mejora de vehículo - ID "..getElementData(veh,"dbid"))

            local health = getElementHealth(veh)
            --[[if health <= 950 then
                return
            else]]
                health = 1000
            --end

            fixVehicle(veh)
            setElementHealth(veh, health)
            if not getElementData(veh, "Impounded") or getElementData(veh, "Impounded") == 0 then
                exports.anticheat:changeProtectedElementDataEx(veh, "enginebroke", 0, false)
                if armoredCars[ getElementModel( veh ) ] then
                    setVehicleDamageProof(veh, true)
                else
                    setVehicleDamageProof(veh, false)
                end
            end
            exports.global:sendLocalMeAction(source, "hace un servicio al vehículo, arreglándolo un poco.")
            exports.logs:dbLog(source, 31, {  veh }, "REPARACIÓN SERVICIO RÁPIDO")
        end
    else
        outputChatBox("Debes estar en el vehículo que deseas reparar.", source, 255, 0, 0)
    end
end
addEvent("serviceVehicle", true)
addEventHandler("serviceVehicle", root, serviceVehicle)

function changeTyre( veh, wheelNumber )
    if (veh) then
        local mechcost = 10
        if (getElementData(source,"faction")[4]) then
            mechcost = mechcost / btrdiscountratio
        end
        if not exports.global:takeMoney(source, mechcost) then
            outputChatBox("No tienes suficiente dinero para cambiar los neumáticos de este vehículo.", source, 255, 0, 0)
        else
            local wheel1, wheel2, wheel3, wheel4 = getVehicleWheelStates( veh )

            if (wheelNumber==1) then -- frente izquierda
                outputDebugString("Neumático 1 cambiado.")
                setVehicleWheelStates ( veh, 0, wheel2, wheel3, wheel4 )
            elseif (wheelNumber==2) then -- trasera izquierda
                outputDebugString("Neumático 2 cambiado.")
                setVehicleWheelStates ( veh, wheel1, wheel2, 0, wheel4 )
            elseif (wheelNumber==3) then -- frente derecha
                outputDebugString("Neumático 3 cambiado.")
                setVehicleWheelStates ( veh, wheel1, 0, wheel2, wheel4 )
            elseif (wheelNumber==4) then -- trasera derecha
                outputDebugString("Neumático 4 cambiado.")
                setVehicleWheelStates ( veh, wheel1, wheel2, wheel3, 0 )
            end

            exports.logs:dbLog(source, 31, {  veh }, "REPARACIÓN CAMBIO DE NEUMÁTICOS")
            exports.global:sendLocalMeAction(source, "cambia el neumático del vehículo.")
        end
    end
end
addEvent("tyreChange", true)
addEventHandler("tyreChange", root, changeTyre)

function changePaintjob( veh, paintjob )
    if (veh) then
        local mechcost = 400
        if (getElementData(source,"faction")[4]) then
            mechcost = mechcost / btrdiscountratio
        end
        if not exports.global:takeMoney(source, mechcost) then
            outputChatBox("No tienes suficiente dinero para repintar este vehículo.", source, 255, 0, 0)
        else
            triggerEvent( "paintjobEndPreview", source, veh )
            if setVehiclePaintjob( veh, paintjob ) then
                local col1, col2 = getVehicleColor( veh )
                if col1 == 0 or col2 == 0 then
                    setVehicleColor( veh, 1, 1, 1, 1 )
                end
                exports.global:sendLocalMeAction(source, "repinta el vehículo.")
                exports.logs:dbLog(source, 6, {  veh }, "MODIFICACIÓN DE PINTURA ".. paintjob)
                exports.vehicle:saveVehicleMods(veh)
            else
                outputChatBox("Este coche ya tiene este diseño de pintura.", source, 255, 0, 0)
            end
        end
    end
end
addEvent("paintjobChange", true)
addEventHandler("paintjobChange", root, changePaintjob)

function editVehicleHeadlights( veh, color1, color2, color3 )
    if (veh) then
        local mechcost = 150
        if (getElementData(source,"faction")[4]) then
            mechcost = mechcost / btrdiscountratio
        end
        if not (exports.global:hasMoney(source, mechcost)) then
            outputChatBox("No tienes suficiente dinero para modificar este vehículo.", source, 255, 0, 0)
        else
            triggerEvent( "headlightEndPreview", source, veh )
            if setVehicleHeadLightColor ( veh, color1, color2, color3) then
    exports.global:takeMoney(source, mechcost)
    
    -- Obtén el nombre del jugador y el ID de la facción
    local playerName = getPlayerName(source)
    local factionID = 9
    local faction = exports.factions:getFactionFromID(factionID)
    
    -- Da el dinero a la facción
    exports.global:giveMoney(faction, mechcost)
    
    -- Registra la transacción bancaria
    local teamName = "Gitanos Motorshop"
    exports["bank"]:addBankTransactionLog(getElementData(source,"dbid"), -9, mechcost, 5, "Mejora de vehículo - ID "..getElementData(veh,"dbid"))
                exports.global:sendLocalMeAction(source, "cambia los faros del vehículo.")
                exports.anticheat:changeProtectedElementDataEx(veh, "headlightcolors", {color1, color2, color3}, true)
                exports.vehicle:saveVehicleMods(veh)
                exports.logs:dbLog(source, 6, {  veh }, "MODIFICACIÓN DE FAROS ".. color1 .. " "..color2.." "..color3)
            else
                outputChatBox("Este coche ya tiene estos faros.", source, 255, 0, 0)
            end
        end
    end
end
addEvent("editVehicleHeadlights", true)
addEventHandler("editVehicleHeadlights", root, editVehicleHeadlights)

 --

function changeVehicleUpgrade( veh, upgrade )
    if (veh) then
        local item = false
        local u = upgrades[upgrade - 999]
        if not u then
            outputDebugString( getPlayerName( source ) .. " intentó añadir una mejora inválida #" .. upgrade )
            return
        end
        name = u[1]
        local mechcost = u[2]
        if (getElementData(source,"faction")[4]) then
            mechcost = mechcost / btrdiscountratio
        end
        if exports.global:hasItem( source, 114, upgrade ) then
            mechcost = 0
            item = true
        end

        if not item and not exports.global:hasMoney( source, mechcost ) then
            outputChatBox("No tienes suficiente dinero para añadir " .. name .. " a este vehículo.", source, 255, 0, 0)
        else
            for i = 0, 16 do
                if upgrade == getVehicleUpgradeOnSlot( veh, i ) then
                    outputChatBox("Este coche ya tiene esta mejora.", source, 255, 0, 0)
                    return
                end
            end
            if addVehicleUpgrade( veh, upgrade ) then
                if item then
                    exports.global:takeItem(source, 114, upgrade)
                else
                    exports.global:takeMoney(source, mechcost)
                end
                exports.global:sendLocalMeAction(source, "añade " .. name .. " al vehículo.")
                exports.vehicle:saveVehicleMods(veh)
                exports.logs:dbLog(source, 6, {  veh }, "MODIFICACIÓN ADICIÓN DE MEJORA "..name)
            else
                outputChatBox("No se pudo aplicar la mejora al coche.", source, 255, 0, 0)
            end
        end
    end
end
addEvent("changeVehicleUpgrade", true)
addEventHandler("changeVehicleUpgrade", root, changeVehicleUpgrade)

function changeVehicleColour(veh, col1, col2, col3, col4)
    if (veh) then
        local mechcost = 100
        if (getElementData(source,"faction")[4]) then
            mechcost = mechcost / btrdiscountratio
        end
        if not (exports.global:hasMoney(source, mechcost)) then
            outputChatBox("No tienes suficiente dinero para repintar este vehículo.", source, 255, 0, 0)
        else
            col = { getVehicleColor( veh, true ) }

            local color1 = col1 or { col[1], col[2], col[3] }
            local color2 = col2 or { col[4], col[5], col[6] }
            local color3 = col3 or { col[7], col[8], col[9] }
            local color4 = col4 or { col[10], col[11], col[12] }

            --outputChatBox("1. "..toJSON(color1), source)
            --outputChatBox("2. "..toJSON(color2), source)
            --outputChatBox("3. "..toJSON(color3), source)
            --outputChatBox("4. "..toJSON(color4), source)

            if setVehicleColor( veh, color1[1], color1[2], color1[3], color2[1], color2[2], color2[3],  color3[1], color3[2], color3[3], color4[1], color4[2], color4[3]) then
    exports.global:takeMoney(source, mechcost)
    
    -- Obtén el nombre del jugador y el ID de la facción
    local playerName = getPlayerName(source)
    local factionID = 9
    local faction = exports.factions:getFactionFromID(factionID)
    
    -- Da el dinero a la facción
    exports.global:giveMoney(faction, mechcost)
    
    -- Registra la transacción bancaria
    local teamName = "Gitanos Motorshop"
    exports["bank"]:addBankTransactionLog(getElementData(source,"dbid"), -9, mechcost, 5, "Mejora de vehículo - ID "..getElementData(veh,"dbid"))
                exports.global:sendLocalMeAction(source, "repinta el vehículo.")
                exports.vehicle:saveVehicleMods(veh)
                exports.logs:dbLog(source, 6, {  veh }, "MODIFICACIÓN REPINTADO "..toJSON(col))
            end
        end
    end
end
addEvent("repaintVehicle", true)
addEventHandler("repaintVehicle", root, changeVehicleColour)

function toggleVehiclePlateState(thePlayer, theVehicle)
    if theVehicle then
        if not exports["item-system"]:hasItem(thePlayer, 58002, 4) then
            exports.hud:sendBottomNotification(thePlayer, "Mecánico", "Necesitas un destornillador plano para hacer esto.")
            return
        end
        
        local dbid = getElementData(theVehicle, "dbid")
        local stat = getElementData(theVehicle, "show_plate") or 1
        
        if (stat == 1) then
            mysql:query_free("UPDATE vehicles SET show_plate = '0' WHERE id='" .. mysql:escape_string(dbid) .. "'")
            exports.anticheat:changeProtectedElementDataEx(theVehicle, "show_plate", 0, true)
            
            triggerEvent("sendAme", thePlayer, "quita las placas del "..exports["global"]:getVehicleName(theVehicle)..".")
			
			setVehiclePlateText( theVehicle, "-" )
            
            exports["item-system"]:giveItem(thePlayer, 335, getElementData(theVehicle, "plate"))

            exports["vehicle_manager"]:addVehicleLogs(dbid, "PLACA QUITADA", thePlayer)
            exports.logs:dbLog(thePlayer, 4, { theVehicle, thePlayer }, "PLACA QUITADA")
        elseif (stat == 0) then
            mysql:query_free("UPDATE vehicles SET show_plate = '1' WHERE id='" .. mysql:escape_string(dbid) .. "'")
            exports.anticheat:changeProtectedElementDataEx(theVehicle, "show_plate", 1, true)
            
            triggerEvent("sendAme", thePlayer, "vuelve a colocar las placas en el "..exports["global"]:getVehicleName(theVehicle)..".")
			
			setVehiclePlateText( theVehicle, getElementData(theVehicle, "plate") )
            
            exports["item-system"]:takeItem(thePlayer, 335, getElementData(theVehicle, "plate"))
    
            exports["vehicle_manager"]:addVehicleLogs(dbid, "PLACA PUESTA", thePlayer)
            exports.logs:dbLog(thePlayer, 4, { theVehicle, thePlayer }, "PLACA PUESTA")
        end
    end
end
addEvent("toggleVehiclePlateStateEvent", true)
addEventHandler("toggleVehiclePlateStateEvent", root, toggleVehiclePlateState)

function toggleVehicleVINState(thePlayer, theVehicle, state)
    if theVehicle then
        if not exports["item-system"]:hasItem(thePlayer, 58002, 4) then
            exports.hud:sendBottomNotification(thePlayer, "Mecánico", "Necesitas un destornillador plano para hacer esto.")
            return
        end
        
        local dbid = getElementData(theVehicle, "dbid")
        local stat = getElementData(theVehicle, "show_vin") or 1
        
        if (stat == 1) then
            mysql:query_free("UPDATE vehicles SET show_vin = '0' WHERE id='" .. mysql:escape_string(dbid) .. "'")
            exports.anticheat:changeProtectedElementDataEx(theVehicle, "show_vin", 0, true)
            
            triggerEvent("sendAme", thePlayer, "quita la etiqueta VIN del "..exports["global"]:getVehicleName(theVehicle)..".")
            
            exports["item-system"]:giveItem(thePlayer, 334, dbid)

            exports["vehicle_manager"]:addVehicleLogs(dbid, "VIN QUITADO", thePlayer)
            exports.logs:dbLog(thePlayer, 4, { theVehicle, thePlayer }, "VIN QUITADO")
        elseif (stat == 0) then
            mysql:query_free("UPDATE vehicles SET show_vin = '1' WHERE id='" .. mysql:escape_string(dbid) .. "'")
            exports.anticheat:changeProtectedElementDataEx(theVehicle, "show_vin", 1, true)
            
            triggerEvent("sendAme", thePlayer, "vuelve a colocar la etiqueta VIN en el "..exports["global"]:getVehicleName(theVehicle)..".")
            
            exports["item-system"]:takeItem(thePlayer, 334, dbid)
    
            exports["vehicle_manager"]:addVehicleLogs(dbid, "VIN PUESTO", thePlayer)
            exports.logs:dbLog(thePlayer, 4, { theVehicle, thePlayer }, "VIN PUESTO")
        end
    end
end
addEvent("toggleVehicleVINStateEvent", true)
addEventHandler("toggleVehicleVINStateEvent", root, toggleVehicleVINState)
