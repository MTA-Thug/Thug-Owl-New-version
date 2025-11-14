--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

reloading = false
function doReload()
    local id = getPedWeapon(localPlayer)  -- Obtiene el ID del arma que el jugador está usando
    if isGun(id) and not weapon_ammoless[id] then  -- Verifica si el ID es un arma y si no está en la lista de armas sin munición
        local slot = getPedWeaponSlot(localPlayer)  -- Obtiene el slot del arma que el jugador está usando
        local dbid = using_weapon[slot]  -- Obtiene el ID del arma desde la tabla 'using_weapon' para ese slot
        local has_ammo, loaded_ammo, duty = clientWeaponAndAmmoCheck(localPlayer, dbid, id)  -- Verifica la munición y el estado del arma
        
        if has_ammo or duty then  -- Verifica si el jugador tiene munición o si el arma es de servicio
            if reloading then  -- Verifica si el arma ya está en proceso de recarga
                playSoundFrontEnd(4)  -- Reproduce un sonido de interfaz (sonido de advertencia)
                outputChatBox("Por favor espera...", 255, 0, 0)  -- Muestra un mensaje de advertencia en el chat
            else
                local total_ammo = getPedTotalAmmo(localPlayer, slot) - 1  -- Obtiene la munición total menos uno
                local one_pack = getWeaponProperty(id, "std", "maximum_clip_ammo")  -- Obtiene la capacidad máxima del cargador del arma
                
                if duty then
                    -- La munición no se ha sincronizado con el servidor.
                    local ammo_in_clip = getPedAmmoInClip(localPlayer)  -- Obtiene la munición actual en el cargador
                    if loaded_ammo ~= total_ammo then
                        playSoundFrontEnd(4)  -- Reproduce un sonido de interfaz (sonido de advertencia)
                        outputChatBox("Por favor espera...", 255, 0, 0)  -- Muestra un mensaje de advertencia en el chat
                    elseif total_ammo > one_pack then
                        local ammo_in_clip = getPedAmmoInClip(localPlayer)  -- Vuelve a obtener la munición actual en el cargador
                        if one_pack ~= 0 and ammo_in_clip < one_pack then
                            reloading = true  -- Marca que se está recargando
                            syncAmmo()  -- Sincroniza la munición con el servidor
                            triggerServerEvent('weapon:reload', resourceRoot, dbid, duty)  -- Llama al evento del servidor para recargar el arma
                            toggleAllControls(false)  -- Desactiva todos los controles del jugador
                            toggleControl('backwards', true)  -- Activa el control hacia atrás
                            toggleControl('forwards', true)  -- Activa el control hacia adelante
                            toggleControl('left', true)  -- Activa el control hacia la izquierda
                            toggleControl('right', true)  -- Activa el control hacia la derecha
                        end
                    else
                        playSoundFrontEnd(4)  -- Reproduce un sonido de interfaz (sonido de advertencia)
                        outputChatBox("¡Tu arma de servicio se quedó sin munición!", 255, 0, 0)  -- Muestra un mensaje indicando que el arma de servicio está sin munición
                    end
                else
                    -- La munición no se ha sincronizado con el servidor.
                    if loaded_ammo ~= total_ammo then
                        playSoundFrontEnd(4)  -- Reproduce un sonido de interfaz (sonido de advertencia)
                        outputChatBox("Por favor espera...", 255, 0, 0)  -- Muestra un mensaje de advertencia en el chat
                    elseif one_pack ~= 0 and total_ammo < one_pack then
                        reloading = true  -- Marca que se está recargando
                        syncAmmo()  -- Sincroniza la munición con el servidor
                        triggerServerEvent('weapon:reload', resourceRoot, dbid)  -- Llama al evento del servidor para recargar el arma
                        toggleAllControls(false)  -- Desactiva todos los controles del jugador
                        toggleControl('backwards', true)  -- Activa el control hacia atrás
                        toggleControl('forwards', true)  -- Activa el control hacia adelante
                        toggleControl('left', true)  -- Activa el control hacia la izquierda
                        toggleControl('right', true)  -- Activa el control hacia la derecha
                    end
                end
            end
        else
            playSoundFrontEnd(4)  -- Reproduce un sonido de interfaz (sonido de advertencia)
            outputChatBox("No tienes nada para cargar en esta arma.", 255, 0, 0)  -- Muestra un mensaje indicando que el jugador no tiene munición para cargar en el arma
        end
    end
end


local reload_timer
function callbackReload()
	if reload_timer and isTimer(reload_timer) then killTimer(reload_timer) end
	reload_timer = setTimer(function()
		toggleAllControls(true)
		reloading = false
	end, 4100, 1)
end
addEvent('weapon:reload:callback', true)
addEventHandler('weapon:reload:callback', resourceRoot, callbackReload)

function bindKeys()
	bindKey("r", "down", doReload)
end
addEventHandler("onClientResourceStart", resourceRoot, bindKeys)

addEventHandler('onClientResourceStop', resourceRoot, function ()
	if reloading then
		toggleAllControls(true)
	end
	guiSetInputEnabled(false)
end)


