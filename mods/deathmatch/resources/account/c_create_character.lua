local locations = {
				-- x, 			y,					 z, 			rot    		int, 	dim 	Location Name
	["default"] = {1168.6484375, -1412.576171875, 13.497941017151, 357.72854614258, 0, 0, "Verona Mall"},
	["igs"] = { 1922.9072265625, -1760.6982421875, 13.546875, 0,			0, 		0, 		"Idlewood Gas Station"},
	["bus"] = {1749.509765625, -1860.5087890625, 13.578649520874, 359.0744, 	0, 		0, 		"Unity Station"},
	["metro"] = {808.88671875, -1354.6513671875, -0.5078125, 139.5092, 			0, 		0,		"Metro Station"},
	["air"] = {1691.6455078125, -2334.001953125, 13.546875, 0.10711, 			0, 		0,		"Los Santos International Airport"},
	["boat"] = {2809.66015625, -2436.7236328125, 13.628322601318, 90.8995, 		0, 		0,		"Santa Maria Dock"},
}
	
local gui = {}
local curskin = 1
local dummyPed = nil
local languageselected = 1
local selectedMonth1 = "January"
local selectedSpawn = "January"
local scrDay = 1
local screenX, screenY = guiGetScreenSize()

function newCharacter_init()
	killLoginIntro()
	
	guiSetInputEnabled(true)
	setElementInterior(localPlayer, 14)
	setElementDimension(localPlayer, 1)
	setCameraInterior(14)
	setCameraMatrix(254.7190,  -41.6,  1002, 256.7190,  -41.6,  1002)
	dummyPed = createPed(217, 258,  -41.6,  1002)
	setElementInterior(dummyPed, 14)
	setPedRotation(dummyPed, 180)
	setElementDimension(dummyPed, getElementDimension(localPlayer))

	gui["_root"] = guiCreateWindow(0, screenY/2-(501/2), 255, 501, "Crear personaje", false)
	guiWindowSetSizable(gui["_root"], false)
	guiWindowSetMovable(gui["_root"], false)

	gui["lblCharName"] = guiCreateLabel(10, 25, 91, 16, "Nombre:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblCharName"], "left", false)
	guiLabelSetVerticalAlign(gui["lblCharName"], "center")

	gui["txtCharName"] = guiCreateEdit(60, 24, 180, 22, "", false, gui["_root"])
	guiEditSetMaxLength(gui["txtCharName"], 32767)

	gui["lblCharNameExplanation"] = guiCreateLabel(10, 50, 235, 65,"Debe seguir el formato:\nNombre Apellido\nPor Ejemplo: Eugenio Garza.\nEsta prohibido nombres de famosos.", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblCharNameExplanation"], "center", false)
	
	gui["lblRace"] = guiCreateLabel(10, 120, 35, 16, "Raza:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblRace"], "left", false)
	guiLabelSetVerticalAlign(gui["lblRace"], "center")

	gui["chkBlack"] =  guiCreateCheckBox ( 60, 120, 55, 16, "Negro", true, false, gui["_root"] )
	addEventHandler("onClientGUIClick", gui["chkBlack"] , newCharacter_raceFix, false)
	gui["chkWhite"] =  guiCreateCheckBox ( 120, 120, 55, 16, "Blanco", false, false, gui["_root"] )
	addEventHandler("onClientGUIClick", gui["chkWhite"] , newCharacter_raceFix, false)
	gui["chkAsian"] =  guiCreateCheckBox ( 180, 120, 55, 16, "Asiatico", false, false, gui["_root"] )
	addEventHandler("onClientGUIClick", gui["chkAsian"] , newCharacter_raceFix, false)

	gui["lblGender"] = guiCreateLabel(10, 140, 35, 13, "Genero:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblGender"], "left", false)
	guiLabelSetVerticalAlign(gui["lblGender"], "center")
	gui["rbMale"] = guiCreateRadioButton(90, 140, 51, 13, "Hombre", false, gui["_root"])
	gui["rbFemale"] = guiCreateRadioButton(150, 140, 82, 13, "Mujer", false, gui["_root"])
	guiRadioButtonSetSelected ( gui["rbMale"], true)
	addEventHandler("onClientGUIClick", gui["rbMale"], newCharacter_updateGender, false)
	addEventHandler("onClientGUIClick", gui["rbFemale"], newCharacter_updateGender, false)

	gui["lblSkin"] = guiCreateLabel(10, 170, 80, 16, "Skin:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblSkin"], "left", false)
	guiLabelSetVerticalAlign(gui["lblSkin"], "center")

	gui["btnPrevSkin"] = guiCreateButton(50, 170, 80, 16, "Anterior", false, gui["_root"])
	addEventHandler("onClientGUIClick", gui["btnPrevSkin"], newCharacter_updateGender, false)
	gui["btnNextSkin"] = guiCreateButton(150, 170, 80, 16, "Siguiente", false, gui["_root"])
	addEventHandler("onClientGUIClick", gui["btnNextSkin"], newCharacter_updateGender, false)

	gui["lblHeight"] = guiCreateLabel(10, 200, 111, 16, "Altura", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblHeight"], "left", false)
	guiLabelSetVerticalAlign(gui["lblHeight"], "center")

	gui["scrHeight"] =  guiCreateScrollBar ( 110, 200, 130, 16, true, false, gui["_root"])
	addEventHandler("onClientGUIScroll", gui["scrHeight"], newCharacter_updateScrollBars, false)
	guiSetProperty(gui["scrHeight"], "StepSize", "0.02")

	gui["lblWeight"] = guiCreateLabel(10, 220, 111, 16, "Peso", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblWeight"], "left", false)
	guiLabelSetVerticalAlign(gui["lblWeight"], "center")

	gui["scrWeight"] =  guiCreateScrollBar ( 110, 220, 130, 16, true, false, gui["_root"])
	addEventHandler("onClientGUIScroll", gui["scrWeight"], newCharacter_updateScrollBars, false)
	guiSetProperty(gui["scrWeight"], "StepSize", "0.01")

	gui["lblAge"] = guiCreateLabel(10, 240, 111, 16, "Edad", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblAge"], "left", false)
	guiLabelSetVerticalAlign(gui["lblAge"], "center")

	gui["scrAge"] =  guiCreateScrollBar ( 110, 240, 130, 16, true, false, gui["_root"])
	addEventHandler("onClientGUIScroll", gui["scrAge"], newCharacter_updateScrollBars, false)
	guiSetProperty(gui["scrAge"], "StepSize", "0.0120")

	gui["lblDay"] = guiCreateLabel(10, 282, 111, 16, "Dia Nacimiento:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblDay"], "left", false)
	guiLabelSetVerticalAlign(gui["lblDay"], "center")

	gui["scrDay"] =  guiCreateScrollBar ( 110, 285, 130, 16, true, false, gui["_root"])
	addEventHandler("onClientGUIScroll", gui["scrDay"], newCharacter_updateScrollBars, false)
	guiSetProperty(gui["scrDay"], "StepSize", "0.0125")

	gui["lblMonth"] = guiCreateLabel(10, 260, 111, 16, "Mes Nacimiento", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblDay"], "left", false)
	guiLabelSetVerticalAlign(gui["lblDay"], "center")

	gui["drpMonth"] =  guiCreateComboBox ( 110, 260, 130, 16, "Enero", false, gui["_root"])
	guiComboBoxAdjustHeight(gui["drpMonth"], 15)
	guiComboBoxAddItem(gui["drpMonth"], "Enero")
	guiComboBoxAddItem(gui["drpMonth"], "Febrero")
	guiComboBoxAddItem(gui["drpMonth"], "Marzo")
	guiComboBoxAddItem(gui["drpMonth"], "Abrl")
	guiComboBoxAddItem(gui["drpMonth"], "Mayo")
	guiComboBoxAddItem(gui["drpMonth"], "Junio")
	guiComboBoxAddItem(gui["drpMonth"], "Julio")
	guiComboBoxAddItem(gui["drpMonth"], "Agosto")
	guiComboBoxAddItem(gui["drpMonth"], "Septiembre")
	guiComboBoxAddItem(gui["drpMonth"], "Octubre")
	guiComboBoxAddItem(gui["drpMonth"], "Noviembre")
	guiComboBoxAddItem(gui["drpMonth"], "Diciembre")

	addEventHandler ( "onClientGUIComboBoxAccepted", root, function ( comboBox )
		if ( comboBox == gui["drpMonth"] ) then
			local item = guiComboBoxGetSelected ( gui["drpMonth"] )
			selectedMonth1 = tostring ( guiComboBoxGetItemText ( gui["drpMonth"] , item ) )
		end
	end, true)

	gui["lblLanguage"] = guiCreateLabel(10, 305, 111, 16, "Idioma:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblLanguage"], "left", false)
	guiLabelSetVerticalAlign(gui["lblLanguage"], "center")

	gui["btnLanguagePrev"] = guiCreateButton(110, 305, 16, 16, "<", false, gui["_root"])
	gui["lblLanguageDisplay"] = guiCreateLabel(126, 305, 98, 16, "Español", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblLanguageDisplay"], "center", true)
	guiLabelSetVerticalAlign(gui["lblLanguageDisplay"], "center", true)

	gui["btnLanguageNext"] = guiCreateButton(224, 305, 16, 16, ">", false, gui["_root"])
	addEventHandler("onClientGUIClick", gui["btnLanguagePrev"] , newCharacter_updateLanguage, false)
	addEventHandler("onClientGUIClick", gui["btnLanguageNext"] , newCharacter_updateLanguage, false)

	gui["btnLangs"] = guiCreateButton(10, 330, 231, 41, "Ver idiomas disponibles", false, gui["_root"])
	addEventHandler("onClientGUIClick", gui["btnLangs"] , newCharacter_viewAllLangs, false)
	
	gui["lblSpawnPoint"] = guiCreateLabel(10, 375, 111, 16, "Punto de spawn:", false, gui["_root"])
	guiLabelSetHorizontalAlign(gui["lblSpawnPoint"], "left", false)
	guiLabelSetVerticalAlign(gui["lblSpawnPoint"], "center")
	
	gui["spawnPoint"] =  guiCreateComboBox ( 110, 375, 130, 16, "", false, gui["_root"])
	guiComboBoxAdjustHeight(gui["spawnPoint"], 5)
	for k, v in pairs(locations) do
		local name = v[7]
		
		local item =guiComboBoxAddItem(gui["spawnPoint"], name)
	end
	addEventHandler ( "onClientGUIComboBoxAccepted", root, function ( comboBox )
		if ( comboBox == gui["spawnPoint"] ) then
			local item = guiComboBoxGetSelected ( gui["spawnPoint"] )
			selectedSpawn = tostring (guiComboBoxGetItemText(gui["spawnPoint"] , item))
		end
	end, true)
	guiComboBoxSetSelected(gui["spawnPoint"], 0)

	gui["btnCreateChar"] = guiCreateButton(10,401, 231, 41, "Crear", false, gui["_root"])
	addEventHandler("onClientGUIClick", gui["btnCreateChar"], newCharacter_attemptCreateCharacter, false)
	
	gui["btnCancel"] = guiCreateButton(10, 446, 231, 41, "Cancelar", false, gui["_root"])
	addEventHandler("onClientGUIClick", gui["btnCancel"], newCharacter_cancel, false)
	
	newCharacter_changeSkin()
	newCharacter_updateScrollBars()
end

function newCharacter_viewAllLangs(button)
	if (source == gui["btnLangs"] and button == "left") then
		if isElement(gui['langWindow']) then return false end

		gui['langWindow'] = guiCreateWindow(720, 339, 339, 446, "Idiomas", false)
		guiWindowSetSizable(gui['langWindow'], false)
		showCursor(true)
	
		gui['langWindowGrid'] = guiCreateGridList(9, 28, 320, 379, false, gui['langWindow'])
		guiGridListAddColumn(gui['langWindowGrid'], "Idiomas", 0.9)
	
		for _, value in ipairs(exports['language-system']:getLanguageList()) do 
			guiGridListAddRow(gui['langWindowGrid'], value)
		end
			
		gui['langWindowCloseBtn'] = guiCreateButton(9, 411, 320, 25, "Cerrar", false, gui['langWindow'])
			
		addEventHandler("onClientGUIClick", gui['langWindowCloseBtn'], function(button)
			if (source == gui['langWindowCloseBtn'] and button == "left") then 
				destroyElement(gui['langWindow'])
				gui['langWindow'] = nil
			end
		end)
	
		addEventHandler("onClientGUIDoubleClick", gui['langWindowGrid'], function(button)
		if (button == "left") then 
			local row = guiGridListGetSelectedItem(gui['langWindowGrid'])
			local selectedLang = guiGridListGetItemText(gui['langWindowGrid'], row, 1)
			guiSetText(gui["lblLanguageDisplay"], exports['language-system']:getLanguageName(row + 1))
			languageselected = row + 1
			end
		end)
	end
end

function newCharacter_raceFix()
	guiCheckBoxSetSelected ( gui["chkAsian"], false )
	guiCheckBoxSetSelected ( gui["chkWhite"], false )
	guiCheckBoxSetSelected ( gui["chkBlack"], false )
	if (source == gui["chkBlack"]) then
		guiCheckBoxSetSelected ( gui["chkBlack"], true )
	elseif (source == gui["chkWhite"]) then
		guiCheckBoxSetSelected ( gui["chkWhite"], true )
	elseif (source == gui["chkAsian"]) then
		guiCheckBoxSetSelected ( gui["chkAsian"], true )
	end

	curskin = 1
	newCharacter_changeSkin(0)
end

function newCharacter_updateGender()
	local diff = 0
	if (source == gui["btnPrevSkin"]) then
		diff = -1
	elseif (source == gui["btnNextSkin"]) then
		diff = 1
	else
		curskin = 1
	end
	newCharacter_changeSkin(diff)
end

function newCharacter_updateLanguage()

	if source == gui["btnLanguagePrev"] then
		if languageselected == 1 then
			languageselected = call( getResourceFromName( "language-system" ), "getLanguageCount" )
		else
			languageselected = languageselected - 1
		end
	elseif source == gui["btnLanguageNext"] then
		if languageselected == call( getResourceFromName( "language-system" ), "getLanguageCount" ) then
			languageselected = 1
		else
			languageselected = languageselected + 1
		end
	end

	guiSetText(gui["lblLanguageDisplay"], tostring(call( getResourceFromName( "language-system" ), "getLanguageName", languageselected )))
end

function newCharacter_updateScrollBars()
	local scrollHeight = guiScrollBarGetScrollPosition(gui["scrHeight"])
	scrollHeight = math.floor((scrollHeight / 2) + 150)

	local scrWeight = guiScrollBarGetScrollPosition(gui["scrWeight"])
	scrWeight = math.floor(scrWeight + 50)

	local scrAge = guiScrollBarGetScrollPosition(gui["scrAge"])
	scrAge = math.floor( (scrAge * 0.8 ) + 18 )

	--local scrollHeight = tonumber(guiGetProperty(gui["scrHeight"], "ScrollPosition")) * 100
	--scrollHeight = math.floor((scrollHeight / 2) + 150)
	guiSetText(gui["lblHeight"], "Height: "..scrollHeight.." CM")

	--local scrWeight = tonumber(guiGetProperty(gui["scrWeight"], "ScrollPosition")) * 310
	--scrWeight = math.floor(scrWeight + 40)
	guiSetText(gui["lblWeight"], "Weight: "..scrWeight.." KG")

	--local scrAge = tonumber(guiGetProperty(gui["scrAge"], "ScrollPosition")) * 100
	--scrAge = math.floor( (scrAge * 0.8 ) + 16 )
	guiSetText(gui["lblAge"], "Edad: "..scrAge.." Años")

	local year = getBirthday(tonumber(scrAge))
	selectedMonth = monthToNumber(selectedMonth1)
	--outputDebugString(selectedMonth)
	local dayCap = daysInMonth(selectedMonth, year) or 31

	scrDay = (tonumber(guiScrollBarGetScrollPosition(gui["scrDay"]))+1)/100
	scrDay = math.floor( scrDay*dayCap )
	if scrDay == 0 then
		scrDay = 1
	end

	guiSetText(gui["lblDay"], "Dia Nacimiento: "..(scrDay or "1"))
end

function newCharacter_changeSkin(diff)
	local array = newCharacters_getSkinArray()
	local skin = 0
	if (diff ~= nil) then
		curskin = curskin + diff
	end

	if (curskin > #array or curskin < 1) then
		curskin = 1
		skin = array[1]
	else
		curskin = curskin
		skin = array[curskin]
	end

	if skin ~= nil then
		spinThePed(dummyPed, skin)
	end
end

function newCharacters_getSkinArray()
	local array = { }
	if (guiCheckBoxGetSelected( gui["chkBlack"] )) then -- BLACK
		if (guiRadioButtonGetSelected( gui["rbMale"] )) then -- BLACK MALE
			array = blackMales
		elseif (guiRadioButtonGetSelected( gui["rbFemale"] )) then -- BLACK FEMALE
			array = blackFemales
		else
			outputChatBox("Selecciona un Genero primero", 0, 255, 0)
		end
	elseif ( guiCheckBoxGetSelected( gui["chkWhite"] ) ) then -- WHITE
		if ( guiRadioButtonGetSelected( gui["rbMale"] ) ) then -- WHITE MALE
			array = whiteMales
		elseif ( guiRadioButtonGetSelected( gui["rbFemale"] ) ) then -- WHITE FEMALE
			array = whiteFemales
		else
			outputChatBox("Selecciona un Genero primero!", 0, 255, 0)
		end
	elseif ( guiCheckBoxGetSelected( gui["chkAsian"] ) ) then -- ASIAN
		if ( guiRadioButtonGetSelected( gui["rbMale"] ) ) then -- ASIAN MALE
			array = asianMales
		elseif ( guiRadioButtonGetSelected( gui["rbFemale"] ) ) then -- ASIAN FEMALE
			array = asianFemales
		else
			outputChatBox("Selecciona a un Genero primero!", 0, 255, 0)
		end
	end
	return array
end

function newCharacter_cancel(hideSelection)
	guiSetInputEnabled(false)
	destroyElement(dummyPed)
	destroyElement(gui["_root"])
	if gui['langWindow'] then
		destroyElement(gui['langWindow'])
	end
	gui = {}
	curskin = 1
	dummyPed = nil
	languageselected = 1
	if hideSelection ~= true then
		local characters = getElementData(localPlayer, "account:characters")

		setTimer(function(characters)
			openIntroPanelEndFrame()
			
			openCharacterPanel(characters)
		end, 2000, 1, characters)
	end
	clearChat()
end

function newCharacter_attemptCreateCharacter()
	local characterName = guiGetText(gui["txtCharName"])
	local nameCheckPassed, nameCheckError = checkValidCharacterName(characterName)
	if not nameCheckPassed then
		authen_msg("Crear personaje", "Error al procesar el nombre de tu personaje:\n".. nameCheckError )
		return
	end

	local race = 0
	if (guiCheckBoxGetSelected(gui["chkBlack"])) then
		race = 0
	elseif (guiCheckBoxGetSelected(gui["chkWhite"])) then
		race = 1
	elseif (guiCheckBoxGetSelected(gui["chkAsian"])) then
		race = 2
	else
		authen_msg("Crear personaje", "Error al procesar su raza:\nNo Seleccionada" )
		return
	end

	local gender = 0
	if (guiRadioButtonGetSelected( gui["rbMale"] )) then
		gender = 0
	elseif (guiRadioButtonGetSelected( gui["rbFemale"] )) then
		gender = 1
	else
		authen_msg("Crear personaje", "Error al procesar su genero:\nNo Seleccionada" )
		return
	end

	local skin = getElementModel( dummyPed )
	if not skin then
		authen_msg("Crear personaje", "Error al procesar la skind de personaje:\nNo Seleccionada." )
		return
	end


	local scrollHeight = guiScrollBarGetScrollPosition(gui["scrHeight"])
	scrollHeight = math.floor((scrollHeight / 2) + 150)

	local scrWeight = guiScrollBarGetScrollPosition(gui["scrWeight"])
	scrWeight = math.floor(scrWeight + 50)

	local scrAge = guiScrollBarGetScrollPosition(gui["scrAge"])
	scrAge = math.floor( (scrAge * 0.8 ) + 16 )
	
	for k, v in pairs(locations) do
		if v[7] == selectedSpawn then
			selectedSpawn = k 
			break
		end
	end

	if languageselected == nil then
		authen_msg("Crear personaje", "Error al Procesar idioma:\nNo Seleccionado." )
		return
	end
	
	guiSetEnabled(gui["btnCancel"], false)
	guiSetEnabled(gui["btnCreateChar"], false)
	guiSetEnabled(gui["_root"], false)
	
	setTimer(function ()
		selectStartPointGUI(characterName, characterDescription, race, gender, skin, scrollHeight, scrWeight, scrAge, languageselected, selectedMonth, scrDay, selectedSpawn) --This is the correct place. /MAXIME
	end, 1000, 1)
end

function newCharacter_response(statusID, statusSubID)
	if (statusID == 1) then
		authen_msg("Crear personaje", "Oops, algo salió mal. Inténtalo de nuevo\no contacta a un Administrador\nError ACC"..tostring(statusSubID) )
	elseif (statusID == 2) then
		if (statusSubID == 1) then
			authen_msg("Crear personaje", "El nombre de Personaje ya esta en\nuso, Lo sentimos. :(!" )
		else
			authen_msg("Crear personaje", "Oops, algo salio mal. Intentalo de nuevo\no contact a un Admnistrador.\nError ACD"..tostring(statusSubID) )
		end
	elseif (statusID == 3) then
		newCharacter_cancel(true)
		triggerServerEvent("accounts:characters:spawn", localPlayer, statusSubID, nil, nil, nil, nil, true)
		triggerServerEvent("updateCharacters", localPlayer)
		
		return
	end

	guiSetEnabled(gui["btnCancel"], true)
	guiSetEnabled(gui["btnCreateChar"], true)
	guiSetEnabled(gui["_root"], true)

end
addEventHandler("accounts:characters:new", root, newCharacter_response)

function selectStartPointGUI(characterName, characterDescription, race, gender, skin, scrollHeight, scrWeight, scrAge, languageselected, selectedMonth, scrDay, selectedSpawn)
	-- use this as a passthrough function to get location details

	triggerServerEvent("accounts:characters:new", localPlayer, characterName, characterDescription, race, gender, skin, scrollHeight, scrWeight, scrAge, languageselected, selectedMonth, scrDay, locations[selectedSpawn])
end

function isThisYearLeap(year)
     if (tonumber(year)%4) == 0 then
          return true
     else
          return false
     end
end

function monthToNumber(monthName)
	if not monthName then
		return 1
	else
		if monthName == "Enero" then
			return 1
		elseif monthName == "Febrero" then
			return 2
		elseif monthName == "Marzo" then
			return 3
		elseif monthName == "Abril" then
			return 4
		elseif monthName == "Mayo" then
			return 5
		elseif monthName == "Junio" then
			return 6
		elseif monthName == "Julio" then
			return 7
		elseif monthName == "Agosto" then
			return 8
		elseif monthName == "Septiembre" then
			return 9
		elseif monthName == "Octubre" then
			return 10
		elseif monthName == "Noviembre" then
			return 11
		elseif monthName == "Diciembre" then
			return 12
		else
			return 1
		end
	end
end

function monthNumberToName(monthNumber)
	if not monthNumber or not tonumber(monthNumber) then
		return "January"
	else
		monthNumber = tonumber(monthNumber)
		if monthNumber == 1 then
			return "Enero"
		elseif monthNumber == 2 then
			return "Febrero"
		elseif monthNumber == 3 then
			return "Marzo"
		elseif monthNumber == 4 then
			return "Abril"
		elseif monthNumber == 5 then
			return "Mayo"
		elseif monthNumber == 6 then
			return "Junio"
		elseif monthNumber == 7 then
			return "Julio"
		elseif monthNumber == 8 then
			return "Agosto"
		elseif monthNumber == 9 then
			return "Septiembre"
		elseif monthNumber == 10 then
			return "Octubre"
		elseif monthNumber == 11 then
			return "Noviembre"
		elseif monthNumber == 12 then
			return "Diciembre"
		else
			return "January"
		end
	end
end

function daysInMonth(month, year)
	if not month or not year or not tonumber(month) or not tonumber(year) then
		return 31
	else
		month = tonumber(month)
		year = tonumber(year)
	end

	if month == 1 then
		return 31
	elseif month == 2 then
		if isThisYearLeap(year) then
			return 29
		else
			return 28
		end
	elseif month == 3 then
		return 31
	elseif month == 4 then
		 return 30
	elseif month == 5 then
		return 31
	elseif month == 6 then
		return 30
	elseif month == 7 then
		return 31
	elseif month == 8 then
		return 31
	elseif month == 9 then
		return 30
	elseif month == 10 then
		return 31
	elseif month == 11 then
		return 30
	elseif month == 12 then
		return 31
	else
		return 31
	end
end

function getBirthday(age)
	if not age or not tonumber(age) then
		return 2015
	else
		age = tonumber(age)
	end

	local time = getRealTime()
	time.year = time.year + 1900
	return (time.year - age)
end

function getBetterDay(day)
	if not day or not tonumber(day) then
		return "1st"
	else
		day = tonumber(day)
		if day == 1 or day == 21 or day == 31 then
			return day.."st"
		elseif day == 2 or day == 22 then
			return day.."nd"
		elseif day == 3 or day == 23 then
			return day.."rd"
		else
			return day.."th"
		end
	end
end

local eventRunning = false
local eventTimer = false

local pedSpinTime = 1000
local pedSpinStartTick = false
local spinPed = false
local spinSkin = false

function spinThePed(thePed, skin)
	if eventRunning then
		removeEventHandler("onClientRender", root, addSpinPed)
		eventRunning = false
		
		if eventTimer and isTimer(eventTimer) then killTimer(eventTimer) end
		eventTimer = false
		
		spinSkin = false
	end
	
	spinSkin = skin
	spinPed = thePed
	
	addEventHandler("onClientRender", root, addSpinPed)
	eventRunning = true
	
	pedSpinStartTick = getTickCount()
end

function addSpinPed()
	local ticksSinceStart = getTickCount()-pedSpinStartTick
	
	if ticksSinceStart < pedSpinTime then
		local _, _, rz = interpolateBetween(0, 0, 0, 0, 0, pedSpinTime, ticksSinceStart/1250, "InBack")
		
		setElementRotation(spinPed, 0, 0, -rz)
	else
		setElementModel(spinPed, spinSkin)
		removeSpinPed()
	end
end

function removeSpinPed()
	if eventRunning then
		removeEventHandler("onClientRender", root, addSpinPed)
		eventRunning = false
		
		if eventTimer and isTimer(eventTimer) then killTimer(eventTimer) end
		eventTimer = false
		
		spinSkin = false
	end
end