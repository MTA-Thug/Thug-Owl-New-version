-- Main Mechanic window
wMechanic, bMechanicOne, bMechanicOne, bMechanicThree, bMechanicFour, bMechanicFive, bMechanicSix, bMechanicEight, bMechanicNine, bMechanicClose = nil

-- Tyre change window
wTyre, bTyreOne, bTyreTwo, bTyreThree, bTyreFour, bTyreClose = nil

-- Paintjob window
wPaintjob, bPaintjob1, bPaintjob2, bPaintjob3, bPaintjob4, bPaintjobClose = nil

-- Upgrade window
wUpgrades, gUpgrades, bUpgradesClose = nil
currencyCharacter = "$"

currentVehicle = nil
vehicleWithPaintjob = { [534] = true, [535] = true, [558] = true, [559] = true, [560] = true, [561] = true, [562] = true, [565] = true, [483] = true }

function displayMechanicJob()
    outputChatBox("#FF9933Usa el menú de #FF0000clic derecho#FF9933 para ver los servicios que puedes ofrecer.", 255, 194, 15, true)
end

local noTyres = { Boat = true, Helicopter = true, Plane = true, Train = true }
local noUpgrades = { Boat = true, Helicopter = true, Plane = true, Train = true, BMX = true }

function mechanicWindow(vehicle)
    local job = getElementData(localPlayer, "job")
    --local playerDimension = getElementDimension(localPlayer)
 --   local faction = getElementData(localPlayer, "faction")
   -- if (job==5) or exports.integration:isPlayerTrialAdmin(localPlayer, true) then
       -- local theTeam = getPlayerTeam(localPlayer)
       -- local factionType = tonumber(getElementData(theTeam, "type"))
		local theTeam = getPlayerTeam(localPlayer)
		local factionType = getElementData(theTeam, "type")
		
        if exports.factions:isInFactionType(localPlayer, 7) then
        if not vehicle then
            outputChatBox("Debes seleccionar un vehículo.", 255, 0, 0)
        else
            currentVehicle = vehicle
            -- Variables de la ventana
            local Width = 200
            local Height = 450
            local screenwidth, screenheight = guiGetScreenSize()
            local X = (screenwidth - Width)/2
            local Y = (screenheight - Height)/2

            if not (wMechanic) then
                -- Crear la ventana
                wMechanic = guiCreateWindow(X, Y, Width, Height, "Opciones del Mecánico", false )

                local y = 0.05
                -- Trabajo de carrocería
                --bMechanicOne = guiCreateButton( 0.05, y, 0.9, 0.1, "Reparación de Carrocería - "..currencyCharacter.."50", true, wMechanic )
                --addEventHandler( "onClientGUIClick", bMechanicOne, bodyworkTrigger, false)
                --y = y + 0.1

                if not isPedInVehicle( localPlayer ) and getPedSimplestTask(localPlayer) ~= "TASK_SIMPLE_CAR_DRIVE" then
                    -- Servicio
                    if getElementHealth(vehicle) > 500 then
                        bMechanicTwo = guiCreateButton( 0.05, y, 0.9, 0.1, "Reparar - "..currencyCharacter.."40", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicTwo, serviceTrigger, false)
                        y = y + 0.1
                    else
                        bMechanicTwo = guiCreateButton( 0.05, y, 0.9, 0.1, "Reparar motor - "..currencyCharacter.."40", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicTwo, serviceTrigger, false)
                        y = y + 0.1
                    end

                    -- Cambio de neumáticos
                    if not noTyres[getVehicleType(vehicle)] then
                        bMechanicThree = guiCreateButton( 0.05, y, 0.9, 0.1, "Cambio de Neumáticos - "..currencyCharacter.."10", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicThree, tyreWindow, false)
                        y = y + 0.1
                    end

                    -- Recolorar
                    if ( tonumber( getElementData(vehicle, "job") or 0 ) == 0 and ( getElementData(vehicle, "faction") == -1 or faction[getElementData(vehicle, "faction")] ) ) then
                        bMechanicFour = guiCreateButton( 0.05, y, 0.9, 0.1, "Repintar Vehículo - "..currencyCharacter.."30", true, wMechanic )

                        addEventHandler( "onClientGUIClick", bMechanicFour, paintWindow, false)
                        y = y + 0.1
                    end

                    -- Pintura
                    if vehicleWithPaintjob[getElementModel(vehicle)] then
                        bMechanicSix = guiCreateButton( 0.05, y, 0.9, 0.1, "Pintura - "..currencyCharacter.."400", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicSix, paintjobWindow, false)
                        y = y + 0.1
                    end

                    -- Reemplazar luces
                    --if vehicleWithPaintjob[getElementModel(vehicle)] then
                        bMechanicNine = guiCreateButton( 0.05, y, 0.9, 0.1, "Reemplazar Luces - "..currencyCharacter.."30", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicNine, replaceLightsWindow, false)
                        y = y + 0.1
                    --end

                    -- eliminar NOS para BTR
                    if getVehicleUpgradeOnSlot(vehicle, 8) ~= 0 then
                        bMechanicSeven = guiCreateButton( 0.05, y, 0.9, 0.1, "Eliminar NOS", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicSeven, removeNosFromVehicle, false)
                        y = y + 0.1
                    end
                    
                    if exports["vehicle"]:hasVehiclePlates(vehicle) then
                        if getElementData(vehicle, "show_plate") == 1 then
                            bMechanicPlate = guiCreateButton( 0.05, y, 0.9, 0.1, "Quitar Placa", true, wMechanic )
                            addEventHandler( "onClientGUIClick", bMechanicPlate, function()
                                triggerServerEvent("toggleVehiclePlateStateEvent", localPlayer, localPlayer, vehicle)
                                closeMechanicWindow()
                            end, false)
                        else
                            bMechanicPlate = guiCreateButton( 0.05, y, 0.9, 0.1, "Colocar Placa", true, wMechanic )
                            addEventHandler( "onClientGUIClick", bMechanicPlate, function()
                                if exports["item-system"]:hasItem(localPlayer, 335, getElementData(vehicle, "plate")) then
                                    triggerServerEvent("toggleVehiclePlateStateEvent", localPlayer, localPlayer, vehicle)
                                    closeMechanicWindow()
                                else
                                    exports.hud:sendBottomNotification(localPlayer, "Mecánico", "No tienes la placa correcta para este vehículo.")
                                    return
                                end
                            end, false)
                        end
                        
                        y = y + 0.1
                    end
                    
                    if getElementData(vehicle, "show_vin") == 1 then
                        bMechanicVIN = guiCreateButton( 0.05, y, 0.9, 0.1, "Eliminar VIN", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicVIN, function()
                            triggerServerEvent("toggleVehicleVINStateEvent", localPlayer, localPlayer, vehicle)
                            closeMechanicWindow()
                        end, false)
                    else
                        bMechanicVIN = guiCreateButton( 0.05, y, 0.9, 0.1, "Colocar VIN", true, wMechanic )
                        addEventHandler( "onClientGUIClick", bMechanicVIN, function()
                            if exports["item-system"]:hasItem(localPlayer, 334, getElementData(vehicle, "dbid")) then
                                triggerServerEvent("toggleVehicleVINStateEvent", localPlayer, localPlayer, vehicle)
                                closeMechanicWindow()
                            else
                                exports.hud:sendBottomNotification(localPlayer, "Mecánico", "No tienes la etiqueta VIN correcta para este vehículo.")
                                return
                            end
                        end, false)
                    end
                    y = y + 0.1
                end

                -- Añadir/Eliminar Tintado
                bMechanicEight = guiCreateButton( 0.05, y, 0.9, 0.1, "Ajustar Tintado", true, wMechanic )
                y = y + 0.1
                guiSetEnabled(bMechanicEight, false)

                if getPedOccupiedVehicle(localPlayer) == currentVehicle then
                    if not getElementData(vehicle, "tinted") then
                        guiSetText(bMechanicEight, "Instalar tintado")
                        guiSetEnabled(bMechanicEight, true)
                        addEventHandler( "onClientGUIClick", bMechanicEight, addTintWindow, false)
                    else
                        guiSetText(bMechanicEight, "Desinstalar tintado")
                        guiSetEnabled(bMechanicEight, true)
                        addEventHandler( "onClientGUIClick", bMechanicEight, removeTintWindow, false)
                    end
                end

                -- Cerrar
                bMechanicClose = guiCreateButton( 0.05, 0.85, 0.9, 0.1, "Cerrar", true, wMechanic )
                addEventHandler( "onClientGUIClick", bMechanicClose, closeMechanicWindow, false )

                showCursor(true)
            end
        end
    end
end
addEvent("openMechanicFixWindow")
addEventHandler("openMechanicFixWindow", root, mechanicWindow)


function removeNosFromVehicle()
	triggerServerEvent( "removeNOS", localPlayer, currentVehicle )
	closeMechanicWindow()
end

function addTintWindow()
	triggerServerEvent("setvehtint", root, localPlayer, "setvehtint", "*", "1")
	closeMechanicWindow()
end

function removeTintWindow()
	triggerServerEvent("setvehtint", root, localPlayer, "setvehtint", "*", "0")
	closeMechanicWindow()
end

function tyreWindow()
    -- Variables de la ventana
    local Width = getVehicleType(currentVehicle) == "Bike" and 100 or 200
    local Height = 300
    local screenwidth, screenheight = guiGetScreenSize()
    local X = (screenwidth - Width)/2
    local Y = (screenheight - Height)/2

    if not (wTyre) then
        -- Crear la ventana
        wTyre = guiCreateWindow(X+100, Y, Width, Height, "Selecciona el que quieres cambiar.", false )

        if getVehicleType(currentVehicle) ~= "Bike" then
            -- Delantero izquierdo
            bTyreOne = guiCreateButton( 0.05, 0.1, 0.45, 0.35, "Delantero\n izquierdo", true, wTyre )
            addEventHandler( "onClientGUIClick", bTyreOne, function(button, state)
                if(button == "left" and state == "up") then

                    triggerServerEvent( "tyreChange", localPlayer, currentVehicle, 1)
                    closeMechanicWindow()

                end
            end, false)

            -- Trasero izquierdo
            bTyreTwo = guiCreateButton( 0.05, 0.5, 0.45, 0.35, "Trasero\n izquierdo", true, wTyre )
            addEventHandler( "onClientGUIClick", bTyreTwo, function(button, state)
                if(button == "left" and state == "up") then

                    triggerServerEvent( "tyreChange", localPlayer, currentVehicle, 2)
                    closeMechanicWindow()

                end
            end, false)

            -- Delantero derecho
            bTyreThree = guiCreateButton( 0.5, 0.1, 0.45, 0.35, "Delantero\n derecho", true, wTyre )
            addEventHandler( "onClientGUIClick", bTyreThree, function(button, state)
                if(button == "left" and state == "up") then

                    triggerServerEvent( "tyreChange", localPlayer, currentVehicle, 3)
                    closeMechanicWindow()

                end
            end, false)

            -- Trasero derecho
            bTyreFour = guiCreateButton( 0.5, 0.5, 0.45, 0.35, "Trasero\n derecho", true, wTyre )
            addEventHandler( "onClientGUIClick", bTyreFour, function(button, state)
                if(button == "left" and state == "up") then

                    triggerServerEvent( "tyreChange", localPlayer, currentVehicle, 4)
                    closeMechanicWindow()

                end
            end, false)
        else
            -- Delantero
            bTyreOne = guiCreateButton( 0.05, 0.1, 0.9, 0.35, "Delantero", true, wTyre )
            addEventHandler( "onClientGUIClick", bTyreOne, function(button, state)
                if(button == "left" and state == "up") then

                    triggerServerEvent( "tyreChange", localPlayer, currentVehicle, 1)
                    closeMechanicWindow()

                end
            end, false)

            -- Trasero
            bTyreThree = guiCreateButton( 0.05, 0.5, 0.9, 0.35, "Trasero", true, wTyre )
            addEventHandler( "onClientGUIClick", bTyreThree, function(button, state)
                if(button == "left" and state == "up") then

                    triggerServerEvent( "tyreChange", localPlayer, currentVehicle, 2)
                    closeMechanicWindow()

                end
            end, false)
        end

        -- Cerrar
        bTyreClose = guiCreateButton( 0.05, 0.9, 0.9, 0.1, "Cerrar", true, wTyre )
        addEventHandler( "onClientGUIClick", bTyreClose,  function(button, state)
            if(button == "left" and state == "up") then

                destroyElement(bTyreOne)
                if bTyreTwo then
                    destroyElement(bTyreTwo)
                end
                destroyElement(bTyreThree)
                if bTyreFour then
                    destroyElement(bTyreFour)
                end
                destroyElement(bTyreClose)
                destroyElement(wTyre)
                wTyre, bTyreOne, bTyreTwo, bTyreThree, bTyreFour, bTyreClose = nil

            end
        end, false)
    end
end

-- Ventana de pintura
wPaint, iColour1, iColour2, iColour3, iColour4, colourChart, bPaintSubmit, bPaintClose, currentColor = nil
r1, g1, b1, r2, g2, b2, r3, g3, b3, r4, g4, b4 = nil
local savedPaintColors = {}
function paintColor(colorIndex)
    if exports.colorblender:isPickerOpened("paintjob") then
        outputChatBox("Todavía estás editando otro color, tonto.", 255, 0 ,0)
        return
    end
    local r, g, b = 0, 0, 0
    r1, g1, b1, r2, g2, b2, r3, g3, b3, r4, g4, b4 = getVehicleColor(currentVehicle, true)
    if colorIndex == 1 then
        r = r1
        g = g1
        b = b1
    elseif colorIndex == 2 then
        r = r2
        g = g2
        b = b2
    elseif colorIndex == 3 then
        r = r3
        g = g3
        b = b3
    elseif colorIndex == 4 then
        r = r4
        g = g4
        b = b4
    end
    currentColor = colorIndex
    exports.colorblender:openPicker("paintjob", string.format("#%02X%02X%02X", r, g, b), "Elige un color para tu vehículo:")
end


addEventHandler("onColorPickerChange", root,
 function(element, hex, r, g, b)
	if element == "paintjob" and currentColor then
		-- Its for us!
		local r1, g1, b1, r2, g2, b2, r3, g3, b3, r4, g4, b4 = getVehicleColor( currentVehicle, true)
		if currentColor == 1 then
			r1 = r
			g1 = g
			b1 = b
		elseif currentColor == 2 then
			r2 = r
			g2 = g
			b2 = b
		elseif currentColor == 3 then
			r3 = r
			g3 = g
			b3 = b
		elseif currentColor == 4 then
			r4 = r
			g4 = g
			b4 = b
		end

		triggerServerEvent( "colorPreview", localPlayer, currentVehicle, {r1, g1, b1}, {r2, g2, b2}, {r3, g3, b3}, {r4, g4, b4})
	elseif element == "headlights" then
		triggerServerEvent( "headlightPreview", localPlayer, currentVehicle, r, g, b)
	end
end)

--

addEventHandler("onColorPickerOK", root,
	function(id, hex, r, g, b)
		if id == 'paintjob' and currentColor then
			savedPaintColors[currentColor] = {r, g, b}
			triggerServerEvent( "colorPreview", localPlayer, currentVehicle, unpack(savedPaintColors))
		elseif id == 'headlights' then
			triggerServerEvent( "headlightEndPreview", localPlayer, currentVehicle)
			triggerServerEvent( "editVehicleHeadlights", localPlayer, currentVehicle, r, g, b)
		end
	end)

--

addEventHandler("onColorPickerCancel", root,
	function(id, hex, r, g, b)
		if id == 'paintjob' then
			triggerServerEvent( "colorPreview", localPlayer, currentVehicle, unpack(savedPaintColors))
		elseif id == 'headlights' then
			triggerServerEvent( "headlightEndPreview", localPlayer, currentVehicle)
		end
	end)

--

function paintWindow()

    local windowWidth = 400
    local windowHeight = 300
    local screenWidth, screenHeight = guiGetScreenSize()
    local windowX = (screenWidth - windowWidth)/2
    local windowY = (screenHeight - windowHeight)/2

    local r1, g1, b1, r2, g2, b2, r3, g3, b3, r4, g4, b4 = getVehicleColor(currentVehicle, true)
    savedPaintColors = { { r1, g1, b1 }, { r2, g2, b2 }, { r3, g3, b3 }, { r4, g4, b4 } }

    if not (wPaint) then
        wPaint = guiCreateWindow(windowX, windowY, windowWidth, windowHeight, "Pintura del Vehículo", false )
        bPaintColor1 = guiCreateButton( 0.05, 0.1, 0.45, 0.2, "Establecer color 1", true, wPaint )
        addEventHandler( "onClientGUIClick", bPaintColor1, function(button, state)
            if(button == "left" and state == "up") then
                paintColor( 1 )
            end
        end, false)
        bPaintColor2 = guiCreateButton( 0.55, 0.1, 0.45, 0.2, "Establecer color 2", true, wPaint )
        addEventHandler( "onClientGUIClick", bPaintColor2, function(button, state)
            if(button == "left" and state == "up") then
                paintColor( 2 )
            end
        end, false)
        bPaintColor3 = guiCreateButton( 0.05, 0.4, 0.45, 0.2, "Establecer color 3", true, wPaint )
        addEventHandler( "onClientGUIClick", bPaintColor3, function(button, state)
            if(button == "left" and state == "up") then
                paintColor( 3 )
            end
        end, false)
        bPaintColor4 = guiCreateButton( 0.55, 0.4, 0.45, 0.2, "Establecer color 4", true, wPaint )
        addEventHandler( "onClientGUIClick", bPaintColor4, function(button, state)
            if(button == "left" and state == "up") then
                paintColor( 4 )
            end
        end, false)

        bPaintSubmit = guiCreateButton( 0.05, 0.75, 0.90, 0.1, "Guardar", true, wPaint )
        addEventHandler( "onClientGUIClick", bPaintSubmit, function(button, state)
            if(button == "left" and state == "up") then
                local r1, g1, b1, r2, g2, b2, r3, g3, b3, r4, g4, b4 = getVehicleColor(currentVehicle, true)
                triggerServerEvent( "colorEndPreview", localPlayer, currentVehicle)
                triggerServerEvent( "repaintVehicle", localPlayer, currentVehicle, {r1, g1, b1}, {r2, g2, b2}, {r3, g3, b3}, {r4, g4, b4})

                exports.colorblender:closePicker("paintjob")
                closeMechanicWindow()
            end
        end, false)

        bPaintClose = guiCreateButton( 0.05, 0.85, 0.90, 0.1, "Cerrar", true, wPaint )
        addEventHandler( "onClientGUIClick", bPaintClose, function(button, state)
            if(button == "left" and state == "up") then
                destroyElement(wPaint)
                wPaint = nil
                triggerServerEvent( "colorEndPreview", localPlayer, currentVehicle)
                exports.colorblender:closePicker("paintjob")
                guiSetInputEnabled(false)
            end
        end, false)
    end
end

function replaceLightsWindow()
    if exports.colorblender:isPickerOpened("paintjob") then
        outputChatBox("Todavía estás editando otro color, tonto.", 255, 0 ,0)
        return
    end

    local r, g, b = getVehicleHeadLightColor(currentVehicle)
    exports.colorblender:openPicker("headlights", string.format("#%02X%02X%02X", r, g, b), "Elige un color para las luces:")
end

function paintjobWindow()
    -- Variables de la ventana
    local Width = 200
    local Height = 300
    local screenwidth, screenheight = guiGetScreenSize()
    local X = (screenwidth - Width)/2
    local Y = (screenheight - Height)/2

    if not (wPaintjob) then
        oldPaintjob = getVehiclePaintjob(currentVehicle)
        oldColors = { getVehicleColor(currentVehicle) }

        -- Crear la ventana
        wPaintjob = guiCreateWindow(X+100, Y, Width, Height, "Selecciona un nuevo diseño de pintura.", false )

        -- Diseño de pintura 1
        bPaintjob1 = guiCreateButton( 0.05, 0.1, 0.9, 0.17, "Diseño 1", true, wPaintjob )
        addEventHandler( "onClientGUIClick", bPaintjob1, function(button, state)
            if(button == "left" and state == "up") then

                triggerServerEvent( "paintjobChange", localPlayer, currentVehicle, 0)
                closeMechanicWindow()

            end
        end, false)
        addEventHandler( "onClientMouseEnter", bPaintjob1, function()
            if source == bPaintjob1 then
                triggerServerEvent( "paintjobPreview", localPlayer, currentVehicle, 0)
            end
        end)

        -- Diseño de pintura 2
        bPaintjob2 = guiCreateButton( 0.05, 0.3, 0.9, 0.17, "Diseño 2", true, wPaintjob )
        addEventHandler( "onClientGUIClick", bPaintjob2, function(button, state)
            if(button == "left" and state == "up") then

                triggerServerEvent( "paintjobChange", localPlayer, currentVehicle, 1)
                closeMechanicWindow()

            end
        end, false)
        addEventHandler( "onClientMouseEnter", bPaintjob2, function()
            if source == bPaintjob2 then
                triggerServerEvent( "paintjobPreview", localPlayer, currentVehicle, 1)
            end
        end)

        -- Diseño de pintura 3
        bPaintjob3 = guiCreateButton( 0.05, 0.5, 0.9, 0.17, "Diseño 3", true, wPaintjob )
        addEventHandler( "onClientGUIClick", bPaintjob3, function(button, state)
            if(button == "left" and state == "up") then

                triggerServerEvent( "paintjobChange", localPlayer, currentVehicle, 2)
                closeMechanicWindow()

            end
        end, false)
        addEventHandler( "onClientMouseEnter", bPaintjob3, function()
            if source == bPaintjob3 then
                triggerServerEvent( "paintjobPreview", localPlayer, currentVehicle, 2)
            end
        end)

        -- Diseño de pintura 4
        bPaintjob4 = guiCreateButton( 0.05, 0.7, 0.9, 0.17, "Diseño 4", true, wPaintjob )
        addEventHandler( "onClientGUIClick", bPaintjob4, function(button, state)
            if(button == "left" and state == "up") then

                triggerServerEvent( "paintjobChange", localPlayer, currentVehicle, 3)
                closeMechanicWindow()

            end
        end, false)
        addEventHandler( "onClientMouseEnter", bPaintjob4, function()
            if source == bPaintjob4 then
                triggerServerEvent( "paintjobPreview", localPlayer, currentVehicle, 3)
            end
        end)

        function restorePaintjob()
            triggerServerEvent( "paintjobEndPreview", localPlayer, currentVehicle)
        end

        addEventHandler( "onClientMouseLeave", bPaintjob1, restorePaintjob)
        addEventHandler( "onClientMouseLeave", bPaintjob2, restorePaintjob)
        addEventHandler( "onClientMouseLeave", bPaintjob3, restorePaintjob)
        addEventHandler( "onClientMouseLeave", bPaintjob4, restorePaintjob)

        -- Cerrar
        bPaintjobClose = guiCreateButton( 0.05, 0.9, 0.9, 0.1, "Cerrar", true, wPaintjob )
        addEventHandler( "onClientGUIClick", bPaintjobClose, function(button, state)
            if(button == "left" and state == "up") then

                destroyElement(bPaintjob1)
                destroyElement(bPaintjob2)
                destroyElement(bPaintjob3)
                destroyElement(bPaintjob4)
                destroyElement(bPaintjobClose)
                destroyElement(wPaintjob)
                wPaintjob, bPaintjob1, bPaintjob2, bPaintjob3, bPaintjob4, bPaintjobClose = nil
                triggerServerEvent( "paintjobEndPreview", localPlayer, currentVehicle)

            end
        end, false)
    end
end


function serviceTrigger()
	triggerServerEvent( "serviceVehicle", localPlayer, currentVehicle )
	closeMechanicWindow()
end

function bodyworkTrigger()
	triggerServerEvent( "repairBody", localPlayer, currentVehicle )
	closeMechanicWindow()
end

function closeMechanicWindow()
	if exports.colorblender:closePicker("headlights") then
		triggerServerEvent( "headlightEndPreview", localPlayer, currentVehicle)
	end

	if(wTyre)then
		destroyElement(bTyreOne)
		if bTyreTwo then
			destroyElement(bTyreTwo)
		end
		destroyElement(bTyreThree)
		if bTyreFour then
			destroyElement(bTyreFour)
		end
		destroyElement(bTyreClose)
		destroyElement(wTyre)
		wTyre, bTyreOne, bTyreTwo, bTyreThree, bTyreFour, bTyreClose = nil
	end

	if(wPaint)then
		if isElement(iColour1) then
			destroyElement(iColour1)
		end
		if isElement(iColour2) then
			destroyElement(iColour2)
		end
		if isElement(iColour3) then
			destroyElement(iColour3)
		end
		if isElement(iColour4) then
			destroyElement(iColour4)
		end
		if isElement(lcol1) then
			destroyElement(lcol1)
		end
		if isElement(lcol2) then
			destroyElement(lcol2)
		end
		if isElement(lcol3) then
			destroyElement(lcol3)
		end
		if isElement(lcol4) then
			destroyElement(lcol4)
		end
		if isElement(colourChart) then
			destroyElement(colourChart)
		end
		if isElement(bPaintClose) then
			destroyElement(bPaintClose)
		end
		destroyElement(wPaint)
		wPaint, iColour1, iColour2, iColour3, iColour4, lcol1, lcol2, lcol3, lcol4, colourChart, bPaintClose = nil
		triggerServerEvent( "colorEndPreview", localPlayer, currentVehicle)
		guiSetInputEnabled(false)
	end

	if wPaintjob then
		destroyElement(bPaintjob1)
		destroyElement(bPaintjob2)
		destroyElement(bPaintjob3)
		destroyElement(bPaintjob4)
		destroyElement(bPaintjobClose)
		destroyElement(wPaintjob)
		wPaintjob, bPaintjob1, bPaintjob2, bPaintjob3, bPaintjob4, bPaintjobClose = nil
		triggerServerEvent( "paintjobEndPreview", localPlayer, currentVehicle)
	end

	if wUpgrades then
		destroyElement(bUpgradesClose)
		destroyElement(gUpgrades)
		destroyElement(wUpgrades)
		wUpgrades, gUpgrades, bUpgradesClose = nil

		if oldUpgradeSlot then
			triggerServerEvent( "upgradeEndPreview", localPlayer, currentVehicle, oldUpgradeSlot)
			oldUpgradeSlot = nil
		end
	end

	if bMechanicOne then
		destroyElement(bMechanicOne)
	end
	if bMechanicTwo then
		destroyElement(bMechanicTwo)
	end
	if bMechanicThree then
		destroyElement(bMechanicThree)
	end
	if bMechanicFour then
		destroyElement(bMechanicFour)
	end
	if bMechanicFive then
		destroyElement(bMechanicFive)
	end
	if bMechanicSix then
		destroyElement(bMechanicSix)
	end
	if bMechanicEight then
		destroyElement(bMechanicEight)
	end
	if bMechanicClose then
		destroyElement(bMechanicClose)
	end
	destroyElement(wMechanic)
	wMechanic, bMechanicOne, bMechanicOne, bMechanicClose, bMechanicThree, bMechanicFour, bMechanicFive, bMechanicSix, bMechanicEight = nil

	currentVehicle = nil
	exports.colorblender:closePicker("paintjob")
	showCursor(false)
	
	if isCursorShowing() then executeCommandHandler("togglecursor") end
end
