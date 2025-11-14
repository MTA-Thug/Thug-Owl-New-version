local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())

------------------------------------------
function search()
	local width = 800
	local height = 570
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	local width = 400
	local height = 250
	
	MDCGUI.window["search"] = dgsCreateWindow(x, y, width, height, "Búsqueda MDT", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["search"], "top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["search"], false)
	dgsWindowSetMovable(MDCGUI.window["search"], false)
	dgsWindowSetSizable(MDCGUI.window["search"], false)
	dgsCenterElement(MDCGUI.window["search"], false, false)
	dgsSetProperty(MDCGUI.window["search"], "titleHeight", 25)
	dgsSetProperty(MDCGUI.window["search"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["search"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["search"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["search"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.searchEdit = dgsCreateEdit(10, 10, width - 20, 40, "", false, MDCGUI.window["search"])
	dgsSetProperty(MDCGUI.searchEdit, "placeHolder", "¿Qué te gustaría buscar?")
	
	MDCGUI.searchCombo = dgsCreateComboBox(10, 60, width - 20, 40, "Selecciona un tipo de búsqueda", false, MDCGUI.window["search"])
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchcharacter") then
		local item = dgsComboBoxAddItem(MDCGUI.searchCombo, "Persona")
		dgsComboBoxSetItemData(MDCGUI.searchCombo, item, 1)
	
		local item = dgsComboBoxAddItem(MDCGUI.searchCombo, "Persona por Huella Digital")
		dgsComboBoxSetItemData(MDCGUI.searchCombo, item, 2)
	end
	
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchvehicle") then
		local item = dgsComboBoxAddItem(MDCGUI.searchCombo, "Vehículo por Matrícula")
		dgsComboBoxSetItemData(MDCGUI.searchCombo, item, 3)

		local item = dgsComboBoxAddItem(MDCGUI.searchCombo, "Vehículo por VIN")
		dgsComboBoxSetItemData(MDCGUI.searchCombo, item, 4)
	end
	
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchproperty") then
		local item = dgsComboBoxAddItem(MDCGUI.searchCombo, "Propiedad por Código Postal (ID)")
		dgsComboBoxSetItemData(MDCGUI.searchCombo, item, 5)
	end
	
	dgsSetProperty(MDCGUI.searchCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	--dgsSetProperty(MDCGUI.searchCombo, "itemColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 175)})
	
	MDCGUI.goButton = dgsCreateButton(10, 110, width - 20, 40, "Buscar", false, MDCGUI.window["search"])
	dgsSetProperty(MDCGUI.goButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.goButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.goButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.goButton, 
		function ()
			local query = dgsGetText(MDCGUI.searchEdit)
			local queryTypeItem = dgsComboBoxGetSelectedItem(MDCGUI.searchCombo)
			
			if queryTypeItem ~= -1 then
				local queryType = dgsComboBoxGetItemData(MDCGUI.searchCombo, queryTypeItem)
				dgsSetVisible(MDCGUI.window["search"], false)
				destroyElement(MDCGUI.window["search"])
			
				triggerServerEvent(resourceName .. ":search", localPlayer, tostring(query), queryType)
			end
		end
	, false)
	MDCGUI.closeButton = dgsCreateButton(10, 160, width - 20, 40, "Atrás", false, MDCGUI.window["search"])
	dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			dgsCloseWindow(MDCGUI.window["search"])
			
			triggerServerEvent(resourceName .. ":main", localPlayer)
		end
	, false)
end

function search_noresult()
	local width = 240
	local height = 140
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2

	MDCGUI.window["noresult"] = dgsCreateWindow(x, y, width, height, "Búsqueda MDT - ¡Sin Resultados!", false, MDCGUI.window["noresult"])
	dgsSetLayer(MDCGUI.window["noresult"], "top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["noresult"], false)
	dgsWindowSetMovable(MDCGUI.window["noresult"], false)
	dgsWindowSetSizable(MDCGUI.window["noresult"], false)
	dgsCenterElement(MDCGUI.window["noresult"], false, false)
	dgsSetProperty(MDCGUI.window["noresult"], "titleHeight", 25)
	dgsSetProperty(MDCGUI.window["noresult"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["noresult"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["noresult"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["noresult"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.errorLabel = dgsCreateLabel(10, 10, width - 20, 20, "¡No pudimos encontrar coincidencias para eso!", false, MDCGUI.window["noresult"])
	
	MDCGUI.closeButton = dgsCreateButton(10, 60, width - 20, 40, "Atrás", false, MDCGUI.window["noresult"])
	dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			dgsCloseWindow(MDCGUI.window["noresult"])
			search()
		end
	, false)
end

function search_error()
	local width = 240
	local height = 110
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2

	MDCGUI.window["searcherror"] = dgsCreateWindow(x, y, width, height, "Búsqueda MDT - ¡Error!", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["searcherror"], "top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["searcherror"], false)
	dgsWindowSetMovable(MDCGUI.window["searcherror"], false)
	dgsWindowSetSizable(MDCGUI.window["searcherror"], false)
	dgsCenterElement(MDCGUI.window["searcherror"], false, false)
	dgsSetProperty(MDCGUI.window["searcherror"], "titleHeight", 25)
	dgsSetProperty(MDCGUI.window["searcherror"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["searcherror"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["searcherror"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["searcherror"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.errorLabel = dgsCreateLabel(10, 10, width - 20, 20, "¡Necesitas seleccionar un tipo de búsqueda!", false, MDCGUI.window["searcherror"])
	
	MDCGUI.closeButton = dgsCreateButton(10, 60, width - 20, 40, "Atrás", false, MDCGUI.window["searcherror"])
	dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			dgsCloseWindow(MDCGUI.window["searcherror"])
			search()
		end
	)
end

------------------------------------------
addEvent(resourceName .. ":search_error", true)
addEvent(resourceName .. ":search_noresult", true)
addEventHandler(resourceName .. ":search_error", root, search_error)
addEventHandler(resourceName .. ":search_noresult", root, search_noresult)
