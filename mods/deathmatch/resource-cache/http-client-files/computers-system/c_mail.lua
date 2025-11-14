-- Email Login
local email_close_button, email_error_label, username_label, username_input, address_label, address_1, address_2, address_f, password_label, password_input, email_login_button, email_register_button, wEmail = nil
-- Email Main
local wEmail, email_tab_panel, inbox_tab, outbox_tab, send_tab = nil
-- Inbox
local inbox_grid, inbox_grid_date, inbox_grid_sender, inbox_grid_subject, inbox_message_datetitle_label, inbox_message_date_label, inbox_message_fromtitle_label, inbox_message_from_label, inbox_message_subjecttitle_label, inbox_message_subject_label, inbox_message_display, inbox_message_label, check_mail_button = nil
-- Outbox
local outbox_grid, outbox_grid_date, outbox_grid_sender, outbox_grid_subject, outbox_message_datetitle_label, outbox_message_date_label, outbox_message_totitle_label, outbox_message_from_label, outbox_message_subjecttitle_label, outbox_message_subject_label, outbox_message_display, outbox_message_label
-- New message
local new_message_to_label, new_message_to_input, new_message_subject_label, new_message_subject_input, new_message_content_label, new_message_content, send_button = nil


------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------- E-mail --------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local activeMail, activeMailOut = nil, nil
local prepared_mail = nil

function openEmailWindow()
    -- Variables de la ventana
    local Width = 300
    local Height = 220
    local screenwidth, screenheight = guiGetScreenSize()
    local X = (screenwidth - Width) / 2
    local Y = (screenheight - Height) / 2
    
    if not (wEmail) then
        -- Crear la ventana
        wEmail = guiCreateWindow(X, Y, Width, Height, "Correo Electrónico", false, wComputer)
        
        -- Botón de cerrar
        email_close_button = guiCreateButton(272, 23, 22, 22, "x", false, wEmail)
        guiSetProperty(email_close_button, "AlwaysOnTop", "True")
        addEventHandler("onClientGUIClick", email_close_button, function()
            prepared_mail = nil
            close_email_window()
        end, false)

        -- Etiqueta de error
        email_error_label = guiCreateLabel(13, 25, 250, 16, "", false, wEmail)
        guiLabelSetColor(email_error_label, 255, 0, 0)
        guiSetFont(email_error_label, "default-bold-small")

        -- Nombre de usuario
        username_label = guiCreateLabel(13, 54, 63, 16, "Nombre de usuario:", false, wEmail)
        username_input = guiCreateEdit(78, 52, 200, 22, "J.Smith", false, wEmail)

        address_label = guiCreateLabel(13, 88, 63, 16, "Proveedor:", false, wEmail)
        address_1 = guiCreateRadioButton(79, 88, 200, 16, "@saonline.sa", false, wEmail)
        address_2 = guiCreateRadioButton(79, 104, 200, 16, "@whiz.sa", false, wEmail)

        local teamID = exports.factions:getCurrentFactionDuty(localPlayer)
        if (teamID == 1) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@lspd.gov", false, wEmail)
        elseif (teamID == 2) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@lses.gov", false, wEmail)
        elseif (teamID == 3) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@lossantos.gov", false, wEmail)
        elseif (teamID == 20) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@sanetwork.sa", false, wEmail)
        elseif (teamID == 4) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@hex.sa", false, wEmail)
        elseif (teamID == 50) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@justice.gov", false, wEmail)
        elseif (teamID == 47) then
            address_f = guiCreateRadioButton(79, 121, 200, 16, "@lsinternational.sa", false, wEmail)
            --elseif (teamName == "Citrus Incorporated") then
            --address_f = guiCreateRadioButton(79, 121, 200, 16, "@citrus.sa", false, wEmail)
        end

        password_label = guiCreateLabel(13, 154, 63, 16, "Contraseña:", false, wEmail)
        password_input = guiCreateEdit(78, 150, 200, 22, "", false, wEmail)
        guiEditSetMasked(password_input, true)
        guiSetProperty(password_input, 'MaskCodepoint', '8226')

        -- Iniciar sesión
        email_login_button = guiCreateButton(67, 184, 70, 26, "Iniciar sesión", false, wEmail)
        addEventHandler("onClientGUIClick", email_login_button, function()
            local username = tostring(guiGetText(username_input))
            if (tostring(username) == "") then -- campo de nombre de usuario
                guiSetText(email_error_label, "¡Ingrese un nombre de usuario!")
            elseif (guiRadioButtonGetSelected(address_1) == false) and (guiRadioButtonGetSelected(address_2) == false) and (guiRadioButtonGetSelected(address_f) == false) then -- proveedor
                guiSetText(email_error_label, "¡Debe seleccionar un proveedor!")
            elseif (tostring(guiGetText(password_input)) == "") then
                guiSetText(email_error_label, "¡Ingrese una contraseña!")
            else
                local password = tostring(guiGetText(password_input)) -- Contraseña

                if (guiRadioButtonGetSelected(address_1) == true) then
                    full_username = tostring(username .. "@saonline.sa")
                elseif (guiRadioButtonGetSelected(address_2) == true) then
                    full_username = tostring(username .. "@whiz.sa")
                elseif (guiRadioButtonGetSelected(address_f) == true) then
                    -- Corrección de la dirección para la autenticación
                    -- Por favor, revisa si esto es necesario o puede ser removido según tu lógica de aplicación.
                    if (teamID == 1) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lspd.gov", false, wEmail)
                    elseif (teamID == 2) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lses.gov", false, wEmail)
                    elseif (teamID == 3) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lossantos.gov", false, wEmail)
                    elseif (teamID == 20) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@sanetwork.sa", false, wEmail)
                    elseif (teamID == 4) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@hex.sa", false, wEmail)
                    elseif (teamID == 50) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@justice.gov", false, wEmail)
                    elseif (teamID == 47) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lsinternational.sa", false, wEmail)
                        --elseif (teamName == "Citrus Incorporated") then
                        --address_f = guiCreateRadioButton(79, 121, 200, 16, "@citrus.sa", false, wEmail)
                    end
                end

                triggerServerEvent("loginEmail", localPlayer, full_username, password, teamID)
            end
        end, false)

        -- Registro
        email_register_button = guiCreateButton(164, 184, 70, 26, "Registrarse", false, wEmail)
        addEventHandler("onClientGUIClick", email_register_button, function()
            local username = tostring(guiGetText(username_input))
            if (tostring(username) == "") then -- campo de nombre de usuario
                guiSetText(email_error_label, "¡Ingrese un nombre de usuario!")
            elseif (guiRadioButtonGetSelected(address_1) == false) and (guiRadioButtonGetSelected(address_2) == false) and (guiRadioButtonGetSelected(address_f) == false) then -- proveedor
                guiSetText(email_error_label, "¡Debe seleccionar un proveedor!")
            elseif (tostring(guiGetText(password_input)) == "") then
                guiSetText(email_error_label, "¡Ingrese una contraseña!")
            else
                local password = tostring(guiGetText(password_input)) -- contraseña

                if (guiRadioButtonGetSelected(address_1) == true) then
                    full_username = tostring(username .. "@saonline.sa")
                    triggerServerEvent("registerEmail", localPlayer, full_username, password)
                elseif (guiRadioButtonGetSelected(address_2) == true) then
                    full_username = tostring(username .. "@whiz.sa")
                    triggerServerEvent("registerEmail", localPlayer, full_username, password)
                elseif (guiRadioButtonGetSelected(address_f) == true) then
                    -- Corrección de la dirección para el registro
                    -- Por favor, revisa si esto es necesario o puede ser removido según tu lógica de aplicación.
                    if (teamID == 1) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lspd.gov", false, wEmail)
                    elseif (teamID == 2) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lses.gov", false, wEmail)
                    elseif (teamID == 3) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lossantos.gov", false, wEmail)
                    elseif (teamID == 20) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@sanetwork.sa", false, wEmail)
                    elseif (teamID == 4) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@hex.sa", false, wEmail)
                    elseif (teamID == 50) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@justice.gov", false, wEmail)
                    elseif (teamID == 47) then
                        address_f = guiCreateRadioButton(79, 121, 200, 16, "@lsinternational.sa", false, wEmail)
                        --elseif (teamName == "Citrus Incorporated") then
                        --address_f = guiCreateRadioButton(79, 121, 200, 16, "@citrus.sa", false, wEmail)
                    end
                    triggerServerEvent("leaderCheck", localPlayer, full_username, password, teamID)
                end
            end
        end, false)

        guiBringToFront(wEmail)
    else
        guiBringToFront(wEmail)
    end
end

function name_error()
    guiSetText(email_error_label, "¡Nombre de usuario ya en uso!")
end
addEvent("name_in_use", true)
addEventHandler("name_in_use", localPlayer, name_error)

function login_error()
    guiSetText(email_error_label, "¡Nombre de usuario o contraseña inválidos!")
end
addEvent("loginError", true)
addEventHandler("loginError", localPlayer, login_error)

function not_leader()
    guiSetText(email_error_label, "¡No puedes registrarte con este proveedor!")
end
addEvent("notLeader", true)
addEventHandler("notLeader", localPlayer, not_leader)

function close_email_window()
    if (username_input) then
        if (address_f) then
            destroyElement(address_f)
            address_f = nil
        end
        destroyElement(email_close_button)
        destroyElement(email_error_label)
        destroyElement(username_label)
        destroyElement(username_input)
        destroyElement(address_label)
        destroyElement(address_1)
        destroyElement(address_2)
        destroyElement(password_label)
        destroyElement(password_input)
        destroyElement(email_login_button)
        destroyElement(email_register_button)
        destroyElement(wEmail)
        email_close_button, email_error_label, username_label, username_input, address_label, address_1, address_2, address_f, password_label, password_input, email_login_button, email_register_button, wEmail = nil

    elseif (inbox_grid) then
        prepared_mail = nil

        destroyElement(inbox_grid)
        destroyElement(inbox_message_datetitle_label)
        destroyElement(inbox_message_date_label)
        destroyElement(inbox_message_fromtitle_label)
        destroyElement(inbox_message_from_label)
        destroyElement(inbox_message_subjecttitle_label)
        destroyElement(inbox_message_subject_label)
        destroyElement(inbox_message_label)
        destroyElement(inbox_message_display)
        destroyElement(check_mail_button)

        destroyElement(outbox_grid)
        destroyElement(outbox_message_datetitle_label)
        destroyElement(outbox_message_date_label)
        destroyElement(outbox_message_totitle_label)
        destroyElement(outbox_message_from_label)
        destroyElement(outbox_message_subjecttitle_label)
        destroyElement(outbox_message_subject_label)
        destroyElement(outbox_message_label)
        destroyElement(outbox_message_display)

        destroyElement(new_message_to_label)
        destroyElement(new_message_to_input)
        destroyElement(new_message_subject_label)
        destroyElement(new_message_subject_input)
        destroyElement(new_message_content_label)
        destroyElement(new_message_content)
        destroyElement(send_button)

        destroyElement(email_close_button)
        destroyElement(inbox_tab)
        destroyElement(outbox_tab)
        destroyElement(send_tab)
        destroyElement(email_tab_panel)
        destroyElement(wEmail)

        inbox_grid, inbox_message_datetitle_label, inbox_message_date_label, inbox_message_fromtitle_label, inbox_message_from_label, inbox_message_subjecttitle_label, inbox_message_subject_label, inbox_message_display, inbox_message_label, check_mail_button = nil
        outbox_grid, outbox_message_datetitle_label, outbox_message_date_label, outbox_message_totitle_label, outbox_message_from_label, outbox_message_subjecttitle_label, outbox_message_subject_label, outbox_message_display, outbox_message_label = nil
        new_message_to_label, new_message_to_input, new_message_subject_label, new_message_subject_input, new_message_content_label, new_message_content, send_button = nil
        email_close_button, inbox_tab, outbox_tab, send_tab, email_tab_panel, wEmail = nil
    end
end
addEvent("closeEmailLogin", true)
addEventHandler("closeEmailLogin", localPlayer, close_email_window)

function show_inbox(inbox_table, accountName)
    if not (wEmail) then
        local Width = 550
        local Height = 450
        local screenwidth, screenheight = guiGetScreenSize()
        local X = (screenwidth - Width) / 2
        local Y = (screenheight - Height) / 2

        -- Crear la ventana
        wEmail = guiCreateWindow(X, Y, Width, Height, "Correo Electrónico", false, wComputer)

        -- Pestañas (Bandeja de entrada, Enviados, Redactar mensaje)
        email_tab_panel = guiCreateTabPanel(0.0, 0.06, 1.0, 1.0, true, wEmail)
        inbox_tab = guiCreateTab("Bandeja de entrada", email_tab_panel)
        outbox_tab = guiCreateTab("Enviados", email_tab_panel)
        send_tab = guiCreateTab("Redactar mensaje", email_tab_panel)
        --account_tab = guiCreateTab("Configuración de cuenta", email_tab_panel)

        ------------------
        -- Redactar mensaje --
        ------------------
        -- Para:
        new_message_to_label = guiCreateLabel(0.1, 0.1, 0.2, 0.05, "Para:", true, send_tab)
        new_message_to_input = guiCreateEdit(0.2, 0.1, 0.3, 0.05, "", true, send_tab)
        -- Asunto:
        new_message_subject_label = guiCreateLabel(0.1, 0.2, 0.2, 0.05, "Asunto:", true, send_tab)
        new_message_subject_input = guiCreateEdit(0.2, 0.2, 0.5, 0.05, "", true, send_tab)
        -- Mensaje:
        new_message_content_label = guiCreateLabel(0.1, 0.3, 0.3, 0.05, "Mensaje:", true, send_tab)
        new_message_content = guiCreateMemo(0.1, 0.4, 0.8, 0.45, "", true, send_tab)
        -- Botón Enviar
        send_button = guiCreateButton(0.4, 0.9, 0.2, 0.08, "Enviar", true, send_tab)
        addEventHandler("onClientGUIClick", send_button, function()
            local to = guiGetText(new_message_to_input)
            local subject = guiGetText(new_message_subject_input)
            local message = guiGetText(new_message_content)

            triggerServerEvent("sendMessage", localPlayer, accountName, to, subject, message)
        end, false)

        if prepared_mail then
            guiSetSelectedTab(email_tab_panel, send_tab)
            if prepared_mail[1] then
                guiSetText(new_message_to_input, prepared_mail[1])
            end
            if prepared_mail[2] then
                guiSetText(new_message_subject_input, prepared_mail[2])
            end
            if prepared_mail[3] then
                guiSetText(new_message_content, prepared_mail[3])
            end
            prepared_mail = nil
        end

        --[[
        ---------------------
        -- Opciones de cuenta --
        ---------------------

        -- Cambiar Contraseña
        old_password_label = guiCreateLabel(0.1, 0.1, 0.3, 0.05, "Contraseña Actual", true, account_tab)
        old_password_input = guiCreateEdit(0.4, 0.1, 0.3, 0.05, "", true, account_tab)
        guiEditSetMasked(old_password_input, true)
        new_password_label = guiCreateLabel(0.1, 0.2, 0.3, 0.05, "Nueva Contraseña", true, account_tab)
        new_password_input = guiCreateEdit(0.4, 0.2, 0.3, 0.05, "", true, account_tab)
        guiEditSetMasked(new_password_input, true)
        confirm_password_label = guiCreateLabel(0.1, 0.3, 0.3, 0.05, "Confirmar Nueva Contraseña", true, account_tab)
        confirm_password_input = guiCreateEdit(0.4, 0.3, 0.3, 0.05, "", true, account_tab)
        guiEditSetMasked(confirm_password_input, true)
        -- Botón Guardar
        save_button = guiCreateButton(0.4, 0.4, 0.2, 0.08, "Guardar", true, account_tab)
        -- Botón Limpiar

        -- Eliminar Cuenta
        delete_account_label = guiCreateLabel(0.1, 0.5, 0.8, 0.3, "Para eliminar esta cuenta de correo, ingresa tu contraseña a continuación y\
                                                            presiona el botón de eliminar cuenta.\
                                                            \
                                                            Eliminar una cuenta es permanente y no se puede deshacer.", true, account_tab)
        delete_account_input = guiCreateEdit(0.1, 0.7, 0.3, 0.05, "", true, account_tab)
        guiEditSetMasked(delete_account_input, true)
        -- Botón
        delete_account_button = guiCreateButton(0.4, 0.8, 0.2, 0.08, "Eliminar Cuenta", true, account_tab)]]

        -- Botón Cerrar
        email_close_button = guiCreateButton(0.94, 0.05, 0.06, 0.05, "x", true, wEmail)
        guiSetProperty(email_close_button, "AlwaysOnTop", "True")
        addEventHandler("onClientGUIClick", email_close_button, close_email_window, false)

        guiBringToFront(wEmail)
    end

    -----------
    -- Bandeja de entrada --
    -----------

    if (inbox_grid) then
        guiGridListClear(inbox_grid)
        destroyElement(inbox_grid)
        inbox_grid = nil
    end
    activeMail = 1
    -- Crear la lista de cuadrícula de mensajes recibidos
    inbox_grid = guiCreateGridList(0.01, 0.02, 0.98, 0.36, true, inbox_tab)
    inbox_grid_date = guiGridListAddColumn(inbox_grid, "Fecha", 0.16)
    inbox_grid_sender = guiGridListAddColumn(inbox_grid, "De", 0.3)
    inbox_grid_subject = guiGridListAddColumn(inbox_grid, "Asunto", 0.5)
    guiGridListSetSortingEnabled(inbox_grid, false)
    if inbox_table[1][1] ~= "" or inbox_table[1][2] ~= "" then
        for key, value in pairs(inbox_table) do
            i_message_date = inbox_table[key][2]
            i_message_sender = inbox_table[key][3]
            i_message_subject = inbox_table[key][4]
            inbox_row = guiGridListAddRow(inbox_grid)
            guiGridListSetItemText(inbox_grid, inbox_row, inbox_grid_date, i_message_date, false, false) -- Fecha Enviada
            guiGridListSetItemText(inbox_grid, inbox_row, inbox_grid_sender, i_message_sender, false, false) -- Remitente
            guiGridListSetItemText(inbox_grid, inbox_row, inbox_grid_subject, i_message_subject, false, false) -- Asunto
        end
        guiGridListSetSelectedItem(inbox_grid, 0, 1)
    end

    if not (inbox_message_datetitle_label) then
        -- Etiquetas estáticas mostrando fecha y remitente
        inbox_message_datetitle_label = guiCreateLabel(0.02, 0.4, 0.96, 0.1, "Fecha recibida:", true, inbox_tab)
        guiSetFont(inbox_message_datetitle_label, "default-bold-small")
        inbox_message_date_label = guiCreateLabel(0.185, 0.4, 0.96, 0.1, tostring(inbox_table[1][2]), true, inbox_tab)

        inbox_message_fromtitle_label = guiCreateLabel(0.5, 0.4, 0.96, 0.1, "De:", true, inbox_tab)
        guiSetFont(inbox_message_fromtitle_label, "default-bold-small")
        inbox_message_from_label = guiCreateLabel(0.575, 0.4, 0.45, 0.1, tostring(inbox_table[1][3]), true, inbox_tab)

        inbox_message_subjecttitle_label = guiCreateLabel(0.02, 0.45, 0.96, 0.1, "Asunto:", true, inbox_tab)
        guiSetFont(inbox_message_subjecttitle_label, "default-bold-small")
        inbox_message_subject_label = guiCreateLabel(0.115, 0.45, 0.8, 0.1, tostring(inbox_table[1][4]), true, inbox_tab)

        -- Panel de desplazamiento mostrando el mensaje seleccionado
        inbox_message_display = guiCreateScrollPane(0.02, 0.52, 0.96, 0.34, true, inbox_tab)
        guiScrollPaneSetScrollBars(inbox_message_display, false, true)
        -- Mostrar el primer mensaje en la etiqueta de texto
        inbox_message_label = guiCreateLabel(0.02, 0.05, 0.96, 4.0, tostring(inbox_table[1][5]), true, inbox_message_display)
        guiLabelSetHorizontalAlign(inbox_message_label, "left", true)
    else
        guiSetText(inbox_message_date_label, tostring(inbox_table[1][2]))
        guiSetText(inbox_message_from_label, tostring(inbox_table[1][3]))
        guiSetText(inbox_message_subject_label, tostring(inbox_table[1][4]))
        guiSetText(inbox_message_label, tostring(inbox_table[1][5]))
    end
    addEventHandler("onClientGUIClick", inbox_grid, function(button, state)
        if (button == "left") then
            local row = tonumber(guiGridListGetSelectedItem(inbox_grid) + 1)
            activeMail = row
            if row > 0 then
                guiSetText(inbox_message_date_label, tostring(inbox_table[row][2]))
                guiSetText(inbox_message_from_label, tostring(inbox_table[row][3]))
                guiSetText(inbox_message_subject_label, tostring(inbox_table[row][4]))
                guiSetText(inbox_message_label, tostring(inbox_table[row][5]))
            end
        end
    end, false)

    if not (check_mail_button) then
        check_mail_button = guiCreateButton(0.2, 0.9, 0.2, 0.08, "Consultar Correo", true, inbox_tab)
        addEventHandler("onClientGUIClick", check_mail_button, function()
            triggerServerEvent("s_getInbox", localPlayer, accountName)
        end, false)

        -- FUNCIÓN ELIMINAR (BANDEJA DE ENTRADA)
        inbox_delete_mail_button = guiCreateButton(0.4, 0.9, 0.2, 0.08, "Eliminar", true, inbox_tab)
        addEventHandler("onClientGUIClick", inbox_delete_mail_button, function()
            local msg = inbox_table[activeMail]
            if msg and msg[2] ~= "" then
                triggerServerEvent("deleteInboxMessage", localPlayer, msg[1], accountName)
            end
        end, false)

        -- BOTÓN RESPONDER
        inbox_reply_button = guiCreateButton(0.6, 0.9, 0.2, 0.08, "Responder", true, inbox_tab)
        addEventHandler("onClientGUIClick", inbox_reply_button, function()
            local msg = inbox_table[activeMail]
            if msg and msg[2] ~= "" then
                guiSetText(new_message_to_input, msg[3])

                if msg[4]:find("Re: ") ~= 1 then
                    guiSetText(new_message_subject_input, "Re: " .. msg[4])
                else
                    guiSetText(new_message_subject_input, msg[4])
                end
                guiSetText(new_message_content, "")
                guiSetSelectedTab(email_tab_panel, send_tab)
            end
        end, false)
    end
end
addEvent("showInbox", true)
addEventHandler("showInbox", localPlayer, show_inbox)

function show_outbox(outbox_table, accountName)
    ------------
    -- Enviados --
    ------------

    if (outbox_grid) then
        destroyElement(outbox_grid)
        outbox_grid = nil
    end
    activeMailOut = 1
    -- Crear la lista de cuadrícula de mensajes enviados
    outbox_grid = guiCreateGridList(0.01, 0.02, 0.98, 0.36, true, outbox_tab)
    outbox_grid_date = guiGridListAddColumn(outbox_grid, "Fecha", 0.16)
    outbox_grid_sender = guiGridListAddColumn(outbox_grid, "Para", 0.3)
    outbox_grid_subject = guiGridListAddColumn(outbox_grid, "Asunto", 0.5)
    guiGridListSetSortingEnabled(outbox_grid, false)

    if outbox_table[1][1] ~= "" or outbox_table[1][2] ~= "" then
        for key, value in pairs(outbox_table) do
            local o_message_date = outbox_table[key][2]
            local o_message_sender = outbox_table[key][3]
            local o_message_subject = outbox_table[key][4]

            local outbox_row = guiGridListAddRow(outbox_grid)
            guiGridListSetItemText(outbox_grid, outbox_row, outbox_grid_date, o_message_date, false, false) -- Fecha Enviada
            guiGridListSetItemText(outbox_grid, outbox_row, outbox_grid_sender, o_message_sender, false, false) -- Destinatario
            guiGridListSetItemText(outbox_grid, outbox_row, outbox_grid_subject, o_message_subject, false, false) -- Asunto
        end
        guiGridListSetSelectedItem(outbox_grid, 0, 1)
    end
    if not (outbox_message_datetitle_label) then
        -- Etiquetas estáticas mostrando fecha y destinatario
        outbox_message_datetitle_label = guiCreateLabel(0.02, 0.4, 0.96, 0.1, "Fecha enviada:", true, outbox_tab)
        guiSetFont(outbox_message_datetitle_label, "default-bold-small")
        outbox_message_date_label = guiCreateLabel(0.185, 0.4, 0.96, 0.1, tostring(outbox_table[1][2]), true, outbox_tab)

        outbox_message_totitle_label = guiCreateLabel(0.5, 0.4, 0.96, 0.1, "Para:", true, outbox_tab)
        guiSetFont(outbox_message_totitle_label, "default-bold-small")
        outbox_message_from_label = guiCreateLabel(0.575, 0.4, 0.45, 0.1, tostring(outbox_table[1][3]), true, outbox_tab)

        outbox_message_subjecttitle_label = guiCreateLabel(0.02, 0.45, 0.96, 0.1, "Asunto:", true, outbox_tab)
        guiSetFont(outbox_message_subjecttitle_label, "default-bold-small")
        outbox_message_subject_label = guiCreateLabel(0.115, 0.45, 0.8, 0.1, tostring(outbox_table[1][4]), true, outbox_tab)

        -- Panel de desplazamiento mostrando el mensaje seleccionado
        outbox_message_display = guiCreateScrollPane(0.02, 0.52, 0.96, 0.34, true, outbox_tab)
        guiScrollPaneSetScrollBars(outbox_message_display, false, true)
        -- Mostrar el primer mensaje en la etiqueta de texto
        outbox_message_label = guiCreateLabel(0.02, 0.05, 0.96, 2.0, tostring(outbox_table[1][5]), true, outbox_message_display)
        guiLabelSetHorizontalAlign(outbox_message_label, "left", true)
    else
        guiSetText(outbox_message_date_label, tostring(outbox_table[1][2]))
        guiSetText(outbox_message_from_label, tostring(outbox_table[1][3]))
        guiSetText(outbox_message_subject_label, tostring(outbox_table[1][4]))
        guiSetText(outbox_message_label, tostring(outbox_table[1][5]))
    end

    addEventHandler("onClientGUIClick", outbox_grid, function(button, state)
        if (button == "left") then
            local row = tonumber(guiGridListGetSelectedItem(outbox_grid) + 1)
            activeMailOut = row
            if row > 0 then
                guiSetText(outbox_message_date_label, tostring(outbox_table[row][2]))
                guiSetText(outbox_message_from_label, tostring(outbox_table[row][3]))
                guiSetText(outbox_message_subject_label, tostring(outbox_table[row][4]))
                guiSetText(outbox_message_label, tostring(outbox_table[row][5]))
            end
        end
    end, false)

    if not (outbox_delete_mail_button) then
        -- FUNCIÓN ELIMINAR (ENVIADOS)
        outbox_delete_mail_button = guiCreateButton(0.4, 0.9, 0.2, 0.08, "Eliminar", true, outbox_tab)
        addEventHandler("onClientGUIClick", outbox_delete_mail_button, function()
            local msg = outbox_table[activeMailOut]
            if msg and msg[2] ~= "" then
                triggerServerEvent("deleteOutboxMessage", localPlayer, msg[1], accountName)
            end
        end, false)
    end
end
addEvent("showOutbox", true)
addEventHandler("showOutbox", localPlayer, show_outbox)

function invalid_address()
    guiSetText(new_message_to_input, "¡Dirección no encontrada!")
end
addEvent("invalidAddress", true)
addEventHandler("invalidAddress", localPlayer, invalid_address)

function c_send_message()
    guiSetSelectedTab(email_tab_panel, outbox_tab)
end
addEvent("c_sendMessage", true)
addEventHandler("c_sendMessage", localPlayer, c_send_message)

function compose_mail(address, title, text)
    prepared_mail = { address, title, text }
    openEmailWindow()
end
