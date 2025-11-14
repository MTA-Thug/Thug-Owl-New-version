local nombrePed = "Sargento E. Stone"

local GUIEditor = {
    label = {},
    edit = {},
    button = {},
    window = {},
    radiobutton = {},
    memo = {},
    gridlist = {}
}

function obtenerHoraCorta(timestamp)
    local meses = { "ENE", "FEB", "MAR", "ABR", "MAY", "JUN", "JUL", "AGO", "SEP", "OCT", "NOV", "DIC" }
    local tiempo = getRealTime(timestamp)
    local ts = nil
    ts = tiempo.hour .. ":" .. ("%02d"):format(tiempo.minute)
    ts = meses[tiempo.month + 1] .. " " .. tiempo.monthday .. ", " .. tostring(tonumber(tiempo.year) + 1900) .. " " .. ts
    return ts
end

addEvent("showPayGUI", true)
addEventHandler("showPayGUI", root, function(tickets)
    if GUIEditor.window[2] and isElement(GUIEditor.window[2]) then
        destroyElement(GUIEditor.window[2])
    else
        GUIEditor.window[2] = guiCreateWindow(501, 210, 637, 342, "Multas No Pagadas", false)
        exports.global:centerWindow(GUIEditor.window[2])
        guiWindowSetSizable(GUIEditor.window[2], false)

        GUIEditor.gridlist[1] = guiCreateGridList(10, 28, 617, 263, false, GUIEditor.window[2])
        guiGridListSetSortingEnabled(GUIEditor.gridlist[1], false)
        guiGridListAddColumn(GUIEditor.gridlist[1], "Fecha de Emisión", 0.25)
        guiGridListAddColumn(GUIEditor.gridlist[1], "Infracciones", 0.5)
        guiGridListAddColumn(GUIEditor.gridlist[1], "Multa", 0.22)
        GUIEditor.button[3] = guiCreateButton(10, 301, 111, 29, "Cerrar", false, GUIEditor.window[2])
        GUIEditor.button[4] = guiCreateButton(518, 301, 109, 29, "Pagar en Efectivo", false, GUIEditor.window[2])
        GUIEditor.button[5] = guiCreateButton(399, 301, 109, 29, "Pagar por Banco", false, GUIEditor.window[2])

        guiSetProperty(GUIEditor.button[4], "Disabled", "True")
        guiSetProperty(GUIEditor.button[5], "Disabled", "True")

        for i, v in ipairs(tickets) do
            guiGridListAddRow(GUIEditor.gridlist[1], obtenerHoraCorta(tickets[i][4]), tickets[i][2], tickets[i][3]:sub(1, string.find(tickets[i][3], " ")))
        end

        addEventHandler("onClientGUIClick", GUIEditor.window[2], function()
            if source == GUIEditor.gridlist[1] then
                local fila = guiGridListGetSelectedItem(GUIEditor.gridlist[1]) + 1
                if fila > 0 then
                    if getElementData(localPlayer, "money") >= tonumber(tickets[fila][3]:sub(2, string.find(tickets[fila][3], " "))) then
                        guiSetProperty(GUIEditor.button[4], "Disabled", "False")
                    else
                        guiSetProperty(GUIEditor.button[4], "Disabled", "True")
                    end
                    if getElementData(localPlayer, "bankmoney") >= tonumber(tickets[fila][3]:sub(2, string.find(tickets[fila][3], " "))) then
                        guiSetProperty(GUIEditor.button[5], "Disabled", "False")
                    else
                        guiSetProperty(GUIEditor.button[5], "Disabled", "True")
                    end
                else
                    guiSetProperty(GUIEditor.button[4], "Disabled", "True")
                    guiSetProperty(GUIEditor.button[5], "Disabled", "True")
                end
            elseif source == GUIEditor.button[3] then
                destroyElement(GUIEditor.window[2])
            elseif source == GUIEditor.button[4] or source == GUIEditor.button[5] then
                local fila = guiGridListGetSelectedItem(GUIEditor.gridlist[1]) + 1
                if fila > 0 then
                    local aPagar = tonumber(tickets[fila][3]:sub(2, string.find(tickets[fila][3], " ")))
                    if source == GUIEditor.button[4] then -- efectivo
                        if aPagar > getElementData(localPlayer, "money") then
                            outputChatBox("No tienes suficiente dinero para pagar en efectivo.", 255, 0, 0)
                            return false
                        end
                        triggerServerEvent("chargePlayer", localPlayer, aPagar, 1, tickets[fila][1], obtenerHoraCorta(tickets[fila][4]))
                        triggerServerEvent("sendAmeClient", localPlayer, "saca $" .. exports.global:formatMoney(aPagar) .. " de su bolsillo y se lo entrega a " .. nombrePed .. ".")
                    else
                        if aPagar > getElementData(localPlayer, "bankmoney") then
                            outputChatBox("No tienes suficiente dinero para pagar por banco.", 255, 0, 0)
                            return false
                        end
                        triggerServerEvent("chargePlayer", localPlayer, aPagar, 2, tickets[fila][1])
                        triggerServerEvent("sendAmeClient", localPlayer, "saca su tarjeta de cajero automático de su bolsillo y la introduce en la máquina.")
                    end
                    guiGridListRemoveRow(GUIEditor.gridlist[1], fila - 1)
                    destroyElement(GUIEditor.window[2])
                end
            end
        end)
    end
end)

local simboloMoneda = exports["global"]:getCurrencyCharacter()

addEvent("showTicketGUI", true)
addEventHandler("showTicketGUI", root, function(vehiculo)
    if GUIEditor.window[1] and isElement(GUIEditor.window[1]) then
        destroyElement(GUIEditor.window[1])
        showCursor(false)
        guiSetInputEnabled(false)
    else
        showCursor(true)
        guiSetInputEnabled(true)

        GUIEditor.window[1] = guiCreateWindow(1075, 186, 377, 332, "Libro de Multas", false)
        exports.global:centerWindow(GUIEditor.window[1])
        guiWindowSetSizable(GUIEditor.window[1], false)

        GUIEditor.label[5] = guiCreateLabel(38, 30, 104, 15, "Multa emitida a:", false, GUIEditor.window[1])
        GUIEditor.radiobutton[1] = guiCreateRadioButton(233, 30, 83, 15, "Persona", false, GUIEditor.window[1])
        --[[ 1ª ]] GUIEditor.edit[1] = guiCreateEdit(10, 79, 172, 24, "", false, GUIEditor.window[1])
        GUIEditor.label[1] = guiCreateLabel(15, 61, 143, 18, "Placa:", false, GUIEditor.window[1])
        GUIEditor.radiobutton[2] = guiCreateRadioButton(152, 30, 71, 15, "Vehículo", false, GUIEditor.window[1])
        GUIEditor.label[2] = guiCreateLabel(200, 61, 143, 18, "Monto de Multa:", false, GUIEditor.window[1])
        --[[ multa ]] GUIEditor.edit[2] = guiCreateEdit(195, 79, 172, 24, "", false, GUIEditor.window[1])
        GUIEditor.label[4] = guiCreateLabel(15, 113, 143, 18, "Fecha y Hora:", false, GUIEditor.window[1])
        --[[ fecha ]] GUIEditor.edit[3] = guiCreateEdit(10, 131, 172, 24, obtenerHoraCorta(getRealTime().timestamp), false, GUIEditor.window[1])
        guiSetProperty(GUIEditor.edit[3], "Disabled", "True")
        GUIEditor.label[4] = guiCreateLabel(15, 165, 143, 18, "Infracciones:", false, GUIEditor.window[1])
        GUIEditor.memo[1] = guiCreateMemo(10, 183, 357, 86, "", false, GUIEditor.window[1])
        GUIEditor.button[1] = guiCreateButton(10, 288, 141, 31, "Cancelar", false, GUIEditor.window[1])
        GUIEditor.button[2] = guiCreateButton(227, 288, 140, 31, "Emitir", false, GUIEditor.window[1])
        guiRadioButtonSetSelected(GUIEditor.radiobutton[2], true)

        if vehiculo then
            guiSetText(GUIEditor.edit[1], getElementData(vehiculo, "plate"))
        end

        addEventHandler("onClientGUIClick", GUIEditor.window[1], function()
            if source == GUIEditor.radiobutton[1] then
                guiSetText(GUIEditor.label[1], "Nombre:")
            elseif source == GUIEditor.radiobutton[2] then
                guiSetText(GUIEditor.label[1], "Placa:")
            elseif source == GUIEditor.button[1] then
                destroyElement(GUIEditor.window[1])
                showCursor(false)
                guiSetInputEnabled(false)
            elseif source == GUIEditor.button[2] then
                if not tonumber(guiGetText(GUIEditor.edit[2])) then
                    outputChatBox("No has ingresado un monto de multa.", 255, 0, 0)
                elseif tonumber(guiGetText(GUIEditor.edit[2])) < 50 or tonumber(guiGetText(GUIEditor.edit[2])) > 10000 then
                    outputChatBox("Solo puedes multar entre "..simboloMoneda.."50 y "..simboloMoneda.."10,000.", 255, 0, 0)
                elseif string.len(guiGetText(GUIEditor.memo[1])) > 100 then
                    outputChatBox("Has superado el límite de 100 caracteres para la descripción de infracciones.", 255, 0, 0)
                else
                    local encontrado = false
                    if guiRadioButtonGetSelected(GUIEditor.radiobutton[1]) then
                        for i, v in ipairs(getElementsByType("player")) do
                            if getPlayerName(v) == guiGetText(GUIEditor.edit[1]) or getPlayerName(v):gsub("_", " ") == guiGetText(GUIEditor.edit[1]) then
                                encontrado = v
                                break
                            end
                        end
                        if not encontrado then
                            outputChatBox("No se pudo encontrar al jugador con nombre " .. guiGetText(GUIEditor.edit[1]) .. ".", 255, 0, 0)
                            return false
                        end
                        triggerServerEvent("givePlayerTicket", localPlayer, encontrado, tonumber(guiGetText(GUIEditor.edit[2])), guiGetText(GUIEditor.memo[1]), obtenerHoraCorta(getRealTime().timestamp))
                    else
                        for i, v in ipairs(getElementsByType("vehicle")) do
                            if getElementData(v, "plate") and string.upper(getElementData(v, "plate")) == string.upper(guiGetText(GUIEditor.edit[1])) then
                                encontrado = v
                                break
                            end
                        end
                        if not encontrado then
                            outputChatBox("No se pudo encontrar el vehículo con placa " .. guiGetText(GUIEditor.edit[1]) .. ".", 255, 0, 0)
                            return false
                        end
                        if getElementData(encontrado, "faction") > 0 or getElementData(encontrado, "job") > 0 then
                            outputChatBox("No puedes multar a un vehículo de facción o de trabajo civil.", 255, 0, 0)
                            return false
                        end
                        triggerServerEvent("giveVehicleTicket", localPlayer, encontrado, string.upper(guiGetText(GUIEditor.edit[1])), guiGetText(GUIEditor.edit[2]), guiGetText(GUIEditor.memo[1]), obtenerHoraCorta(getRealTime().timestamp))
                    end
                    destroyElement(GUIEditor.window[1])
                    showCursor(false)
                    guiSetInputEnabled(false)
                end
            end
        end)
    end
end)
