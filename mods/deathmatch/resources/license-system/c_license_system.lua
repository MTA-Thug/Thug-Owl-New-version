local currencyCharacter = exports["global"]:getCurrencyCharacter()


wLicense, licenseList, bAcceptLicense, bCancel, bBuyLicense = nil
local Johnson = createPed(211, 1099, -767.7998046875, 976.52996826172)
setPedRotation(Johnson, 180)
setElementDimension(Johnson, 4)
setElementInterior(Johnson, 5)
setElementData(Johnson, "talk", 1, false)
setElementData(Johnson, "name", "Carla Cooper", false)
setPedAnimation(Johnson, "FOOD", "FF_Sit_Look", -1, true, false, false)

local dominick = createPed(187, 1108.599609375, -767.2998046875, 976.59997558594)
setPedRotation(dominick, 180)
setElementDimension(dominick, 4)
setElementInterior(dominick, 5)
setElementData(dominick, "talk", 1, false)
setElementData(dominick, "name", "Dominick Hollingsworth", false)
setPedAnimation(dominick, "FOOD", "FF_Sit_Look", -1, true, false, false)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
local cost = {
    ["car"] = 300,
    ["bike"] = 200,
    ["boat"] = 950,
    ["fishing"] = 250,
}

function showLicenseWindow()
    closewLicense()
    triggerServerEvent("onLicenseServer", localPlayer)

    local vehiclelicense = getElementData(localPlayer, "license.car")
    local bikelicense = getElementData(localPlayer, "license.bike")
    local boatlicense = getElementData(localPlayer, "license.boat")
    local pilotlicense = getElementData(localPlayer, "license.pilot")
    local fishlicense = getElementData(localPlayer, "license.fish")

    local width, height = 300, 400
    local scrWidth, scrHeight = guiGetScreenSize()
    local x = scrWidth/2 - (width/2)
    local y = scrHeight/2 - (height/2)

    wLicense = guiCreateWindow(x, y, width, height, "DMV - Solicitar una nueva licencia", false)

    licenseList = guiCreateGridList(0.05, 0.05, 0.9, 0.8, true, wLicense)
    local column = guiGridListAddColumn(licenseList, "Licencia", 0.6)
    local column2 = guiGridListAddColumn(licenseList, "Costo", 0.3)

    if (vehiclelicense ~= 1) then
        local row = guiGridListAddRow(licenseList)
        guiGridListSetItemText(licenseList, row, column, "Licencia de Coche", false, false)
        guiGridListSetItemText(licenseList, row, column2, "" .. currencyCharacter .. "" .. cost["car"], true, false)
    end

    if (bikelicense ~= 1) then
        local row2 = guiGridListAddRow(licenseList)
        guiGridListSetItemText(licenseList, row2, column, "Licencia de Moto", false, false)
        guiGridListSetItemText(licenseList, row2, column2, "" .. currencyCharacter .. "" .. cost["bike"], true, false)
    end

    if (boatlicense ~= 1) then
        local row3 = guiGridListAddRow(licenseList)
        guiGridListSetItemText(licenseList, row3, column, "Licencia de Barco", false, false)
        guiGridListSetItemText(licenseList, row3, column2, "" .. currencyCharacter .. "" .. cost["boat"], true, false)
    end

    if (fishlicense ~= 1) then
        local row4 = guiGridListAddRow(licenseList)
        guiGridListSetItemText(licenseList, row4, column, "Permiso de Pesca", false, false)
        guiGridListSetItemText(licenseList, row4, column2, "" .. currencyCharacter .. "" .. cost["fishing"], true, false)
    end

    bAcceptLicense = guiCreateButton(0.05, 0.85, 0.3, 0.1, "Tomar examen", true, wLicense)
    --bBuyLicense = guiCreateButton(0.05 + 0.3, 0.85, 0.3, 0.1, "Comprar & Omitir Examen\n(" .. exports.donators:getPerks(22)[2] .. " GCs)", true, wLicense)
    bCancel = guiCreateButton(0.05 + 0.3 + 0.3, 0.85, 0.3, 0.1, "Cancelar", true, wLicense)

    showCursor(true)

    addEventHandler("onClientGUIClick", bAcceptLicense, acceptLicense)
    addEventHandler("onClientGUIClick", bBuyLicense, acceptLicense)
    addEventHandler("onClientGUIClick", bCancel, cancelLicense)
end
addEvent("onLicense", true)
addEventHandler("onLicense", root, showLicenseWindow)

local gui = {}
function showRecoverLicenseWindow()
    closeRecoverLicenseWindow()
    showCursor(true)
    local vehiclelicense = getElementData(localPlayer, "license.car")
    local bikelicense = getElementData(localPlayer, "license.bike")
    local boatlicense = getElementData(localPlayer, "license.boat")
    local pilotlicense = getElementData(localPlayer, "license.pilot")
    local fishlicense = getElementData(localPlayer, "license.fish")

    local width, height = 300, 400
    local scrWidth, scrHeight = guiGetScreenSize()
    local x = scrWidth/2 - (width/2)
    local y = scrHeight/2 - (height/2)

    gui.wLicense = guiCreateWindow(x, y, width, height, "DMV - Recuperar licencia perdida", false)

    gui.licenseList = guiCreateGridList(0.05, 0.05, 0.9, 0.8, true, gui.wLicense)
    gui.column = guiGridListAddColumn(gui.licenseList, "Licencia", 0.6)
    gui.column2 = guiGridListAddColumn(gui.licenseList, "Costo", 0.3)

    gui.row = guiGridListAddRow(gui.licenseList)
    guiGridListSetItemText(gui.licenseList, gui.row, gui.column, "Licencia de Coche", false, false)
    guiGridListSetItemText(gui.licenseList, gui.row, gui.column2, "" .. currencyCharacter .. "" .. cost["car"]/10, true, false)

    gui.row2 = guiGridListAddRow(gui.licenseList)
    guiGridListSetItemText(gui.licenseList, gui.row2, gui.column, "Licencia de Moto", false, false)
    guiGridListSetItemText(gui.licenseList, gui.row2, gui.column2, "" .. currencyCharacter .. "" .. cost["bike"]/10, true, false)

    gui.row3 = guiGridListAddRow(gui.licenseList)
    guiGridListSetItemText(gui.licenseList, gui.row3, gui.column, "Licencia de Barco", false, false)
    guiGridListSetItemText(gui.licenseList, gui.row3, gui.column2, "" .. currencyCharacter .. "" .. cost["boat"]/10, true, false)

    gui.row4 = guiGridListAddRow(gui.licenseList)
    guiGridListSetItemText(gui.licenseList, gui.row4, gui.column, "Permiso de Pesca", false, false)
    guiGridListSetItemText(gui.licenseList, gui.row4, gui.column2, "" .. currencyCharacter .. "" .. cost["fishing"]/10, true, false)

    gui.bRecover = guiCreateButton(0.05, 0.85, 0.45, 0.1, "Recuperar", true, gui.wLicense)
    gui.bCancel = guiCreateButton(0.5, 0.85, 0.45, 0.1, "Cancelar", true, gui.wLicense)

    addEventHandler("onClientGUIClick", gui.bRecover, function()
        local row, col = guiGridListGetSelectedItem(gui.licenseList)
        if (row == -1) or (col == -1) then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "¡Por favor, selecciona una licencia primero!")
            return false
        end

        local licensetext = guiGridListGetItemText(gui.licenseList, guiGridListGetSelectedItem(gui.licenseList), 1)
        local licensecost = 0

        if (licensetext == "Licencia de Coche") then
            if vehiclelicense ~= 1 then
                exports.hud:sendBottomNotification(localPlayer, getElementData(dominick, "name"), "Lo siento, no podemos encontrar una licencia para ti en nuestros registros. Por favor, consulta con la agente Carla Cooper en la otra sala.")
                return false
            end
            triggerServerEvent("license:recover", localPlayer, licensetext, cost["car"]/10, 133, getElementData(dominick, "name"))
        end
        if (licensetext == "Licencia de Moto") then
            if bikelicense ~= 1 then
                exports.hud:sendBottomNotification(localPlayer, getElementData(dominick, "name"), "Lo siento, no podemos encontrar una licencia para ti en nuestros registros. Por favor, consulta con la agente Carla Cooper en la otra sala.")
                return false
            end
            triggerServerEvent("license:recover", localPlayer, licensetext, cost["bike"]/10, 153, getElementData(dominick, "name"))
        end
        if (licensetext == "Licencia de Barco") then
            if boatlicense ~= 1 then
                exports.hud:sendBottomNotification(localPlayer, getElementData(dominick, "name"), "Lo siento, no podemos encontrar una licencia para ti en nuestros registros. Por favor, consulta con la agente Carla Cooper en la otra sala.")
                return false
            end
            triggerServerEvent("license:recover", localPlayer, licensetext, cost["boat"]/10, 155, getElementData(dominick, "name"))
        end
        if (licensetext == "Permiso de Pesca") then
            if fishlicense ~= 1 then
                exports.hud:sendBottomNotification(localPlayer, getElementData(dominick, "name"), "Lo siento, no podemos encontrar una licencia para ti en nuestros registros. Por favor, consulta con la agente Carla Cooper en la otra sala.")
                return false
            end
            triggerServerEvent("license:recover", localPlayer, licensetext, cost["fishing"]/10, 154, getElementData(dominick, "name"))
        end
    end, false)

    addEventHandler("onClientGUIClick", gui.bCancel, function()
        closeRecoverLicenseWindow()
    end, false)
end
addEvent("showRecoverLicenseWindow", true)
addEventHandler("showRecoverLicenseWindow", root, showRecoverLicenseWindow)

function closeRecoverLicenseWindow()
    if gui.wLicense and isElement(gui.wLicense) then
        destroyElement(gui.wLicense)
        gui.wLicense = nil
        showCursor(false)
    end
end

function acceptLicense(button, state)
    if (button == "left") then
        if (source == bAcceptLicense) or (source == bBuyLicense) then
            local row, col = guiGridListGetSelectedItem(licenseList)
            if (row == -1) or (col == -1) then
                exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "¡Por favor, selecciona una licencia primero!")
                return false
            end

            local license = 0
            local licensetext = guiGridListGetItemText(licenseList, guiGridListGetSelectedItem(licenseList), 1)
            local licensecost = 0

            if (licensetext == "Licencia de Coche") then
                license = 1
                licensecost = cost["car"]
                minimumAge = 16
            end
            if (licensetext == "Licencia de Moto") then
                license = 2
                licensecost = cost["bike"]
                minimumAge = 16
            end
			if (licensetext == "Licencia de Barco") then
    license = 3
    licensecost = cost["boat"]
          end 
         if (licensetext == "Permiso de Pesca") then
    license = 5
    licensecost = cost["fishing"]
end

-- Verificar si la licencia es válida
if license <= 0 then
    return false
end

-- Verificar edad mínima si se requiere
if minimumAge then
    local characterAge = tonumber(getElementData(localPlayer, "age")) or 0
    if characterAge < minimumAge then
        exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes tener al menos " .. tostring(minimumAge) .. " años para obtener una " .. tostring(licensetext) .. ".")
        return false
    end
end

-- Verificar si el jugador tiene suficiente dinero
if source == bAcceptLicense then
    if not exports.global:hasMoney(localPlayer, licensecost) then
        exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "No tienes los " .. currencyCharacter .. "" .. licensecost .. " requeridos para esta licencia.")
        return false
    end
end

-- Procesar la solicitud de licencia
if source == bAcceptLicense then
    if (license == 1) then
        if getElementData(localPlayer, "license.car") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.car") .. " horas antes de poder obtener una " .. licensetext .. ".")
        elseif (getElementData(localPlayer, "license.car") == 0) then
            triggerServerEvent("payFee", localPlayer, licensecost, "una licencia de conductor de automóviles")
            createlicenseTestIntroWindow() -- Tomar el examen teórico de conducción.
            destroyElement(licenseList)
            destroyElement(bAcceptLicense)
            destroyElement(bCancel)
            destroyElement(wLicense)
            wLicense, licenseList, bAcceptLicense, bCancel = nil, nil, nil, nil
            showCursor(false)
        elseif (getElementData(localPlayer, "license.car") == 3) then
            initiateDrivingTest()
        end
    elseif (license == 2) then
        if getElementData(localPlayer, "license.bike") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.bike") .. " horas antes de poder obtener una " .. licensetext .. ".")
        elseif (getElementData(localPlayer, "license.bike") == 0) then
            triggerServerEvent("payFee", localPlayer, licensecost, "una licencia de motocicleta")
            createlicenseBikeTestIntroWindow() -- Tomar el examen teórico de motocicleta.
            destroyElement(licenseList)
            destroyElement(bAcceptLicense)
            destroyElement(bCancel)
            destroyElement(wLicense)
            wLicense, licenseList, bAcceptLicense, bCancel = nil, nil, nil, nil
            showCursor(false)
        elseif (getElementData(localPlayer, "license.bike") == 3) then
            initiateBikeTest()
        end
    elseif (license == 3) then
        if getElementData(localPlayer, "license.boat") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.boat") .. " horas antes de poder obtener una " .. licensetext .. ".")
        elseif (getElementData(localPlayer, "license.boat") == 0) then
            triggerServerEvent("payFee", localPlayer, licensecost, "una licencia de barco")
            createlicenseBoatTestIntroWindow() -- Tomar el examen teórico de barco.
            destroyElement(licenseList)
            destroyElement(bAcceptLicense)
            destroyElement(bCancel)
            destroyElement(wLicense)
            wLicense, licenseList, bAcceptLicense, bCancel = nil, nil, nil, nil
            showCursor(false)
        end
    elseif (license == 5) then
        if getElementData(localPlayer, "license.fish") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.fish") .. " horas antes de poder obtener una " .. licensetext .. ".")
        elseif (getElementData(localPlayer, "license.fish") == 0) then
            triggerServerEvent("payFee", localPlayer, licensecost, "un permiso de pesca")
            triggerServerEvent("acceptFishLicense", localPlayer)
            destroyElement(licenseList)
            destroyElement(bAcceptLicense)
            destroyElement(bCancel)
            destroyElement(wLicense)
            wLicense, licenseList, bAcceptLicense, bCancel = nil, nil, nil, nil
            showCursor(false)
        end
    end
elseif source == bBuyLicense then
    if license == 1 then
        if getElementData(localPlayer, "license.car") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.car") .. " horas antes de poder obtener una " .. licensetext .. ".")
            return
        end
        triggerServerEvent("acceptCarLicense", localPlayer, true)
        closewLicense()
    elseif license == 2 then
        if getElementData(localPlayer, "license.bike") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.bike") .. " horas antes de poder obtener una " .. licensetext .. ".")
            return
        end
        triggerServerEvent("acceptBikeLicense", localPlayer, true)
        closewLicense()
    elseif license == 3 then
        if getElementData(localPlayer, "license.boat") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.boat") .. " horas antes de poder obtener una " .. licensetext .. ".")
            return
        end
        triggerServerEvent("acceptBoatLicense", localPlayer, true)
        closewLicense()
    elseif license == 5 then
        if getElementData(localPlayer, "license.fish") < 0 then
            exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Debes esperar otras " .. -getElementData(localPlayer, "license.fish") .. " horas antes de poder obtener una " .. licensetext .. ".")
            return
        end
        triggerServerEvent("acceptFishLicense", localPlayer, true)
        closewLicense()
      end
     end
    end
   end
  end 
function cancelLicense(button, state)
    if (source == bCancel) and (button == "left") then
        destroyElement(licenseList)
        destroyElement(bAcceptLicense)
        destroyElement(bCancel)
        destroyElement(wLicense)
        wLicense, licenseList, bAcceptLicense, bCancel = nil, nil, nil, nil
        showCursor(false)
    end
end

function closewLicense()
    if wLicense and isElement(wLicense) then
        destroyElement(wLicense)
        wLicense = nil
        showCursor(false)
    end
end

-- Asociar la tecla de aceleración con una función para verificar el estado del vehículo
bindKey("accelerate", "down",
    function()
        local veh = getPedOccupiedVehicle(localPlayer)
        if veh and getVehicleOccupant(veh) == localPlayer then
            if isElementFrozen(veh) and getVehicleEngineState(veh) then
                if getVehicleType(veh) == 'veh' or getVehicleType(veh) == 'Bike' then
                    exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "El caballete está aplicado. Usa /kickstand para liberarlo.")
                elseif getVehicleType(veh) == 'Boat' then
                    exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "Tu ancla está aplicada. Usa /anchor para levantarla.")
                else
                    exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "El freno de mano está aplicado. Usa /handbrake para liberarlo.")
                end
            elseif not getVehicleEngineState(veh) and getVehicleType(veh) ~= 'Bike' and getVehicleType(veh) ~= 'BMX' then
                exports.hud:sendBottomNotification(localPlayer, "Departamento de Vehículos Motorizados", "El motor está apagado. Presiona 'J' para encenderlo.")
            end
        end
    end
)
