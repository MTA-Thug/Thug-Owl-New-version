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
    
    ts = (tonumber(time.hour) >= 12 and tostring(tonumber(time.hour) - 12) or time.hour) .. ":" .. ("%02d"):format(time.minute) .. (tonumber(time.hour) >= 12 and " PM" or " AM")
    
    if month then
        ts = months[time.month + 1] .. " " .. time.monthday .. ", " .. ts
    end
    
    if day then
        ts = days[time.weekday + 1] .. ", " .. ts
    end
    
    return ts
end

------------------------------------------
function add_apb()
    local width = 400
    local height = 280
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["addapb"] = dgsCreateWindow(x, y, width, height, "MDT Agregar APB", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["addapb"], "top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["addapb"], false)
    dgsWindowSetMovable(MDCGUI.window["addapb"], false)
    dgsCenterElement(MDCGUI.window["addapb"], false, false)
    dgsSetProperty(MDCGUI.window["addapb"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["addapb"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["addapb"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["addapb"], "textColor", tocolor(0, 0, 0, 255))
    
    local y = 10
    MDCGUI.timeLabel = dgsCreateLabel(10, y, 70, 20, "Fecha: ", false, MDCGUI.window["addapb"])
    y = y + 30
    MDCGUI.descLabel = dgsCreateLabel(10, y, 70, 20, "Descripción: ", false, MDCGUI.window["addapb"])
    y = y + 70
    MDCGUI.personLabel = dgsCreateLabel(10, y, 70, 40, "Persona \nInvolucrada: ", false, MDCGUI.window["addapb"])
    
    local y = 10
    MDCGUI.time2Label = dgsCreateLabel(80, y, width - 90, 20, getTime(true, true, false), false, MDCGUI.window["addapb"])
    y = y + 30
    MDCGUI.descMemo = dgsCreateMemo(80, y, width - 90, 60, "", false, MDCGUI.window["addapb"])
    dgsSetProperty(MDCGUI.descMemo, "placeHolder", "Por favor describe por qué el APB está activo...")
    y = y + 70
    MDCGUI.personEdit = dgsCreateEdit(80, y, width - 90, 30, "", false, MDCGUI.window["addapb"])
    dgsSetProperty(MDCGUI.personEdit, "placeHolder", "Esto puede ser un nombre completo o una descripción visual...")
    
    MDCGUI.addButton = dgsCreateButton(10, height - 120, width - 20, 40, "Agregar APB", false, MDCGUI.window["addapb"])
    dgsSetProperty(MDCGUI.addButton, "color", { tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230) })
    dgsSetProperty(MDCGUI.addButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.addButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.addButton, 
        function ()
            if source == MDCGUI.addButton then
                local description = dgsGetText(MDCGUI.descMemo)
                local person = dgsGetText(MDCGUI.personEdit)
                dgsSetVisible(MDCGUI.window["addapb"], false)
                destroyElement(MDCGUI.window["addapb"])
                
                triggerServerEvent(resourceName .. ":add_apb", localPlayer, description, person)
            end
        end
    , false)
    
    MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["addapb"])
    dgsSetProperty(MDCGUI.closeButton, "color", { tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230) })
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            if source == MDCGUI.closeButton then
                dgsCloseWindow(MDCGUI.window["addapb"])
                
                triggerServerEvent(resourceName .. ":main", localPlayer)
            end
        end
    , false)
end

function view_apb(id, characterName, description, issuedBy)
    local width = 400
    local height = 320
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["viewapb"] = dgsCreateWindow(x, y, width, height, "MDT Ver APB", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["viewapb"], "top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["viewapb"], false)
    dgsWindowSetMovable(MDCGUI.window["viewapb"], false)
    dgsWindowSetSizable(MDCGUI.window["viewapb"], false)
    dgsCenterElement(MDCGUI.window["viewapb"], false, false)
    --dgsSetProperty(MDCGUI.window["viewapb"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["viewapb"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["viewapb"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["viewapb"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["viewapb"], "textColor", tocolor(0, 0, 0, 255))
    
    local y = 30
    MDCGUI.issuedLabel = dgsCreateLabel(10, y, 70, 20, "Emitido Por: ", false, MDCGUI.window["viewapb"])
    y = y + 30
    MDCGUI.descLabel = dgsCreateLabel(10, y, 70, 20, "Descripción: ", false, MDCGUI.window["viewapb"])
    y = y + 70
    MDCGUI.personLabel = dgsCreateLabel(10, y, 70, 40, "Persona \nInvolucrada: ", false, MDCGUI.window["viewapb"])
    
    y = 30
    
    MDCGUI.issuedEdit = dgsCreateEdit(80, y, width - 90, 30, issuedBy, false, MDCGUI.window["viewapb"])
    dgsEditSetReadOnly(MDCGUI.issuedEdit, true)
    y = y + 40
    
    MDCGUI.descMemo = dgsCreateMemo(80, y, width - 90, 60, description, false, MDCGUI.window["viewapb"])
    dgsMemoSetReadOnly(MDCGUI.descMemo, true)
    y = y + 70
    
    MDCGUI.personButton = dgsCreateButton(80, y, width - 90, 30, characterName, false, MDCGUI.window["viewapb"])
    dgsSetProperty(MDCGUI.personButton, "color", { tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230) })
    dgsSetProperty(MDCGUI.personButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.personButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.personButton,
        function()
            dgsSetVisible(MDCGUI.window["viewapb"], false)
            destroyElement(MDCGUI.window["viewapb"])
            
            triggerServerEvent(resourceName .. ":search", localPlayer, characterName, 1)
        end
    , false)
    
    MDCGUI.addButton = dgsCreateButton(10, height - 100, width - 20, 40, "Eliminar APB", false, MDCGUI.window["viewapb"])
    dgsSetProperty(MDCGUI.addButton, "color", { tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230) })
    dgsSetProperty(MDCGUI.addButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.addButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.addButton, 
        function ()
            dgsSetVisible(MDCGUI.window["viewapb"], false)
            destroyElement(MDCGUI.window["viewapb"])
            
            triggerServerEvent(resourceName .. ":remove_apb", localPlayer, id)
        end
    , false)
    
    if issuedBy ~= getMDCAccountID() and getMDCAccountRank() < 1 then
        dgsSetEnabled(MDCGUI.addButton, false)
    end
    
    MDCGUI.closeButton = dgsCreateButton(10, height - 50, width - 20, 40, "Volver", false, MDCGUI.window["viewapb"])
    dgsSetProperty(MDCGUI.closeButton, "color", { tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230) })
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            dgsCloseWindow(MDCGUI.window["viewapb"])
            
            triggerServerEvent(resourceName .. ":main", localPlayer)
        end
    , false)
end
