local driver = false
local shooting = false
local helpText,helpAnimation
lastSlot = 0
settings = {}


--This function simply sets up the driveby upon vehicle entry
local function setupDriveby( player, seat )
	--If his seat is 0, store the fact that he's a driver
	if seat == 0 then 
		driver = true
	else
		driver = false
	end
	--By default, we set the player's equiped weapon to nothing.
	setPedWeaponSlot( localPlayer, 0 )
	if settings.autoEquip then
		toggleDriveby()
	end
end
addEventHandler( "onClientPlayerVehicleEnter", localPlayer, setupDriveby )
-- Informa al servidor que el script del cliente ha sido descargado y iniciado
addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()),
    function()
        bindKey("mouse2", "down", "Alternar Driveby", "")
        bindKey("e", "down", "Arma de driveby siguiente", "1")
        bindKey("q", "down", "Arma de driveby anterior", "-1")
        toggleControl("vehicle_next_weapon", false)
        toggleControl("vehicle_previous_weapon", false)
        triggerServerEvent("driveby_clientScriptLoaded", localPlayer)
        helpText = dxText:create("", 0.5, 0.85)
        helpText:scale(1)
        helpText:type("stroke", 1)
    end
)

addEventHandler("onClientResourceStop", getResourceRootElement(getThisResource()),
    function()
        toggleControl("vehicle_next_weapon", true)
        toggleControl("vehicle_previous_weapon", true)
    end
)

-- Obtiene los detalles de configuración del servidor y actúa según ellos
addEvent("doSendDriveBySettings", true)
addEventHandler("doSendDriveBySettings", localPlayer,
    function(newSettings)
        settings = newSettings
        -- Cambiamos los vehículos bloqueados a una tabla indexada que es más fácil de verificar
        local newTable = {}
        for key, vehicleID in ipairs(settings.blockedVehicles) do
            newTable[vehicleID] = true
        end
        settings.blockedVehicles = newTable
    end
)

-- Esta función maneja la clave para alternar el driveby
function toggleDriveby()
    -- Cursor, sí no
    if isCursorShowing() then return end
    -- Si no está en un vehículo, no se moleste
    if not isPedInVehicle(localPlayer) then return end
    -- Si es un vehículo bloqueado, no se permite
    local vehicleID = getElementModel(getPedOccupiedVehicle(localPlayer))
    if (getVehicleType(getPedOccupiedVehicle(localPlayer)) == "Automobile" and getElementData(getPedOccupiedVehicle(localPlayer), "vehicle:windowstat") == 0) or getVehicleType(getPedOccupiedVehicle(localPlayer)) == "BMX" then
    else
        if settings.blockedVehicles[vehicleID] then return end
        -- ¿Tiene un arma equipada?
        local equippedWeapon = getPedWeaponSlot(localPlayer)
        if equippedWeapon == 0 then
            -- Decidir si es conductor o pasajero
            if (driver) then
                weaponsTable = settings.driver
            else
                weaponsTable = settings.passenger
            end
            -- Necesitamos obtener el arma switchTo encontrando cualquier ID válida
            local switchTo
            local switchToWeapon
            local lastSlotAmmo = getPedTotalAmmo(localPlayer, lastSlot)
            if not lastSlotAmmo or lastSlotAmmo == 0 or getSlotFromWeapon(getPedWeapon(localPlayer, lastSlot)) == 0 then
                for key, weaponID in ipairs(weaponsTable) do
                    local slot = getSlotFromWeapon(weaponID)
                    local weapon = getPedWeapon(localPlayer, slot)
                    if weapon == 1 then weapon = 0 end -- Si es un nudillo, configúralo como un puño para evitar confusión

                    -- Si el arma que tiene el jugador es válida
                    if weapon == weaponID then
                        local totalAmmoPerWeapon = getPedTotalAmmo(localPlayer, slot) - 1
                        if totalAmmoPerWeapon > 0 then
                            -- Si no se definió slot switchTo, o el slot era 4 (el slot SMG tiene prioridad)
                            if not switchTo or slot == 4 then
                                switchTo = slot
                                switchToWeapon = weaponID
                            end
                        end
                    end
                end
            else
                local lastSlotWeapon = getPedWeapon(localPlayer, lastSlot)
                for key, weaponID in ipairs(weaponsTable) do -- Si nuestro último arma usada es un arma válida
                    if weaponID == lastSlotWeapon then
                        switchTo = lastSlot
                        switchToWeapon = lastSlotWeapon
                        break
                    end
                end
            end
            -- Si no se encontró un arma válida, no configure nada.
            if not switchTo then return end
            setPedDoingGangDriveby(localPlayer, true)
            setPedWeaponSlot(localPlayer, switchTo)
            -- Configura nuestro limitador de driveby
            limitDrivebySpeed(switchToWeapon)
            -- Desactivar las teclas de mirar a la izquierda/derecha, parecen convertirse en acelerar/frenar (heredado de la versión de PS2)
            toggleControl("vehicle_look_left", false)
            toggleControl("vehicle_look_right", false)
            toggleControl("vehicle_secondary_fire", false)
            toggleTurningKeys(vehicleID, false)
            addEventHandler("onClientPlayerVehicleExit", localPlayer, removeKeyToggles)
            local prevw, nextw = next(getBoundKeys("Previous driveby weapon")), next(getBoundKeys("Next driveby weapon"))
            if prevw and nextw then
                if animation then Animation:remove() end
                helpText:text("Presiona '"..prevw.."' o '"..nextw.."' para cambiar de arma")
                fadeInHelp()
                setTimer(fadeOutHelp, 10000, 1)
            end
        else
            -- Si es así, quítala
            setPedDoingGangDriveby(localPlayer, false)
            setPedWeaponSlot(localPlayer, 0)
            limitDrivebySpeed(switchToWeapon)
            toggleControl("vehicle_look_left", true)
            toggleControl("vehicle_look_right", true)
            toggleControl("vehicle_secondary_fire", true)
            toggleTurningKeys(vehicleID, true)
            fadeOutHelp()
            removeEventHandler("onClientPlayerVehicleExit", localPlayer, removeKeyToggles)
        end
    end
end
addCommandHandler("Toggle Driveby", toggleDriveby)

function removeKeyToggles(vehicle)
    toggleControl("vehicle_look_left", true)
    toggleControl("vehicle_look_right", true)
    toggleControl("vehicle_secondary_fire", true)
    toggleTurningKeys(getElementModel(vehicle), true)
    fadeOutHelp()
    removeEventHandler("onClientPlayerVehicleExit", localPlayer, removeKeyToggles)
end

-- Esta función maneja la tecla para cambiar de arma en driveby
function switchDrivebyWeapon(key, progress)
    progress = tonumber(progress)
    if not progress then return end
    -- Si el botón de disparo está siendo presionado, no cambie
    if shooting then return end
    -- Si no está en un vehículo, no se moleste
    if not isPedInVehicle(localPlayer) then return end
    -- Si no está en modo driveby, tampoco se moleste
    local currentWeapon = getPedWeapon(localPlayer)
    if currentWeapon == 1 then currentWeapon = 0 end -- Si es un nudillo, configúralo como un puño para evitar confusión
    local currentSlot = getPedWeaponSlot(localPlayer)
    if currentSlot == 0 then return end
    if (driver) then
        weaponsTable = settings.driver
    else
        weaponsTable = settings.passenger
    end
    -- Compila una lista de armas del jugador
    local switchTo
    for key, weaponID in ipairs(weaponsTable) do
        if weaponID == currentWeapon then
            local i = key + progress
            -- Seguimos recorriendo la tabla hasta volver a nuestra clave original
            while i ~= key do
                nextWeapon = weaponsTable[i]
                if nextWeapon then
                    local slot = getSlotFromWeapon(nextWeapon)
                    local weapon = getPedWeapon(localPlayer, slot)
                    local totalAmmoPerWeapon = getPedTotalAmmo(localPlayer, slot) - 1
                    if (weapon == nextWeapon) then
                        if totalAmmoPerWeapon > 0 then
                            switchToWeapon = weapon
                            switchTo = slot
                            break
                        end
                    end
                end
                -- Regresamos al principio si no quedan armas válidas en la tabla
                if not weaponsTable[i + progress] then
                    if progress < 0 then
                        i = #weaponsTable
                    else
                        i = 1
                    end
                else
                    i = i + progress
                end
            end
            break
        end
    end
    -- Si no se encontró un arma válida, no configure nada.
    if not switchTo then return end
    lastSlot = switchTo
    setPedWeaponSlot(localPlayer, switchTo)
    limitDrivebySpeed(switchToWeapon)
end
addCommandHandler("Next driveby weapon", switchDrivebyWeapon)
addCommandHandler("Previous driveby weapon", switchDrivebyWeapon)

-- Aquí está el código que limita la velocidad de disparo (para que las armas lentas no disparen ridículamente rápido)
local limiterTimer
function limitDrivebySpeed(weaponID)
    local speed = settings.shotdelay[tostring(weaponID)]
    if not speed then
        if not isControlEnabled("vehicle_fire") then
            toggleControl("vehicle_fire", true)
        end
        removeEventHandler("onClientPlayerVehicleExit", localPlayer, unbindFire)
        removeEventHandler("onClientPlayerWasted", localPlayer, unbindFire)
        unbindKey("vehicle_fire", "both", limitedKeyPress)
    else
        if isControlEnabled("vehicle_fire") then
            toggleControl("vehicle_fire", false)
            addEventHandler("onClientPlayerVehicleExit", localPlayer, unbindFire)
            addEventHandler("onClientPlayerWasted", localPlayer, unbindFire)
            bindKey("vehicle_fire", "both", limitedKeyPress, speed)
        end
    end
end

function unbindFire()
    unbindKey("vehicle_fire", "both", limitedKeyPress)
    if not isControlEnabled("vehicle_fire") then
        toggleControl("vehicle_fire", true)
    end
    removeEventHandler("onClientPlayerVehicleExit", localPlayer, unbindFire)
    removeEventHandler("onClientPlayerWasted", localPlayer, unbindFire)
end

local block
function limitedKeyPress(key, keyState, speed)
    if keyState == "down" then
        if block == true then return end
        shooting = true
        pressKey("vehicle_fire")
        block = true
        setTimer(function() block = false end, speed, 1)
        limiterTimer = setTimer(pressKey, speed, 0, "vehicle_fire")
    else
        shooting = false
        for k, timer in ipairs(getTimers()) do
            if timer == limiterTimer then
                killTimer(limiterTimer)
            end
        end
    end
end

function pressKey(controlName)
    setPedControlState(localPlayer, controlName, true)
    setTimer(setPedControlState, 150, 1, localPlayer, controlName, false)
end

--- Alternancia izquierda/derecha
local bikes = { [581]=true, [509]=true, [481]=true, [462]=true, [521]=true, [463]=true,
    [510]=true, [522]=true, [461]=true, [448]=true, [468]=true, [586]=true }
function toggleTurningKeys(vehicleID, state)
    if bikes[vehicleID] then
        if not settings.steerBikes then
            toggleControl("vehicle_left", state)
            toggleControl("vehicle_right", state)
        end
    else
        if not settings.steerCars then
            toggleControl("vehicle_left", state)
            toggleControl("vehicle_right", state)
        end
    end
end

function fadeInHelp()
    if helpAnimation then helpAnimation:remove() end
    local _, _, _, a = helpText:color()
    if a == 255 then return end
    helpAnimation = Animation.createAndPlay(helpText, Animation.presets.dxTextFadeIn(300))
    setTimer(function() helpText:color(255, 255, 255, 255) end, 300, 1)
end

function fadeOutHelp()
    if helpAnimation then helpAnimation:remove() end
    local _, _, _, a = helpText:color()
    if a == 0 then return end
    helpAnimation = Animation.createAndPlay(helpText, Animation.presets.dxTextFadeOut(300))
    setTimer(function() helpText:color(255, 255, 255, 0) end, 300, 1)
end
