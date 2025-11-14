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
function display_person (charactername, age, dob, char_weight, char_height, gender, car_license, bike_license, boat_license, fish_license, gun_license, gun2_license, pdjail, ethnicity, phone, occupation, address, photo, details, created_by, wanted, wanted_by, wanted_details, charid, vehicles, properties, crimes, fingerprint, pilotEvents, pilotDetails, pilotLicenses)
	local width = 800
	local height = 570
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["displayperson"] = dgsCreateWindow(x, y, width, height, "MDT Busqueda - Person: ".. charactername:gsub("_", " "), false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["displayperson"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["displayperson"], false)
	dgsWindowSetMovable (MDCGUI.window["displayperson"], false)
	dgsCenterElement(MDCGUI.window["displayperson"], false, false)
	dgsSetProperty(MDCGUI.window["displayperson"], "titleHeight", 0)
	dgsSetProperty(MDCGUI.window["displayperson"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["displayperson"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["displayperson"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["displayperson"], "textColor", tocolor(0, 0, 0, 255))
	
	local characterRace = tonumber(ethnicity)
	if characterRace == 0 then
		characterRace = "Negro"
	elseif characterRace == 1 then
		characterRace = "Caucasico"
	elseif characterRace == 2 then
		characterRace = "Asiatico"
	elseif characterRace == 3 then
		characterRace = "Hispano"
	end
	
	local time = getRealTime()
	local timeyear = time.year + 1900
	local day = day
	local month = month
	local age = age
	
	if tostring(fingerprint) then
		if fingerprint and string.len(fingerprint) > 2 then
			fingerprint = fingerprint
		else
			fingerprint = "No registrada"
		end
	else
		fingerprint = "No registrada"
	end
	
	local moveItUpDawg = 20
    MDCGUI.nameLabel = dgsCreateLabel(10, 30-moveItUpDawg, 180, 20, "Nombre: " .. charactername:gsub("_", " "), false, MDCGUI.window["displayperson"])
    MDCGUI.ageLabel = dgsCreateLabel(10, 50-moveItUpDawg, 180, 20, "Edad: " .. age, false, MDCGUI.window["displayperson"])
    MDCGUI.genderLabel = dgsCreateLabel(10, 70-moveItUpDawg, 180, 20, "Género: " .. (tonumber(gender) == 0 and "Masculino" or "Femenino"), false, MDCGUI.window["displayperson"])
    MDCGUI.ethnicLabel = dgsCreateLabel(10, 90-moveItUpDawg, 240, 20, "Etnia: " .. characterRace, false, MDCGUI.window["displayperson"])
    MDCGUI.incarcLabel = dgsCreateLabel(10, 110-moveItUpDawg, 180, 20, "Encarcelado: " .. (tonumber(pdjail) == 1 and "Sí" or "No"), false, MDCGUI.window["displayperson"])
    MDCGUI.dobLabel = dgsCreateLabel(10, 130-moveItUpDawg, 180, 20, "Fecha de Nacimiento: " .. dob, false, MDCGUI.window["displayperson"])
    MDCGUI.fingerprintLabel = dgsCreateLabel(10, 150-moveItUpDawg, 290, 20, "Huella Digital: " .. tostring(fingerprint), false, MDCGUI.window["displayperson"])
    
    MDCGUI.phoneLabel = dgsCreateLabel(315, 30-moveItUpDawg, 240, 20, "Teléfono: " .. phone, false, MDCGUI.window["displayperson"])
    MDCGUI.occupLabel = dgsCreateLabel(315, 50-moveItUpDawg, 240, 20, "Ocupación: " .. occupation, false, MDCGUI.window["displayperson"])
    MDCGUI.addressLabel = dgsCreateLabel(315, 70-moveItUpDawg, 240, 20, "Dirección: " .. address, false, MDCGUI.window["displayperson"])
    MDCGUI.weightLabel = dgsCreateLabel(315, 90-moveItUpDawg, 240, 20, "Peso: " .. char_weight .. "kg" , false, MDCGUI.window["displayperson"])
    MDCGUI.heightLabel = dgsCreateLabel(315, 110-moveItUpDawg, 240, 20, "Altura: " .. char_height .. "cm" , false, MDCGUI.window["displayperson"])
    
	
	MDCGUI.updateButton	= dgsCreateButton(width - 200, 30-moveItUpDawg, 190, 30, "Actualizar detalles", false, MDCGUI.window["displayperson"])
	dgsSetProperty(MDCGUI.updateButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.updateButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.updateButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.updateButton, 
		function ()
			destroyElement(MDCGUI.window["displayperson"])
			
			update_person(charactername, charid, dob, ethnicity, phone, occupation, address, photo, details)
		end
		, false)
		MDCGUI.wantedButton	= dgsCreateButton(width - 200, 70-moveItUpDawg, 190, 30, (tonumber(wanted) == 1 and "Actualizar orden" or "Publicar orden")  , false, MDCGUI.window["displayperson"])
		dgsSetProperty(MDCGUI.wantedButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.wantedButton, "textColor", tocolor(255, 255, 255))
		dgsSetProperty(MDCGUI.wantedButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.wantedButton, 
			function ()
				destroyElement(MDCGUI.window["displayperson"])
				
				update_warrant(charactername, charid, wanted, wanted_details)
			end
		, false)
		MDCGUI.addButton	= dgsCreateButton(width - 200, 110-moveItUpDawg, 190, 30, "Añadir antecedente", false, MDCGUI.window["displayperson"])
		dgsSetProperty(MDCGUI.addButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.addButton, "textColor", tocolor(255, 255, 255))
		dgsSetProperty(MDCGUI.addButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.addButton, 
			function ()
				destroyElement(MDCGUI.window["displayperson"])
				
				
				add_crime(charid, charactername)
			end
		, false)
		MDCGUI.removeButton	= dgsCreateButton(width - 200, 150-moveItUpDawg, 190, 30, "Remover antecedente", false, MDCGUI.window["displayperson"])
		dgsSetProperty(MDCGUI.removeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.removeButton, "textColor", tocolor(255, 255, 255))
		dgsSetProperty(MDCGUI.removeButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.removeButton, function ()
			local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.crimesTable)
			--outputDebugString("Row: "..selectedRow.." - Col: "..selectedCol.."")
			
			if selectedRow > 0 and selectedCol > 0 then
				local crime_id = dgsGridListGetItemData(MDCGUI.crimesTable, selectedRow, MDCGUI.crimeCol)
				if tonumber(crime_id) then
					if tonumber(getElementData(localPlayer, "mdc_supervisor")) > 0 or officer == getElementData(localPlayer, "mdc_account") then
						triggerServerEvent(resourceName .. ":remove_crime", localPlayer, charactername, crime_id)
					else
						remove_crime_noperm(charactername)
					end
				else
					remove_crime_noid(charactername)
				end
				destroyElement(MDCGUI.window["displayperson"])
			else
				remove_crime_noid(charactername)
				destroyElement(MDCGUI.window["displayperson"])
			end
		end, false)
		
		MDCGUI.closeButton	= dgsCreateButton(width - 200, 190-moveItUpDawg, 190, 30, "Atrás", false, MDCGUI.window["displayperson"])
		dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
		dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
		dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
		addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function ()
			dgsCloseWindow(MDCGUI.window["displayperson"])
			
			if getElementData(localPlayer, "mdc_close_to") then
				triggerServerEvent(resourceName .. ":search", localPlayer, getElementData(localPlayer, "mdc_close_to"), getElementData(localPlayer, "mdc_close_type"))
				
				setElementData(localPlayer, "mdc_close_to", nil)
			else
				triggerServerEvent(resourceName..":main", localPlayer)
			end
		end, false)
	
	MDCGUI.panel = dgsCreateTabPanel (width - 200, 230-moveItUpDawg, 190, 330, false, MDCGUI.window["displayperson"])
	MDCGUI.vehicleTab	= dgsCreateTab("Vehiculos", MDCGUI.panel)
	dgsSetProperty(MDCGUI.vehicleTab, "textColor", tocolor(0, 0, 0))
	dgsSetProperty(MDCGUI.vehicleTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
	dgsSetProperty(MDCGUI.vehicleTab,"font", "default-bold")
	MDCGUI.propertyTab	= dgsCreateTab("Propiedades", MDCGUI.panel)
	dgsSetProperty(MDCGUI.propertyTab, "textColor", tocolor(0, 0, 0))
	dgsSetProperty(MDCGUI.propertyTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
	dgsSetProperty(MDCGUI.propertyTab,"font", "default-bold")
	
	--Vehicles
	MDCGUI.vehicleTable	= dgsCreateGridList (0, 0, 190, 310, false, MDCGUI.vehicleTab)
	dgsSetProperty(MDCGUI.vehicleTable, "bgColor", tocolor(8, 28, 36, 255))
	dgsSetProperty(MDCGUI.vehicleTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
	MDCGUI.vehicleCol	= dgsGridListAddColumn(MDCGUI.vehicleTable, "Vehículos", 0.95)
	
	if (#vehicles > 0) then
		for i = 1, #vehicles, 1 do
			local row = dgsGridListAddRow (MDCGUI.vehicleTable)

			dgsGridListSetItemText(MDCGUI.vehicleTable, row, MDCGUI.vehicleCol, vehicles[ i ][ 4 ] .. " - "..tostring(vehicles[ i ][ 3 ]), false, false)
			dgsGridListSetItemData(MDCGUI.vehicleTable, row, MDCGUI.vehicleCol, vehicles[ i ][ 3 ])
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchvehicle") then
			addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.vehicleTable, function()
				local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.vehicleTable)
				local vehiclePlate = dgsGridListGetItemData(MDCGUI.vehicleTable, selectedRow, selectedCol)
				setElementData(localPlayer, "mdc_close_to", charactername)
				setElementData(localPlayer, "mdc_close_type", 1)
				triggerServerEvent(resourceName .. ":search", localPlayer, vehiclePlate, 3)
				
				destroyElement(MDCGUI.window["displayperson"])
			end, false)
		end
	else
		local row = dgsGridListAddRow (MDCGUI.vehicleTable)
		dgsGridListSetItemText (MDCGUI.vehicleTable, row, MDCGUI.vehicleCol, "Sin vehículos", false, false)
	end
	
	--Properties
	MDCGUI.propTable	= dgsCreateGridList (0, 0, 190, 310, false, MDCGUI.propertyTab)
	dgsSetProperty(MDCGUI.propTable, "bgColor", tocolor(8, 28, 36, 255))
	dgsSetProperty(MDCGUI.propTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
	MDCGUI.propCol		= dgsGridListAddColumn(MDCGUI.propTable, "Propiedades", 0.95)
	
	if (#properties > 0) then
		for i = 1, #properties, 1 do
			local row = dgsGridListAddRow (MDCGUI.propTable)
			dgsGridListSetItemText(MDCGUI.propTable, row, MDCGUI.propCol, properties[ i ][ 2 ], false, false)
			dgsGridListSetItemData(MDCGUI.propTable, row, MDCGUI.propCol, properties[ i ][ 1 ])
		end
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchproperty") then
			addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.propTable, function ()
				local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.propTable)
				local propertyID = dgsGridListGetItemData(MDCGUI.propTable, selectedRow, selectedCol)
				setElementData(localPlayer, "mdc_close_to", charactername)
				setElementData(localPlayer, "mdc_close_type", 1)
				
				triggerServerEvent(resourceName .. ":search", localPlayer, propertyID, 5)
				
				destroyElement(MDCGUI.window["displayperson"])
			end, false)
		end
	else
		local row = dgsGridListAddRow (MDCGUI.propTable)
		dgsGridListSetItemText (MDCGUI.propTable, row, MDCGUI.propCol, "Sin propiedades", false, false)
	end
	
	--Crimes & Details
	MDCGUI.mainPanel	= dgsCreateTabPanel (10, 190-moveItUpDawg, 480, 270, false, MDCGUI.window["displayperson"])
	
	MDCGUI.crimesTab	= dgsCreateTab("Antecedentes", MDCGUI.mainPanel)
	dgsSetProperty(MDCGUI.crimesTab, "textColor", tocolor(0, 0, 0))
	dgsSetProperty(MDCGUI.crimesTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
	dgsSetProperty(MDCGUI.crimesTab,"font", "default-bold")
	MDCGUI.crimesTable	= dgsCreateGridList (0, 0, 480, 250, false, MDCGUI.crimesTab)
	dgsSetProperty(MDCGUI.crimesTable, "bgColor", tocolor(8, 28, 36, 255))
	dgsSetProperty(MDCGUI.crimesTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
	MDCGUI.dateCol		= dgsGridListAddColumn(MDCGUI.crimesTable, "Fecha", 0.3)
	MDCGUI.crimeCol		= dgsGridListAddColumn(MDCGUI.crimesTable, "Crimen", 0.35)
	MDCGUI.punishCol	= dgsGridListAddColumn(MDCGUI.crimesTable, "Castigo", 0.3)
	
	MDCGUI.licensesTab	= dgsCreateTab("Licencias", MDCGUI.mainPanel)
	dgsSetProperty(MDCGUI.licensesTab, "textColor", tocolor(0, 0, 0))
	dgsSetProperty(MDCGUI.licensesTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
	dgsSetProperty(MDCGUI.licensesTab,"font", "default-bold")
	MDCGUI.licensesTable	= dgsCreateGridList (0, 0, 480, 250, false, MDCGUI.licensesTab)
	dgsSetProperty(MDCGUI.licensesTable, "bgColor", tocolor(8, 28, 36, 255))
	dgsSetProperty(MDCGUI.licensesTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
	MDCGUI.licensesNameCol	= dgsGridListAddColumn(MDCGUI.licensesTable, "Licencia", 0.6)
	MDCGUI.licensesStatusCol	= dgsGridListAddColumn(MDCGUI.licensesTable, "", 0.35)
	
	local car_row = dgsGridListAddRow (MDCGUI.licensesTable)
		dgsGridListSetItemText(MDCGUI.licensesTable, car_row, MDCGUI.licensesNameCol, "Licencia de conducir", false, false)
	local bike_row = dgsGridListAddRow (MDCGUI.licensesTable)
		dgsGridListSetItemText(MDCGUI.licensesTable, bike_row, MDCGUI.licensesNameCol, "Licencia de moto", false, false)
	local boat_row = dgsGridListAddRow (MDCGUI.licensesTable)
		dgsGridListSetItemText(MDCGUI.licensesTable, boat_row, MDCGUI.licensesNameCol, "Licencia de barco", false, false)
	local fish_row = dgsGridListAddRow (MDCGUI.licensesTable)
		dgsGridListSetItemText(MDCGUI.licensesTable, fish_row, MDCGUI.licensesNameCol, "Permiso de pesca", false, false)
	local gun_row = dgsGridListAddRow (MDCGUI.licensesTable)
		dgsGridListSetItemText(MDCGUI.licensesTable, gun_row, MDCGUI.licensesNameCol, "Licencia de armas - Nvl 1", false, false)
	local gun2_row = dgsGridListAddRow (MDCGUI.licensesTable)
		dgsGridListSetItemText(MDCGUI.licensesTable, gun2_row, MDCGUI.licensesNameCol, "Licencia de armas - Nvl 2", false, false)
	
	if tonumber(car_license) == 1 then
		dgsGridListSetItemText(MDCGUI.licensesTable, car_row, MDCGUI.licensesStatusCol, "Sí", false, false)
	else
		dgsGridListSetItemText(MDCGUI.licensesTable, car_row, MDCGUI.licensesStatusCol, "No", false, false)
	end
	if tonumber(bike_license) == 1 then
		dgsGridListSetItemText(MDCGUI.licensesTable, bike_row, MDCGUI.licensesStatusCol, "Sí", false, false)
	else
		dgsGridListSetItemText(MDCGUI.licensesTable, bike_row, MDCGUI.licensesStatusCol, "No", false, false)
	end
	if tonumber(boat_license) == 1 then
		dgsGridListSetItemText(MDCGUI.licensesTable, boat_row, MDCGUI.licensesStatusCol, "Sí", false, false)
	else
		dgsGridListSetItemText(MDCGUI.licensesTable, boat_row, MDCGUI.licensesStatusCol, "No", false, false)
	end
	if tonumber(fish_license) == 1 then
		dgsGridListSetItemText(MDCGUI.licensesTable, fish_row, MDCGUI.licensesStatusCol, "Sí", false, false)
	else
		dgsGridListSetItemText(MDCGUI.licensesTable, fish_row, MDCGUI.licensesStatusCol, "No", false, false)
	end
	if tonumber(gun_license) == 1 then
		dgsGridListSetItemText(MDCGUI.licensesTable, gun_row, MDCGUI.licensesStatusCol, "Sí", false, false)
	else
		dgsGridListSetItemText(MDCGUI.licensesTable, gun_row, MDCGUI.licensesStatusCol, "No", false, false)
	end
	if tonumber(gun2_license) == 1 then
		dgsGridListSetItemText(MDCGUI.licensesTable, gun2_row, MDCGUI.licensesStatusCol, "Sí", false, false)
	else
		dgsGridListSetItemText(MDCGUI.licensesTable, gun2_row, MDCGUI.licensesStatusCol, "No", false, false)
	end
	
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "seepilot") then
		MDCGUI.pilotEventsTab = dgsCreateTab("Eventos Piloto", MDCGUI.mainPanel)
		dgsSetProperty(MDCGUI.pilotEventsTab, "textColor", tocolor(0, 0, 0))
		dgsSetProperty(MDCGUI.pilotEventsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
		dgsSetProperty(MDCGUI.pilotEventsTab, "font", "default-bold")
		
		MDCGUI.pilotEventsTable	= dgsCreateGridList(0, 0, 480, 250, false, MDCGUI.pilotEventsTab)
		dgsSetProperty(MDCGUI.pilotEventsTable, "bgColor", tocolor(8, 28, 36, 255))
		dgsSetProperty(MDCGUI.pilotEventsTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
		
		MDCGUI.pilotEventsDateCol = dgsGridListAddColumn(MDCGUI.pilotEventsTable, "Fecha", 0.3)
		MDCGUI.pilotEventsCrimeCol = dgsGridListAddColumn(MDCGUI.pilotEventsTable, "Evento", 0.35)
		MDCGUI.pilotEventsPunishCol = dgsGridListAddColumn(MDCGUI.pilotEventsTable, "Acciones tomadas", 0.3)

		MDCGUI.pilotDetailsTab = dgsCreateTab("Notas piloto", MDCGUI.mainPanel)
		dgsSetProperty(MDCGUI.pilotDetailsTab, "textColor", tocolor(0, 0, 0))
		dgsSetProperty(MDCGUI.pilotDetailsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
		dgsSetProperty(MDCGUI.pilotDetailsTab, "font", "default-bold")
		
		MDCGUI.pilotDetailsMemo	= dgsCreateMemo(0, 0, 480, 210, pilotDetails or "", false, MDCGUI.pilotDetailsTab )
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "editpilot") then	
			MDCGUI.pilotDetailsButton = dgsCreateButton(0, 210, 480, 40, "Actualizar", false, MDCGUI.pilotDetailsTab)
			dgsSetProperty(MDCGUI.pilotDetailsButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
			dgsSetProperty(MDCGUI.pilotDetailsButton, "textColor", tocolor(255, 255, 255))
			dgsSetProperty(MDCGUI.pilotDetailsButton, "font", "default-bold")
	
			addEventHandler("onDgsMouseClickDown", MDCGUI.pilotDetailsButton, function()
				local pilotDetails = dgsGetText(MDCGUI.pilotDetailsMemo)
				
				triggerServerEvent(resourceName..":update_pilot_details", localPlayer, charid, charactername, pilotDetails)
				
				destroyElement(MDCGUI.window["displayperson"])
			end, false)
			
			dgsMemoSetReadOnly(MDCGUI.pilotDetailsMemo, false)
		else
			dgsMemoSetReadOnly(MDCGUI.pilotDetailsMemo, true)
		end

		if (#pilotEvents > 0) then
			for i = 1, #pilotEvents, 1 do
				local row = dgsGridListAddRow(MDCGUI.pilotEventsTable)
				dgsGridListSetItemText( MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsDateCol, getShortTime( pilotEvents[ i ][ 5 ] ), false, false )
				dgsGridListSetItemText( MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsCrimeCol, pilotEvents[ i ][ 2 ], false, false )
				dgsGridListSetItemText( MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsPunishCol, pilotEvents[ i ][ 3 ], false, false )
				dgsGridListSetItemData( MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsDateCol, pilotEvents[ i ][ 5 ] )
				dgsGridListSetItemData( MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsCrimeCol, pilotEvents[ i ][ 1 ] )
				dgsGridListSetItemData( MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsPunishCol, pilotEvents[ i ][ 4 ] )
			end

			addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.pilotEventsTable, function()
				local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.pilotEventsTable)
				if selectedRow > -1 then
					local crime_id = dgsGridListGetItemData(MDCGUI.pilotEventsTable, selectedRow, MDCGUI.pilotEventsCrimeCol)
					local occured = dgsGridListGetItemData(MDCGUI.pilotEventsTable, selectedRow, MDCGUI.pilotEventsDateCol)
					local crime = dgsGridListGetItemText(MDCGUI.pilotEventsTable, selectedRow, MDCGUI.pilotEventsCrimeCol)
					local punishment = dgsGridListGetItemText(MDCGUI.pilotEventsTable, selectedRow, MDCGUI.pilotEventsPunishCol)
					local officer = dgsGridListGetItemData(MDCGUI.pilotEventsTable, selectedRow, MDCGUI.pilotEventsPunishCol)
					
					destroyElement(MDCGUI.window["displayperson"])
					
					view_pilot_event(charid, charactername, crime_id, occured, crime, punishment, officer)
				end
			end, false)
		else
			local row = dgsGridListAddRow(MDCGUI.pilotEventsTable)
			dgsGridListSetItemText(MDCGUI.pilotEventsTable, row, MDCGUI.pilotEventsDateCol, "Sin eventos", false, false)
		end
		
		MDCGUI.pilotLicensesTab	= dgsCreateTab("Pilot Licenses", MDCGUI.mainPanel)
		dgsSetProperty(MDCGUI.pilotLicensesTab, "textColor", tocolor(0, 0, 0))
		dgsSetProperty(MDCGUI.pilotLicensesTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
		dgsSetProperty(MDCGUI.pilotLicensesTab, "font", "default-bold")
		
		MDCGUI.pilotLicensesTable = dgsCreateGridList(0, 0, 480, 250, false, MDCGUI.pilotLicensesTab)
		dgsSetProperty(MDCGUI.pilotLicensesTable, "bgColor", tocolor(8, 28, 36, 255))
		dgsSetProperty(MDCGUI.pilotLicensesTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
		MDCGUI.pilotLicensesLicenseCol = dgsGridListAddColumn(MDCGUI.pilotLicensesTable, "Licencia", 0.35)
		MDCGUI.pilotLicensesIssuedCol = dgsGridListAddColumn(MDCGUI.pilotLicensesTable, "Emitida", 0.3)
		MDCGUI.pilotLicensesOfficerCol = dgsGridListAddColumn(MDCGUI.pilotLicensesTable, "Emitida por", 0.29)
		
		if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "editpilot") then
			dgsSetSize(MDCGUI.pilotLicensesTable, 480, 200, false)
			MDCGUI.pilotLicenseRevokeButton = dgsCreateButton(10, 210, 230, 30, "Revocar seleccionada", false, MDCGUI.pilotLicensesTab)
			dgsSetProperty(MDCGUI.pilotLicenseRevokeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
			dgsSetProperty(MDCGUI.pilotLicenseRevokeButton, "textColor", tocolor(255, 255, 255))
			dgsSetProperty(MDCGUI.pilotLicenseRevokeButton, "font", "default-bold")
			addEventHandler("onDgsMouseClickDown", MDCGUI.pilotLicenseRevokeButton, function()
				local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.pilotLicensesTable)
				if selectedRow and selectedRow ~= -1 then
					local license_uid = dgsGridListGetItemData(MDCGUI.pilotLicensesTable, selectedRow, MDCGUI.pilotLicensesLicenseCol)
					local licensetext = dgsGridListGetItemText(MDCGUI.pilotLicensesTable, selectedRow, MDCGUI.pilotLicensesLicenseCol)
					
					triggerServerEvent(resourceName .. ":remove_pilot_license", localPlayer, charid, charactername, license_uid, licensetext)
					
					destroyElement(MDCGUI.window["displayperson"])
				else
					mdc_errorWin("Debe realizar una selección antes de realizar una acción!")
				end
			end, false)
			
			MDCGUI.pilotLicenseIssueButton = dgsCreateButton(240, 210, 230, 30, "Emitir licencia", false, MDCGUI.pilotLicensesTab)
			dgsSetProperty(MDCGUI.pilotLicenseIssueButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
			dgsSetProperty(MDCGUI.pilotLicenseIssueButton, "textColor", tocolor(255, 255, 255))
			dgsSetProperty(MDCGUI.pilotLicenseIssueButton, "font", "default-bold")
			addEventHandler("onDgsMouseClickDown", MDCGUI.pilotLicenseIssueButton, function()
				add_pilot_license(charid, charactername)
				
				destroyElement(MDCGUI.window["displayperson"])
			end, false)
		end
		
		pilotHasLicenses = {}
		if (#pilotLicenses > 0) then
			for i = 1, #pilotLicenses, 1 do
				local row = dgsGridListAddRow(MDCGUI.pilotLicensesTable)
				local licenseText
				local pilotLicense = tonumber(pilotLicenses[i][2]) -- - 1
				if(pilotLicense == 1) then
					licenseText = "ARC"
				elseif(pilotLicense == 2) then
					licenseText = "Permiso de manejo en aeropuerto"
				elseif(pilotLicense == 3) then
					licenseText = "ROT"
				elseif(pilotLicense == 4) then
					licenseText = "SER"
				elseif(pilotLicense == 5) then
					licenseText = "MER"
				elseif(pilotLicense == 6) then
					licenseText = "TER"
				elseif(pilotLicense == 7) then
					licenseText = "Typerating: "..tostring(getVehicleNameFromModel(pilotLicenses[i][3]))
				elseif(pilotLicense == 8) then
					licenseText = "CFI"
				elseif(pilotLicense == 9) then
					licenseText = "CPL"
				end
				
				if licenseText then
					--licenseText = licenseText.." ("..tostring(pilotLicense)..")"
					table.insert(pilotHasLicenses, {pilotLicense, pilotLicenses[i][3]})
					dgsGridListSetItemText( MDCGUI.pilotLicensesTable, row, MDCGUI.pilotLicensesLicenseCol, licenseText, false, false )
					dgsGridListSetItemText( MDCGUI.pilotLicensesTable, row, MDCGUI.pilotLicensesIssuedCol, getShortTime( pilotLicenses[ i ][ 5 ] ), false, false )
					dgsGridListSetItemText( MDCGUI.pilotLicensesTable, row, MDCGUI.pilotLicensesOfficerCol, pilotLicenses[ i ][ 4 ] or "", false, false )
					dgsGridListSetItemData( MDCGUI.pilotLicensesTable, row, MDCGUI.pilotLicensesLicenseCol, pilotLicenses[ i ][ 1 ] )
				end
			end
		else
			local row = dgsGridListAddRow ( MDCGUI.pilotLicensesTable )
			dgsGridListSetItemText ( MDCGUI.pilotLicensesTable, row, MDCGUI.pilotLicensesLicenseCol, "Sin licencias", false, false )
		end
	end
	
	MDCGUI.detailsTab	= dgsCreateTab("Detalles", MDCGUI.mainPanel)
	dgsSetProperty(MDCGUI.detailsTab, "textColor", tocolor(0, 0, 0))
	dgsSetProperty(MDCGUI.detailsTab, "tabColor", {tocolor(227, 208, 79, 255), tocolor(227, 208, 79, 200) , tocolor(227, 208, 79, 230)})
	dgsSetProperty(MDCGUI.detailsTab,"font", "default-bold")
	MDCGUI.detailsMemo	= dgsCreateMemo(0, 0, 480, 210, details, false, MDCGUI.detailsTab)
	
	MDCGUI.detailsButton= dgsCreateButton(0, 210, 480, 40, "Actualizar", false, MDCGUI.detailsTab)
	dgsSetProperty(MDCGUI.detailsButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.detailsButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.detailsButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.detailsButton, function ()
		if source == MDCGUI.detailsButton then
			local details = dgsGetText(MDCGUI.detailsMemo)
			destroyElement(MDCGUI.window["displayperson"])
			
			triggerServerEvent(resourceName..":update_details", localPlayer, charid, charactername, details)
		end
	end, false)
	dgsMemoSetReadOnly(MDCGUI.detailsMemo, false)
	
	if (#crimes > 0) then
		for i = 1, #crimes, 1 do
			local row = dgsGridListAddRow (MDCGUI.crimesTable)
			dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.dateCol, getShortTime(crimes[ i ][ 5 ]), false, false)
			dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.crimeCol, crimes[ i ][ 2 ], false, false)
			dgsGridListSetItemText(MDCGUI.crimesTable, row, MDCGUI.punishCol, crimes[ i ][ 3 ], false, false)
			dgsGridListSetItemData(MDCGUI.crimesTable, row, MDCGUI.dateCol, crimes[ i ][ 5 ])
			dgsGridListSetItemData(MDCGUI.crimesTable, row, MDCGUI.crimeCol, crimes[ i ][ 1 ])
			dgsGridListSetItemData(MDCGUI.crimesTable, row, MDCGUI.punishCol, crimes[ i ][ 4 ])
		end
		
		addEventHandler("onDgsMouseDoubleClickDown", MDCGUI.crimesTable,
			function ()
				if source == MDCGUI.crimesTable then
					local selectedRow, selectedCol = dgsGridListGetSelectedItem(MDCGUI.crimesTable)
					local crime_id = dgsGridListGetItemData(MDCGUI.crimesTable, selectedRow, MDCGUI.crimeCol)
					local occured = dgsGridListGetItemData(MDCGUI.crimesTable, selectedRow, MDCGUI.dateCol)
					local crime = dgsGridListGetItemText(MDCGUI.crimesTable, selectedRow, MDCGUI.crimeCol)
					local punishment = dgsGridListGetItemText(MDCGUI.crimesTable, selectedRow, MDCGUI.punishCol)
					local officer = dgsGridListGetItemData(MDCGUI.crimesTable, selectedRow, MDCGUI.punishCol)
					view_crime(charid, charactername, crime_id, occured, crime, punishment, officer)
					
					destroyElement(MDCGUI.window["displayperson"])
				end
			end
		, false)
	else
		local row = dgsGridListAddRow (MDCGUI.crimesTable)
		dgsGridListSetItemText (MDCGUI.crimesTable, row, MDCGUI.dateCol, "Sin antecedentes", false, false)
	end
	
	--Warrant
	MDCGUI.warrantTable	= dgsCreateGridList (10, 470, 480, 70, false, MDCGUI.window["displayperson"])
	dgsSetProperty(MDCGUI.warrantTable, "bgColor", tocolor(8, 28, 36, 255))
	dgsSetProperty(MDCGUI.warrantTable, "rowColor", {tocolor(8, 28, 36, 255), tocolor(8, 28, 50, 200), tocolor(8, 28, 50, 230)})
	MDCGUI.warrantCol	= dgsGridListAddColumn(MDCGUI.warrantTable, (tonumber(wanted) == 1 and ("Emitida por " .. wanted_by) or "No hay busqueda activa."), 0.95)
	local row = dgsGridListAddRow (MDCGUI.warrantTable)
	dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.warrantCol, (tonumber(wanted) == 1 and ( string.sub(wanted_details, 0, 75)) or "Nada"), false, false)
	if not wanted_details then wanted_details = "" end
	
	if string.len(wanted_details) >= 75 then
		local count = 1
		while true do
			local row = dgsGridListAddRow (MDCGUI.warrantTable)
			dgsGridListSetItemText(MDCGUI.warrantTable, row, MDCGUI.warrantCol, string.sub(wanted_details, 75 * count + 1, count * 75 + 75), false, false)
			count = count + 1
			if string.len(wanted_details) < count * 75 then
				break
			end
		end
	end
	--Photo
	if photo and tonumber(photo) and tonumber(photo) > 0 then
		MDCGUI.photo		= dgsCreateImage (width - 168, 435, 128, 128, ":account-system/img/" .. ("%03d"):format(photo) .. ".png", false, MDCGUI.window["displayperson"])
	end
end

function update_person(charactername, charid, dob, ethnicity, phone, occupation, address, photo, details)
	local width = 400
	local height = 370
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["updateperson"] = dgsCreateWindow(x, y, width, height-75, "MDT Actualizar detalles", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["updateperson"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["updateperson"], false)
	dgsWindowSetMovable (MDCGUI.window["updateperson"], false)
	dgsCenterElement(MDCGUI.window["updateperson"], false, false)
	dgsSetProperty(MDCGUI.window["updateperson"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["updateperson"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["updateperson"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["updateperson"], "textColor", tocolor(0, 0, 0, 255))
	
	local y = 17
	MDCGUI.phoneLabel	= dgsCreateLabel(10, y, 100, 20, "Teléfono: ", false, MDCGUI.window["updateperson"])
	y = y + 40
	MDCGUI.occupLabel	= dgsCreateLabel(10, y, 100, 20, "Ocupación: ", false, MDCGUI.window["updateperson"])
	y = y + 40
	MDCGUI.addressLabel	= dgsCreateLabel(10, y, 100, 20, "Domicilio: ", false, MDCGUI.window["updateperson"])
	y = y + 40
	MDCGUI.photoLabel	= dgsCreateLabel(10, y, 100, 20, "Foto: ", false, MDCGUI.window["updateperson"])
	
	local y = 10
	MDCGUI.phoneEdit	= dgsCreateEdit(80, y, width - 90, 30, phone, false, MDCGUI.window["updateperson"])
	y = y + 40
	MDCGUI.occupEdit	= dgsCreateEdit(80, y, width - 90, 30, occupation, false, MDCGUI.window["updateperson"])
	y = y + 40
	MDCGUI.addressEdit	= dgsCreateEdit(80, y, width - 90, 30, address, false, MDCGUI.window["updateperson"])
	y = y + 40
	MDCGUI.photosCheck	= dgsCreateCheckBox(80, y, width - 90, 30, "Actualizar foto?", false, false, MDCGUI.window["updateperson"])
	
	
	MDCGUI.updateButton = dgsCreateButton(10, height - 195, width - 20, 40, "Actualizar detalles", false, MDCGUI.window["updateperson"])
	dgsSetProperty(MDCGUI.updateButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.updateButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.updateButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.updateButton, 
		function ()
			if source == MDCGUI.updateButton then
				phone = dgsGetText(MDCGUI.phoneEdit)
				occupation = dgsGetText(MDCGUI.occupEdit)
				address = dgsGetText(MDCGUI.addressEdit)
				if dgsCheckBoxGetSelected (MDCGUI.photosCheck) then
					photo = -1
				end
				destroyElement(MDCGUI.window["updateperson"])

				triggerServerEvent(resourceName .. ":update_person", localPlayer, charid, charactername, phone, occupation, address, photo)
			end
		end
	, false)
	
	MDCGUI.closeButton = dgsCreateButton(10, height - 145, width - 20, 40, "Atrás", false, MDCGUI.window["updateperson"])
	dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			if source == MDCGUI.closeButton then
				destroyElement(MDCGUI.window["updateperson"])
	
				triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
			end
		end
	, false)
end

function update_warrant(charactername, charid, wanted, wanted_details)
	local width = 400
	local height = 240
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["updatewarrant"] = dgsCreateWindow(x, y, width, height, "MDT Actualizar Detalles", false, MDCGUIbezel)
	dgsSetLayer(MDCGUI.window["updatewarrant"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["updatewarrant"], false)
	dgsWindowSetMovable (MDCGUI.window["updatewarrant"], false)
	dgsCenterElement(MDCGUI.window["updatewarrant"], false, false)
	dgsSetProperty(MDCGUI.window["updatewarrant"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["updatewarrant"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["updatewarrant"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["updatewarrant"], "textColor", tocolor(0, 0, 0, 255))
	local y = 37 + 20
	MDCGUI.wantedLabel		= dgsCreateLabel(10, y, 70, 50, "Orden \nDetalles: ", false, MDCGUI.window["updatewarrant"])
	
	local y = 10
	MDCGUI.wantedCheck	= dgsCreateCheckBox(80, y, width - 91, 30, "Busqueda activa", false, false, MDCGUI.window["updatewarrant"])
	if tonumber(wanted) == 1 then
		dgsCheckBoxSetSelected (MDCGUI.wantedCheck, true)
	end
addEventHandler("onDgsMouseClickDown", MDCGUI.wantedCheck, function()
    local new_wanted = dgsCheckBoxGetSelected(MDCGUI.wantedCheck)
    dgsSetText(MDCGUI.wantedCheck, (new_wanted and "Orden Activa" or "Orden No Activa"))
end, false)

local y = y + 40
MDCGUI.wantedMemo = dgsCreateMemo(80, y, width - 90, 60, wanted_details, false, MDCGUI.window["updatewarrant"])
dgsSetProperty(MDCGUI.wantedMemo, "placeHolder", "¿Por qué estás publicando una orden de búsqueda para esta persona?")

MDCGUI.updateButton = dgsCreateButton(10, height - 120, width - 20, 40, "Actualizar Orden", false, MDCGUI.window["updatewarrant"])
dgsSetProperty(MDCGUI.updateButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
dgsSetProperty(MDCGUI.updateButton, "textColor", tocolor(255, 255, 255))
dgsSetProperty(MDCGUI.updateButton, "font", "default-bold")
addEventHandler("onDgsMouseClickDown", MDCGUI.updateButton, function ()
    if source == MDCGUI.updateButton then
        local new_wanted = dgsCheckBoxGetSelected (MDCGUI.wantedCheck) and 1 or 0
        local details = dgsGetText(MDCGUI.wantedMemo)
        
        destroyElement(MDCGUI.window["updatewarrant"])
        
        triggerServerEvent(resourceName .. ":update_warrant", localPlayer, charid, charactername, new_wanted, details)
    end
end, false)

MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["updatewarrant"])
dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function ()
    if source == MDCGUI.closeButton then
        destroyElement(MDCGUI.window["updatewarrant"])
        
        triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
    end
end, false)
end

function add_crime(charid, charactername)
    local width = 400
    local height = 300
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["addcrime"] = dgsCreateWindow(x, y, width, height, "MDT Agregar Antecedente: "..charactername:gsub("_", " "), false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["addcrime"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["addcrime"], false)
    dgsWindowSetMovable (MDCGUI.window["addcrime"], false)
    dgsCenterElement(MDCGUI.window["addcrime"], false, false)
    dgsSetProperty(MDCGUI.window["addcrime"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["addcrime"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["addcrime"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["addcrime"], "textColor", tocolor(0, 0, 0, 255))
    
    local y = 10
    MDCGUI.timeLabel  = dgsCreateLabel(10, y, 70, 20, "Fecha: ", false, MDCGUI.window["addcrime"])
    y = y + 30
    MDCGUI.crimeLabel = dgsCreateLabel(10, y, 70, 20, "Detalle: ", false, MDCGUI.window["addcrime"])
    y = y + 70
    MDCGUI.punishLabel = dgsCreateLabel(10, y, 70, 20, "Castigo: ", false, MDCGUI.window["addcrime"])
    
    local y = 10
    MDCGUI.time2Label = dgsCreateLabel(80, y, width - 90, 20, getTime(true, true, false), false, MDCGUI.window["addcrime"])
    y = y + 30
    MDCGUI.crimeMemo = dgsCreateMemo(80, y, width - 90, 60, "", false, MDCGUI.window["addcrime"])
    dgsSetProperty(MDCGUI.crimeMemo, "placeHolder", "Algunos detalles de lo que ocurrió.")
    y = y + 70
    MDCGUI.punishMemo = dgsCreateMemo(80, y, width - 90, 60, "", false, MDCGUI.window["addcrime"])
    dgsSetProperty(MDCGUI.punishMemo, "placeHolder", "Qué castigo se dio.")
    
    MDCGUI.addButton = dgsCreateButton(10, height - 120, width - 20, 40, "Agregar Antecedente", false, MDCGUI.window["addcrime"])
    dgsSetProperty(MDCGUI.addButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.addButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.addButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.addButton, 
        function ()
            local crime = dgsGetText(MDCGUI.crimeMemo)
            local punishment = dgsGetText(MDCGUI.punishMemo)
            destroyElement(MDCGUI.window["addcrime"])
            
            triggerServerEvent(resourceName .. ":add_crime", localPlayer, charid, charactername, crime, punishment)
        end
    , false)
    
    MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["addcrime"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            destroyElement(MDCGUI.window["addcrime"])
            
            triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
        end
    , false)
end


function view_crime(charid, charactername, id, occured, crime, punishment, officer)
    local width = 400
    local height = 300
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2

    MDCGUI.window["removecrime"] = dgsCreateWindow(x, y, width, height, "MDT Ver Crimen", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["removecrime"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["removecrime"], false)
    dgsWindowSetMovable (MDCGUI.window["removecrime"], false)
    dgsCenterElement(MDCGUI.window["removecrime"], false, false)
    dgsSetProperty(MDCGUI.window["removecrime"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["removecrime"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["removecrime"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["removecrime"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["removecrime"], "textColor", tocolor(0, 0, 0, 255))
    
    local y = 30
    MDCGUI.timeLabel     = dgsCreateLabel(10, y, 70, 20, "Fecha: ", false, MDCGUI.window["removecrime"])
    y = y + 30
    MDCGUI.idLabel       = dgsCreateLabel(10, y, 70, 20, "ID del Crimen: ", false, MDCGUI.window["removecrime"])
    y = y + 30
    MDCGUI.crimeLabel    = dgsCreateLabel(10, y, 70, 20, "Crimen: ", false, MDCGUI.window["removecrime"])
    y = y + 70
    MDCGUI.punishLabel   = dgsCreateLabel(10, y, 70, 20, "Castigo: ", false, MDCGUI.window["removecrime"])
    y = y + 70
    MDCGUI.officerLabel  = dgsCreateLabel(10, y, 70, 20, "Oficial: ", false, MDCGUI.window["removecrime"])
    MDCGUI.officerLabel  = dgsCreateLabel(80, y, width - 90, 20, officer, false, MDCGUI.window["removecrime"])
    
    y = 30
    MDCGUI.time2Label    = dgsCreateLabel(80, y, width - 90, 20, getTime(true, true, occured), false, MDCGUI.window["removecrime"])
    y = y + 30
    MDCGUI.id2Label      = dgsCreateLabel(80, y, width - 90, 20, DEC_HEX(tonumber(id)), false, MDCGUI.window["removecrime"])
    y = y + 30
    MDCGUI.crimeMemo     = dgsCreateMemo(80, y, width - 90, 60, crime, false, MDCGUI.window["removecrime"])
    dgsMemoSetReadOnly(MDCGUI.crimeMemo, true)
    y = y + 70
    MDCGUI.punishMemo    = dgsCreateMemo(80, y, width - 90, 60, punishment, false, MDCGUI.window["removecrime"])
    dgsMemoSetReadOnly(MDCGUI.punishMemo, true)
    
    MDCGUI.closeButton = dgsCreateButton(10, height - 50, width - 20, 40, "Volver", false, MDCGUI.window["removecrime"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            destroyElement(MDCGUI.window["removecrime"])
            
            triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
        end
    , false)
end

function remove_crime_noid (charactername)
    local width = 250
    local height = 110
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["removecrimenoid"] = dgsCreateWindow(x, y, width, height, "MDT Error al Eliminar", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["removecrimenoid"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["removecrimenoid"], false)
    dgsWindowSetMovable (MDCGUI.window["removecrimenoid"], false)
    dgsCenterElement(MDCGUI.window["removecrimenoid"], false, false)
    dgsSetProperty(MDCGUI.window["removecrimenoid"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["removecrimenoid"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["removecrimenoid"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["removecrimenoid"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["removecrimenoid"], "textColor", tocolor(0, 0, 0, 255))
    
    MDCGUI.errorLabel = dgsCreateLabel(10, 30, width - 20, 20, "¡Necesitas seleccionar un crimen para eliminar!", false, MDCGUI.window["removecrimenoid"])
    
    MDCGUI.closeButton = dgsCreateButton(10, 60, width - 20, 40, "Volver", false, MDCGUI.window["removecrimenoid"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            destroyElement(MDCGUI.window["removecrimenoid"])
            
            triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
        end
    , false)
end


function remove_crime_noperm(charactername)
    local width = 250
    local height = 110
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    
    MDCGUI.window["removecrimenoperm"] = dgsCreateWindow(x, y, width, height, "MDT Error al Eliminar", false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["removecrimenoperm"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["removecrimenoperm"], false)
    dgsWindowSetMovable (MDCGUI.window["removecrimenoperm"], false)
    dgsCenterElement(MDCGUI.window["removecrimenoperm"], false, false)
    dgsSetProperty(MDCGUI.window["removecrimenoperm"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["removecrimenoperm"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["removecrimenoperm"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["removecrimenoperm"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["removecrimenoperm"], "textColor", tocolor(0, 0, 0, 255))
    
    MDCGUI.errorLabel = dgsCreateLabel(10, 30, width - 20, 20, "¡No tienes permiso para eso!", false, MDCGUI.window["removecrimenoperm"])
    
    MDCGUI.closeButton = dgsCreateButton(10, 60, width - 20, 40, "Volver", false, MDCGUI.window["removecrimenoperm"])
    dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
        function ()
            dgsCloseWindow(MDCGUI.window["removecrimenoperm"])
            
            triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
        end
    , false)
end


function add_pilot_license(charid, charactername)
    local width = 400
    local height = 300
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    MDCGUI.window["addpilotlicense"] = dgsCreateWindow(x, y, width, height, "MDC Emitir Licencia de Piloto: "..charactername:gsub("_", " "), false, MDCGUI.window["bezel"])
    dgsSetLayer(MDCGUI.window["addpilotlicense"],"top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["addpilotlicense"], false)
    dgsWindowSetMovable (MDCGUI.window["addpilotlicense"], false)
    dgsCenterElement(MDCGUI.window["addpilotlicense"], false, false)
    dgsSetProperty(MDCGUI.window["addpilotlicense"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["addpilotlicense"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["addpilotlicense"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["addpilotlicense"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["addpilotlicense"], "textColor", tocolor(0, 0, 0, 255))
    
    local y = 30
    MDCGUI.timeLabel = dgsCreateLabel(10, y, 70, 20, "Fecha: ", false, MDCGUI.window["addpilotlicense"])
    y = y + 30
    MDCGUI.crimeLabel = dgsCreateLabel(10, y, 70, 20, "Licencia: ", false, MDCGUI.window["addpilotlicense"])
    y = y + 70
    MDCGUI.punishLabel = dgsCreateLabel(10, y, 70, 20, "Aeronave: ", false, MDCGUI.window["addpilotlicense"])

    y = 30
    MDCGUI.time2Label = dgsCreateLabel(80, y, width - 90, 20, getTime(true, true, false), false, MDCGUI.window["addpilotlicense"])
    y = y + 30
    MDCGUI.LicenseCombo = dgsCreateComboBox(80, y, width - 90, 30, "-Seleccionar licencia-", false, MDCGUI.window["addpilotlicense"])
    dgsSetProperty(MDCGUI.LicenseCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "ARC")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "Permiso de Conducción en Aeropuerto")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "ROT")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "SER")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "MER")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "TER")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "Calificación de Tipo")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "CFI")
    dgsComboBoxAddItem(MDCGUI.LicenseCombo, "CPL")

    y = y + 70
    MDCGUI.AircraftCombo = dgsCreateComboBox(80, y, width - 90, 30, "-Seleccionar tipo de aeronave-", false, MDCGUI.window["addpilotlicense"])
    dgsSetProperty(MDCGUI.AircraftCombo, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Andromada")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "AT-400")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Beagle")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Cargobob")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Cropduster")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Dodo")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Hunter")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Hydra")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Leviathan")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Maverick")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Nevada")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Noticiero Chopper")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Policía Maverick")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Raindance")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Rustler")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Seasparrow")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Shamal")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Skimmer")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Sparrow")
    dgsComboBoxAddItem(MDCGUI.AircraftCombo, "Stuntplane")

    dgsSetVisible(MDCGUI.punishLabel, false)
    dgsSetVisible(MDCGUI.AircraftCombo, false)
    dgsSetEnabled(MDCGUI.AircraftCombo, false)

    addEventHandler("onDgsComboBoxSelect", MDCGUI.LicenseCombo, function()
        local license = tonumber(dgsComboBoxGetSelectedItem(MDCGUI.LicenseCombo)) or -1
        if (license == 7) then
            dgsSetVisible(MDCGUI.punishLabel, true)
            dgsSetVisible(MDCGUI.AircraftCombo, true)
            dgsSetEnabled(MDCGUI.AircraftCombo, true)
        else
            dgsComboBoxSetSelectedItem(MDCGUI.AircraftCombo, -1)
            dgsSetVisible(MDCGUI.AircraftCombo, false)
            dgsSetEnabled(MDCGUI.AircraftCombo, false)
            dgsSetVisible(MDCGUI.punishLabel, false)
        end
    end, false)
    
    dgsComboBoxSetSelectedItem(MDCGUI.AircraftCombo, 1)

    MDCGUI.addLicenseButton = dgsCreateButton(10, height - 100, width - 20, 40, "Emitir Licencia", false, MDCGUI.window["addpilotlicense"])
    dgsSetProperty(MDCGUI.addLicenseButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.addLicenseButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.addLicenseButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.addLicenseButton, function()
        pilotLicenseNames = {
            [1] = "ARC",
            [2] = "Permiso de Conducción en Aeropuerto",
            [3] = "ROT",
            [4] = "SER",
            [5] = "MER",
            [6] = "TER",
            [7] = "Calificación de Tipo",
            [8] = "CFI",
            [9] = "CPL",
        }


local license = (tonumber(dgsComboBoxGetSelectedItem(MDCGUI.LicenseCombo)) or -1)
if (license <= 0) then
    errorWin("¡Selecciona una licencia para emitir!")
    return
end

local aircraft = "NULL"
local aircraftName = false
if license == 7 then
    aircraftName = dgsComboBoxGetItemText(MDCGUI.AircraftCombo, dgsComboBoxGetSelectedItem(MDCGUI.AircraftCombo))
    aircraft = getVehicleModelFromName(aircraftName)
    if not aircraft then
        if (license == 7) then
            mdc_errorWin("¡Calificación de tipo inválida!")
            return
        end
    end
end

for k, v in ipairs(pilotHasLicenses) do
    if (v[1] == license) then
        if (license == 7) then
            if (tonumber(v[2]) == tonumber(aircraft)) then
                --mensaje de error
                mdc_errorWin("¡Esta persona ya está calificada para " .. tostring(aircraftName) .. "!")
                return
            end
        else
            --mensaje de error
            mdc_errorWin("¡Esta persona ya tiene una licencia de piloto de " .. tostring(pilotLicenseNames[license]) .. "!")
            return
        end
    end
end

--verificar requisitos previos
if (license == 3 or license == 4) then --ROT o SER
    if not hasPilotLicense(1) then
        mdc_errorWin("¡El ARC debe ser aprobado antes de obtener una licencia de piloto!")
        return
    end
elseif (license == 5) then --MER
    if not hasPilotLicense(4) then
        mdc_errorWin("¡Licencia SER requerida antes de obtener una MER!")
        return
    end
elseif (license == 6) then --TER
    if not hasPilotLicense(5) then
        mdc_errorWin("¡Licencia MER requerida antes de obtener una TER!")
        return
    end
elseif (license == 7) then --Calificación de Tipo
    local pilotAircraftLicenseRequired = {
        [592] = 6, --Andromada, TER
        [577] = 6, --AT-400, TER
        [511] = 5, --Beagle, MER
        [548] = 3, --Cargobob, ROT
        [512] = 4, --Cropduster, SER
        [593] = 4, --Dodo, SER
        [425] = 3, --Hunter, ROT
        [520] = 6, --Hydra, TER
        [417] = 3, --Leviathan, ROT
        [487] = 3, --Maverick, ROT
        [553] = 5, --Nevada, MER
        [488] = 3, --Noticiero Chopper, ROT
        [497] = 3, --Policía Maverick, ROT
        [563] = 3, --Raindance, ROT
        [476] = 4, --Rustler, SER
        [447] = 3, --Seasparrow, ROT
        [519] = 6, --Shamal, TER
        [460] = 4, --Skimmer, SER
        [469] = 3, --Sparrow, ROT
        [513] = 4, --Stuntplane, SER
    }
    if not hasPilotLicense(pilotAircraftLicenseRequired[aircraft]) then
        mdc_errorWin(tostring(pilotLicenseNames[pilotAircraftLicenseRequired[aircraft]]) .. " licencia requerida para " .. tostring(aircraftName) .. "!")
        return
    end
end

triggerServerEvent(resourceName .. ":add_pilot_license", localPlayer, charid, charactername, license, aircraft)

destroyElement(MDCGUI.window["addpilotlicense"])
end, false)

MDCGUI.closeButton = dgsCreateButton(10, height - 50, width - 20, 40, "Cerrar", false, MDCGUI.window["addpilotlicense"])
dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function()
    triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 0)

    destroyElement(MDCGUI.window["addpilotlicense"])
end, false)
end


function hasPilotLicense(license, aircraft)
	for k,v in ipairs(pilotHasLicenses) do
		if(v[1] == license) then
			if(license == 7) then
				if(v[2] == aircraft) then
					return true
				end
			else
				return true
			end
		end
	end
	return false
end

function view_pilot_event(charid, charactername, id, occured, crime, punishment, officer)
    local width = 400
    local height = 300
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    MDCGUI.window["viewpilotevent"] = dgsCreateWindow(x, y, width, height, "MDC Ver Evento de Piloto", false, MDCGUI.bezel)
    dgsSetLayer(MDCGUI.window["viewpilotevent"], "top")
    dgsWindowSetCloseButtonEnabled(MDCGUI.window["viewpilotevent"], false)
    dgsWindowSetMovable(MDCGUI.window["viewpilotevent"], false)
    dgsCenterElement(MDCGUI.window["viewpilotevent"], false, false)
    dgsSetProperty(MDCGUI.window["viewpilotevent"], "titleHeight", 0)
    dgsSetProperty(MDCGUI.window["viewpilotevent"], "color", tocolor(24, 40, 65, 255))
    dgsSetProperty(MDCGUI.window["viewpilotevent"], "titleColor", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["viewpilotevent"], "titleColorBlur", tocolor(227, 208, 79, 255))
    dgsSetProperty(MDCGUI.window["viewpilotevent"], "textColor", tocolor(0, 0, 0, 255))
    
    local y = 30
    MDCGUI.timeLabel = dgsCreateLabel(10, y, 70, 20, "Fecha: ", false, MDCGUI.window["viewpilotevent"])
    y = y + 30
    MDCGUI.idLabel = dgsCreateLabel(10, y, 70, 20, "ID del Evento: ", false, MDCGUI.window["viewpilotevent"])
    y = y + 30
    MDCGUI.crimeLabel = dgsCreateLabel(10, y, 70, 20, "Evento: ", false, MDCGUI.window["viewpilotevent"])
    y = y + 70
    MDCGUI.punishLabel = dgsCreateLabel(10, y, 70, 20, "Acciones\nTomadas: ", false, MDCGUI.window["viewpilotevent"])
    y = y + 70
    MDCGUI.officerLabel = dgsCreateLabel(10, y, 70, 20, "Oficial: ", false, MDCGUI.window["viewpilotevent"])
    MDCGUI.officerLabel = dgsCreateLabel(80, y, width - 90, 20, officer, false, MDCGUI.window["viewpilotevent"])

    y = 30
    MDCGUI.time2Label = dgsCreateLabel(80, y, width - 90, 20, getTime(true, true, occured), false, MDCGUI.window["viewpilotevent"])
    y = y + 30
    MDCGUI.id2Label = dgsCreateLabel(80, y, width - 90, 20, DEC_HEX(tonumber(id)), false, MDCGUI.window["viewpilotevent"])
    y = y + 30
    MDCGUI.crimeMemo = dgsCreateMemo(80, y, width - 90, 60, crime, false, MDCGUI.window["viewpilotevent"])
    dgsMemoSetReadOnly(MDCGUI.crimeMemo, true)
    y = y + 70
    MDCGUI.punishMemo = dgsCreateMemo(80, y, width - 90, 60, punishment, false, MDCGUI.window["viewpilotevent"])
    dgsMemoSetReadOnly(MDCGUI.punishMemo, true)

    MDCGUI.closeButton = dgsCreateButton(10, height - 50, width - 20, 40, "Cerrar", false, MDCGUI.window["viewpilotevent"])
    dgsSetProperty(MDCGUI.closeButton, "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
    dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
    dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
    addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function()
        destroyElement(MDCGUI.window["viewpilotevent"])
        
        triggerServerEvent(resourceName .. ":search", localPlayer, charactername, 1)
    end, false)
end

------------------------------------------
addEvent(resourceName .. ":display_person", true)
addEventHandler(resourceName .. ":display_person", root, display_person)
