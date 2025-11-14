

local currentObject
local currentUseData, currentMoveData, currentPickupData, currentUseDataType, currentMoveDataType, currentPickupDataType = {}, {}, {}, nil, nil, nil
function getPermissions(elemento)
	if getElementParent(getElementParent(elemento)) == getResourceRootElement(getThisResource()) then
		local perm = getElementData(elemento, "worlditem.permissions")
		if perm then
			return perm
		else
			return getPermissionsFromDB(elemento)
		end
	end
	return false
end

function itemPropertiesGUI(objeto)
	if not objeto then return end
	if canEditItemProperties(localPlayer, objeto) then
		currentObject = objeto
		currentUseData, currentMoveData, currentPickupData, currentUseDataType, currentMoveDataType, currentPickupDataType = {}, {}, {}, nil, nil, nil
		if propertiesWindow then
			destroyElement(propertiesWindow)
		end

		GUIEditor = {
		    tab = {},
		    tabpanel = {},
		    label = {},
		    button = {},
		    combobox = {},
		    checkbox = {}
		}
		
		local sx, sy = guiGetScreenSize()
		local w, h = 332, 391
		local x = (sx/2)-(w/2)
		local y = (sy/2)-(h/2)
		propertiesWindow = guiCreateWindow(x, y, w, h, "Propiedades del ítem", false)
		guiWindowSetSizable(propertiesWindow, false)

		-- obtener datos
		local id = tonumber(getElementData(objeto, "id")) or 0
		local itemID = tonumber(getElementData(objeto, "itemID")) or 0
		local itemValue = getElementData(objeto, "itemValue")
		local metadata = getElementData(objeto, "metadata") or {}
		local creator = tonumber(getElementData(objeto, "creator")) or 0
		local createdDate = getElementData(objeto, "createdDate")
		local protected = getElementData(objeto, "protected")
		local useExactValues = getElementData(objeto, "useExactValues")
		permissions = getPermissions(objeto) or {}
		--outputDebugString("#permissions = "..tostring(#permissions))
		local itemName = tostring(exports.global:getItemName(itemID, itemValue, metadata))

		if protected and protected ~= 0 then
			protected = true
		else
			protected = false
		end
		local protectedText = ""
		if protected then
			protectedText = "Sí"
		else
			protectedText = "No"
		end

		local creatorName = tostring(creator)

		if createdDate then
			createdDateText = tostring(createdDate)
		else	
			createdDateText = "Desconocida"
		end

		local itemValueText
		if not itemValue then
			itemValueText = ""
		else
			if exports["item-system"]:getItemHideItemValue(itemID) then
				if exports.integration:isPlayerTrialAdmin(localPlayer) and exports.global:isStaffOnDuty(localPlayer) or exports.integration:isPlayerScripter(localPlayer) and exports.global:isStaffOnDuty(localPlayer) then
					itemValueText = tostring(itemValue).." (oculto)"
				else
					itemValueText = "(oculto)"
				end
			else
				itemValueText = tostring(itemValue)
			end
		end

		GUIEditor.button[4] = guiCreateButton(158, 354, 164, 27, "Guardar", false, propertiesWindow)
		GUIEditor.button[5] = guiCreateButton(9, 354, 147, 27, "Cancelar", false, propertiesWindow)
			addEventHandler("onClientGUIClick", GUIEditor.button[5], hideItemPropertiesGUI, false)
			addEventHandler("onClientGUIClick", GUIEditor.button[4], saveItemProperties, false)

		GUIEditor.tabpanel[1] = guiCreateTabPanel(9, 27, 314, 323, false, propertiesWindow)

		GUIEditor.tab[1] = guiCreateTab("Detalles", GUIEditor.tabpanel[1])

		GUIEditor.label[1] = guiCreateLabel(7, 8, 300, 19, itemName, false, GUIEditor.tab[1])
		guiSetFont(GUIEditor.label[1], "default-bold-small")
		
		local itemIDtext = "ID del ítem: "..tostring(itemID)
		local itemName2 = exports.global:getItemName(itemID)
		if(itemName ~= itemName2) then
			itemIDtext = "ID del ítem: "..tostring(itemID).." ("..tostring(exports.global:getItemName(itemID))..")"
		end
		GUIEditor.label[10] = guiCreateLabel(7, 32, 299, 21, tostring(itemIDtext), false, GUIEditor.tab[1])
		GUIEditor.label[11] = guiCreateLabel(7, 53, 299, 21, "Valor del ítem: "..itemValueText, false, GUIEditor.tab[1])

		GUIEditor.label[2] = guiCreateLabel(7, 74, 299, 21, "Colocado por: "..creatorName, false, GUIEditor.tab[1])
		GUIEditor.label[3] = guiCreateLabel(7, 95, 299, 21, "Fecha de colocación: "..createdDateText, false, GUIEditor.tab[1])
		GUIEditor.label[4] = guiCreateLabel(7, 116, 299, 21, "Protegido: "..protectedText, false, GUIEditor.tab[1])
		GUIEditor.checkbox[1] = guiCreateCheckBox(7, 137, 299, 21, "Usar posición exacta", useExactValues, false, GUIEditor.tab[1])

		GUIEditor.tab[2] = guiCreateTab("Permisos", GUIEditor.tabpanel[1])

		GUIEditor.label[5] = guiCreateLabel(9, 11, 46, 18, "Usar:", false, GUIEditor.tab[2])

		GUIEditor.button[1] = guiCreateButton(62, 35, 240, 25, "Definir", false, GUIEditor.tab[2])
			addEventHandler("onClientGUIClick", GUIEditor.button[1], 
				function ()
					local num = 1
					local action = "use"
					local type
					local text = guiComboBoxGetItemText(GUIEditor.combobox[num], guiComboBoxGetSelected(GUIEditor.combobox[num]) or 1)
					for k,v in ipairs(permissionTypes) do
						if v[1] == text then
							type = v[2]
							break
						end
					end
					local oldData
					if permissions[action] == type then
						oldData = permissions[action.."Data"]
					end 	
					showDataSet(type, action, oldData)
				end
			, false)

		GUIEditor.button[2] = guiCreateButton(62, 99, 240, 25, "Definir", false, GUIEditor.tab[2])
			addEventHandler("onClientGUIClick", GUIEditor.button[2], 
				function ()
					local num = 2
					local action = "move"
					local type
					local text = guiComboBoxGetItemText(GUIEditor.combobox[num], guiComboBoxGetSelected(GUIEditor.combobox[num]) or 1)
					for k,v in ipairs(permissionTypes) do
						if v[1] == text then
							type = v[2]
							break
						end
					end
					local oldData
					if permissions[action] == type then
						oldData = permissions[action.."Data"]
					end 	
					showDataSet(type, action, oldData)
				end
			, false)

		GUIEditor.button[3] = guiCreateButton(62, 166, 240, 25, "Definir", false, GUIEditor.tab[2])
			addEventHandler("onClientGUIClick", GUIEditor.button[3], 
				function ()
					local num = 3
					local action = "pickup"
					local type
					local text = guiComboBoxGetItemText(GUIEditor.combobox[num], guiComboBoxGetSelected(GUIEditor.combobox[num]) or 1)
					for k,v in ipairs(permissionTypes) do
						if v[1] == text then
							type = v[2]
							break
						end
					end
					local oldData = nil
					if permissions[action] == type then
						oldData = permissions[action.."Data"]
					end 	
					showDataSet(type, action, oldData)
				end
			, false)

		GUIEditor.combobox[1] = guiCreateComboBox(60, 9, 244, 115, "", false, GUIEditor.tab[2])
			for k,v in ipairs(permissionTypes) do
				local row = guiComboBoxAddItem(GUIEditor.combobox[1], v[1])
				if v[2] == permissions.use then
					guiComboBoxSetSelected(GUIEditor.combobox[1], row)
					if v[3] then
						guiSetVisible(GUIEditor.button[1], true)
					else
						guiSetVisible(GUIEditor.button[1], false)
					end
				end
			end
			addEventHandler("onClientGUIComboBoxAccepted", GUIEditor.combobox[1], 
				function ()
					local num = 1
					local combo = GUIEditor.combobox[num]
					local btn = GUIEditor.button[num]
					local name = guiComboBoxGetItemText(combo, guiComboBoxGetSelected(combo))
					for k,v in ipairs(permissionTypes) do
						if name == v[1] then
							if v[3] then
								guiSetVisible(btn, true)
							else
								guiSetVisible(btn, false)
							end
							break
						end
					end
				end
			, false)
		GUIEditor.combobox[2] = guiCreateComboBox(60, 73, 244, 115, "", false, GUIEditor.tab[2])
			for k,v in ipairs(permissionTypes) do
				local row = guiComboBoxAddItem(GUIEditor.combobox[2], v[1])
				if v[2] == permissions.move then
					guiComboBoxSetSelected(GUIEditor.combobox[2], row)
					if v[3] then
						guiSetVisible(GUIEditor.button[2], true)
					else
						guiSetVisible(GUIEditor.button[2], false)
					end
				end
			end
			addEventHandler("onClientGUIComboBoxAccepted", GUIEditor.combobox[2], 
				function ()
					local num = 2
					local combo = GUIEditor.combobox[num]
					local btn = GUIEditor.button[num]
					local name = guiComboBoxGetItemText(combo, guiComboBoxGetSelected(combo))
					for k,v in ipairs(permissionTypes) do
						if name == v[1] then
							if v[3] then
								guiSetVisible(btn, true)
							else
								guiSetVisible(btn, false)
							end
							break
						end
					end
				end
			, false)
		GUIEditor.combobox[3] = guiCreateComboBox(60, 138, 244, 115, "", false, GUIEditor.tab[2])
			for k,v in ipairs(permissionTypes) do
				local row = guiComboBoxAddItem(GUIEditor.combobox[3], v[1])
				if v[2] == permissions.pickup then
					guiComboBoxSetSelected(GUIEditor.combobox[3], row)
					if v[3] then
						guiSetVisible(GUIEditor.button[3], true)
					else
						guiSetVisible(GUIEditor.button[3], false)
					end
				end
			end
			addEventHandler("onClientGUIComboBoxAccepted", GUIEditor.combobox[3], 
				function ()
					local num = 3
					local combo = GUIEditor.combobox[num]
					local btn = GUIEditor.button[num]
					local name = guiComboBoxGetItemText(combo, guiComboBoxGetSelected(combo))
					for k,v in ipairs(permissionTypes) do
						if name == v[1] then
							if v[3] then
								guiSetVisible(btn, true)
							else
								guiSetVisible(btn, false)
							end
							break
						end
					end
				end
			, false)

		GUIEditor.label[6] = guiCreateLabel(9, 75, 46, 18, "Mover:", false, GUIEditor.tab[2])
		GUIEditor.label[7] = guiCreateLabel(9, 140, 46, 18, "Recoger:", false, GUIEditor.tab[2])
		GUIEditor.label[8] = guiCreateLabel(9, 239, 296, 56, "Estas configuraciones definen quién puede usar, mover y recoger este ítem. El personaje que dejó el ítem, los administradores y cualquiera con llave del interior pueden editar estas configuraciones. Los ítems marcados como 'protegidos' por un administrador no pueden ser movidos o recogidos hasta que sean desprotegidos por un administrador.", false, GUIEditor.tab[2])
		guiSetFont(GUIEditor.label[8], "default-small")
		guiLabelSetHorizontalAlign(GUIEditor.label[8], "left", true)
		GUIEditor.label[9] = guiCreateLabel(9, 204, 112, 18, "Protegido: "..protectedText, false, GUIEditor.tab[2])
		
		local newCreatorName
		for k,v in ipairs(getElementsByType("player")) do
			local dbid = tonumber(getElementData(v, "dbid")) or 0
			if dbid == creator then
				newCreatorName = getPlayerName(v):gsub("_", " ")
				break
			end
		end
		if newCreatorName then
			guiSetText(GUIEditor.label[2], "Colocado por: "..newCreatorName)
		end
		triggerServerEvent("item-world:getItemPropertiesData", getResourceRootElement(), objeto)
	end
end
addEvent("showItemProperties", true)
addEventHandler("showItemProperties", root, itemPropertiesGUI)

function hideItemPropertiesGUI()
	if propertiesWindow then
		if isElement(propertiesWindow) then
			destroyElement(propertiesWindow)
		end
		propertiesWindow = nil
	end
	currentObject = nil
	currentUseData, currentMoveData, currentPickupData, currentUseDataType, currentMoveDataType, currentPickupDataType = {}, {}, {}, nil, nil, nil
end

function itemPropertiesGUIFillData(objeto, creatorName, createdDate, protected)
	if currentObject == objeto then
		if creatorName and isElement(GUIEditor.label[2]) then
			guiSetText(GUIEditor.label[2], "Colocado por: "..creatorName:gsub("_", " "))
		end
		if isElement(GUIEditor.label[3]) then
			if createdDate then
				createdDate = tostring(createdDate)
			else	
				createdDate = "Desconocida"
			end
			guiSetText(GUIEditor.label[3], "Fecha de colocación: "..createdDate)
		end
		if isElement(GUIEditor.label[4]) then
			if protected then
				protected = "Sí"
			else
				protected = "No"
			end
			guiSetText(GUIEditor.label[4], "Protegido: "..protected)
			guiSetText(GUIEditor.label[9], "Protegido: "..protected)
		end		
	end
end
addEvent("item-world:fillItemPropertiesGUI", true)
addEventHandler("item-world:fillItemPropertiesGUI", getResourceRootElement(), itemPropertiesGUIFillData)


function trim(s)
	s = s:gsub("^%s*(.-)%s*$", "%1")
	s = s:gsub("\n", "")
	return s
end

function saveItemProperties(button, state)	
	local object = currentObject
	if not object then return end
	
	local useText = guiComboBoxGetItemText(GUIEditor.combobox[1], guiComboBoxGetSelected(GUIEditor.combobox[1]) or 1)
	local moveText = guiComboBoxGetItemText(GUIEditor.combobox[2], guiComboBoxGetSelected(GUIEditor.combobox[2]) or 1)
	local pickupText = guiComboBoxGetItemText(GUIEditor.combobox[3], guiComboBoxGetSelected(GUIEditor.combobox[3]) or 1)
	local useExactValueChecked = guiCheckBoxGetSelected( GUIEditor.checkbox[1] )

	local use, move, pickup
	local useData, moveData, pickupData = {}, {}, {}
	for k,v in ipairs(permissionTypes) do
		if v[1] == useText then
			use = v[2]
			if v[3] then
				useData = currentUseData or {}
			end
		end
		if v[1] == moveText then
			move = v[2]
			if v[3] then
				moveData = currentMoveData or {}
			end
		end
		if v[1] == pickupText then
			pickup = v[2]
			if v[3] then
				pickupData = currentPickupData or {}
			end
		end	
	end

	triggerServerEvent("item-world:saveItemProperties", getResourceRootElement(), object, use, useData, move, moveData, pickup, pickupData, useExactValueChecked)
	
	hideItemPropertiesGUI()
end
function showDataSet(type, action, oldData)
	if dataWindow then
		if isElement(dataWindow) then
			destroyElement(dataWindow)
		end
		dataWindow = nil
	end

	dataAction = action

	local newData = {}

	local currentData
	if action == "use" then
		currentData = currentUseData
		currentDataType = currentUseDataType
	elseif action == "move" then
		currentData = currentMoveData
		currentDataType = currentMoveDataType
	elseif action == "pickup" then
		currentData = currentPickupData
		currentDataType = currentPickupDataType
	end

	if type == 4 then --facciones
		local sx, sy = guiGetScreenSize()
		local w, h = 385, 445
		local x = (sx/2)-(w/2)
		local y = (sy/2)-(h/2)
		dataWindow = guiCreateWindow(x, y, w, h, "Seleccionar facciones", false)
		guiWindowSetSizable(dataWindow, false)

		inputCharName = guiCreateEdit(9, 50, 276, 27, "", false, dataWindow)
		local btnAdd = guiCreateButton(288, 52, 88, 25, "Agregar", false, dataWindow)
		feedbackLabel = guiCreateLabel(12, 26, 361, 22, "Ingrese el nombre o ID de una facción para agregar.", false, dataWindow)
		inputGridlist = guiCreateGridList(9, 88, 367, 265, false, dataWindow)
			guiGridListAddColumn(inputGridlist, "ID", 0.1)
			guiGridListAddColumn(inputGridlist, "Facción", 0.8)
		
		local btnSave = guiCreateButton(10, 401, 366, 31, "Establecer datos", false, dataWindow)
		local btnRemove = guiCreateButton(9, 357, 116, 30, "Eliminar seleccionado", false, dataWindow)
		local btnRemoveAll = guiCreateButton(130, 357, 116, 30, "Eliminar todos", false, dataWindow)

		addEventHandler("onClientGUIClick", btnAdd, 
			function ()
				local faction = guiGetText(inputCharName)
				if faction then
					local factionID, factionName
					if tonumber(faction) then --si es número (ID de facción)
						factionID = tonumber(faction)
						factionName = exports.factions:getFactionName(factionID)
					else --nombre de facción
						factionID = exports.factions:getFactionIDFromName(faction)
						factionName = faction
					end

					if factionID and factionName then
						local alreadyAdded = false
						local rows = guiGridListGetRowCount(inputGridlist) - 1

						if rows > 50 then
							guiSetText(feedbackLabel, "Demasiadas entradas.")
							guiLabelSetColor(feedbackLabel, 255, 0, 0)							
						else
							local i = 0
							while i <= rows do
								if(tonumber(guiGridListGetItemText(inputGridlist, i, 1)) == factionID) then
									alreadyAdded = true
									break
								end
								i = i + 1
							end

							if alreadyAdded then
								guiSetText(inputCharName, "")
								guiSetText(feedbackLabel, "Ingrese el nombre o ID de una facción para agregar.")
								guiLabelSetColor(feedbackLabel, 255, 255, 255)
							else
								local row = guiGridListAddRow(inputGridlist)
								guiGridListSetItemText(inputGridlist, row, 1, tostring(factionID), false, true)
								guiGridListSetItemText(inputGridlist, row, 2, tostring(factionName), false, true)
								guiSetText(inputCharName, "")
								guiSetText(feedbackLabel, "Ingrese el nombre o ID de una facción para agregar.")
								guiLabelSetColor(feedbackLabel, 255, 255, 255)
							end
						end
					else
						guiSetText(feedbackLabel, "No encontrado.")
						guiLabelSetColor(feedbackLabel, 255, 0, 0)
					end
				else
					guiSetText(feedbackLabel, "Ingrese el nombre o ID de una facción para agregar.")
					guiLabelSetColor(feedbackLabel, 255, 255, 255)					
				end
			end
		, false)	

		addEventHandler("onClientGUIClick", btnRemove, 
			function ()
				local row, column = guiGridListGetSelectedItem(inputGridlist)
				if(row >= 0) then
					guiGridListRemoveRow(inputGridlist, row)
				end
			end
		, false)		

		addEventHandler("onClientGUIClick", btnRemoveAll, 
			function ()
				guiGridListClear(inputGridlist)
			end
		, false)

		addEventHandler("onClientGUIClick", btnSave, 
			function ()
				local newData = {}
				local rows = guiGridListGetRowCount(inputGridlist) - 1
				local i = 0
				while i <= rows do
					local faction = tonumber(guiGridListGetItemText(inputGridlist, i, 1))
					table.insert(newData, faction)
					i = i + 1
				end

				outputConsole(tostring(toJSON(newData)))

				if dataAction == "use" then
					currentUseData = newData
					currentUseDataType = type
				elseif dataAction == "move" then
					currentMoveData = newData
					currentMoveDataType = type
				elseif dataAction == "pickup" then
					currentPickupData = newData
					currentPickupDataType = type
				end
				hideDataSet()
			end
		, false)

		guiSetInputMode("no_binds_when_editing")

		if currentData and currentDataType == type then
			for k, v in ipairs(currentData) do
				local factionID = tonumber(v)
				local factionName = exports.factions:getFactionName(factionID)
				local row = guiGridListAddRow(inputGridlist)
				guiGridListSetItemText(inputGridlist, row, 1, tostring(factionID), false, true)
				guiGridListSetItemText(inputGridlist, row, 2, tostring(factionName), false, false)
			end
		elseif oldData then
			for k, v in ipairs(oldData) do
				local factionID = tonumber(v)
				local factionName = exports.factions:getFactionName(factionID)
				local row = guiGridListAddRow(inputGridlist)
				guiGridListSetItemText(inputGridlist, row, 1, tostring(factionID), false, true)
				guiGridListSetItemText(inputGridlist, row, 2, tostring(factionName), false, false)
			end
		end

	elseif type == 5 then --personajes
		local sx, sy = guiGetScreenSize()
		local w, h = 385, 445
		local x = (sx/2)-(w/2)
		local y = (sy/2)-(h/2)
		dataWindow = guiCreateWindow(x, y, w, h, "Seleccionar personajes", false)
		guiWindowSetSizable(dataWindow, false)

		inputCharName = guiCreateEdit(9, 50, 276, 27, "", false, dataWindow)
		local btnAdd = guiCreateButton(288, 52, 88, 25, "Agregar", false, dataWindow)
		feedbackLabel = guiCreateLabel(12, 26, 361, 22, "Ingrese el nombre de un personaje para agregar.", false, dataWindow)
		inputGridlist = guiCreateGridList(9, 88, 367, 265, false, dataWindow)
			guiGridListAddColumn(inputGridlist, "Nombre del Personaje", 0.9)
		
		local btnSave = guiCreateButton(10, 401, 366, 31, "Establecer datos", false, dataWindow)
		local btnRemove = guiCreateButton(9, 357, 116, 30, "Eliminar seleccionado", false, dataWindow)
		local btnRemoveAll = guiCreateButton(130, 357, 116, 30, "Eliminar todos", false, dataWindow)

		addEventHandler("onClientGUIClick", btnAdd, 
			function ()
				local charname = guiGetText(inputCharName)
				if charname then
					local alreadyAdded = false
					local rows = guiGridListGetRowCount(inputGridlist) - 1

					if rows > 50 then
						guiSetText(feedbackLabel, "Demasiadas entradas.")
						guiLabelSetColor(feedbackLabel, 255, 0, 0)					
					else
						local i = 0
						while i <= rows do
							if(guiGridListGetItemText(inputGridlist, i, 1) == charname) then
								alreadyAdded = true
								break
							end
							i = i + 1
						end

						if alreadyAdded then
							guiSetText(inputCharName, "")
							guiSetText(feedbackLabel, "Ingrese el nombre de un personaje para agregar.")
							guiLabelSetColor(feedbackLabel, 255, 255, 255)
						else
							local row = guiGridListAddRow(inputGridlist)
							guiGridListSetItemText(inputGridlist, row, 1, tostring(charname), false, false)
							guiSetText(inputCharName, "")
							guiSetText(feedbackLabel, "Ingrese el nombre de un personaje para agregar.")
							guiLabelSetColor(feedbackLabel, 255, 255, 255)
						end
					end
				else
					guiSetText(feedbackLabel, "Ingrese el nombre de un personaje para agregar.")
					guiLabelSetColor(feedbackLabel, 255, 255, 255)
				end
			end
		, false)	

		addEventHandler("onClientGUIClick", btnRemove, 
			function ()
				local row, column = guiGridListGetSelectedItem(inputGridlist)
				if(row >= 0) then
					guiGridListRemoveRow(inputGridlist, row)
				end
			end
		, false)		

		addEventHandler("onClientGUIClick", btnRemoveAll, 
			function ()
				guiGridListClear(inputGridlist)
			end
		, false)

		addEventHandler("onClientGUIClick", btnSave, 
			function ()
				local newData = {}
				local rows = guiGridListGetRowCount(inputGridlist) - 1
				local i = 0
				while i <= rows do
					local charname = guiGridListGetItemText(inputGridlist, i, 1)
					table.insert(newData, charname)
					i = i + 1
				end

				outputConsole(tostring(toJSON(newData)))

				if dataAction == "use" then
					currentUseData = newData
					currentUseDataType = type
				elseif dataAction == "move" then
					currentMoveData = newData
					currentMoveDataType = type
				elseif dataAction == "pickup" then
					currentPickupData = newData
					currentPickupDataType = type
				end
				hideDataSet()
			end
		, false)

		guiSetInputMode("no_binds_when_editing")

		if currentData and currentDataType == type then
			for k, v in ipairs(currentData) do
				local row = guiGridListAddRow(inputGridlist)
				guiGridListSetItemText(inputGridlist, row, 1, tostring(v), false, false)
			end
		elseif oldData then
			for k, v in ipairs(oldData) do
				local row = guiGridListAddRow(inputGridlist)
				guiGridListSetItemText(inputGridlist, row, 1, tostring(v), false, false)
			end
		end

	elseif type == 8 then --cadena de consulta
		local sx, sy = guiGetScreenSize()
		local w, h = 429, 168
		local x = (sx/2)-(w/2)
		local y = (sy/2)-(h/2)
        dataWindow = guiCreateWindow(x, y, w, h, "Escribir cadena de consulta Exciter", false)
        guiWindowSetSizable(dataWindow, false)
        local oldText = ""
        if oldData then
        	if oldData[1] then
        		oldText = tostring(oldData[1])
        	end
        end
        inputDataMemo = guiCreateMemo(13, 32, 402, 91, oldText, false, dataWindow)
        local btn = guiCreateButton(16, 126, 392, 32, "Establecer datos", false, dataWindow)
			addEventHandler("onClientGUIClick", btn, 
				function ()
					local querystring = trim(guiGetText(inputDataMemo))
					local newData = { querystring }

					outputConsole(toJSON(newData))

					if dataAction == "use" then
						currentUseData = newData
						currentUseDataType = type
					elseif dataAction == "move" then
						currentMoveData = newData
						currentMoveDataType = type
					elseif dataAction == "pickup" then
						currentPickupData = newData
						currentPickupDataType = type
					end
					hideDataSet()
				end
			, false)
		guiSetInputMode("no_binds_when_editing")

		if currentData and currentDataType == type then
			guiSetText(inputDataMemo, tostring(currentData[1]))
		elseif oldData then
			guiSetText(inputDataMemo, tostring(oldData[1]))
		end

	end
end


function hideDataSet()
	if dataWindow then
		if isElement(dataWindow) then
			destroyElement(dataWindow)
		end
		dataWindow = nil
	end
end