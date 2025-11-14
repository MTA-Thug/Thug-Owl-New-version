local locs = {}

function canViewTPS(thePlayer)
    -- groups who can open /tps
    if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) or exports.integration:isPlayerVMT(thePlayer) then
        return true
    else
        return false
    end
end

function canManageTPS(thePlayer)
    -- groups who can manage (add, delete) /tps
    -- same definition as checkElementUse()
    if exports.integration:isPlayerLeadAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
        return true
    else
        return false
    end
end

function updateLocationData()
    locs = {}
    local locations = exports.mysql:query("SELECT `id`, `location_value`, `location_description`, `posX`, `posY`, `posZ`, `rot`, `int`, `dim`, `location_creator` FROM `admin_teleports`")
    while true do
        local r = exports.mysql:fetch_assoc(locations)
        if not r then
            break
        end

        locs[r.location_value] = r
    end
end
addEventHandler("onResourceStart", resourceRoot, updateLocationData)

function checkLocationDuplication(loc)
    local check = exports.mysql:query_fetch_assoc("SELECT `location_value` FROM `admin_teleports` WHERE `location_value`='"..exports.global:toSQL(loc).."'")

    if check and check["location_value"] == tostring(loc) then
        return true
    else
        return false
    end
end

function openLocationManager(thePlayer)
    if canViewTPS(thePlayer) then
        triggerClientEvent(thePlayer, "client:openLocationManager", thePlayer, locs)
    else
        return nil
    end
end
addEvent("server:openLocationManager", true)
addEventHandler("server:openLocationManager", root, openLocationManager)
addCommandHandler("tps", openLocationManager)

function addNewLocation(thePlayer, newValue, newDesc)
    if canManageTPS(thePlayer) then
        if not newValue or not newDesc then
            return nil
        else
            newValue = string.upper(tostring(newValue)) -- evitar duplicaciones, se ve más ordenado
        end

        if string.len(newValue) >= 10 or string.len(newDesc) >= 25 then
            -- debería haber sido detectado de todos modos
            return nil
        end

        local isDuplicate = checkLocationDuplication(newValue)
        if isDuplicate then
            exports.hud:sendBottomNotification(thePlayer, "Administrador de Ubicaciones", tostring(newValue) .. " ¡ya está marcado! Intenta con un nombre diferente.")
            return nil
        end

        local x, y, z = getElementPosition(thePlayer)
        local rx, ry, rz = getElementRotation(thePlayer)
        local dimension, interior = getElementDimension(thePlayer), getElementInterior(thePlayer)

        local accountID = getElementData(thePlayer, "account:id")

        local newValue = exports.mysql:escape_string(newValue)
        local newDesc = exports.mysql:escape_string(newDesc)

        if exports.mysql:query_free("INSERT INTO `admin_teleports` SET `location_value`='"..newValue.."', `location_description`='"..newDesc.."', `location_creator`='"..accountID.."', `posX`='"..x.."', `posY`='"..y.."', `posZ`='"..z.."', `rot`='"..rz.."', `int`='"..interior.."', `dim`='"..dimension.."'") then
            exports.hud:sendBottomNotification(thePlayer, "Administrador de Ubicaciones", "Has añadido "..newValue.." como una ubicación de teletransporte exitosamente.")
            updateLocationData()
        else
            outputChatBox("ERROR: Ocurrió un error al intentar actualizar la base de datos. Contacta a un scripter con el código de referencia #ASTP_S3", thePlayer, 255, 0, 0)
        end
    end
end
addEvent("addNewLocation", true)
addEventHandler("addNewLocation", root, addNewLocation)

function deleteLocation(thePlayer, id)
    if canManageTPS(thePlayer) then
        if not id or not tonumber(id) then
            return nil
        end

        local loc = exports.mysql:query_fetch_assoc("SELECT `location_value` FROM `admin_teleports` WHERE `id`='"..id.."'")

        if not loc or not loc["location_value"] or not checkLocationDuplication(loc["location_value"]) then
            exports.hud:sendBottomNotification(thePlayer, "Administrador de Ubicaciones", "La fila seleccionada no existe en la base de datos o ya ha sido eliminada.")
            return nil
        end

        if exports.mysql:query_free("DELETE FROM `admin_teleports` WHERE `id`='"..id.."'") then
            exports.hud:sendBottomNotification(thePlayer, "Administrador de Ubicaciones", "Has eliminado la ubicación "..loc["location_value"].." exitosamente.")
            updateLocationData()
        else
            outputChatBox("ERROR: Ocurrió un error de MySQL. Contacta a un scripter con el código de error: #ADMTP02", thePlayer, 255, 0, 0)
        end
    end
end
addEvent("deleteLocation", true)
addEventHandler("deleteLocation", root, deleteLocation)


-- Teleport to location

function teleportToLocation(thePlayer, commandName, target, optionalPlayer)
    if (exports.integration:isPlayerTrialAdmin(thePlayer) or
            exports.integration:isPlayerScripter(thePlayer) or
            exports.integration:isPlayerHeadVMT(thePlayer)) then
        if not (target) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [lugar] [jugador a teletransportar (opcional)]", thePlayer, 255, 194, 14)
            outputChatBox("Todas las ubicaciones de /gotoplace se pueden ver en /tps.", thePlayer, 255, 194, 14)
            triggerEvent("showPlaces", root, thePlayer)
        elseif not optionalPlayer and target then
            local target = string.upper(tostring(target))
            if locs[target] then
                locVal = locs[target]["location_value"]
                locDesc = locs[target]["location_description"]
                locCreator = locs[target]["location_creator"]
                locX = locs[target]["posX"]
                locY = locs[target]["posY"]
                locZ = locs[target]["posZ"]
                locRotate = locs[target]["rot"]
                locInt = locs[target]["int"]
                locDim = locs[target]["dim"]
                outputChatBox("Te has teletransportado a " .. tostring(locVal) .. ".", thePlayer, 0, 255, 0)
                if (isPedInVehicle(thePlayer)) then
                    local veh = getPedOccupiedVehicle(thePlayer)
                    setElementAngularVelocity(veh, 0, 0, 0)
                    setElementPosition(veh, locX, locY, locZ)
                    setVehicleRotation(veh, 0, 0, locRotate)
                    setTimer(setElementAngularVelocity, 50, 20, veh, 0, 0, 0)

                    setElementDimension(veh, locDim)
                    setElementInterior(veh, locInt)

                    setElementDimension(thePlayer, locDim)
                    setElementInterior(thePlayer, locInt)
                    setCameraInterior(thePlayer, locInt)
                else
                    detachElements(thePlayer)
                    setElementPosition(thePlayer, locX, locY, locZ)
                    setPedRotation(thePlayer, locRotate)
                    setElementDimension(thePlayer, locDim)
                    setCameraInterior(thePlayer, locInt)
                    setElementInterior(thePlayer, locInt)
                end
            else
                outputChatBox("Ubicación inválida ingresada, consulta /tps para ubicaciones de /gotoplace.", thePlayer, 255, 0, 0)
            end
        elseif optionalPlayer and target then
            local target = string.upper(tostring(target))
            local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, optionalPlayer)
            if targetPlayer then
                local logged = getElementData(targetPlayer, "loggedin")
                if (logged==0) then
                    outputChatBox("¡El jugador no está conectado!", thePlayer, 255, 0 , 0)
                elseif locs[target] then
                    locVal = locs[target]["location_value"]
                    locDesc = locs[target]["location_description"]
                    locCreator = locs[target]["location_creator"]
                    locX = locs[target]["posX"]
                    locY = locs[target]["posY"]
                    locZ = locs[target]["posZ"]
                    locRotate = locs[target]["rot"]
                    locInt = locs[target]["int"]
                    locDim = locs[target]["dim"]
                    outputChatBox("Te has teletransportado a "..tostring(locVal).." por "..exports.global:getPlayerFullIdentity(thePlayer)..".", targetPlayer, 255, 194, 14)
                    outputChatBox("Has teletransportado a "..exports.global:getPlayerFullIdentity(targetPlayer).." a "..tostring(locVal)..".", thePlayer, 255, 194, 14)
                    if (isPedInVehicle(targetPlayer)) then
                        local veh = getPedOccupiedVehicle(targetPlayer)
                        setElementAngularVelocity(veh, 0, 0, 0)
                        setElementPosition(veh, locX, locY, locZ)
                        setVehicleRotation(veh, 0, 0, locRotate)
                        setTimer(setElementAngularVelocity, 50, 20, veh, 0, 0, 0)

                        setElementDimension(veh, locDim)
                        setElementInterior(veh, locInt)

                        setElementDimension(targetPlayer, locDim)
                        setElementInterior(targetPlayer, locInt)
                        setCameraInterior(targetPlayer, locInt)
                    else
                        detachElements(targetPlayer)
                        setElementPosition(targetPlayer, locX, locY, locZ)
                        setPedRotation(targetPlayer, locRotate)
                        setElementDimension(targetPlayer, locDim)
                        setCameraInterior(targetPlayer, locInt)
                        setElementInterior(targetPlayer, locInt)
                    end
                else
                    outputChatBox("Ubicación inválida ingresada, consulta /places para ayuda.", thePlayer, 255, 0, 0)
                end
            end
        else
            outputChatBox("ERROR: Contacta a un scripter con el código #T97sA", thePlayer, 255)
        end
    end
end
addCommandHandler("gotoplace", teleportToLocation, false, false)

----------------------------[IR AL JUGADOR]---------------------------------------
function gotoPlayer(thePlayer, commandName, target)
    if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) or exports.integration:isPlayerVMT(thePlayer) or exports.integration:isPlayerMapper(thePlayer) then
        if commandName:lower() == "goto" then
            if not (target) then
                outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador]", thePlayer, 255, 194, 14)
            else
                local username = getPlayerName(thePlayer)
                local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

                if targetPlayer then
                    local logged = getElementData(targetPlayer, "loggedin")

                    if (logged==0) then
                        outputChatBox("El jugador no está conectado.", thePlayer, 255, 0 , 0)
                    else
                        detachElements(thePlayer)
                        local x, y, z = getElementPosition(targetPlayer)
                        local interior = getElementInterior(targetPlayer)
                        local dimension = getElementDimension(targetPlayer)
                        local r = getPedRotation(targetPlayer)

                        -- Cálculos matemáticos para evitar que el jugador quede atascado en el objetivo
                        x = x + ( ( math.cos ( math.rad ( r ) ) ) * 2 )
                        y = y + ( ( math.sin ( math.rad ( r ) ) ) * 2 )

                        -- Solo permitir a los miembros de MT teletransportarse a personas que están en el informe que están manejando.
                        if not (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) or exports.integration:isPlayerVMT(thePlayer)) and (exports.integration:isPlayerMapper(thePlayer)) then
                            local reporter = exports['report']:grabReporter(getPlayerName(thePlayer))
                            if isPedInVehicle(thePlayer) then
                                outputChatBox("No puedes estar en un vehículo al usar este comando.", thePlayer, 255, 0, 0)
                                return 
                            end

                            if targetPlayer ~= reporter then
                                outputChatBox("Solo puedes teletransportarte al jugador que reporta.", thePlayer, 255, 0, 0)
                                return
                            end

                            setElementPosition(thePlayer, x, y, z)
                            setElementInterior(thePlayer, interior)
                            setElementDimension(thePlayer, dimension)
                            outputChatBox(username.." se ha teletransportado a ti.", targetPlayer)
                            return 
                        end

                        setCameraInterior(thePlayer, interior)

                        if (isPedInVehicle(thePlayer)) then
                            local veh = getPedOccupiedVehicle(thePlayer)
                            setElementAngularVelocity(veh, 0, 0, 0)
                            setElementInterior(thePlayer, interior)
                            setElementDimension(thePlayer, dimension)
                            setElementInterior(veh, interior)
                            setElementDimension(veh, dimension)
                            setElementPosition(veh, x, y, z + 1)
                            warpPedIntoVehicle ( thePlayer, veh ) 
                            setTimer(setElementAngularVelocity, 50, 20, veh, 0, 0, 0)
                        elseif getElementData(thePlayer, "recontp") then
                            triggerClientEvent(thePlayer, "recon:goto", thePlayer, x, y, z, interior, dimension, r)
                        else
                            setElementPosition(thePlayer, x, y, z)
                            setElementInterior(thePlayer, interior)
                            setElementDimension(thePlayer, dimension)
                        end
                        outputChatBox("Te has teletransportado al jugador " .. targetPlayerName .. ".", thePlayer)

                        local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
                        if hiddenAdmin == 0 then
                            outputChatBox("El admin " .. username .. " se ha teletransportado a ti. ", targetPlayer)
                        end
                    end
                end
            end
        else
            local username = getPlayerName(thePlayer)
            local logged = getElementData(target, "loggedin")
            if (logged==0) then
                outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
            else
                detachElements(thePlayer)
                local x, y, z = getElementPosition(target)
                local interior = getElementInterior(target)
                local dimension = getElementDimension(target)
                local r = getPedRotation(target)

                -- Cálculos matemáticos para evitar que el jugador quede atascado en el objetivo
                x = x + ( ( math.cos ( math.rad ( r ) ) ) * 2 )
                y = y + ( ( math.sin ( math.rad ( r ) ) ) * 2 )

                setCameraInterior(thePlayer, interior)

                if (isPedInVehicle(thePlayer)) then
                    local veh = getPedOccupiedVehicle(thePlayer)
                    setElementAngularVelocity(veh, 0, 0, 0)
                    setElementInterior(thePlayer, interior)
                    setElementDimension(thePlayer, dimension)
                    setElementInterior(veh, interior)
                    setElementDimension(veh, dimension)
                    setElementPosition(veh, x, y, z + 1)
                    warpPedIntoVehicle ( thePlayer, veh ) 
                    setTimer(setElementAngularVelocity, 50, 20, veh, 0, 0, 0)
                else
                    setElementPosition(thePlayer, x, y, z)
                    setElementInterior(thePlayer, interior)
                    setElementDimension(thePlayer, dimension)
                end
                outputChatBox("Has aceptado la solicitud de teletransporte de " .. getPlayerName(target):gsub("_", " ") .. ".", thePlayer)
                outputChatBox("El admin " .. username .. " ha aceptado tu solicitud de teletransporte.", target)
            end
        end
    end
end
addCommandHandler("goto", gotoPlayer, false, false)



function getPlayer(thePlayer, commandName, from, to)
    if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) or exports.integration:isPlayerVMT(thePlayer) then
        if not from or not to then
            outputChatBox("SINTAXIS: /" .. commandName .. " [Jugador que envía] [Jugador al que se envía]", thePlayer, 255, 194, 14)
        else
            local admin = getPlayerName(thePlayer):gsub("_", " ")
            local fromplayer, targetPlayerName1 = exports.global:findPlayerByPartialNick(thePlayer, from)
            local toplayer, targetPlayerName2 = exports.global:findPlayerByPartialNick(thePlayer, to)

            if fromplayer and toplayer then
                local logged1 = getElementData(fromplayer, "loggedin")
                local logged2 = getElementData(toplayer, "loggedin")

                if not logged1 or not logged2 then
                    outputChatBox("Al menos uno de los jugadores no está conectado.", thePlayer, 255, 0, 0)
                else
                    local playerAdmLvl = exports["integration"]:getAdminLevel(thePlayer) or 0
                    local targetAdmLvl = exports["integration"]:getAdminLevel(fromplayer) or 0
                    if playerAdmLvl < targetAdmLvl then
                        outputChatBox("Enviando solicitud de teletransporte a " .. targetPlayerName1 .. " ya que tienen un rango superior al tuyo.", thePlayer, 255, 194, 14)
                        outputChatBox(getPlayerName(thePlayer):gsub("_", " ") .. " quiere teletransportarte a ellos. /atp para aceptar, /dtp para negar.", toplayer, 255, 194, 14)
                        setElementData(toplayer, "teleport:targetPlayer", thePlayer)
                        return
                    end

                    detachElements(fromplayer)
                    local x, y, z = getElementPosition(toplayer)
                    local interior = getElementInterior(toplayer)
                    local dimension = getElementDimension(toplayer)
                    local r = getPedRotation(toplayer)

                    -- Cálculos matemáticos para evitar que el objetivo quede atascado en el jugador
                    x = x + ( ( math.cos ( math.rad ( r ) ) ) * 2 )
                    y = y + ( ( math.sin ( math.rad ( r ) ) ) * 2 )

                    if isPedInVehicle(fromplayer) then
                        local veh = getPedOccupiedVehicle(fromplayer)
                        setElementAngularVelocity(veh, 0, 0, 0)
                        setElementPosition(veh, x, y, z + 1)
                        setTimer(setElementAngularVelocity, 50, 20, veh, 0, 0, 0)
                        setElementInterior(veh, interior)
                        setElementDimension(veh, dimension)
                    else
                        setElementPosition(fromplayer, x, y, z)
                        setElementInterior(fromplayer, interior)
                        setElementDimension(fromplayer, dimension)
                    end

                    outputChatBox("Has teletransportado al jugador " .. targetPlayerName1:gsub("_", " ") .. " a " .. targetPlayerName2:gsub("_", " ") .. ".", thePlayer)

                    local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
                    if hiddenAdmin == 0 then
                        outputChatBox("Un admin " .. admin .. " te ha teletransportado a " .. targetPlayerName2:gsub("_", " ") .. ".", fromplayer)
                        outputChatBox("Un admin " .. admin .. " ha teletransportado a " .. targetPlayerName1:gsub("_", " ") .. " hacia ti.", toplayer)
                    else
                        outputChatBox("Un admin oculto te ha teletransportado a " .. targetPlayerName2:gsub("_", " ") .. ".", fromplayer)
                        outputChatBox("Un admin oculto ha teletransportado a " .. targetPlayerName1:gsub("_", " ") .. " hacia ti.", toplayer)
                    end
                end
            end
        end
    end
end
addCommandHandler("sendto", getPlayer, false, false)

----------------------------[TRAER JUGADOR AQUÍ]---------------------------------------
function getPlayer(thePlayer, commandName, target)
    if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
        if not target then
            outputChatBox("SINTAXIS: /" .. commandName .. " /gethere [Nick parcial del jugador]", thePlayer, 255, 194, 14)
        else
            local username = getPlayerName(thePlayer)
            local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
            if targetPlayer then
                local logged = getElementData(targetPlayer, "loggedin")
                if logged == 0 then
                    outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
                else
                    local playerAdmLvl = exports["integration"]:getAdminLevel(thePlayer) or 0
                    local targetAdmLvl = exports["integration"]:getAdminLevel(targetPlayer) or 0
                    if playerAdmLvl < targetAdmLvl then
                        outputChatBox("Enviando solicitud de teletransporte a " .. targetPlayerName .. " ya que tienen un rango superior al tuyo.", thePlayer, 255, 194, 14)
                        outputChatBox(getPlayerName(thePlayer):gsub("_", " ") .. " quiere teletransportarte a ellos. /atp para aceptar, /dtp para negar.", targetPlayer, 255, 194, 14)
                        setElementData(targetPlayer, "teleport:targetPlayer", thePlayer)
                        return
                    end

                    detachElements(targetPlayer)
                    local x, y, z = getElementPosition(thePlayer)
                    local interior = getElementInterior(thePlayer)
                    local dimension = getElementDimension(thePlayer)
                    local r = getPedRotation(thePlayer)
                    setCameraInterior(targetPlayer, interior)

                    -- Cálculos matemáticos para evitar que el objetivo quede atascado en el jugador
                    x = x + ( ( math.cos ( math.rad ( r ) ) ) * 2 )
                    y = y + ( ( math.sin ( math.rad ( r ) ) ) * 2 )

                    if isPedInVehicle(targetPlayer) then
                        local veh = getPedOccupiedVehicle(targetPlayer)
                        setElementAngularVelocity(veh, 0, 0, 0)
                        setElementPosition(veh, x, y, z + 1)
                        setTimer(setElementAngularVelocity, 50, 20, veh, 0, 0, 0)
                        setElementInterior(veh, interior)
                        setElementDimension(veh, dimension)
                    else
                        setElementPosition(targetPlayer, x, y, z)
                        setElementInterior(targetPlayer, interior)
                        setElementDimension(targetPlayer, dimension)
                    end

                    outputChatBox("Has teletransportado al jugador " .. targetPlayerName .. " hacia ti.", thePlayer)

                    local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
                    if hiddenAdmin == 0 then
                        outputChatBox("El admin " .. username .. " te ha teletransportado hacia ellos.", targetPlayer)
                    end
                end
            end
        end
    end
end
addCommandHandler("gethere", getPlayer, false, false)
addCommandHandler("get", getPlayer, false, false)

function acceptTeleport(thePlayer)
    local targetPlayer = getElementData(thePlayer, "teleport:targetPlayer")
    if not targetPlayer then
        outputChatBox("No tienes ninguna solicitud de teletransporte pendiente.", thePlayer, 255, 0, 0)
    else
        gotoPlayer(thePlayer, "LOL", targetPlayer)
        removeElementData(thePlayer, "teleport:targetPlayer")
    end
end
addCommandHandler("atp", acceptTeleport, false, false)

function denyTeleport(thePlayer)
    local targetPlayer = getElementData(thePlayer, "teleport:targetPlayer")
    if not targetPlayer then
        outputChatBox("No tienes ninguna solicitud de teletransporte pendiente.", thePlayer, 255, 0, 0)
    else
        outputChatBox("Has rechazado la solicitud de teletransporte de " .. getPlayerName(targetPlayer):gsub("_", " ") .. ".", thePlayer)
        outputChatBox(getPlayerName(thePlayer):gsub("_", " ") .. " ha rechazado tu solicitud de teletransporte.", targetPlayer)
        removeElementData(thePlayer, "teleport:targetPlayer")
    end
end
addCommandHandler("dtp", denyTeleport, false, false)


local teleportLocations = {
	-- 			x					y					z			int dim	rot
	ls = { 1479.9873046875, -1710.9453125, 13.36874961853, 	0, 	0,	0	},
	sf = { -1988.5693359375, 507.0029296875, 35.171875,	0, 	0,	90	},
	lsia = { -1689.0689697266, 	-536.7919921875, 	14.254997, 	0, 	0,	252	},
	lv = { 1691.6801757813, 	1449.1293945313, 	10.765375,	0, 	0,	268	},
	pc = { 2253.66796875, 		-85.0478515625, 	28.086093,	0, 	0,	180	},
	--bank = { 596.82421875, -1245.7109375, 18.19867515564, 0, 0, 24 }, old bank
	bank = { 1570.4228515625, -1337.3984375, 16.484375, 0, 0, 180 },
	cityhall = { 1481.578125, -1768.6279296875, 18.795755386353, 0, 0, 3 },
	crusher = { 2438.7314453125, -2092.6240234375, 13.546875, 0, 0, 267 },
	--dmv = {  -1978.2578125, 440.484375, 35.171875,  0,  0,  90 },
	bayside = {  -2620.103515625, 2271.232421875, 8.1442451477051, 0, 0, 360 },
	sfpd = {  -1607.71875, 722.9853515625, 12.368106842041, 0, 0, 360 },
	igs = {  1968.3681640625, -1764.0224609375, 13.546875, 0, 0, 120 },
	lsia = { 1967.7998046875, -2180.470703125, 13.546875, 0, 0, 165 },
	ash = { 1178.9794921875, -1324.212890625, 14.146828651428, 0, 0, 268 },
	dmv = { 1094.306640625, -1791.857421875, 13.617427825928, 0, 0, 255 },
	lstr = {  2668.1298828125, -2554.9990234375, 13.614336013794, 0, 0, 180 },
	vgs = { 996.34375, -920.4052734375, 42.1796875, 0, 0, 6 },
}

------------- [gotoMark]
addEvent( "gotoMark", true )
addEventHandler( "gotoMark", getRootElement( ),
	function( x, y, z, interior, dimension, name )
		if type( x ) == "number" and type( y ) == "number" and type( z ) == "number" and type( interior ) == "number" and type( dimension ) == "number" then
			if getElementData ( client, "loggedin" ) == 1 and ( exports.integration:isPlayerTrialAdmin(client) or exports.integration:isPlayerHeadVMT( client ) or exports.integration:isPlayerMapper( clientclient ) or exports.integration:isPlayerScripter(client)) then
				local vehicle = nil
				local seat = nil

				if(isPedInVehicle ( client )) then
					 vehicle =  getPedOccupiedVehicle ( client )
					seat = getPedOccupiedVehicleSeat ( client )
				end
				detachElements(client)

				if(vehicle and (seat ~= 0)) then
					removePedFromVehicle (client )
					exports.anticheat:changeProtectedElementDataEx(client, "realinvehicle", 0, false)
					setElementPosition(client, x, y, z)
					setElementInterior(client, interior)
					setElementDimension(client, dimension)
				elseif(vehicle and seat == 0) then
					removePedFromVehicle (client )
					exports.anticheat:changeProtectedElementDataEx(client, "realinvehicle", 0, false)
					setElementPosition(vehicle, x, y, z)
					setElementInterior(vehicle, interior)
					setElementDimension(vehicle, dimension)
					warpPedIntoVehicle ( client, vehicle, 0)
				else
					setElementPosition(client, x, y, z)
					setElementInterior(client, interior)
					setElementDimension(client, dimension)
				end

				outputChatBox( "Teletransportado al marcador " .. ( name and " '" .. name .. "'" or "" ) .. ".", client, 0, 255, 0 )
			end
		end
	end
)

function osendtoLS(thePlayer, commandName, ...)
    if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
        if not (...) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [nombre exacto del personaje]", thePlayer, 255, 0, 0)
        else
            local character = table.concat({...}, "_")
            if getPlayerFromName(character) then
                kickPlayer(getPlayerFromName(character), "Cambio de ubicación del personaje")
            end

            local result = mysql:query_fetch_assoc("SELECT id, account FROM characters WHERE charactername='" .. mysql:escape_string(character) .. "'")
            local charid = tonumber(result["id"])
            local account = tonumber(result["account"])
            if charid then
                mysql:query_free("UPDATE characters SET x=1520.0029296875, y=-1701.2421875, z=13.546875, rotation=275.00024414063, interior_id=0, dimension_id=0 WHERE id = " .. mysql:escape_string(charid))
                outputChatBox("Jugador fuera de línea enviado a Pershing Square.", thePlayer, 0, 255, 0)
            else
                outputChatBox("Jugador no encontrado.", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("osendtols", osendtoLS, false, false)
