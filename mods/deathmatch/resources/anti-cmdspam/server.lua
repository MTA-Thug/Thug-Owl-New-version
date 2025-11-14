local spam = {}
local uTimers = {}
local antispamCooldown = 5000
local LOG_COMMANDS = false
local resourceCache = false

function onCmd(commandName)
    if LOG_COMMANDS and not resourceCache then
        resourceCache = {}
        -- almacenar/ordenar comandos en la tabla donde la clave es el recurso y el valor es una tabla con comandos
        for _, subtable in pairs(getCommandHandlers()) do
            local commandName = subtable[1]
            local theResource = subtable[2]
                    
            resourceCache[commandName] = getResourceName(theResource)
        end
    end

    if not getElementData(source, "cmdDisabled") and commandName ~= 'Next' and commandName ~= 'Previous' then
        spam[source] = tonumber(spam[source] or 0) + 1
        local playerName = getPlayerName(source):gsub('_', ' ')
        if spam[source] == 25 then
            outputChatBox('   Por favor, trata de no hacer spam excesivo o tendrás tus comandos desactivados.', source, 255, 0, 0)
            exports.global:sendMessageToAdmins("[ANTI-CMDSPAM] Jugador '" .. playerName .. "' detectado por posiblemente hacer spam con "..tonumber(spam[source]).." comandos / "..(antispamCooldown/1000).." segundos. ('/"..commandName.."').")
        elseif spam[source] > 50 then
            exports.global:sendMessageToAdmins("[ANTI-CMDSPAM] Jugador '" .. playerName .. "' ha tenido sus comandos desactivados por hacer spam con "..tonumber(spam[source]).." comandos / "..(antispamCooldown/1000).." segundos. ('/"..commandName.."').")
            outputChatBox('   Tu uso de comandos ha sido desactivado.', source, 255, 0, 0)
            exports.anticheat:changeProtectedElementDataEx(source, "cmdDisabled", true)
            spam[source] = 0
        end
    
        if isTimer(uTimers[source]) then
            killTimer(uTimers[source])
        end
    
        uTimers[source] = setTimer(function(source)
            spam[source] = 0
            
            if isElement(source) and getElementData(source, "cmdDisabled") then
                exports.anticheat:changeProtectedElementDataEx(source, "cmdDisabled", false)
            end
        end, antispamCooldown, 1, source)
        if LOG_COMMANDS then
            theResource = "Desconocido"
            if resourceCache[commandName] ~= nil then
                theResource = resourceCache[commandName]
            end
            outputServerLog('[CMD] '.. playerName ..' ejecutó el comando /'.. commandName ..' desde ' .. theResource)
            outputDebugString('[CMD] '.. playerName ..' ejecutó el comando /'.. commandName ..' desde ' .. theResource)
        end
    else
        cancelEvent()
    end
end
addEventHandler('onPlayerCommand', root, onCmd)

function quitPlayer()
    spam[source] = nil
end
addEventHandler("onPlayerQuit", root, quitPlayer)
