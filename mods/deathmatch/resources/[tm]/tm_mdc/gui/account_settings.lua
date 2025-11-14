local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())

------------------------------------------

function account_settings()
    local width = 400
    local height = getMDCAccountRank() > 0 and 260 or 210
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["accountsettings"] = dgsCreateWindow(x, y, width, height, "Configuración de Cuenta MDT", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["accountsettings"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["accountsettings"], false)
    dgsWindowSetMovable(MDCGUI.window["accountsettings"], false)
    dgsWindowSetSizable(MDCGUI.window["accountsettings"], false)
    
    dgsCenterElement(MDCGUI.window["accountsettings"], false, false)
    dgsSetProperty(MDCGUI.window["accountsettings"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "textColor", tocolor(0, 0, 0, 255))
    
    MDCGUI.passLabel = dgsCreateLabel(10, 17, 70, 20, "Contraseña: ", false, MDCGUI.window["accountsettings"])
    MDCGUI.repeatLabel = dgsCreateLabel(10, 56, 100, 20, "Repetir: ", false, MDCGUI.window["accountsettings"])
    
    MDCGUI.passEdit = dgsCreateEdit(80, 10, width - 90, 30, "", false, MDCGUI.window["accountsettings"])
    dgsSetProperty(MDCGUI.passEdit, "placeHolder", "Introduce Nueva Contraseña ((No uses contraseñas reales))")
    MDCGUI.repeatEdit = dgsCreateEdit(80, 50, width - 90, 30, "", false, MDCGUI.window["accountsettings"])
    dgsSetProperty(MDCGUI.repeatEdit, "placeHolder", "Repite Nueva Contraseña ((No uses contraseñas reales))")
    
    MDCGUI.editButton = dgsCreateButton(10, (getMDCAccountRank() > 0 and height - 170 or height - 120), width - 20, 40, "Cambiar Contraseña", false, MDCGUI.window["accountsettings"])
    dgsSetProperty(MDCGUI.editButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.editButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.editButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.editButton, 
        function ()
            local pass = dgsGetText(MDCGUI.passEdit)
            local rep = dgsGetText(MDCGUI.repeatEdit)
            if pass == "" or rep == "" then return end
            
            if pass == rep then
                triggerServerEvent(resourceName .. ":edit_self", localPlayer, pass)
            else
                edit_failure()
            end
            destroyElement(MDCGUI.window["accountsettings"])
        end
    , false)
    
    if getMDCAccountRank() > 0 then
        MDCGUI.supervisorButton = dgsCreateButton(10, height - 120, width - 20, 40, "Administrador del Sistema", false, MDCGUI.window["accountsettings"])
        dgsSetProperty(MDCGUI.supervisorButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
        dgsSetProperty(MDCGUI.supervisorButton, "textColor", tocolor(255, 255, 255))
        dgsSetProperty(MDCGUI.supervisorButton, "font", "default-bold")
        addEventHandler("onDgsMouseClickDown", MDCGUI.supervisorButton,
            function ()
                if source == MDCGUI.supervisorButton then
                    destroyElement(MDCGUI.window["accountsettings"])
                    
                    triggerServerEvent(resourceName .. ":system_supervisor", localPlayer)
                end
            end
        , false)
    end
    
    MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["accountsettings"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            if source == MDCGUI.closeButton then
                dgsCloseWindow(MDCGUI.window["accountsettings"])
                
                triggerServerEvent(resourceName..":main", localPlayer)
            end
        end
    , false)
end

function edit_success()
    local width = 240
    local height = 110
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["accountsettings"] = dgsCreateWindow(x, y, width, height, "Cuenta MDT - Actualizada", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["accountsettings"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["accountsettings"], false)
    dgsWindowSetMovable (MDCGUI.window["accountsettings"], false)
    dgsCenterElement(MDCGUI.window["accountsettings"], false, false)
    dgsSetProperty(MDCGUI.window["accountsettings"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "textColor", tocolor(0, 0, 0, 255))
    
    MDCGUI.errorLabel = dgsCreateLabel(10, 10, width - 20, 20, "Tu cuenta ha sido actualizada.", false, MDCGUI.window["accountsettings"])
    dgsLabelSetHorizontalAlign(MDCGUI.errorLabel, "center", true)
    
    MDCGUI.closeButton = dgsCreateButton(10, 40, width - 20, 40, "Volver", false, MDCGUI.window["accountsettings"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            destroyElement(MDCGUI.window["accountsettings"])
            
            account_settings()
        end
    , false)
end

function edit_failure()
    local width = 240
    local height = 110
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2

    MDCGUI.window["accountsettings"] = dgsCreateWindow(x, y, width, height, "Cuenta MDT - Error", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["accountsettings"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["accountsettings"], false)
    dgsWindowSetMovable (MDCGUI.window["accountsettings"], false)
    dgsCenterElement(MDCGUI.window["accountsettings"], false, false)
    dgsSetProperty(MDCGUI.window["accountsettings"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["accountsettings"], "textColor", tocolor(0, 0, 0, 255))
    
    MDCGUI.errorLabel = dgsCreateLabel(10, 10, width - 20, 20, "Esas contraseñas no coinciden.", false, MDCGUI.window["accountsettings"])
    dgsLabelSetHorizontalAlign(MDCGUI.errorLabel, "center", true)
    
    MDCGUI.closeButton = dgsCreateButton(10, 40, width - 20, 40, "Volver", false, MDCGUI.window["accountsettings"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            destroyElement(MDCGUI.window["accountsettings"])
                
            account_settings()
        end
    , false)
end

------------------------------------------

addEvent(resourceName..":edit_self_success", true)
addEventHandler(resourceName..":edit_self_success", root, edit_success)
