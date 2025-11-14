local OFFLINEMODE, ACCOUNT_ID, ACCOUNT_USERNAME = false, nil, nil

function enterCommand(commandName, ...)
    triggerServerEvent("checkCommandEntered", localPlayer, localPlayer, commandName, ...)
end
addCommandHandler("check", enterCommand, false, false)

function CreateCheckWindow()
    local width, height = guiGetScreenSize()
    Button = {}
    Window = guiCreateWindow(width-400, height/4, 400, 385, "Revisión de Cuenta - Jugador en Línea", false)
    guiWindowSetSizable(Window, false)
    Button[3] = guiCreateButton(0.85, 0.86, 0.12, 0.125, "Cerrar", true, Window)
    addEventHandler("onClientGUIClick", Button[3], CloseCheck)
    Label = {
        guiCreateLabel(0.03, 0.06, 0.95, 0.0887, "Nombre: N/A", true, Window),
        guiCreateLabel(0.03, 0.10, 0.66, 0.0887, "IP: N/A", true, Window),
        guiCreateLabel(0.03, 0.26, 0.66, 0.0887, "Dinero: N/A", true, Window),
        guiCreateLabel(0.03, 0.30, 0.17, 0.0806, "Salud: N/A", true, Window),
        guiCreateLabel(0.03, 0.34, 0.17, 0.0806, "Piel: N/A", true, Window),
        guiCreateLabel(0.55, 0.30, 0.30, 0.0806, "Arma: N/A", true, Window),
        guiCreateLabel(0.55, 0.34, 0.30, 0.0806, "Armadura: N/A", true, Window),
        guiCreateLabel(0.03, 0.38, 0.66, 0.0806, "Facción: N/A", true, Window),
        guiCreateLabel(0.03, 0.18, 0.66, 0.0806, "Ping: N/A", true, Window),
        guiCreateLabel(0.03, 0.42, 0.56, 0.0806, "Vehículo: N/A", true, Window),
        guiCreateLabel(0.55, 0.38, 0.66, 0.0806, "Advertencias: N/A", true, Window),
        guiCreateLabel(0.55, 0.42, 0.97, 0.0766, "Ubicación: N/A", true, Window),
        guiCreateLabel(0.7, 0.06, 0.4031, 0.0766, "X:", true, Window),
        guiCreateLabel(0.7, 0.10, 0.4031, 0.0766, "Y: N/A", true, Window),
        guiCreateLabel(0.7, 0.14, 0.4031, 0.0766, "Z: N/A", true, Window),
        guiCreateLabel(0.7, 0.18, 0.2907, 0.0806, "Interior: N/A", true, Window),
        guiCreateLabel(0.7, 0.22, 0.2907, 0.0806, "Dimensión: N/A", true, Window),
        guiCreateLabel(0.03, 0.14, 0.66, 0.0887, "Rango de Staff: N/A", true, Window),
        guiCreateLabel(0.7, 0.26, 0.4093, 0.0806, "Horas en el Personaje: N/A\n~ Total: N/A", true, Window),
        guiCreateLabel(0.03, 0.22, 0.66, 0.0887, "GameCoins: N/A", true, Window),
        guiCreateLabel(0.03, 0.50, 0.66, 0.0806, "", true, Window),
    }

    -- notas del jugador
    memo = guiCreateMemo(0.03, 0.55, 0.8, 0.42, "", true, Window)
    addEventHandler("onClientGUIClick", Window,
        function(button, state)
            if button == "left" and state == "up" then
                if source == memo then
                    guiSetInputEnabled(true)
                else
                    guiSetInputEnabled(false)
                end
            end
        end
    )
    Button[4] = guiCreateButton(0.85, 0.60, 0.12, 0.125, "Guardar\nNota", true, Window)
    addEventHandler("onClientGUIClick", Button[4], SaveNote, false)

    Button[5] = guiCreateButton(0.03, 0.47, 0.80, 0.07, "Historial: N/A", true, Window)
    addEventHandler("onClientGUIClick", Button[5], ShowHistory, false)

    Button[6] = guiCreateButton(0.85, 0.73, 0.12, 0.125, "Inventario", true, Window)
    addEventHandler("onClientGUIClick", Button[6], showInventory, false)

    Button[7] = guiCreateButton(0.85, 0.47, 0.12, 0.125, "Copiar Detalles de Admin", true, Window)
    addEventHandler("onClientGUIClick", Button[7], function(button, state)
        if (button == "left") then
            local time = getRealTime()
            local content = table.concat({"", "(" .. tostring(time.monthday) .. "/" .. tostring(time.month + 1) .. "/" .. tostring(time.year + 1900) .. ")", getElementData(localPlayer, "account:username")}, " - ")
            if setClipboard(content) then
                outputChatBox("Detalles de admin copiados al portapapeles exitosamente.", 0, 255, 0)
            end
        end
    end, false)

    guiSetVisible(Window, false)
end

function OpenCheck(ip, adminreports, donPoints, note, history, warns, points, transfers, bankmoney, money, adminlevel, hoursPlayed, accountname, hoursAcc, accountID, offline)
    if Window and isElement(Window) then
        destroyElement(Window)
        showCursor(false)
    end

    ACCOUNT_ID = accountID
    ACCOUNT_USERNAME = accountname

    if offline then
        OFFLINEMODE = true
    else
        OFFLINEMODE = false
    end

    CreateCheckWindow()
    player = source

    if not OFFLINEMODE then
        guiSetText(Label[1], "Nombre de Usuario: " .. accountname .. " (" .. getPlayerName(player):gsub("_", " ") .. ")")
    else
        guiSetText(Label[1], "Nombre de Usuario: " .. accountname)
        guiSetText(Button[6], "N/A")
        guiSetText(Window, "Revisión de Cuenta - Jugador Desconectado")
        guiSetProperty(Button[6], "Disabled", "True")
    end

    if adminreports == nil then
        adminreports = "-1"
    end

    if donPoints == nil then
        donPoints = "Desconocido"
    end

    if transfers == nil then
        transfers = "N/A"
    end

    if points == nil then
        points = "N/A"
    end

    if warns == nil then
        warns = "N/A"
    end

    if history == nil then
        history = "N/A"
    else
        local total = 0
        local str = {}
        local gramma = "Punto Activo"

        if tonumber(points) > 1 then
            gramma = "Puntos Activos"
        end

        if tonumber(points) > 0 then
            table.insert(str, points .. " " .. gramma)
        end

        history = table.concat(str, " - ")
    end

    if bankmoney == nil then
        bankmoney = "-1"
    end

    guiSetText(Label[2], "IP: " .. ip)
    guiSetText(Label[18], "Rango de Staff: " .. adminlevel .. " (" .. adminreports .. " Reportes)")
    guiSetText(Label[11], "Advertencias: " .. warns)
    if not exports.integration:isPlayerTrialAdmin(localPlayer) then
        guiSetText(Label[3], "Dinero: N/A (Banco: N/A)")
    else
        local currencyCharacter = exports["global"]:getCurrencyCharacter()
        guiSetText(Label[3], "Dinero: " .. currencyCharacter .. exports.global:formatMoney(money) .. " (Banco: " .. currencyCharacter .. exports.global:formatMoney(bankmoney) .. ")")
    end
    guiSetText(Button[5], history)
    guiSetText(Label[20], "GameCoins: " .. exports.global:formatMoney(donPoints))
    guiSetText(Label[19], "Horas en el Personaje: " .. (hoursPlayed or "N/A") .. "\n~ Total: " .. (hoursAcc or "N/A"))

    if (player == localPlayer) and not exports.integration:isPlayerAdmin(localPlayer) and not OFFLINEMODE then
        guiSetText(memo, "-No puedes ver tu propia nota-")
        guiMemoSetReadOnly(memo, true)
        guiSetEnabled(Button[4], false)
    elseif not exports.integration:isPlayerTrialAdmin(localPlayer) then
        guiSetText(memo, "-No tienes acceso a la nota de admin-")
        guiMemoSetReadOnly(memo, true)
        guiSetEnabled(Button[4], false)
    else
        guiSetText(memo, note or "ERROR: NO SE PUDO OBTENER LA NOTA")
        guiSetEnabled(Button[4], true)
        guiMemoSetReadOnly(memo, false)
    end

    if not guiGetVisible(Window) then
        guiSetVisible(Window, true)
    end
end

addEvent("onCheck", true)
addEventHandler("onCheck", root, OpenCheck)

function getPlayerTeams(thePlayer)
    playerFactions = {}
    for k, v in pairs(getElementData(thePlayer, "faction")) do
        table.insert(playerFactions, k)
    end
    return "Facciones: " .. table.concat(playerFactions, ", ") or "Facciones: N/A"
end

addEventHandler("onClientRender", root,
    function()
        if Window and isElement(Window) and guiGetVisible(Window) and isElement(player) then
            local x, y, z = 0, 0, 0

            if OFFLINEMODE then
                guiSetText(Label[13], "X: N/A")
                guiSetText(Label[14], "Y: N/A")
                guiSetText(Label[15], "Z: N/A")
            elseif exports.integration:isPlayerLeadAdmin(localPlayer) then
                x, y, z = getElementPosition(player)
                guiSetText(Label[13], "X: " .. string.format("%.5f", x))
                guiSetText(Label[14], "Y: " .. string.format("%.5f", y))
                guiSetText(Label[15], "Z: " .. string.format("%.5f", z))
            end

            if not OFFLINEMODE then
                guiSetText(Label[4], "Salud: " .. math.floor(getElementHealth(player)))
                guiSetText(Label[5], "Armadura: " .. math.floor(getPedArmor(player)))
                guiSetText(Label[6], "Piel: " .. getElementModel(player))
            else
                guiSetText(Label[4], "Salud: N/A")
                guiSetText(Label[5], "Armadura: N/A")
                guiSetText(Label[6], "Piel: N/A")
            end

            local weapon = getPedWeapon(player)
            if weapon then
                weapon = getWeaponNameFromID(weapon)
            elseif OFFLINEMODE then
                weapon = "N/A"
            else
                weapon = "N/A"
            end
            guiSetText(Label[7], "Arma: " .. weapon)

            if not OFFLINEMODE then
                guiSetText(Label[8], getPlayerTeams(player))
                guiSetText(Label[9], "Ping: " .. getPlayerPing(player))
            end

            local vehicle = getPedOccupiedVehicle(player)
            if vehicle and not OFFLINEMODE then
                guiSetText(Label[10], "Vehículo: " .. getElementData(vehicle, "dbid") .. "")
            else
                guiSetText(Label[10], "Vehículo: N/A")
            end

            guiSetText(Label[12], "Ubicación: N/A")
            guiSetText(Label[16], "Interior: N/A")
            guiSetText(Label[17], "Dimensión: N/A")
        end
    end
)

function CloseCheck(button, state)
    if source == Button[3] and button == "left" and state == "up" then
        destroyElement(Window)
        showCursor(false)
    end
end


function SaveNote(button, state)
    if source == Button[4] and button == "left" and state == "up" then
        local text = guiGetText(memo)
        if text then
            triggerServerEvent("savePlayerNote", localPlayer, ACCOUNT_ID, ACCOUNT_USERNAME, text)
        end
    end
end

function ShowHistory(button, state)
    if source == Button[5] and button == "left" and state == "up" then
        triggerServerEvent("showOfflineAdminHistory", localPlayer, ACCOUNT_ID, ACCOUNT_USERNAME)
    end
end

function showInventory(button, state)
    if source == Button[6] and button == "left" and state == "up" then
        triggerServerEvent("admin:showInventory", player)
    end
end

local wHist, gHist, bClose, lastElement

-- ventana

addEvent("cshowAdminHistory", true)
addEventHandler("cshowAdminHistory", root,
    function(info, targetID)
        if wHist then
            destroyElement(wHist)
            wHist = nil

            showCursor(false)
        else
            local sx, sy = guiGetScreenSize()

            local name
            if targetID == nil then
                name = getPlayerName(source)
            else
                name = "Cuenta " .. tostring(targetID)
            end

            wHist = guiCreateWindow(sx / 2 - 350, sy / 2 - 250, 800, 600, "Historial de Admin: " .. name, false)

            -- fecha, acción, razón, duración, a.nombre, c.nombre_personaje, id

            gHist = guiCreateGridList(0, 0.04, 1, 0.88, true, wHist)
            local colID = guiGridListAddColumn(gHist, "ID", 0.05)
            local colAction = guiGridListAddColumn(gHist, "Acción", 0.07)
            local colChar = guiGridListAddColumn(gHist, "Personaje", 0.2)
            local colReason = guiGridListAddColumn(gHist, "Razón", 0.25)
            local colDuration = guiGridListAddColumn(gHist, "Duración", 0.07)
            local colAdmin = guiGridListAddColumn(gHist, "Admin", 0.15)
            local colDate = guiGridListAddColumn(gHist, "Fecha", 0.15)

            for _, res in pairs(info) do
                local row = guiGridListAddRow(gHist)
                guiGridListSetItemText(gHist, row, colID, res[7] or "?", false, true)
                guiGridListSetItemText(gHist, row, colAction, getHistoryAction(res[2]), false, false)
                guiGridListSetItemText(gHist, row, colChar, res[6], false, false)
                guiGridListSetItemText(gHist, row, colReason, res[3], false, false)
                guiGridListSetItemText(gHist, row, colDuration, historyDuration(res[4], tonumber(res[2])), false, false)
                guiGridListSetItemText(gHist, row, colAdmin, res[5], false, false)
                guiGridListSetItemText(gHist, row, colDate, res[1], false, false)
            end

            local bremove = guiCreateButton(0, 0.93, 0.5, 0.07, "Eliminar", true, wHist)
            addEventHandler("onClientGUIClick", bremove,
                function(button, state)
                    if exports.integration:isPlayerTrialAdmin(localPlayer) then
                        local row, col = guiGridListGetSelectedItem(gHist)
                        if row ~= -1 and col ~= -1 then
                            local gridID = guiGridListGetItemText(gHist, row, col)
                            local record = getHistoryRecordFromId(info, gridID)
                            if tonumber(record[2]) == 6 then
                                return outputChatBox("Este registro no puede ser eliminado.", 255, 0, 0)
                            end
                            if not exports.integration:isPlayerLeadAdmin(localPlayer) and tonumber(record[8]) ~= getElementData(localPlayer, "account:id") then
                                return outputChatBox("Solo puedes eliminar el historial de admin que creaste. De lo contrario, se requiere un Lead Admin o superior.", 255, 0, 0)
                            end
                            triggerServerEvent("admin:removehistory", localPlayer, gridID)
                            destroyElement(wHist)
                            wHist = nil
                            showCursor(false)
                        else
                            outputChatBox("Necesitas seleccionar un registro.", 255, 0, 0)
                        end
                    else
                        outputChatBox("Por favor, envía un ticket en el Centro de Soporte para apelar y eliminar este registro de historial de admin.", 255, 0, 0)
                    end
                end, false
            )

            bClose = guiCreateButton(0.52, 0.93, 0.47, 0.07, "Cerrar", true, wHist)
            addEventHandler("onClientGUIClick", bClose,
                function(button, state)
                    if button == "left" and state == "up" then
                        destroyElement(wHist)
                        wHist = nil

                        showCursor(false)
                    end
                end, false
            )

            showCursor(true)
        end
    end
)
