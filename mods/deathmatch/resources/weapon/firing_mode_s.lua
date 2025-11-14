--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

function updateFireMode(mode)
    if (tonumber(mode) and (tonumber(mode) >= 0 and tonumber(mode) <= 1)) then
        -- Establecer el modo de disparo del arma
        exports.anticheat:setEld(client, "firemode", mode, 'one')
        
        -- Reproducir sonido del modo de disparo
        triggerEvent('global:playSound3D', client, ':weapon/sounds/firingmode.mp3', false, 20, 100, false, false)
        
        -- Aplicar animación si el jugador no está agachado ni en un vehículo
        if not (isPedDucked(client)) and not isPedInVehicle(client) then
            exports.global:applyAnimation(client, "BUDDY", "buddy_reload", 1000, false, true, true)
        end
        
        -- Ejecutar comando para mostrar el cambio de modo de disparo en el chat
        executeCommandHandler('ame', client, "cambia el modo de disparo a "..(mode == 0 and 'automático' or 'semi-automático')..".")
    end
end

-- Registrar el evento "firemode" y asociarlo con la función updateFireMode
addEvent("firemode", true)
addEventHandler("firemode", root, updateFireMode)
