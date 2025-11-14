local blip, marker

local function destroyPreviousGps()
    if blip ~= nil then
        destroyElement(blip)
        destroyElement(marker)
    end

    blip, marker = nil, nil
end
addCommandHandler("gps", function (command, zipCode)
    if not exports.global:hasItem(localPlayer, 111) then
        outputChatBox("No tienes un GPS.", 255, 100, 100)
        return
    end

    if not zipCode or not tonumber(zipCode) then
        if blip ~= nil then
            destroyPreviousGps()
            outputChatBox('GPS despejado.', 100, 100, 255)
        end

        outputChatBox("Sintaxis: /" .. command .. " [código postal]", 255, 255, 255)
        return
    end

    local dbid, entrance = exports['interior_system']:findProperty(player, zipCode)
    if not entrance then
        outputChatBox("No hay propiedad con ese código postal.", 255, 100, 100)
        return
    end

    if getElementDimension(entrance) ~= 0 then
        outputChatBox("Ese código postal no está disponible en este sistema.", 255, 100, 100)
        return
    end

    destroyPreviousGps()

    local x, y, z = getElementPosition(entrance)

    blip = createBlip(x, y, z, 0, 2, 100, 255, 100)
    marker = createMarker(x, y, z, "checkpoint", 1, 100, 255, 100, 255)
    addEventHandler("onClientMarkerHit", marker, function (hitPlayer)
        if hitPlayer == localPlayer then
            destroyPreviousGps()
            outputChatBox("¡Has llegado!", 100, 255, 100)
        end
    end)

    outputChatBox("El destino ha sido cargado en tu GPS, resaltado en verde.", 100, 255, 100)
end, false, false)
