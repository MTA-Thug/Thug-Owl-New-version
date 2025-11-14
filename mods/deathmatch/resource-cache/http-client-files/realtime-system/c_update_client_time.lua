function updateClientTime(hour, minute)
    setTime(hour, minute)
end
addEvent("updateClientTime", true)
addEventHandler("updateClientTime", root, updateClientTime)

function doStuff(commandName, time)
    if not tostring(time) or tostring(time) == nil then
        outputChatBox("SINTAXIS: /settime [Día o Noche]", 255, 194, 14)
        return
    end

    if getElementDimension(localPlayer) == 0 then
        outputChatBox("No puedes usar este comando mientras estás fuera.", 255, 0, 0)
        return
    end

    if string.lower(tostring(time)) == "día" then
        setTime(12, 0)

        outputChatBox("Hora del cliente establecida en día, los objetos interiores aparecerán más brillantes.", 0, 255, 0)
    elseif string.lower(tostring(time)) == "noche" then
        setTime(0, 0)

        outputChatBox("Hora del cliente establecida en noche, los objetos interiores aparecerán más oscuros.", 0, 255, 0)
    else
        outputChatBox("SINTAXIS: /settime [Día o Noche]", 255, 194, 14)
    end
end
addCommandHandler("settime", doStuff)

addEventHandler('setPlayerInsideInterior', root, function () 
    if source == localPlayer and getElementDimension(localPlayer) == 0 then
        triggerServerEvent("realtime:refreshClientTime", resourceRoot)
    end
end)

function onStart()
    triggerServerEvent("realtime:refreshClientTime", resourceRoot)
end
addEventHandler("onClientResourceStart", resourceRoot, onStart)
