--local vehicleTempPosList = {}

function restartSingleResource(thePlayer, commandName, resourceName, seconds)
    if (exports["integration"]:isPlayerScripter(thePlayer) or exports["integration"]:isPlayerAdmin(thePlayer)) then
        if not (resourceName) then
            outputChatBox("SINTAXIS: /restartres [Nombre del Recurso] [Retraso en Segundos]", thePlayer, 255, 194, 14)
        else
            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
            local theResource = getResourceFromName(tostring(resourceName))
            local username = getElementData(thePlayer, "account:username")
            local adminTitle = exports.global:getPlayerFullIdentity(thePlayer, 2)
            if (theResource) then

                -- Limita /restartres para administradores+ solo a 'artifacts'.
                if (resourceName:lower() ~= "artifacts") and not exports["integration"]:isPlayerLeadAdmin(thePlayer) and not exports["integration"]:isPlayerScripter(thePlayer) then
                    return false
                end
                if not seconds or not tonumber(seconds) or tonumber(seconds) < 1 then seconds = 1 else seconds = math.ceil(tonumber(seconds)) end
                local delayTime = 1000 * seconds
                if resourceName:lower() == "elevator-system" then
                    if (not getElementData(thePlayer, "resconfirmed") and not exports.integration:isPlayerScripter(thePlayer)) then
                        outputChatBox("¿Estás seguro de que deseas reiniciar Elevator-system? Esto causará un gran retraso. Reescribe el comando si estás seguro.", thePlayer)
                        setElementData(thePlayer, "resconfirmed", true)
                        setTimer(function ()
                            setElementData(thePlayer, "resconfirmed", false)
                        end, 10000, 1)
                        return false
                    else
                        outputChatBox("* El sistema de elevadores se reiniciará en "..seconds.." segundos! *", root, 255, 0, 0)
                        outputChatBox("* Tu juego puede congelarse por un momento, por favor, espera.. *", root, 255, 0, 0)
                    end

                elseif resourceName:lower() == "item-system" then
                    if (not getElementData(thePlayer, "resconfirmed") and not exports.integration:isPlayerScripter(thePlayer)) then
                        outputChatBox("¿Estás seguro de que deseas reiniciar Item-system? Esto causará un gran retraso. Reescribe el comando si estás seguro.", thePlayer)
                        setElementData(thePlayer, "resconfirmed", true)
                        setTimer(function ()
                            setElementData(thePlayer, "resconfirmed", false)
                        end, 10000, 1)
                        return false
                    else
                        outputChatBox("* El sistema de ítems se reiniciará en ".. seconds .." segundos! *", root, 255, 0, 0)
                        outputChatBox("* Tu juego puede congelarse por un momento. *", root, 255, 0, 0)
                        outputChatBox("* Puede tardar hasta un minuto antes de que tu inventario vuelva a aparecer. *", root, 255, 0, 0)
                    end

                elseif resourceName:lower() == "shop-system" then
                    if (not getElementData(thePlayer, "resconfirmed") and not exports.integration:isPlayerScripter(thePlayer)) then
                        outputChatBox("¿Estás seguro de que deseas reiniciar Shop-system? Esto causará un gran retraso. Reescribe el comando si estás seguro.", thePlayer)
                        setElementData(thePlayer, "resconfirmed", true)
                        setTimer(function ()
                            setElementData(thePlayer, "resconfirmed", false)
                        end, 10000, 1)
                        return false
                    else
                        outputChatBox("* El sistema de tiendas se reiniciará en "..seconds.." segundos! *", root, 255, 0, 0)
                        outputChatBox("* Habrá problemas de red durante este tiempo, por favor, espera.. *", root, 255, 0, 0)
                    end
                elseif resourceName:lower() == "item-world" then
                    if (not getElementData(thePlayer, "resconfirmed") and not exports.integration:isPlayerScripter(thePlayer)) then
                        outputChatBox("¿Estás seguro de que deseas reiniciar Item-world? Esto causará un gran retraso. Reescribe el comando si estás seguro.", thePlayer)
                        outputChatBox("MSG de Scripters: Por favor, no reinicies esto a menos que -sepas- que realmente lo necesitas.", thePlayer)
                        setElementData(thePlayer, "resconfirmed", true)
                        setTimer(function ()
                            setElementData(thePlayer, "resconfirmed", false)
                        end, 10000, 1)
                        return false
                    else
                        outputChatBox("* Item-world se reiniciará en "..seconds.." segundos! *", root, 255, 0, 0)
                        outputChatBox("* Habrá problemas de red durante este tiempo, por favor, espera.. *", root, 255, 0, 0)
                    end
                end
                setTimer(function ()
                    if getResourceState(theResource) == "running" then
                        restartResource(theResource)
                        outputChatBox("El recurso " .. resourceName .. " fue reiniciado.", thePlayer, 0, 255, 0)
                        exports.global:sendWrnToStaff(adminTitle.." reinició el recurso '" .. resourceName .. "'.", "SCRIPT", 255, 0, 0, true)
                    elseif getResourceState(theResource) == "loaded" then
                        startResource(theResource, true)
                        outputChatBox("El recurso " .. resourceName .. " fue iniciado.", thePlayer, 0, 255, 0)
                        exports.global:sendWrnToStaff(adminTitle.." inició el recurso '" .. resourceName .. "'.", "SCRIPT", 255, 0, 0, true)
                    elseif getResourceState(theResource) == "failed to load" then
                        outputChatBox("El recurso " .. resourceName .. " no pudo ser cargado (" .. getResourceLoadFailureReason(theResource) .. ")", thePlayer, 255, 0, 0)
                    else
                        outputChatBox("El recurso " .. resourceName .. " no pudo ser iniciado (" .. getResourceState(theResource) .. ")", thePlayer, 255, 0, 0)
                    end
                end, delayTime, 1)
            else
                outputChatBox("Recurso no encontrado.", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("restartres", restartSingleResource)

function stopSingleResource(thePlayer, commandName, resourceName)
    if (exports["integration"]:isPlayerScripter(thePlayer) or exports.integration:isPlayerHeadAdmin(thePlayer)) then
        if not (resourceName) then
            outputChatBox("SINTAXIS: /stopres [Nombre del Recurso]", thePlayer, 255, 194, 14)
        else
            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
            local theResource = getResourceFromName(tostring(resourceName))
            local username = getElementData(thePlayer, "account:username")
            local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
            if (theResource) then
                if stopResource(theResource) then
                    outputChatBox("El recurso " .. resourceName .. " fue detenido.", thePlayer, 0, 255, 0)
                    if hiddenAdmin == 0 then
                        exports.global:sendMessageToAdmins("AdmScript: " .. tostring(adminTitle) .. " " .. username .. " detuvo el recurso '" .. resourceName .. "'.")
                    else
                        exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto detuvo el recurso '" .. resourceName .. "'.")
                    end
                else
                    outputChatBox("No se pudo detener el recurso " .. resourceName .. ".", thePlayer, 255, 0, 0)
                end
            else
                outputChatBox("Recurso no encontrado.", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("stopres", stopSingleResource)


function startSingleResource(thePlayer, commandName, resourceName)
    if (exports["integration"]:isPlayerScripter(thePlayer) or exports.integration:isPlayerHeadAdmin(thePlayer)) then
        if not (resourceName) then
            outputChatBox("SINTAXIS: /startres [Nombre del Recurso]", thePlayer, 255, 194, 14)
        else
            local theResource = getResourceFromName(tostring(resourceName))
            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
            local username = getElementData(thePlayer, "account:username")
            local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
            if (theResource) then
                if getResourceState(theResource) == "running" then
                    outputChatBox("El recurso " .. resourceName .. " ya está en ejecución.", thePlayer, 0, 255, 0)
                elseif getResourceState(theResource) == "loaded" then
                    startResource(theResource, true)
                    outputChatBox("El recurso " .. resourceName .. " fue iniciado.", thePlayer, 0, 255, 0)
                    if hiddenAdmin == 0 then
                        exports.global:sendMessageToAdmins("AdmScript: " .. tostring(adminTitle) .. " " .. username .. " inició el recurso '" .. resourceName .. "'.")
                    else
                        exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto inició el recurso '" .. resourceName .. "'.")
                    end
                elseif getResourceState(theResource) == "failed to load" then
                    outputChatBox("El recurso " .. resourceName .. " no pudo ser cargado (" .. getResourceLoadFailureReason(theResource) .. ")", thePlayer, 255, 0, 0)
                else
                    outputChatBox("El recurso " .. resourceName .. " no pudo ser iniciado (" .. getResourceState(theResource) .. ")", thePlayer, 255, 0, 0)
                end
            else
                outputChatBox("Recurso no encontrado.", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("startres", startSingleResource)

function startAllResources(thePlayer, commandName)
    -- Verifica si el jugador tiene permisos para ejecutar el comando
    if exports["integration"]:isPlayerScripter(thePlayer) or exports.integration:isPlayerHeadAdmin(thePlayer) then
        local resources = getResources()  -- Obtiene una lista de todos los recursos
        local startedResources = {}
        local failedResources = {}
        
        for _, resource in ipairs(resources) do
            local resourceName = getResourceName(resource)
            
            if getResourceState(resource) == "loaded" then
                if startResource(resource, true) then
                    table.insert(startedResources, resourceName)
                else
                    table.insert(failedResources, resourceName)
                end
            elseif getResourceState(resource) == "failed to load" then
                table.insert(failedResources, resourceName)
            end
        end
        
        -- Envía mensajes de resultado al jugador
        if #startedResources > 0 then
            outputChatBox("Recursos iniciados: " .. table.concat(startedResources, ", "), thePlayer, 0, 255, 0)
        end
        
        if #failedResources > 0 then
            outputChatBox("Recursos que no pudieron iniciarse: " .. table.concat(failedResources, ", "), thePlayer, 255, 0, 0)
        end
        
        -- Notifica a los administradores
        local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
        local username = getElementData(thePlayer, "account:username")
        local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
        
        if hiddenAdmin == 0 then
            exports.global:sendMessageToAdmins("AdmScript: " .. tostring(adminTitle) .. " " .. username .. " inició todos los recursos.")
        else
            exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto inició todos los recursos.")
        end
    end
end
addCommandHandler("startall", startAllResources)

function getResState(thePlayer, commandName, resourceName)
    if (exports["integration"]:isPlayerScripter(thePlayer) or exports.integration:isPlayerHeadAdmin(thePlayer)) then
        if not (resourceName) then
            outputChatBox("SINTAXIS: /resstate [Nombre del Recurso]", thePlayer, 255, 194, 14)
        else
            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
            local theResource = getResourceFromName(tostring(resourceName))
            local username = getElementData(thePlayer, "account:username")
            local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
            if (theResource) then
                local resState = getResourceState(theResource)
                local statusColour = {
                    ["loaded"] = "#FFFFFF",
                    ["running"] = "#00FF00",
                    ["starting"] = "#FFF700",
                    ["stopping"] = "#FFF700",
                    ["failed to load"] = "#FF0000"
                }

                if resState then
                    outputChatBox("#E7D9B0El recurso " .. resourceName .. " está "..statusColour[tostring(resState)]..tostring(resState).."#E7D9B0.", thePlayer, 231, 217, 176, true)
                    if(resState == "failed to load") then
                        local reason = getResourceLoadFailureReason(theResource)
                        if reason then
                            outputChatBox("  "..tostring(reason),thePlayer)
                        end
                    end
                end
            else
                outputChatBox("Recurso no encontrado.", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("resstate", getResState)


function restartGateKeepers(thePlayer, commandName)
    if exports.integration:isPlayerTrialAdmin(thePlayer) then
        local theResource = getResourceFromName("gatekeepers-system")
        if theResource then
            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
            if getResourceState(theResource) == "running" then
                restartResource(theResource)
                outputChatBox("Los Gatekeepers fueron reiniciados.", thePlayer, 0, 255, 0)
                if hiddenAdmin == 0 then
                    exports.global:sendMessageToAdmins("AdmScript: " .. getPlayerName(thePlayer) .. " reinició los Gatekeepers.")
                else
                    exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto reinició los Gatekeepers.")
                end
                exports.logs:dbLog(thePlayer, 4, thePlayer, "RESETSTEVIE")
            elseif getResourceState(theResource) == "loaded" then
                startResource(theResource)
                outputChatBox("Los Gatekeepers fueron iniciados.", thePlayer, 0, 255, 0)
                if hiddenAdmin == 0 then
                    exports.global:sendMessageToAdmins("AdmScript: " .. getPlayerName(thePlayer) .. " inició los Gatekeepers.")
                else
                    exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto inició los Gatekeepers.")
                end
                exports.logs:dbLog(thePlayer, 4, thePlayer, "RESETSTEVIE")
            elseif getResourceState(theResource) == "failed to load" then
                outputChatBox("No se pudo cargar los Gatekeepers (" .. getResourceLoadFailureReason(theResource) .. ")", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("restartgatekeepers", restartGateKeepers)

-- DESACTIVADO, Ahora se usa /refreshcarshops. Menos intensivo para el servidor.
function restartCarShop(thePlayer, commandName)
    if exports.integration:isPlayerAdmin(thePlayer) then
        local theResource = getResourceFromName("carshop-system")
        if theResource then
            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
            if getResourceState(theResource) == "running" then
                restartResource(theResource)
                outputChatBox("Los Carshops fueron reiniciados.", thePlayer, 0, 255, 0)
                if hiddenAdmin == 0 then
                    exports.global:sendMessageToAdmins("AdmScript: " .. getPlayerName(thePlayer) .. " reinició los Carshops.")
                else
                    exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto reinició los Carshops.")
                end
                exports.logs:dbLog(thePlayer, 4, thePlayer, "RESETCARSHOP")
            elseif getResourceState(theResource) == "loaded" then
                startResource(theResource)
                outputChatBox("Los Carshops fueron iniciados.", thePlayer, 0, 255, 0)
                if hiddenAdmin == 0 then
                    exports.global:sendMessageToAdmins("AdmScript: " .. getPlayerName(thePlayer) .. " inició los Carshops.")
                else
                    exports.global:sendMessageToAdmins("AdmScript: Un administrador oculto inició los Carshops.")
                end
                exports.logs:dbLog(thePlayer, 4, thePlayer, "RESETCARSHOP")
            elseif getResourceState(theResource) == "failed to load" then
                outputChatBox("No se pudo cargar los Carshops (" .. getResourceLoadFailureReason(theResource) .. ")", thePlayer, 255, 0, 0)
            end
        end
    end
end
--addCommandHandler("restartcarshops", restartCarShop)

-- ACL
function reloadACL(thePlayer)
    if (exports["integration"]:isPlayerScripter(thePlayer) or exports.integration:isPlayerTrialAdmin(thePlayer)) then
        local acl = aclReload()
        local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
        if acl then
            outputChatBox("¡El ACL se ha recargado exitosamente!", thePlayer, 0, 255, 0)
            if hiddenAdmin == 0 then
                exports.global:sendMessageToAdmins("AdmACL: " .. getPlayerName(thePlayer):gsub("_"," ") .. " ha recargado la configuración del ACL.")
            else
                exports.global:sendMessageToAdmins("AdmACL: Un administrador oculto ha recargado la configuración del ACL.")
            end
        else
            outputChatBox("¡No se pudo recargar el ACL!", thePlayer, 255, 0, 0)
        end
    end
end
addCommandHandler("reloadacl", reloadACL, false, false)

function getVehTempPosList()
    --[[return vehicleTempPosList]]
end
