local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())

------------------------------------------
function getTime(day, month, timestamp)
    local months = { "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre" }
    local days = { "Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado" }
    local time = nil
    local ts = nil
    
    if timestamp then
        time = getRealTime(timestamp)
    else
        time = getRealTime()
    end
    
    ts = (tonumber(time.hour) >= 12 and tostring(tonumber(time.hour) - 12) or time.hour) .. ":"..("%02d"):format(time.minute)..(tonumber(time.hour) >= 12 and " PM" or " AM")
    
    if month then
        ts =  months[ time.month + 1 ] .. " ".. time.monthday .. ", " .. ts
    end
    
    if day then
        ts = days[ time.weekday + 1 ].. ", " .. ts
    end
    
    return ts
end

function getShortTime(timestamp)
    local months = { "ENE", "FEB", "MAR", "ABR", "MAY", "JUN", "JUL", "AGO", "SEP", "OCT", "NOV", "DIC" }
    local time = nil
    local ts = nil
    
    if timestamp then
        time = getRealTime(timestamp)
    else
        time = getRealTime()
    end
    
    ts = time.hour .. ":"..("%02d"):format(time.minute)
    ts =  months[ time.month + 1 ] .. " ".. time.monthday .. ", " .. tostring(tonumber(time.year) + 1900) .. " " .. ts
    
    return ts
end

function DEC_HEX(IN)
    local B,K,OUT,I,D=16,"0123456789ABCDEF","",0
    while IN>0 do
        I=I+1
        IN,D=math.floor(IN/B),math.mod(IN,B)+1
        OUT=string.sub(K,D,D)..OUT
    end
    return OUT
end

------------------------------------------
function display_vehicle(id, model, color1, color2, color3, color4, plate, faction, owner, owner_type, impounded, crimes, vehName)
    local width = 500
    local height = 520
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["displayvehicle"] = dgsCreateWindow(x, y, width, height, "Búsqueda MDT - Vehículo: ".. plate, false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["displayvehicle"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["displayvehicle"], false)
    dgsWindowSetMovable (MDCGUI.window["displayvehicle"], false)
    dgsCenterElement(MDCGUI.window["displayvehicle"], false, false)
    dgsSetProperty(MDCGUI.window["displayvehicle"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["displayvehicle"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["displayvehicle"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["displayvehicle"], "textColor", tocolor(0, 0, 0, 255))
    
    MDCGUI.nameLabel    = dgsCreateLabel(10, 5, 180, 20, "Vehículo: ", false, MDCGUI.window["displayvehicle"])
    MDCGUI.plateLabel   = dgsCreateLabel(10, 25, 180, 20, "Placa: ", false, MDCGUI.window["displayvehicle"])
    MDCGUI.primaryLabel = dgsCreateLabel(10, 45, 180, 20, "Color Primario: ", false, MDCGUI.window["displayvehicle"])
    MDCGUI.secondLabel  = dgsCreateLabel(10, 65, 180, 20, "Color Secundario: ", false, MDCGUI.window["displayvehicle"])
    --MDCGUI.vinLabel      = dgsCreateLabel(10, 110, 180, 20, "Número VIN: ", false, MDCGUI.window["displayvehicle"])
    MDCGUI.ownerLabel   = dgsCreateLabel(10, 105, 220, 20, "Propietario: ", false, MDCGUI.window["displayvehicle"])
    
    MDCGUI.impoundLabel = dgsCreateLabel(10, 125, 220, 20, "Inmovilizado: ", false, MDCGUI.window["displayvehicle"])
    MDCGUI.impound2Label = dgsCreateLabel(105, 125, 220, 20, (tonumber(impounded) == 1 and "Sí" or "No"), false, MDCGUI.window["displayvehicle"])
    MDCGUI.registeredLabel = dgsCreateLabel(10, 145, 220, 20, "Registrado: ", false, MDCGUI.window["displayvehicle"])
    MDCGUI.registered2Label = dgsCreateLabel(105, 145, 220, 20, (registered and tonumber(registered) == 1 and "Sí" or "No"), false, MDCGUI.window["displayvehicle"])
    
    local function color1_tocolor() local colors = fromJSON(color1) dxDrawRectangle(x + 105, y + 65, 18, 18, tocolor(colors[1], colors[2], colors[3]), true) end
    local function color2_tocolor() local colors = fromJSON(color2) dxDrawRectangle(x + 105, y + 85, 18, 18, tocolor(colors[1], colors[2], colors[3]), true) end
    addEventHandler("onClientRender", root, color1_tocolor)
    addEventHandler("onClientRender", root, color2_tocolor)
    
    MDCGUI.name2Label      = dgsCreateLabel(105, 5, 180, 20, vehName or getVehicleNameFromModel(model), false, MDCGUI.window["displayvehicle"])
    MDCGUI.plate2Label     = dgsCreateLabel(105, 25, 180, 20, plate, false, MDCGUI.window["displayvehicle"])

    if owner_type ~= 1 then
        MDCGUI.owner2Label    = dgsCreateLabel(105, 105, 220, 20, owner:gsub("_", " "), false, MDCGUI.window["displayvehicle"])
    else
        MDCGUI.ownerButton    = dgsCreateButton(105, 103, 220, 20, owner:gsub("_", " "), false, MDCGUI.window["displayvehicle"])
        dgsSetProperty(MDCGUI.ownerButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
        dgsSetProperty(MDCGUI.ownerButton, "textColor", tocolor(255, 255, 255))
        dgsSetProperty(MDCGUI.ownerButton, "font", "default-bold")
        
        if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchcharacter") then
            addEventHandler("onDgsMouseClickDown", MDCGUI.ownerButton, function ()
                removeEventHandler("onClientRender", root, color1_tocolor)
                removeEventHandler("onClientRender", root, color2_tocolor)
                dgsSetVisible(MDCGUI.window["displayvehicle"], false)
                destroyElement(MDCGUI.window["displayvehicle"])
                
                setElementData(localPlayer, "mdc_close_to", id)
                setElementData(localPlayer, "mdc_close_type", 4)
                
                triggerServerEvent(resourceName .. ":search", localPlayer, owner, 1)
            end, false)
        else
            dgsSetEnabled(MDCGUI.ownerButton, false)
        end
    end
    
    MDCGUI.mainPanel    = dgsCreateTabPanel(10, 165, width - 20, 270, false, MDCGUI.window["displayvehicle"])
    MDCGUI.crimesTab    = dgsCreateTab("Infracciones de Velocidad", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.crimesTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.crimesTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.crimesTab, "font", "default-bold")
    MDCGUI.crimesTable  = dgsCreateGridList(0, 0, width - 20, 250, false, MDCGUI.crimesTab)
    dgsSetProperty(MDCGUI.crimesTable, "bgColor", tocolor(8, 28, 36, 255))
    dgsSetProperty(MDCGUI.crimesTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    MDCGUI.dateCol      = dgsGridListAddColumn(MDCGUI.crimesTable, "Fecha", 0.3)
    MDCGUI.speedCol     = dgsGridListAddColumn(MDCGUI.crimesTable, "Velocidad", 0.15)
    MDCGUI.locCol       = dgsGridListAddColumn(MDCGUI.crimesTable, "Ubicación", 0.25)
    
    if #crimes > 0 then
        for i = 1, #crimes do
            local row = dgsGridListAddRow(MDCGUI.crimesTable)
            dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.dateCol, crimes[i][1], false, false)
            dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.speedCol, crimes[i][2], false, false)
            dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.locCol, crimes[i][3], false, false)
        end
    else
        local row = dgsGridListAddRow(MDCGUI.crimesTable)
        dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.dateCol, "Sin Infracciones de Velocidad", false, false)
    end
    
    MDCGUI.dmvTab = dgsCreateTab("Historial DMV", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.dmvTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.dmvTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.dmvTab, "font", "default-bold")
    
    MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["displayvehicle"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            removeEventHandler("onClientRender", root, color1_tocolor)
            removeEventHandler("onClientRender", root, color2_tocolor)
            
            dgsCloseWindow(MDCGUI.window["displayvehicle"])
            
            if getElementData(localPlayer, "mdc_close_to") then
                triggerServerEvent(resourceName .. ":search", localPlayer, getElementData(localPlayer, "mdc_close_to"), getElementData(localPlayer, "mdc_close_type"))
            else
                triggerServerEvent(resourceName..":main", localPlayer)
            end
        end
    , false)
end

------------------------------------------
addEvent(resourceName .. ":display_vehicle", true)
addEventHandler(resourceName .. ":display_vehicle", root, display_vehicle)
