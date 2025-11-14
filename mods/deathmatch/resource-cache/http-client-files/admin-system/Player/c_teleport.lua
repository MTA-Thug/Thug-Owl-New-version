local gui = {}
local data = {}
local sx, sy = guiGetScreenSize()

function openLocationManager(locationData)
    if locationData and type(locationData) == "table" then
        data = locationData
    end

    terminateLocationManager()
    showCursor(true)

    local w, h = 400, 250

    gui.manager = guiCreateWindow(sx/2-w/2, sy/2-h/2, w, h, "Administrador de Ubicaciones de Teleportación", false)

    gui.grid = guiCreateGridList(10, 23, 380, 172, false, gui.manager)
    gui.colID = guiGridListAddColumn(gui.grid, "ID", 0.1)
    gui.colValue = guiGridListAddColumn(gui.grid, "Valor", 0.2)
    gui.colDesc = guiGridListAddColumn(gui.grid, "Descripción", 0.4)
    gui.colCreator = guiGridListAddColumn(gui.grid, "Creador", 0.2)

    for v, k in pairs(data) do
        gui.row = guiGridListAddRow(gui.grid)
        local a, b = gui.grid, gui.row
        guiGridListSetItemText(a, b, gui.colID, k["id"], false, true)
        guiGridListSetItemText(a, b, gui.colValue, k["location_value"], false, false)
        guiGridListSetItemText(a, b, gui.colDesc, k["location_description"], false, false)
        guiGridListSetItemText(a, b, gui.colCreator, exports.cache:getUsernameFromId(k["location_creator"]) or "Desconocido", false, false)
    end

    gui.addNew = guiCreateButton(10, 205, 71, 35, "Agregar Nuevo", false, gui.manager)
    addEventHandler("onClientGUIClick", gui.addNew, function ()
            openNewLocation()
            exports.global:playSoundSuccess()
    end, false)

    gui.deleteSelected = guiCreateButton(87, 205, 71, 35, "Eliminar", false, gui.manager)
    addEventHandler("onClientGUIClick", gui.deleteSelected, function ()
            local r, c = guiGridListGetSelectedItem(gui.grid)
            if r ~= -1 and c ~= -1 then
                local id = guiGridListGetItemText(gui.grid, r, 1)
                triggerServerEvent("deleteLocation", localPlayer, localPlayer, id)
                exports.global:playSoundCreate()
                terminateLocationManager()
                updateLocations()
            else
                exports.global:playSoundError()
                exports.hud:sendBottomNotification(localPlayer, "Administrador de Ubicaciones", "Por favor, selecciona una ubicación de la lista primero.")
            end
    end, false)

    gui.closeWindow = guiCreateButton(299, 205, 91, 35, "Cerrar", false, gui.manager)
    addEventHandler("onClientGUIClick", gui.closeWindow, function ()
            if source == gui.closeWindow then
                terminateLocationManager()
            end
    end, false)
    
    if canManage(localPlayer) then
        guiSetEnabled(gui.addNew, true)
        guiSetEnabled(gui.deleteSelected, true)
    end
end
addEvent("client:openLocationManager", true)
addEventHandler("client:openLocationManager", root, openLocationManager)

function terminateLocationManager()
    if gui.manager and isElement(gui.manager) then
        destroyElement(gui.manager)
        gui.manager = nil
        showCursor(false)
        terminateNewLocation()
    end
end

function openNewLocation()
    terminateNewLocation()
    terminateLocationManager()
    showCursor(true)
    guiSetInputEnabled(true)

    if canManage(localPlayer) then
        local w, h = 400, 150
        local status = "Tu posición actual será utilizada para este marcador."
        local c1, c2, c3 = 255, 255, 255 -- blanco
        local r = 1
        local failures = 0
        local fool = getElementData(localPlayer, "account:username")

        gui.newLocation = guiCreateWindow(sx/2-w/2, sy/2-h/2, w, h, "Creador de Marcadores de Teleportación", false)

        gui.valueLabel = guiCreateLabel(10, 53, 54, 15, "Valor", false, gui.newLocation)
        gui.valueInput = guiCreateEdit(10, 28, 150, 25, "", false, gui.newLocation)

        gui.descLabel = guiCreateLabel(164, 53, 118, 15, "Descripción de Ubicación", false, gui.newLocation)
        gui.descInput = guiCreateEdit(164, 28, 226, 25, "", false, gui.newLocation)

        gui.localeMessage = guiCreateLabel(10, 78, 380, 22, status, false, gui.newLocation)
        gui.localeStatusColor = guiLabelSetColor(gui.localeMessage, c1, c2, c3)

        gui.newCreate = guiCreateButton(240, 110, 150, 30, "Crear", false, gui.newLocation)
            -- [[ Crear Ventana de Ubicación ]] --
            addEventHandler("onClientGUIClick", gui.newCreate, function ()
                if source == gui.newCreate then --1
                    local newValue = guiGetText(gui.valueInput)
                    local newDesc = guiGetText(gui.descInput)

                    if string.len(newValue) < r or string.len(newDesc) < r then
                        exports.global:playSoundError()

                        -- Mensajes de error de Easter Egg
                        local failedGroup = {
                            "¡Ni el \"Valor\" ni la \"Descripción de Ubicación\" pueden quedar vacíos!",
                            "Inténtalo de nuevo, no puedes dejar ninguno de los campos vacíos.",
                            "Wow, en serio " .. fool .. ", ¡solo llena algo en ambos campos! No es difícil.",
                            "Eres la razón por la que no podemos tener cosas bonitas.",
                            "¡Tenías un maldito trabajo " .. fool .. "!",
                            "Quizás no sea un trabajo bien remunerado, ¿pero y qué?",
                            "También necesitamos uno en la descripción, si eso ayuda.",
                            "No, pero vamos, ¿aún estás vivo después de fallar tan estrepitosamente?",
                            "Necesitas texto en ambos campos, Valor y Descripción de Ubicación.",
                            "¡Necesitas texto en ambos campos, Valor y Descripción de Ubicación!",
                            "¡YoU nEed TExt iN boTh vaLUE aNd LocAtioN deSCRIPTioN!",
                            "¡Por favor, ingresa un valor para ambos campos!",
                            "¡Por favor, ingresa un valor para ambos campos!",
                            "¡Por favor, ingresa un valor para ambos campos!",
                            "¡Por favor, ingresa un valor para ambos campos!",
                            "Adiós, " .. fool .. ".",
                            "TERMINAR"
                        }

                        if (failures < 17) then
                            failures = failures + 1
                        end

                        failureMessage = failedGroup[failures]
                            -- Cuando llega a 18, desactiva la entrada O seguirá cambiando el texto
                            if failureMessage == "TERMINAR" then
                                guiSetText(gui.localeMessage, failedGroup[1])
                            else
                                local c1, c2, c3 = 255, 0, 0 -- rojo
                                guiLabelSetColor(gui.localeMessage, c1, c2, c3)
                                guiSetText(gui.localeMessage, failureMessage)
                            end

                        return
                    end

                        if string.len(newValue) >= 10 or string.len(newDesc) >= 25 then
                            guiSetText(gui.localeMessage, "¡El valor y la descripción solo pueden tener hasta 10 y 25 caracteres!")
                            local c1, c2, c3 = 255, 0, 0 -- rojo
                            guiLabelSetColor(gui.localeMessage, c1, c2, c3)
                        elseif string.find(newValue, " ") then
                            guiSetText(gui.localeMessage, "¡Tu valor no puede contener un espacio!")
                            local c1, c2, c3 = 255, 0, 0 -- rojo
                            guiLabelSetColor(gui.localeMessage, c1, c2, c3)
                        else
                            triggerServerEvent("addNewLocation", localPlayer, localPlayer, newValue, newDesc)
                            exports.global:playSoundCreate()
                            updateLocations()
                            terminateNewLocation()
                        end
                end
            end)

    gui.closeNewWindow = guiCreateButton(10, 110, 90, 30, "Cancelar", false, gui.newLocation)
    addEventHandler("onClientGUIClick", gui.closeNewWindow,
        function()
            if source == gui.closeNewWindow then
                terminateNewLocation()
            end
        end)
    end
end

function terminateNewLocation()
    if gui.newLocation and isElement(gui.newLocation) then
        destroyElement(gui.newLocation)
        openLocationManager()
        gui.newLocation = nil
        showCursor(true)
        guiSetInputEnabled(false)
    end
end

function updateLocations()
    triggerServerEvent("server:openLocationManager", root, localPlayer)
end

function canView(thePlayer)
    -- grupos que pueden abrir /tps
    if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerLeadAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
        return true
    else
        return false
    end
end

function canManage(thePlayer)
    -- grupos que pueden gestionar (agregar, eliminar) /tps
    -- misma definición que checkElementUse()
    if exports.integration:isPlayerLeadAdmin(thePlayer) then
        return true
    else
        return false
    end
end
