wMonitor, monitorList, bRemove, bCancel = nil

function showMonitorWindow(content, ableToRemove)
	if wMonitor then
		destroyElement(wMonitor)
		wMonitor = nil
	end
	
	local width, height = 635, 436
	local scrWidth, scrHeight = guiGetScreenSize()
	local x = scrWidth/2 - (width/2)
	local y = scrHeight/2 - (height/2)
	
	wMonitor = guiCreateWindow(x, y, width, height, "Monitor Admin v1.0", false)
	guiWindowSetSizable(wMonitor, false)
	monitorList = guiCreateGridList(9, 26, 617, 375, false, wMonitor)
	local column = guiGridListAddColumn(monitorList, "Usuario", 0.2)
	local column2 = guiGridListAddColumn(monitorList, "Nombre", 0.25)
	local column3 = guiGridListAddColumn(monitorList, "Razón", 1)
	
	for row, value in ipairs(content) do
		local row = guiGridListAddRow(monitorList)
		guiGridListSetItemText(monitorList, row, column, value[1], false, false)
		guiGridListSetItemText(monitorList, row, column2, value[2], false, false)
		guiGridListSetItemText(monitorList, row, column3, value[3], false, false)
	end
	
	bRemove = guiCreateButton(10, 405, 201, 22, "ELIMINAR", false, wMonitor)
	bEdit = guiCreateButton(211, 405, 214, 22, "EDITAR", false, wMonitor)
	bCancel = guiCreateButton(425, 405, 201, 22, "CANCELAR", false, wMonitor)
	
	if (ableToRemove) then
		addEventHandler("onClientGUIClick", bRemove, removePlayerFromList, false)
		addEventHandler("onClientGUIClick", bEdit, editPlayerFromList, false)
	else
		guiSetEnabled(bRemove, false)
		guiSetEnabled(bEdit, false)
	end
	
	addEventHandler("onClientGUIClick", bCancel, closeMonitor, false)
	addEventHandler("onClientGUIDoubleClick", monitorList, copyMonitorToClipboard, false)
	showCursor(true)
end
addEvent("onMonitorPopup", true)
addEventHandler("onMonitorPopup", root, showMonitorWindow)

function removePlayerFromList(button, state)
	if button == "left" and state == "up" then
		local row, col = guiGridListGetSelectedItem(monitorList)
		
		if (row == -1) or (col == -1) then
			outputChatBox("¡Por favor selecciona un jugador primero!", 255, 0, 0)
		else
			local name = tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 2))
			local player = getPlayerFromName(name:gsub(" ", "_"))
			if player then
				triggerServerEvent("monitor:remove", player)
			else
				outputChatBox("No existe tal jugador (ya no)...", 255, 0, 0)
			end
		end
	end
end

function editPlayerFromList(button, state)
	if button == "left" and state == "up" then
		local row, col = guiGridListGetSelectedItem(monitorList)
		if (row == -1) or (col == -1) then
			outputChatBox("¡Por favor selecciona un jugador primero!", 255, 0, 0)
		else
			local name = tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 2))
			local player = getPlayerFromName(name:gsub(" ", "_"))
			if player then
				showMonitorEdit(tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 1)), tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 2)), tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 3)))
			else
				outputChatBox("No existe tal jugador (ya no)...", 255, 0, 0)
			end
		end
	end
end

function copyMonitorToClipboard(button, state)
	if button == "left" and state == "up" then
		local row, col = guiGridListGetSelectedItem(monitorList)
		if (row == -1) or (col == -1) then
			outputChatBox("¡Por favor selecciona un jugador primero!", 255, 0, 0)
		else
			local name = tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 2))
			local player = getPlayerFromName(name:gsub(" ", "_"))
			if player then
				if setClipboard(tostring(guiGridListGetItemText(monitorList, guiGridListGetSelectedItem(monitorList), 3))) then
					outputChatBox("Contenido del monitor copiado al portapapeles.")
				end
			else
				outputChatBox("No existe tal jugador (ya no)...", 255, 0, 0)
			end
		end
	end
end

function closeMonitor(button, state)
	if button == "left" and state == "up" then
		destroyElement(wMonitor)
		wMonitor = nil
		showCursor(false)
	end
end

local guiLogIn = nil

function showoMonitorAdd()
	if guiLogIn then
		return
	end
	local screenwidth, screenheight = guiGetScreenSize()
	
	local Width = 250
	local Height = 150
	local X = (screenwidth - Width) / 2
	local Y = (screenheight - Height) / 2
	
	guiLogIn = guiCreateWindow(X, Y, Width, Height, "Añadir alguien al sistema de monitoreo", false)
	
	guiUserLabel = guiCreateLabel(0.05, 0.15, 0.9, 0.2, "Usuario exacto:", true, guiLogIn)
	guiUserNameEdit = guiCreateEdit(0.05, 0.25, 0.9, 0.2, "", true, guiLogIn)
	guiPasswordLabel = guiCreateLabel(0.05, 0.45, 0.9, 0.2, "Razón:", true, guiLogIn)
	guiPasswordEdit = guiCreateEdit(0.05, 0.55, 0.9, 0.2, "", true, guiLogIn)

	guiLogInBackButton = guiCreateButton(0.15, 0.8, 0.3, 0.2, "Cancelar", true, guiLogIn)
	guiLogInSubmitButton = guiCreateButton(0.55, 0.8, 0.3, 0.2, "Siguiente", true, guiLogIn)
 	
	guiSetInputEnabled(true)
	addEventHandler("onClientGUIClick", guiLogInBackButton, function(button, state)
		if (button == "left") then
			destroyElement(guiLogIn)
			guiSetInputEnabled(false)
			guiLogIn = nil
		end
	end, false)
	
	addEventHandler("onClientGUIClick", guiLogInSubmitButton, function(button, state)
		if (button == "left") then
			triggerServerEvent("monitor:add", localPlayer, guiGetText(guiUserNameEdit), guiGetText(guiPasswordEdit))
			destroyElement(guiLogIn)
			guiSetInputEnabled(false)
			guiLogIn = nil
		end
	end, false)
end
addEvent("monitor:oadd", true)
addEventHandler("monitor:oadd", root, showoMonitorAdd)

function showoMonitorAdd2()
	if guiLogIn then
		return
	end
	local screenwidth, screenheight = guiGetScreenSize()
	
	local Width = 240
	local Height = 79
	local X = (screenwidth - Width) / 2
	local Y = (screenheight - Height) / 2
	
	guiSetInputEnabled(true)
	guiLogIn = guiCreateWindow(X, Y, Width, Height, "Monitor Admin", false)
	guiWindowSetSizable(guiLogIn, false)
	guiUserLabel = guiCreateLabel(11, 22, 64, 22, "Usuario:", false, guiLogIn)
	guiLabelSetVerticalAlign(guiUserLabel, "center")
	guiLabelSetHorizontalAlign(guiUserLabel, "center", false)
	guiSetFont(guiUserLabel, "default-bold-small")
	guiUserNameEdit = guiCreateEdit(81, 22, 150, 22, "", false, guiLogIn)
	guiLogInBackButton = guiCreateButton(11, 50, 109, 20, "Cancelar", false, guiLogIn)
	guiLogInSubmitButton = guiCreateButton(120, 50, 111, 20, "Siguiente", false, guiLogIn)
	
	addEventHandler("onClientGUIClick", guiLogInBackButton, function(button, state)
		if (button == "left") then
			destroyElement(guiLogIn)
			guiSetInputEnabled(false)
			guiLogIn = nil
		end
	end, false)
	
	addEventHandler("onClientGUIClick", guiLogInSubmitButton, function(button, state)
		if (button == "left") then
			triggerServerEvent("monitor:checkUsername", localPlayer, guiGetText(guiUserNameEdit))
			destroyElement(guiLogIn)
			guiSetInputEnabled(false)
			guiLogIn = nil
		end
	end, false)
end
addEvent("monitor:oadd2", true)
addEventHandler("monitor:oadd2", root, showoMonitorAdd2)

function showMonitorEdit(username, charname, monitorContent)
	guiSetInputEnabled(true)
	
	local screenwidth, screenheight = guiGetScreenSize()
	local Width = 420
	local Height = 165
	local X = (screenwidth - Width) / 2
	local Y = (screenheight - Height) / 2
	
	wMonitorEdit = guiCreateWindow(X, Y, Width, Height, "Monitor Admin en " .. charname .. " (" .. username .. ")", false)
	guiWindowSetSizable(wMonitorEdit, false)
	mMonitorContent = guiCreateMemo(9, 25, 402, 113, monitorContent, false, wMonitorEdit)
	bSave1 = guiCreateButton(9, 138, 201, 21, "GUARDAR", false, wMonitorEdit)
	bCancel1 = guiCreateButton(210, 138, 201, 21, "CANCELAR", false, wMonitorEdit)
	addEventHandler("onClientGUIClick", bCancel1, function(button, state)
		if (button == "left") then
			destroyElement(wMonitorEdit)
			guiSetInputEnabled(false)
			wMonitorEdit = nil
		end
	end, false)
	
	addEventHandler("onClientGUIClick", bSave1, function(button, state)
		if (button == "left") then
			triggerServerEvent("monitor:onSaveEdittedMonitor", localPlayer, localPlayer, username, guiGetText(mMonitorContent), tostring(charname):gsub(" ", "_"))
			destroyElement(wMonitorEdit)
			guiSetInputEnabled(false)
			wMonitorEdit = nil
		end
	end, false)
end
