function mixDrugs(drug1, drug2, drug1name, drug2name)
    -- Definiciones de ID para los ítems resultantes
    local drugID
    local drugName

    -- Determinación del tipo de droga basado en los ítems de entrada
    if (drug1 == 31 and drug2 == 31) then -- Cocaine
        drugID = 34
    elseif (drug1 == 30 and drug2 == 31) or (drug1 == 31 and drug2 == 30) then -- Drug 2
        drugID = 35
    elseif (drug1 == 32 and drug2 == 31) or (drug1 == 31 and drug2 == 32) then -- Drug 3
        drugID = 36
    elseif (drug1 == 33 and drug2 == 31) or (drug1 == 31 and drug2 == 33) then -- Drug 4
        drugID = 37
    elseif (drug1 == 30 and drug2 == 30) then -- Marijuana
        drugID = 38
    elseif (drug1 == 30 and drug2 == 32) or (drug1 == 32 and drug2 == 30) then -- Drug 6
        drugID = 39
    elseif (drug1 == 30 and drug2 == 33) or (drug1 == 33 and drug2 == 30) then -- Drug 7
        drugID = 40
    elseif (drug1 == 32 and drug2 == 32) then -- LSD
        drugID = 41
    elseif (drug1 == 32 and drug2 == 33) or (drug1 == 33 and drug2 == 32) then -- Drug 9
        drugID = 42
    elseif (drug1 == 33 and drug2 == 33) then -- Angel Dust
        drugID = 43
    end

    drugName = getItemName(drugID)

    -- Verificar que el nombre y el ID de la nueva droga son válidos
    if (drugName == nil or drugID == nil) then
        outputChatBox("Error #1000 - Reportar en bugs: " .. exports["global"]:getServerWebLink(), client, 255, 0, 0)
        return
    end

    -- Obtener el valor de los ítems desde la función getItemValue
    local item1Value = getItemValue(client, drug1)
    local item2Value = getItemValue(client, drug2)

    -- Verificar si el valor de los ítems es válido
    if not item1Value or not item2Value then
        outputChatBox("Error al obtener el valor de los ítems.", client, 255, 0, 0)
        return
    end

    local takeItem1Success = false
    local takeItem2Success = false
    local reduceAmount = 1

    -- Manejo de la reducción de unidades basadas en itemValue
    if item1Value > 1 then
        takeItem1Success = exports.global:takeItem(client, drug1, reduceAmount)
        if takeItem1Success then
            exports.global:updateItemValue(client, drug1, item1Value - reduceAmount)
        end
    else
        takeItem1Success = exports.global:takeItem(client, drug1)
    end

    if item2Value > 1 then
        takeItem2Success = exports.global:takeItem(client, drug2, reduceAmount)
        if takeItem2Success then
            exports.global:updateItemValue(client, drug2, item2Value - reduceAmount)
        end
    else
        takeItem2Success = exports.global:takeItem(client, drug2)
    end

    -- Verificar si la toma de los ítems fue exitosa
    if not takeItem1Success or not takeItem2Success then
        outputChatBox("No tienes suficientes ítems para mezclar.", client, 255, 0, 0)
        -- Devolver ítems en caso de fallo
        if not takeItem1Success then
            exports.global:giveItem(client, drug1, 1)
        end
        if not takeItem2Success then
            exports.global:giveItem(client, drug2, 1)
        end
        return
    end

    -- Intentar dar el nuevo ítem al jugador
    local given = exports.global:giveItem(client, drugID, 1)

    if (given) then
        outputChatBox("Has mezclado '" .. drug1name .. "' y '" .. drug2name .. "' para formar '" .. drugName .. "'", client)
        exports.global:sendLocalMeAction(client, "mezcla algunos productos químicos.")
    else
        -- Si no hay suficiente espacio, devolver los ítems originales
        outputChatBox("No tienes suficiente espacio para mezclar estos productos químicos.", client, 255, 0, 0)
        exports.global:giveItem(client, drug1, 1)
        exports.global:giveItem(client, drug2, 1)
    end
end
addEvent("mixDrugs", true)
addEventHandler("mixDrugs", root, mixDrugs)



-- Comando para ver la vida de un jugador
addCommandHandler("checkhealth",
    function(player, command, targetPlayerName)
        if not targetPlayerName then
            outputChatBox("Uso: /checkhealth [nombre del jugador]", player, 255, 0, 0)
            return
        end

        local targetPlayer = getPlayerFromName(targetPlayerName)

        if targetPlayer then
            local health = getElementHealth(targetPlayer)
            outputChatBox("La vida de " .. getPlayerName(targetPlayer) .. " es " .. math.floor(health), player, 0, 255, 0)
        else
            outputChatBox("Jugador no encontrado: " .. targetPlayerName, player, 255, 0, 0)
        end
    end
)

