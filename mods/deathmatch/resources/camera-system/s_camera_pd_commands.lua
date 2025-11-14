-- Alterna el estado de la cámara de velocidad cercana.
function toggleTrafficCam(thePlayer, commandName)
    local isLoggedIn = getElementData(thePlayer, "loggedin") or 0
    if (isLoggedIn == 1) then        
        -- factiontype == law
        if exports.factions:isInFactionType(thePlayer, 2) then
            local resultColshape
            local results = 0
            
            -- Obtiene el colshape actual
            for k, theColshape in ipairs(exports.pool:getPoolElementsByType("colshape")) do
                local isSpeedcam = getElementData(theColshape, "speedcam")
                if (isSpeedcam) then
                    if (isElementWithinColShape(thePlayer, theColshape)) then
                        resultColshape = theColshape
                        results = results + 1
                    end
                end
            end

            if (results == 0) then
                outputChatBox("El sistema devuelve un error: No se encontró ninguna cámara de velocidad cercana.", thePlayer, 255, 0, 0)
            elseif (results > 1) then
                outputChatBox("El sistema devuelve un error: Demasiadas cámaras de velocidad cerca.", thePlayer, 255, 0, 0)
            else
                local gender = getElementData(thePlayer, "gender")
                local genderm = "su"
                if (gender == 1) then
                    genderm = "su"
                end
            
                -- Muestra un mensaje local sobre la acción realizada
                exports.global:sendLocalText(thePlayer, " *" .. getPlayerName(thePlayer):gsub("_", " ") .. " pulsa algunas teclas en " .. genderm .. " computadora móvil.", 255, 51, 102)
                local result = toggleTrafficCam(resultColshape)
                if (result == 0) then
                    outputChatBox("Error SPDCM03, por favor, informa en el mantis.", thePlayer, 255, 0, 0)
                elseif (result == 1) then
                    outputChatBox("La cámara de velocidad ha sido desactivada.", thePlayer, 0, 255, 0)
                else
                    outputChatBox("La cámara de velocidad ha sido activada.", thePlayer, 0, 255, 0)
                end
            end
        end
    end
end
addCommandHandler("togglespeedcam", toggleTrafficCam)
addCommandHandler("camaravelocidad", toggleTrafficCam)
