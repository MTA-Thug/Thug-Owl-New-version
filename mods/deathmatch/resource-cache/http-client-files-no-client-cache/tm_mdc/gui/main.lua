currentUsername = false
currentFaction = false

local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())

------------------------------------------
function getMDCAccountID()
	return getElementData(localPlayer, "mdc_account")
end

function getMDCAccountRank()
	return tonumber(getElementData(localPlayer, "mdc_supervisor"))
end

function getMDCAccountFaction()
	return tonumber(getElementData(localPlayer, "mdc_faction"))
end

function getMDCAccountUsername()
	return getElementData(localPlayer, "mdc_username")
end

function receiveMDCInfo(warrants, apb, calls, stolenVehs, impounds, speedingViolations, firearmLicenseApps, mdtLogs, confiscations, serverTime)
	if MDCGUI.window["main"] and isElement(MDCGUI.window["main"]) then
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seeapb") then
			dgsGridListClear(MDCGUI.apbTable)
			if (#apb > 0) then
				for i = 1, #apb, 1 do
					local row = dgsGridListAddRow(MDCGUI.apbTable)
					dgsGridListSetItemText(MDCGUI.apbTable, row, MDCGUI.personCol, apb[i][1]:gsub("_", " "), false, false)
					dgsGridListSetItemText(MDCGUI.apbTable, row, MDCGUI.wantedCol, apb[i][2], false, false)
					dgsGridListSetItemText(MDCGUI.apbTable, row, MDCGUI.issuedByCol, apb[i][3], false, false)
					dgsGridListSetItemText(MDCGUI.apbTable, row, MDCGUI.factionApbCol, exports["factions"]:getFactionNameShort(apb[i][5]), false, false)
					dgsGridListSetItemData(MDCGUI.apbTable, row, MDCGUI.personCol, apb[i][4])
				end
				
				addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.apbTable, function()
					local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.apbTable)
					local characterName = dgsGridListGetItemText(MDCGUI.apbTable, selectedRow, MDCGUI.personCol)
					local description = dgsGridListGetItemText(MDCGUI.apbTable, selectedRow, MDCGUI.wantedCol)
					local issuedBy = dgsGridListGetItemText(MDCGUI.apbTable, selectedRow, MDCGUI.issuedByCol)
					local id = dgsGridListGetItemData(MDCGUI.apbTable, selectedRow, MDCGUI.personCol)
					view_apb(id, characterName, description, issuedBy)
					
					dgsSetVisible(MDCGUI.window["main"], false)
					destroyElement(MDCGUI.window["main"])
				end, false)
			else
				local row = dgsGridListAddRow(MDCGUI.apbTable)
				dgsGridListSetItemText(MDCGUI.apbTable, row, MDCGUI.personCol, "Sin APBs", false, false)
			end
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seewarrant") then
			dgsGridListClear(MDCGUI.warrantTable)
			if (#warrants > 0) then
				for i = 1, #warrants, 1 do
					local row = dgsGridListAddRow(MDCGUI.warrantTable)
					dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.charCol, warrants[i][1]:gsub("_", " "), false, false)
					dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.warrantCol, warrants[i][2], false, false)
					dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.issuedCol, warrants[i][3], false, false)
					dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.factionCol, exports["factions"]:getFactionNameShort(warrants[i][4]), false, false)
				end
				
				addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.warrantTable, function()
					local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.warrantTable)
					local characterName = dgsGridListGetItemText(MDCGUI.warrantTable, selectedRow, MDCGUI.charCol)
					triggerServerEvent(resourceName .. ":search", localPlayer, characterName, 1)
					
					dgsSetVisible(MDCGUI.window["main"], false)
					destroyElement(MDCGUI.window["main"])
				end, false)
			else
				local row = dgsGridListAddRow(MDCGUI.warrantTable)
				dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.charCol, "Sin Ordenes", false, false)
			end
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "see911") then
			dgsGridListClear(MDCGUI.callsTable)
			if not calls then calls = {} end
			if (#calls > 0) then
				for i = 1, #calls, 1 do
					local row = dgsGridListAddRow(MDCGUI.callsTable)
					dgsGridListSetItemText(MDCGUI.callsTable, row, 1, calls[i][3], false, false)
					dgsGridListSetItemText(MDCGUI.callsTable, row, 2, calls[i][4], false, false)
					dgsGridListSetItemText(MDCGUI.callsTable, row, 3, calls[i][5], false, false)
				end
				
			else
				local row = dgsGridListAddRow(MDCGUI.callsTable)
				dgsGridListSetItemText(MDCGUI.callsTable, row, 1, "Sin Llamadas 911", false, false)
			end
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seeimpound") then
			dgsGridListClear(MDCGUI.imps_lots_list)
			for i, oneLane in pairs(impounds) do
				local row = dgsGridListAddRow(MDCGUI.imps_lots_list)
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_lane, oneLane.lane, false, true)
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_model, oneLane.name or "-", false, false)
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_plate, oneLane.plate or "-", false, false)
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_vin, oneLane.vin or "-", false, false)
				local release = "Confiscado"
				local fine = oneLane.fine and exports.global:formatMoney(oneLane.fine) or "-"
				if oneLane.id then
					if not oneLane.release_date then
						release = "Confiscado"
						fine = "Irrelevante"
					else
						release = oneLane.release_date
					end
				else
					release = "-"
				end
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_days, release, false, false)
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_fine, fine, false, true)
				dgsGridListSetItemText(MDCGUI.imps_lots_list, row, MDCGUI.imps_lots_list_col_id, oneLane.id or "-", false, true)
			end
			addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.imps_lots_list, function()
				if source == MDCGUI.imps_lots_list then
					local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.imps_lots_list)
					local vehid = dgsGridListGetItemText(MDCGUI.imps_lots_list, selectedRow, MDCGUI.imps_lots_list_col_vin)
					if vehid ~= "" then
						triggerServerEvent(resourceName .. ":search", localPlayer, vehid, 3)
						
						destroyElement(MDCGUI.window["main"])
					end
				end
			end, false)
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seestolenveh") then
			dgsGridListClear(MDCGUI.stolenVehsTable)
			if not stolenVehs then stolenVehs = {} end
			if (#stolenVehs > 0) then
				for i = 1, #stolenVehs, 1 do
					local row = dgsGridListAddRow(MDCGUI.stolenVehsTable)
					dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, MDCGUI.vinCol, stolenVehs[i][1], false, false)
					dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, MDCGUI.plateCol, stolenVehs[i][2], false, false)
					dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, MDCGUI.nameCol, stolenVehs[i][3], false, false)
					dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, MDCGUI.ownerCol, stolenVehs[i][4], false, false)
					dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, MDCGUI.dateCol, stolenVehs[i][5], false, false)
					dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, MDCGUI.phoneCol, stolenVehs[i][6], false, false)
				end
				
				addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.stolenVehsTable, function()
					local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.stolenVehsTable)
					if selectedRow < 1 then return end
					
					local vehicleID = dgsGridListGetItemText(MDCGUI.stolenVehsTable, selectedRow, MDCGUI.vinCol)
					triggerServerEvent(resourceName .. ":search", localPlayer, vehicleID, 4)
					
					destroyElement(MDCGUI.window["main"])
				end, false)
			else
				local row = dgsGridListAddRow(MDCGUI.stolenVehsTable)
				dgsGridListSetItemText(MDCGUI.stolenVehsTable, row, 1, "Ninguno", false, false)
			end
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seelicenseapps") then
			--[[dgsGridListClear(MDCGUI.firearmLicenseApplicationsTable)
			if not firearmLicenseApps then firearmLicenseApps = {} end
			if (#firearmLicenseApps > 0) then
				for i = 1, #firearmLicenseApps, 1 do
					local row = dgsGridListAddRow(MDCGUI.firearmLicenseApplicationsTable)
					dgsGridListSetItemText(MDCGUI.firearmLicenseApplicationsTable, row, MDCGUI.firearmsAppIDCol, firearmLicenseApps[i][1], false, false)
					dgsGridListSetItemText(MDCGUI.firearmLicenseApplicationsTable, row, MDCGUI.firearmsAppStateCol, firearmLicenseApps[i][2], false, false)
					dgsGridListSetItemText(MDCGUI.firearmLicenseApplicationsTable, row, MDCGUI.firearmsAppNameCol, firearmLicenseApps[i][3], false, false)
					dgsGridListSetItemText(MDCGUI.firearmLicenseApplicationsTable, row, MDCGUI.firearsAppFNameCol, firearmLicenseApps[i][4], false, false)
					
					dgsGridListSetItemData(MDCGUI.firearmLicenseApplicationsTable, row, 1, i)
				end
			else
				local row = dgsGridListAddRow(MDCGUI.firearmLicenseApplicationsTable)
				dgsGridListSetItemText(MDCGUI.firearmLicenseApplicationsTable, row, 1, "Ninguno", false, false)
			end
			if getMDCAccountRank() > 0 then
				addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.firearmLicenseApplicationsTable,
					function ()
						if source == MDCGUI.firearmLicenseApplicationsTable then
							local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.firearmLicenseApplicationsTable)
							if selectedRow > 0 then
								local licenseAppID = dgsGridListGetItemData(MDCGUI.firearmLicenseApplicationsTable, selectedRow, 1)
								
								if licenseAppID then
									destroyElement(MDCGUI.window["main"])

									display_license_app(firearmLicenseApps[licenseAppID][1], firearmLicenseApps[licenseAppID][2], firearmLicenseApps[licenseAppID][3], firearmLicenseApps[licenseAppID][4], firearmLicenseApps[licenseAppID][5], firearmLicenseApps[licenseAppID][6], firearmLicenseApps[licenseAppID][7], firearmLicenseApps[licenseAppID][8], firearmLicenseApps[licenseAppID][9])
								end
							end
						end
					end
				, false)
			end]]
		end
		
if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seespeedingviolations") then
	dgsGridListClear(MDCGUI.speedingViolationsTable)
	if not speedingViolations then speedingViolations = {} end
	if (#speedingViolations > 0) then
		for i = 1, #speedingViolations, 1 do
			local row = dgsGridListAddRow(MDCGUI.speedingViolationsTable)
			dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, MDCGUI.speedingPlateCol, speedingViolations[i][2], false, false)
			dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, MDCGUI.speedingModelCol, speedingViolations[i][1], false, false)
			dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, MDCGUI.speedingOwnerCol, speedingViolations[i][4], false, false)
			dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, MDCGUI.speedingLocationCol, speedingViolations[i][3], false, false)
			dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, MDCGUI.speedingSpeedCol, speedingViolations[i][6].." KM/H", false, false)
			dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, MDCGUI.speedingTimeCol, speedingViolations[i][5].."", false, false)
		end
		
		addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.speedingViolationsTable, function()
			local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.speedingViolationsTable)
			if selectedRow < 1 then return end
			local vehiclePlate = dgsGridListGetItemText(MDCGUI.speedingViolationsTable, selectedRow, MDCGUI.speedingPlateCol)
			
			triggerServerEvent(resourceName .. ":search", localPlayer, vehiclePlate, 3)
			
			destroyElement(MDCGUI.window["main"])
		end, false)
	else
		local row = dgsGridListAddRow(MDCGUI.speedingViolationsTable)
		dgsGridListSetItemText(MDCGUI.speedingViolationsTable, row, 1, "Ninguno", false, false)
	end
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seeconfiscations") then
	dgsGridListClear(MDCGUI.confiscationsTable)
	if not confiscations then confiscations = {} end
	if (#confiscations > 0) then
		for i = 1, #confiscations, 1 do
			local row = dgsGridListAddRow(MDCGUI.confiscationsTable)
			dgsGridListSetItemText(MDCGUI.confiscationsTable, row, MDCGUI.speedingPlateCol, confiscations[i][2], false, false)
			dgsGridListSetItemText(MDCGUI.confiscationsTable, row, MDCGUI.speedingModelCol, confiscations[i][1], false, false)
			dgsGridListSetItemText(MDCGUI.confiscationsTable, row, MDCGUI.speedingOwnerCol, confiscations[i][4], false, false)
			dgsGridListSetItemText(MDCGUI.confiscationsTable, row, MDCGUI.speedingLocationCol, confiscations[i][3], false, false)
			dgsGridListSetItemText(MDCGUI.confiscationsTable, row, MDCGUI.speedingSpeedCol, confiscations[i][6].." KM/H", false, false)
			dgsGridListSetItemText(MDCGUI.confiscationsTable, row, MDCGUI.speedingTimeCol, confiscations[i][5].."", false, false)
		end
		
		addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.confiscationsTable, function()
			local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.confiscationsTable)
			if selectedRow < 1 then return end
			local vehiclePlate = dgsGridListGetItemText(MDCGUI.confiscationsTable, selectedRow, MDCGUI.speedingPlateCol)
			
			triggerServerEvent(resourceName .. ":search", localPlayer, vehiclePlate, 3)
			
			destroyElement(MDCGUI.window["main"])
		end, false)
	else
		local row = dgsGridListAddRow(MDCGUI.confiscationsTable)
		dgsGridListSetItemText(MDCGUI.confiscationsTable, row, 1, "Ninguno", false, false)
	end
end

dgsGridListClear(MDCGUI.MDTLogsTable)
if not mdtLogs then mdtLogs = {} end
if (#mdtLogs > 0) then
	for i = 1, #mdtLogs, 1 do
		local row = dgsGridListAddRow(MDCGUI.MDTLogsTable)
		dgsGridListSetItemText(MDCGUI.MDTLogsTable, row, MDCGUI.MDTLogsIDCol, mdtLogs[i][1], false, false)
		dgsGridListSetItemText(MDCGUI.MDTLogsTable, row, MDCGUI.MDTLogsUserCol, mdtLogs[i][2], false, false)
		dgsGridListSetItemText(MDCGUI.MDTLogsTable, row, MDCGUI.MDTLogsReasonCol, mdtLogs[i][3], false, false)
		dgsGridListSetItemText(MDCGUI.MDTLogsTable, row, MDCGUI.MDTLogsTimeCol, mdtLogs[i][4], false, false)
	end
else
	local row = dgsGridListAddRow(MDCGUI.MDTLogsTable)
	dgsGridListSetItemText(MDCGUI.MDTLogsTable, row, 1, "Ninguno", false, false)
end

dgsSetText(MDCGUI.dateLabel, "Fecha: "..os.date("%d/%m/%Y", serverTime))
	end
end
addEvent("receiveMDCInfo", true)
addEventHandler("receiveMDCInfo", root, receiveMDCInfo)


function main()
	if MDCGUI.window["loginwindow"] and isElement(MDCGUI.window["loginwindow"]) then destroyElement(MDCGUI.window["loginwindow"]) end
	triggerServerEvent("sendBackMDCInfo", localPlayer)
	
	showCursor(true)

	local width = 800
	local height = 570
	local bezelWidth = 941
	local bezelHeight = 654
	local x2 = SCREEN_X / 2 - bezelWidth / 2
	local y2 = SCREEN_Y / 2 - bezelHeight / 2
	
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["main"] = dgsCreateWindow(x, y, width, height, "MDT Principal", false)
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["main"], false)
	dgsWindowSetMovable (MDCGUI.window["main"], false)
	dgsSetProperty(MDCGUI.window["main"], "titleHeight", 0)
	dgsSetProperty(MDCGUI.window["main"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["main"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["main"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["main"], "textColor", tocolor(0, 0, 0, 255))
	
	local factionID = getElementData(localPlayer, "mdc_faction") or 0
	local factionLogoDir = "img/factions/"..factionID..".png"
	MDCGUI.logoImage = dgsCreateImage(10, 10, 100, 100, factionLogoDir, false, MDCGUI.window["main"])
	
	local factionID = getElementData(localPlayer, "mdc_faction") or 0
	local factionShortName = exports["factions"]:getFactionNameShort(factionID)
	MDCGUI.dateLabel = dgsCreateLabel(0, 15, 820, 30, "", false, MDCGUI.window["main"])
	dgsLabelSetHorizontalAlign(MDCGUI.dateLabel, "right", true)
	dgsSetProperty(MDCGUI.dateLabel, "font", "default-bold")
	
	MDCGUI.titleLabel = dgsCreateLabel(0, 30, 820, 30, "Conectado: "..getMDCAccountUsername(), false, MDCGUI.window["main"])
	dgsLabelSetHorizontalAlign(MDCGUI.titleLabel, "right", true)
	dgsSetProperty(MDCGUI.titleLabel, "font", "default-bold")
	
	MDCGUI.titleLabel = dgsCreateLabel(0, 30, 850, 30, "Terminal de Datos Móvil - ["..factionShortName.."]", false, MDCGUI.window["main"])
	dgsSetProperty(MDCGUI.titleLabel, "wordBreak", true)
    dgsLabelSetHorizontalAlign(MDCGUI.titleLabel, "center", true)
	dgsSetProperty(MDCGUI.titleLabel, "textColor", tocolor(255, 255, 255, 255))
	dgsSetProperty(MDCGUI.titleLabel, "textSize", {2, 2})
	dgsSetProperty(MDCGUI.titleLabel, "font", "default-bold")
	
	MDCGUI.titleLabel = dgsCreateLabel(0, 60, 850, 30, "[BASE DE DATOS NACIONAL DE POLICÍAS ESTADOUNIDENSES]", false, MDCGUI.window["main"])
	dgsSetProperty(MDCGUI.titleLabel, "wordBreak", true)
    dgsLabelSetHorizontalAlign(MDCGUI.titleLabel, "center", true)
	dgsSetProperty(MDCGUI.titleLabel, "textColor", tocolor(255, 255, 255, 255))
	dgsSetProperty(MDCGUI.titleLabel, "textSize", {2.5, 2.5})
	dgsSetProperty(MDCGUI.titleLabel, "font", "default-bold")
	
	local height = 450
	
	local spacer = 10
	local quarter = width / 4.05
	local button = { x = spacer, y = 130, width = quarter - spacer, height = 50 }
	
	-- Botón de Búsqueda
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchcharacter") or hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchvehicle") or hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchproperty") then
		MDCGUI.searchButton = dgsCreateButton(button.x, button.y, button.width, button.height, "Buscar", false, MDCGUI.window["main"])
		dgsSetProperty(MDCGUI.searchButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.searchButton, "textColor", tocolor(255, 255, 255))
				dgsSetProperty(MDCGUI.searchButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.searchButton, 
			function()
				dgsSetVisible(MDCGUI.window["main"], false)
				destroyElement(MDCGUI.window["main"])
				
				search()
			end
		, false)
		MDCGUI.searchButtonImage = dgsCreateImage(5, 5, 40, 40, "img/search.png", false, MDCGUI.searchButton)
	end
	
	-- Botón de Añadir APB
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "addapb") then
		button.x = button.x + button.width + spacer
		MDCGUI.addButton = dgsCreateButton(button.x, button.y, button.width, button.height, "Añadir APB", false, MDCGUI.window["main"])
		dgsSetProperty(MDCGUI.addButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.addButton, "textColor", tocolor(255, 255, 255))
		dgsSetProperty(MDCGUI.addButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.addButton, 
			function()
				dgsSetVisible(MDCGUI.window["main"], false)
				destroyElement(MDCGUI.window["main"])
				
				add_apb()
			end
		, false)
		MDCGUI.apbButtonImage = dgsCreateImage(5, 5, 40, 40, "img/add.png", false, MDCGUI.addButton)
	end
	
	-- Botón de Configuración de Cuenta
	button.x = button.x + button.width + spacer
	MDCGUI.accountButton = dgsCreateButton(button.x, button.y, button.width, button.height, "Ajustes cuenta", false, MDCGUI.window["main"])
	dgsSetProperty(MDCGUI.accountButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.accountButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.accountButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.accountButton, 
		function()
			dgsSetVisible(MDCGUI.window["main"], false)
			destroyElement(MDCGUI.window["main"])
			
			account_settings()
		end
	, false)
	MDCGUI.accountButtonImage = dgsCreateImage(5, 5, 40, 40, "img/settings.png", false, MDCGUI.accountButton)
	
	-- Botón de Configuración Estatal
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "controllicenses") or hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "controltolls") then
		button.x = button.x + button.width + spacer
		MDCGUI.settingsButton = dgsCreateButton(button.x, button.y, button.width, button.height, "Control peajes", false, MDCGUI.window["main"])
		dgsSetProperty(MDCGUI.settingsButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.settingsButton, "textColor", tocolor(255, 255, 255))
		dgsSetProperty(MDCGUI.settingsButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.settingsButton, 
			function()
				dgsSetVisible(MDCGUI.window["main"], false)
				destroyElement(MDCGUI.window["main"])
				
				state_settings()
			end
		, false)
		MDCGUI.settingsButtonImage = dgsCreateImage(5, 5, 40, 40, "img/settings.png", false, MDCGUI.settingsButton)
	end
	
MDCGUI.mainPanel = dgsCreateTabPanel(10, 190, width - 20, height - 130, false, MDCGUI.window["main"])

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seeapb") then
    MDCGUI.apbTab = dgsCreateTab("Sospechosos", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.apbTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.apbTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.apbTab, "font", "default-bold")
    MDCGUI.apbTable = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.apbTab)
    dgsSetProperty(MDCGUI.apbTable, "bgColor", tocolor(8, 28, 36, 255))
    dgsSetProperty(MDCGUI.apbTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    MDCGUI.personCol = dgsGridListAddColumn(MDCGUI.apbTable, "Sospechoso", 0.2)
    MDCGUI.wantedCol = dgsGridListAddColumn(MDCGUI.apbTable, "APB", 0.45)
    MDCGUI.issuedByCol = dgsGridListAddColumn(MDCGUI.apbTable, "Oficial", 0.175)
    MDCGUI.factionApbCol = dgsGridListAddColumn(MDCGUI.apbTable, "Facción", 0.175)
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seewarrant") then
    MDCGUI.warrantTab = dgsCreateTab("Órdenes de Arresto", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.warrantTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.warrantTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.warrantTab, "font", "default-bold")
    MDCGUI.warrantTable = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.warrantTab)
    dgsSetProperty(MDCGUI.warrantTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    dgsSetProperty(MDCGUI.warrantTable, "bgColor", tocolor(8, 28, 36, 255))
    MDCGUI.charCol = dgsGridListAddColumn(MDCGUI.warrantTable, "Sospechoso", 0.2)
    MDCGUI.warrantCol = dgsGridListAddColumn(MDCGUI.warrantTable, "Orden de Arresto", 0.45)
    MDCGUI.issuedCol = dgsGridListAddColumn(MDCGUI.warrantTable, "Oficial", 0.175)
    MDCGUI.factionCol = dgsGridListAddColumn(MDCGUI.warrantTable, "Facción", 0.175)
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "see911") then
    MDCGUI.callsTab = dgsCreateTab("Llamadas 911", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.callsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.callsTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.callsTab, "font", "default-bold")
    MDCGUI.callsTable = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.callsTab)
    dgsSetProperty(MDCGUI.callsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    dgsSetProperty(MDCGUI.callsTable, "bgColor", tocolor(8, 28, 36, 255))
    MDCGUI.phoneCol = dgsGridListAddColumn(MDCGUI.callsTable, "Teléfono", 0.125)
    MDCGUI.convoCol = dgsGridListAddColumn(MDCGUI.callsTable, "Descripción", 0.65)
    MDCGUI.timeCol = dgsGridListAddColumn(MDCGUI.callsTable, "Hora", 0.225)
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seeimpound") then
    MDCGUI.imps_lots = dgsCreateTab("Depósitos", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.imps_lots, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.imps_lots, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.imps_lots, "font", "default-bold")
    MDCGUI.imps_lots_list = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.imps_lots)
    dgsSetProperty(MDCGUI.imps_lots_list, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    dgsSetProperty(MDCGUI.imps_lots_list, "bgColor", tocolor(8, 28, 36, 255))
    --MDCGUI.imps_lots_list_col_dep = dgsGridListAddColumn(MDCGUI.imps_lots_list, "Department", 0.1)
    MDCGUI.imps_lots_list_col_lane = dgsGridListAddColumn(MDCGUI.imps_lots_list, "Carril", 0.05)
    MDCGUI.imps_lots_list_col_days = dgsGridListAddColumn(MDCGUI.imps_lots_list, "Fecha de Liberación", 0.2)
    MDCGUI.imps_lots_list_col_fine = dgsGridListAddColumn(MDCGUI.imps_lots_list, "Multa ($)", 0.1)
    MDCGUI.imps_lots_list_col_model = dgsGridListAddColumn(MDCGUI.imps_lots_list, "Modelo del Vehículo", 0.4)
    MDCGUI.imps_lots_list_col_plate = dgsGridListAddColumn(MDCGUI.imps_lots_list, "Placa", 0.1)
    MDCGUI.imps_lots_list_col_vin = dgsGridListAddColumn(MDCGUI.imps_lots_list, "VIN", 0.1)
    MDCGUI.imps_lots_list_col_id = dgsGridListAddColumn(MDCGUI.imps_lots_list, "((ID del Vehículo))", 0.2)
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seestolenveh") then
    MDCGUI.stolenVehsTab = dgsCreateTab("Vehículos Robados", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.stolenVehsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.stolenVehsTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.stolenVehsTab, "font", "default-bold")
    MDCGUI.stolenVehsTable = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.stolenVehsTab)
    dgsSetProperty(MDCGUI.stolenVehsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    dgsSetProperty(MDCGUI.stolenVehsTable, "bgColor", tocolor(8, 28, 36, 255))
    MDCGUI.vinCol = dgsGridListAddColumn(MDCGUI.stolenVehsTable, "VIN", 0.1)
    MDCGUI.plateCol = dgsGridListAddColumn(MDCGUI.stolenVehsTable, "Placa", 0.2)
    MDCGUI.nameCol = dgsGridListAddColumn(MDCGUI.stolenVehsTable, "Modelo del Vehículo", 0.2)
    MDCGUI.ownerCol = dgsGridListAddColumn(MDCGUI.stolenVehsTable, "Propietario", 0.15)
    MDCGUI.dateCol = dgsGridListAddColumn(MDCGUI.stolenVehsTable, "Fecha", 0.2)
    MDCGUI.phoneCol = dgsGridListAddColumn(MDCGUI.stolenVehsTable, "Número de Teléfono", 0.1)
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seespeedingviolations") then
    MDCGUI.speedingViolationsTab = dgsCreateTab("Violaciones de Velocidad", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.speedingViolationsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.speedingViolationsTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.speedingViolationsTab, "font", "default-bold")
    MDCGUI.speedingViolationsTable = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.speedingViolationsTab)
    MDCGUI.speedingPlateCol = dgsGridListAddColumn(MDCGUI.speedingViolationsTable, "Placa", 0.2)
    MDCGUI.speedingModelCol = dgsGridListAddColumn(MDCGUI.speedingViolationsTable, "Modelo del Vehículo", 0.2)
    MDCGUI.speedingOwnerCol = dgsGridListAddColumn(MDCGUI.speedingViolationsTable, "Propietario", 0.2)
    MDCGUI.speedingLocationCol = dgsGridListAddColumn(MDCGUI.speedingViolationsTable, "Ubicación", 0.2)
    MDCGUI.speedingSpeedCol = dgsGridListAddColumn(MDCGUI.speedingViolationsTable, "Velocidad", 0.2)
    MDCGUI.speedingTimeCol = dgsGridListAddColumn(MDCGUI.speedingViolationsTable, "Hora", 0.2)
    dgsSetProperty(MDCGUI.speedingViolationsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    dgsSetProperty(MDCGUI.speedingViolationsTable, "bgColor", tocolor(8, 28, 36, 255))
end

if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seeconfiscations") then
    MDCGUI.confiscationsTab = dgsCreateTab("Confiscaciones", MDCGUI.mainPanel)
    dgsSetProperty(MDCGUI.confiscationsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
    dgsSetProperty(MDCGUI.confiscationsTab, "textColor", tocolor(0, 0, 0))
    dgsSetProperty(MDCGUI.confiscationsTab, "font", "default-bold")
    MDCGUI.confiscationsTable = dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.confiscationsTab)
    MDCGUI.firearmsAppIDCol = dgsGridListAddColumn(MDCGUI.confiscationsTable, "Número de Confiscación", 0.2)
    MDCGUI.firearmsAppStateCol = dgsGridListAddColumn(MDCGUI.confiscationsTable, "Nombre del Sospechoso", 0.2)
    MDCGUI.firearmsAppNameCol = dgsGridListAddColumn(MDCGUI.confiscationsTable, "Artículo(s) Incautado(s)", 0.4)
    MDCGUI.firearsAppFNameCol = dgsGridListAddColumn(MDCGUI.confiscationsTable, "Hora", 0.2)
    dgsSetProperty(MDCGUI.confiscationsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
    dgsSetProperty(MDCGUI.confiscationsTable, "bgColor", tocolor(8, 28, 36, 255))
end

	
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seelicenseapps") then
		--[[MDCGUI.licenseApplicationsTab = dgsCreateTab("Wep. License Apps.", MDCGUI.mainPanel)
		dgsSetProperty(MDCGUI.licenseApplicationsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
		dgsSetProperty(MDCGUI.licenseApplicationsTab, "textColor", tocolor(0, 0, 0))
		dgsSetProperty(MDCGUI.licenseApplicationsTab,"font", "default-bold")
		MDCGUI.firearmLicenseApplicationsTable	= dgsCreateGridList(0, 0, width - 20, height - 150, false, MDCGUI.licenseApplicationsTab)
		MDCGUI.firearmsAppIDCol = dgsGridListAddColumn(MDCGUI.firearmLicenseApplicationsTable, "App ID", 0.2)
		MDCGUI.firearmsAppStateCol = dgsGridListAddColumn(MDCGUI.firearmLicenseApplicationsTable, "App State", 0.2)
		MDCGUI.firearmsAppNameCol = dgsGridListAddColumn(MDCGUI.firearmLicenseApplicationsTable, "Applicant Name", 0.2)
		MDCGUI.firearsAppFNameCol = dgsGridListAddColumn(MDCGUI.firearmLicenseApplicationsTable, "Reason", 0.4)
		dgsSetProperty(MDCGUI.firearmLicenseApplicationsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
		dgsSetProperty(MDCGUI.firearmLicenseApplicationsTable, "bgColor", tocolor(8, 28, 36, 255))]]
	end
	
MDCGUI.MDTLogsTab = dgsCreateTab("Registros MDT", MDCGUI.mainPanel)
dgsSetProperty(MDCGUI.MDTLogsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200), tocolor(227, 208, 79, 230)})
dgsSetProperty(MDCGUI.MDTLogsTab, "textColor", tocolor(0, 0, 0))
dgsSetProperty(MDCGUI.MDTLogsTab, "font", "default-bold")
MDCGUI.MDTLogsTable = dgsCreateGridList(0, 0, width - 20, height - 180, false, MDCGUI.MDTLogsTab)
MDCGUI.MDTLogsIDCol = dgsGridListAddColumn(MDCGUI.MDTLogsTable, "ID de Registro", 0.1)
MDCGUI.MDTLogsUserCol = dgsGridListAddColumn(MDCGUI.MDTLogsTable, "Usuario", 0.2)
MDCGUI.MDTLogsReasonCol = dgsGridListAddColumn(MDCGUI.MDTLogsTable, "Descripción", 0.5)
MDCGUI.MDTLogsTimeCol = dgsGridListAddColumn(MDCGUI.MDTLogsTable, "Hora", 0.2)
dgsSetProperty(MDCGUI.MDTLogsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
dgsSetProperty(MDCGUI.MDTLogsTable, "bgColor", tocolor(8, 28, 36, 255))

MDCGUI.corruptionLabel = dgsCreateLabel(0, 280, width - 20, 30, "¿Crees que has sido testigo de corrupción? Por favor, repórtalo a un supervisor. - Habla y sé un héroe.", false, MDCGUI.MDTLogsTab)
dgsLabelSetHorizontalAlign(MDCGUI.corruptionLabel, "center", true)
dgsSetProperty(MDCGUI.corruptionLabel, "font", "default-bold")

MDCGUI.closeButton = dgsCreateButton(10, height + 70, width - 20, 40, "Cerrar Sesión", false, MDCGUI.window["main"])
dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function()
    closeMDCDown()
    login()
end, false)
end
------------------------------------------
addEvent(resourceName..":main", true)
addEventHandler(resourceName..":main", root, main)

function closeMDCDown()
	showCursor(false)
	
	if isCursorShowing() then executeCommandHandler("togglecursor") end

	if MDCGUI.window["main"] and isElement(MDCGUI.window["main"]) then destroyElement(MDCGUI.window["main"]) end
	if MDCGUI.window["bezel"] and isElement(MDCGUI.window["bezel"]) then destroyElement(MDCGUI.window["bezel"]) end
	if MDCGUI.window["bezellights"] and isElement(MDCGUI.window["bezellights"]) then destroyElement(MDCGUI.window["bezellights"]) end
	
	if mdcLightTimer and isTimer(mdcLightTimer) then killTimer(mdcLightTimer) end
	
	setElementData(localPlayer, "mdc", false, true)
	
	triggerServerEvent("closeMDCServerEvent", localPlayer, localPlayer)
end
addEvent(resourceName..":closeMDC", true)
addEventHandler(resourceName..":closeMDC", root, closeMDCDown)