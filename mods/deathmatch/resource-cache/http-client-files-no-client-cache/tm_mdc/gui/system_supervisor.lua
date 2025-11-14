local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())
------------------------------------------

function system_supervisor (users, count)
	local width = 400
	local height = 400
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["systemadmin"] = dgsCreateWindow(x, y, width, height, "Supervisor del Sistema MDT", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["systemadmin"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["systemadmin"], false)
	dgsWindowSetMovable (MDCGUI.window["systemadmin"], false)
	dgsCenterElement(MDCGUI.window["systemadmin"], false, false)
	dgsSetProperty(MDCGUI.window["systemadmin"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["systemadmin"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["systemadmin"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["systemadmin"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.usersTable	= dgsCreateGridList (10, 70, width - 20, height - 90 - 60, false, MDCGUI.window["systemadmin"])
	dgsSetProperty(MDCGUI.usersTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
	dgsSetProperty(MDCGUI.usersTable, "bgColor", tocolor(8, 28, 36, 255))
	MDCGUI.userCol		= dgsGridListAddColumn(MDCGUI.usersTable, "Usuario", 0.5)
	MDCGUI.factionCol		= dgsGridListAddColumn(MDCGUI.usersTable, "Facción", 0.3)
	MDCGUI.levelCol		= dgsGridListAddColumn(MDCGUI.usersTable, "Nivel", 0.2)
	
	MDCGUI.usersRows = { }
	for i = 1, count - 1, 1 do
		if tonumber(users[ i ][ 4 ]) == getMDCAccountFaction() then
			MDCGUI.usersRows[ i ] = dgsGridListAddRow (MDCGUI.usersTable)
			dgsGridListSetItemText (MDCGUI.usersTable, MDCGUI.usersRows[ i ], MDCGUI.userCol, users[ i ][ 2 ], false, false)
			dgsGridListSetItemText (MDCGUI.usersTable, MDCGUI.usersRows[ i ], MDCGUI.factionCol, exports["factions"]:getFactionNameShort(tonumber(users[ i ][ 4 ])), false, false)
			dgsGridListSetItemText (MDCGUI.usersTable, MDCGUI.usersRows[ i ], MDCGUI.levelCol, (tonumber(users[ i ][ 3 ]) == 0 and "Oficial" or "Supervisor"), false, false)
			dgsGridListSetItemData (MDCGUI.usersTable, MDCGUI.usersRows[ i ], MDCGUI.factionCol, users[ i ][ 4 ])
			dgsGridListSetItemData (MDCGUI.usersTable, MDCGUI.usersRows[ i ], MDCGUI.userCol, users[ i ][ 1 ])
		end
	end
	
	MDCGUI.createButton = dgsCreateButton(10, 10, (width / 3) - 15, 50, "Crear Cuenta", false, MDCGUI.window["systemadmin"])
	dgsSetProperty(MDCGUI.createButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.createButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.createButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.createButton, 
		function()
			dgsSetVisible(MDCGUI.window["systemadmin"], false)
			destroyElement(MDCGUI.window["systemadmin"])
			
			create()
		end
	, false)
	
	MDCGUI.editButton = dgsCreateButton(width / 3 + 5, 10, (width / 3) - 10, 50, "Editar Cuenta", false, MDCGUI.window["systemadmin"])
	dgsSetProperty(MDCGUI.editButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.editButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.editButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.editButton, 
		function()
			local row, col = dgsGridListGetSelectedItem (MDCGUI.usersTable)
			if row ~= -1 and col ~= -1 then
				local accountID =  dgsGridListGetItemData (MDCGUI.usersTable, row, MDCGUI.userCol)
				local user =  dgsGridListGetItemText (MDCGUI.usersTable, row, MDCGUI.userCol)
				local level =  dgsGridListGetItemText (MDCGUI.usersTable, row, MDCGUI.levelCol)
				local factionID =  dgsGridListGetItemData (MDCGUI.usersTable, row, MDCGUI.factionCol)
				
				if accountID then
					edit(accountID, user, level, factionID)
					dgsCloseWindow(MDCGUI.window["systemadmin"])
				end
			else
				exports.hud:sendBottomNotification(localPlayer, "[Mobile Data Terminal]", "Debes seleccionar un usuario MDT para editar.")
			end
		end
	, false)
	
	MDCGUI.deleteButton = dgsCreateButton((width / 3 * 2) + 5, 10, (width / 3) - 15, 50, "Eliminar Cuenta", false, MDCGUI.window["systemadmin"])
	dgsSetProperty(MDCGUI.deleteButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.deleteButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.deleteButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.deleteButton,
		function()
			local row, col = dgsGridListGetSelectedItem (MDCGUI.usersTable)
			
			if row ~= -1 and col ~= -1 then
				local accountID =  dgsGridListGetItemData (MDCGUI.usersTable, row, MDCGUI.userCol)
				if accountID then
					triggerServerEvent(resourceName..":delete_account", localPlayer, accountID)
					
					dgsCloseWindow(MDCGUI.window["systemadmin"])
				end
			end
		end
	, false)
	
	MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["systemadmin"])
	dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			triggerServerEvent(resourceName..":main", localPlayer)
			
			dgsCloseWindow(MDCGUI.window["systemadmin"])
		end
	, false)
end

function create()
	local width = 400
	local height = 290
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["systemadmincreate"] = dgsCreateWindow(x, y, width, height, "MDT Crear Cuenta", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["systemadmincreate"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["systemadmincreate"], false)
	dgsWindowSetMovable (MDCGUI.window["systemadmincreate"], false)
	dgsCenterElement(MDCGUI.window["systemadmincreate"], false, false)
	dgsSetProperty(MDCGUI.window["systemadmincreate"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["systemadmincreate"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["systemadmincreate"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["systemadmincreate"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.userLabel	= dgsCreateLabel(10, 17, 70, 20, "Usuario: ", false, MDCGUI.window["systemadmincreate"])
	MDCGUI.passLabel	= dgsCreateLabel(10, 56, 100, 20, "Contraseña: ", false, MDCGUI.window["systemadmincreate"])
	MDCGUI.factionLabel	= dgsCreateLabel(10, 90, 100, 20, "Facción: ", false, MDCGUI.window["systemadmincreate"])
	MDCGUI.levelLabel	= dgsCreateLabel(10, 130, 100, 20, "Nivel: ", false, MDCGUI.window["systemadmincreate"])
	
	MDCGUI.userEdit	= dgsCreateEdit(80, 10, width - 90, 30, "", false, MDCGUI.window["systemadmincreate"])
	dgsSetProperty(MDCGUI.userEdit, "placeHolder", "Introduce el Nuevo Nombre de Usuario ((IC, ej; PO1-M_Legend-001))")
	MDCGUI.passEdit	= dgsCreateEdit(80, 50, width - 90, 30, "", false, MDCGUI.window["systemadmincreate"])
	dgsSetProperty(MDCGUI.passEdit, "placeHolder", "Introduce la Nueva Contraseña ((No uses contraseñas reales))")
	
	MDCGUI.factionCombo = dgsCreateComboBox (80, 90, width - 90, 30, "Selecciona una Facción", false, MDCGUI.window["systemadmincreate"])
	dgsSetProperty(MDCGUI.factionCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	for k, v in pairs(mdcFactions) do
		local item = dgsComboBoxAddItem(MDCGUI.factionCombo, exports["factions"]:getFactionNameShort(k))
		dgsComboBoxSetItemData(MDCGUI.factionCombo, item, k)
	end
	
	MDCGUI.levelCombo = dgsCreateComboBox (80, 130, width - 90, 30, "Selecciona un Nivel", false, MDCGUI.window["systemadmincreate"])
	dgsSetProperty(MDCGUI.levelCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsComboBoxAddItem(MDCGUI.levelCombo, "Oficial")
	dgsComboBoxAddItem(MDCGUI.levelCombo, "Supervisor")
	
	MDCGUI.editButton = dgsCreateButton(10, height - 120, width - 20, 40, "Crear", false, MDCGUI.window["systemadmincreate"])
	dgsSetProperty(MDCGUI.editButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.editButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.editButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.editButton, 
		function ()
			if source == MDCGUI.editButton then
				local user = dgsGetText(MDCGUI.userEdit)
				local pass = dgsGetText(MDCGUI.passEdit)
				local level = dgsComboBoxGetSelectedItem(MDCGUI.levelCombo)
				local faction = dgsComboBoxGetSelectedItem(MDCGUI.factionCombo)
				local factionID = dgsComboBoxGetItemData(MDCGUI.factionCombo, faction)
				
				if level < 0 then level = 0 end
				
				dgsCloseWindow(MDCGUI.window["systemadmincreate"])
		
				triggerServerEvent(resourceName .. ":create_account", localPlayer, user, pass, level, factionID)
			end
		end
	, false)
	
	MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["systemadmincreate"])
	dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			if source == MDCGUI.closeButton then
				dgsCloseWindow(MDCGUI.window["systemadmincreate"])
		
				triggerServerEvent(resourceName .. ":system_supervisor", localPlayer)
			end
		end
	, false)
end
addEvent(resourceName..":system_supervisor", true)
addEventHandler(resourceName..":system_supervisor", root, system_supervisor)


function edit(accountID, user, level, factionID)
	local width = 400
	local height = 290
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["systemadminedit"] = dgsCreateWindow(x, y, width, height, "MDT Editar Cuenta: "..user, false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["systemadminedit"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["systemadminedit"], false)
	dgsWindowSetMovable (MDCGUI.window["systemadminedit"], false)
	dgsCenterElement(MDCGUI.window["systemadminedit"], false, false)
	dgsSetProperty(MDCGUI.window["systemadminedit"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["systemadminedit"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["systemadminedit"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["systemadminedit"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.userLabel	= dgsCreateLabel(10, 17, 70, 20, "Usuario: ", false, MDCGUI.window["systemadminedit"])
	MDCGUI.passLabel	= dgsCreateLabel(10, 56, 100, 20, "Contraseña: ", false, MDCGUI.window["systemadminedit"])
	MDCGUI.factionLabel	= dgsCreateLabel(10, 90, 100, 20, "Facción: ", false, MDCGUI.window["systemadminedit"])
	MDCGUI.levelLabel	= dgsCreateLabel(10, 130, 100, 20, "Nivel: ", false, MDCGUI.window["systemadminedit"])
	
	MDCGUI.userEdit	= dgsCreateEdit(80, 10, width - 90, 30, user, false, MDCGUI.window["systemadminedit"])
	dgsSetProperty(MDCGUI.userEdit, "placeHolder", "Introduce el Nuevo Nombre de Usuario ((IC, ej; PO1-M_Legend-001))")
	MDCGUI.passEdit	= dgsCreateEdit(80, 50, width - 90, 30, "", false, MDCGUI.window["systemadminedit"])
	dgsSetProperty(MDCGUI.passEdit, "placeHolder", "Introduce la Nueva Contraseña ((No uses contraseñas reales))")
	
	MDCGUI.factionCombo = dgsCreateComboBox (80, 90, width - 90, 30, factionID, false, MDCGUI.window["systemadminedit"])
	dgsSetProperty(MDCGUI.factionCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	for k, v in pairs(mdcFactions) do
		local item = dgsComboBoxAddItem(MDCGUI.factionCombo, exports["factions"]:getFactionNameShort(k))
		dgsComboBoxSetItemData(MDCGUI.factionCombo, item, k)
		
		if k == tonumber(factionID) then
			dgsComboBoxSetSelectedItem(MDCGUI.factionCombo, item)
		end
	end
	
	MDCGUI.levelCombo = dgsCreateComboBox (80, 130, width - 90, 30, level, false, MDCGUI.window["systemadminedit"])
	dgsSetProperty(MDCGUI.levelCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsComboBoxAddItem(MDCGUI.levelCombo, "Oficial")
	dgsComboBoxAddItem(MDCGUI.levelCombo, "Supervisor")
	if level == "Oficial" then
		dgsComboBoxSetSelectedItem(MDCGUI.levelCombo, 1)
	else
		dgsComboBoxSetSelectedItem(MDCGUI.levelCombo, 2)
	end
	
	MDCGUI.editButton = dgsCreateButton(10, height - 120, width - 20, 40, "Guardar", false, MDCGUI.window["systemadminedit"])
	dgsSetProperty(MDCGUI.editButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.editButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.editButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.editButton, 
		function ()
			if source == MDCGUI.editButton then
				local user = dgsGetText(MDCGUI.userEdit)
				local pass = dgsGetText(MDCGUI.passEdit)
				local level = dgsComboBoxGetSelectedItem(MDCGUI.levelCombo)
				local faction = dgsComboBoxGetSelectedItem(MDCGUI.factionCombo)
				local factionID = dgsComboBoxGetItemData(MDCGUI.factionCombo, faction)
				
				dgsCloseWindow(MDCGUI.window["systemadminedit"])
		
				triggerServerEvent(resourceName .. ":edit_account", localPlayer, accountID, user, pass, level, factionID)
			end
		end
	, false)
	
	MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["systemadminedit"])
	dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			if source == MDCGUI.closeButton then
				dgsCloseWindow(MDCGUI.window["systemadminedit"])
		
				triggerServerEvent(resourceName .. ":system_supervisor", localPlayer)
			end
		end
	, false)
end
