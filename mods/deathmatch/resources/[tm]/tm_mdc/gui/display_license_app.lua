local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())
------------------------------------------

function display_license_app(appID, appState, appCharacter, appReason, appPhone, appAddress, appDate, appCharacterID, appResponse)
    local width = 800
    local height = 570
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2

    MDCGUI.window["displaylicenseapp"] = dgsCreateWindow(x, y, width, height, "MDT - Solicitud de Licencia de Arma", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["displaylicenseapp"], "top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["displaylicenseapp"], false)
    dgsWindowSetMovable(MDCGUI.window["displaylicenseapp"], false)
    dgsCenterElement(MDCGUI.window["displaylicenseapp"], false, false)
    dgsSetProperty(MDCGUI.window["displaylicenseapp"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["displaylicenseapp"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["displaylicenseapp"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["displaylicenseapp"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["displaylicenseapp"], "textColor", tocolor(0, 0, 0, 255))

    MDCGUI.appIDLabel = dgsCreateLabel(0, 0, 800, 20, "Formulario de Licencia de Nivel 1 - " .. appDate .. "", false, MDCGUI.window["displaylicenseapp"])
    dgsSetProperty(MDCGUI.appIDLabel, "wordBreak", true)
    dgsLabelSetHorizontalAlign(MDCGUI.appIDLabel, "center", true)
    dgsSetProperty(MDCGUI.appIDLabel, "textColor", tocolor(255, 255, 255, 255))
    dgsSetProperty(MDCGUI.appIDLabel, "textSize", {2, 2})
    dgsSetProperty(MDCGUI.appIDLabel, "font", "default-bold")

    local heightY = 50
    MDCGUI.photo = dgsCreateImage(width - 168, heightY, 128, 128, ":account-system/img/001.png", false, MDCGUI.window["displaylicenseapp"])

    MDCGUI.appIDLabel = dgsCreateLabel(10, heightY, 180, 20, "ID de Solicitud: " .. appID .. "", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20

    MDCGUI.appStateLabel = dgsCreateLabel(10, heightY, 180, 20, "Estado de Solicitud: " .. appState .. "", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20

    MDCGUI.appCharacterLabel = dgsCreateLabel(10, heightY, 180, 20, "Nombre del Solicitante: " .. appCharacter .. "", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20

    local interiorName = "Desconocido"
    for key, value in pairs(getElementsByType("interior")) do
        local interiorDBID = getElementData(value, "dbid")

        if tonumber(interiorDBID) == tonumber(appAddress) then
            interiorName = getElementData(value, "name")
        end
    end

    MDCGUI.appAddressLabel = dgsCreateLabel(10, heightY, 180, 20, "Dirección: " .. interiorName .. " (Código Postal: " .. appAddress .. ")", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20

    MDCGUI.appPhoneLabel = dgsCreateLabel(10, heightY, 180, 20, "Número de Teléfono: " .. appPhone .. "", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20

    MDCGUI.appReasonLabel = dgsCreateLabel(10, heightY, 180, 20, "Motivo de la Solicitud:", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20

    MDCGUI.appReasonMemo = dgsCreateMemo(10, heightY, 780, 80, "" .. appReason .. "", false, MDCGUI.window["displaylicenseapp"])
    dgsMemoSetReadOnly(MDCGUI.appReasonMemo, true)
    heightY = heightY + 90

    MDCGUI.propertyCheckButton = dgsCreateButton(10, heightY, width - 20, 40, "Buscar Propiedad", false, MDCGUI.window["displaylicenseapp"])
    dgsSetProperty(MDCGUI.propertyCheckButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.propertyCheckButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.propertyCheckButton, "font", "default-bold")

    addEventHandler("onDgsMouseClickDown", MDCGUI.propertyCheckButton, function()
        if source == MDCGUI.propertyCheckButton then
            --[[setElementData(localPlayer, "mdc_close_to", nil)
            setElementData(localPlayer, "mdc_close_type", 1)]]
            triggerServerEvent(resourceName .. ":search", localPlayer, appAddress, 5)

            destroyElement(MDCGUI.window["displaylicenseapp"])
        end
    end, false)
    heightY = heightY + 50

    MDCGUI.backgroundCheckButton = dgsCreateButton(10, heightY, width - 20, 40, "Verificación de Antecedentes", false, MDCGUI.window["displaylicenseapp"])
    dgsSetProperty(MDCGUI.backgroundCheckButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.backgroundCheckButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.backgroundCheckButton, "font", "default-bold")

    addEventHandler("onDgsMouseClickDown", MDCGUI.backgroundCheckButton, function()
        if source == MDCGUI.backgroundCheckButton then
            --[[setElementData(localPlayer, "mdc_close_to", nil)
            setElementData(localPlayer, "mdc_close_type", 1)]]
            triggerServerEvent(resourceName .. ":search", localPlayer, appCharacter, 1)

            destroyElement(MDCGUI.window["displaylicenseapp"])
        end
    end, false)
    heightY = heightY + 50

    MDCGUI.appResponseLabel = dgsCreateLabel(10, heightY, 180, 20, "Respuesta de la Solicitud:", false, MDCGUI.window["displaylicenseapp"])
    heightY = heightY + 20
    if appState == "Pendiente" then
        MDCGUI.appResponseMemo = dgsCreateMemo(10, heightY, 780, 50, "", false, MDCGUI.window["displaylicenseapp"])
        heightY = heightY + 60

        MDCGUI.button["declinelicense"] = dgsCreateButton(10, heightY, width / 2 - 10, 40, "Rechazar Solicitud", false, MDCGUI.window["displaylicenseapp"])
        dgsSetProperty(MDCGUI.button["declinelicense"], "color", {tocolor(212, 39, 23, 255), tocolor(212, 39, 23, 200), tocolor(212, 39, 23, 230)})
        dgsSetProperty(MDCGUI.button["declinelicense"], "textColor", tocolor(255, 255, 255))
        dgsSetProperty(MDCGUI.button["declinelicense"], "font", "default-bold")

        addEventHandler("onDgsMouseClickDown", MDCGUI.button["declinelicense"], function()
            if source == MDCGUI.button["declinelicense"] then
                local responseText = dgsGetText(MDCGUI.appResponseMemo)
                if responseText and string.len(responseText) > 32 then
                    dgsSetEnabled(MDCGUI.button["declinelicense"], false)
                    dgsSetEnabled(MDCGUI.button["acceptlicense"], false)
                    dgsSetEnabled(MDCGUI.backgroundCheckButton, false)
                    dgsSetEnabled(MDCGUI.propertyCheckButton, false)
                    dgsSetEnabled(MDCGUI.closeButton, false)

                    triggerServerEvent("updateWeaponLicenseAppState", localPlayer, localPlayer, responseText, appID, 2)

                    destroyElement(MDCGUI.window["displaylicenseapp"])

                    dgsCloseWindow(MDCGUI.window["displaylicenseapp"])

                    triggerServerEvent(resourceName .. ":main", localPlayer)
                else
                    exports.hud:sendBottomNotification(localPlayer, "[Terminal de Datos Móvil]", "La razón de la respuesta debe tener al menos 32 caracteres.")
                end
            end
        end, false)

        MDCGUI.button["acceptlicense"] = dgsCreateButton(10 + width / 2 - 10, heightY, width / 2 - 10, 40, "Aceptar Solicitud", false, MDCGUI.window["displaylicenseapp"])
        dgsSetProperty(MDCGUI.button["acceptlicense"], "color", {tocolor(39, 212, 23, 255), tocolor(39, 212, 23, 200), tocolor(39, 212, 23, 230)})
        dgsSetProperty(MDCGUI.button["acceptlicense"], "textColor", tocolor(255, 255, 255))
        dgsSetProperty(MDCGUI.button["acceptlicense"], "font", "default-bold")
        heightY = heightY + 50

        addEventHandler("onDgsMouseClickDown", MDCGUI.button["acceptlicense"], function()
            if source == MDCGUI.button["acceptlicense"] then
                local responseText = dgsGetText(MDCGUI.appResponseMemo)
                if responseText and string.len(responseText) > 32 then
                    dgsSetEnabled(MDCGUI.button["declinelicense"], false)
                    dgsSetEnabled(MDCGUI.button["acceptlicense"], false)
                    dgsSetEnabled(MDCGUI.backgroundCheckButton, false)
                    dgsSetEnabled(MDCGUI.propertyCheckButton, false)
                    dgsSetEnabled(MDCGUI.closeButton, false)

                    triggerServerEvent("updateWeaponLicenseAppState", localPlayer, localPlayer, responseText, appID, 1)

                    dgsCloseWindow(MDCGUI.window["displaylicenseapp"])

                    triggerServerEvent(resourceName .. ":main", localPlayer)
                else
                    exports.hud:sendBottomNotification(localPlayer, "[Terminal de Datos Móvil]", "La razón de la respuesta debe tener al menos 32 caracteres.")
                end
            end
        end, false)
    else
        MDCGUI.appResponseMemo = dgsCreateMemo(10, heightY, 780, 50, "" .. appResponse .. "", false, MDCGUI.window["displaylicenseapp"])
        dgsMemoSetReadOnly(MDCGUI.appResponseMemo, true)
        heightY = heightY + 60
    end

    MDCGUI.closeButton = dgsCreateButton(10, 520, width - 20, 40, "Volver", false, MDCGUI.window["displaylicenseapp"])
    dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function()
        dgsCloseWindow(MDCGUI.window["displaylicenseapp"])

        triggerServerEvent(resourceName .. ":main", localPlayer)
    end, false)
end
