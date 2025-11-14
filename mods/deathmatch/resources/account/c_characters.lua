addEvent("account:character:select", true )
addEvent("account:character:spawned", true)

characterPanelUI = {
	window = {},
	button = {},
	edit = {},
	scrollpane = {},
	checkbox = {},
	combobox = {},
	label = {},
	image = {},
}

local selectedCharacter = 1
local sx, sy = guiGetScreenSize()

loginScreens = {
	[1] = { 1324.1245117188, -718.6396484375, 110.76223754883, 1341.3719482422, -817.13720703125, 109.88974761963 },
	[2] = { 2174.9399414063, -1064.8714599609, 79.458114624023, 2085.4343261719, -1109.4544677734, 78.4111328125 },
	[3] = { 2088.4868164063, -1751.0032958984, 13.419298171997, 1991.2004394531, -1772.8931884766, 20.915758132935 },
	[4] = { 1393.1622314453, -1568.7086181641, 88.128997802734, 1456.677734375, -1637.5545654297, 53.114582061768 },
	[5] = { 46.309753417969, -1698.5400390625, 51.138675689697, 118.90101623535, -1766.6478271484, 41.555904388428 },
}
endCam = {
        [0] = {591.1669921875, -1827.3310546875, 10.137532234191, 570.09375, -1849.947265625, 4.968677997},
        [1] = {2511.8854980469, -1679.1414794922, 17.823833465576, 2425.4426269531, -1641.1086425781, -15.056860923767},
        [2] = {1553.4459228516, -1365.8366699219, 332.95718383789, 1495.1271972656, -1295.9808349609, 291.49520874023},
        [3] = {-2233.2431640625, -1705.6872558594, 484.6149597168, -2268.3579101563, -1797.0213623047, 463.99838256836},
}
startCam = {
        [0] = {1309.4599609375, -2123.7509765625, 106.98361206055, 1309.53515625, -1818.5615234375, 76.211189270 },
        [1] = {2637.0703125, -1719.1510009766, 90.978698730469, 2636.2329101563, -1718.8670654297, 90.511764526367},
        [2] = {1862.1447753906, -1743.5769042969, 616.80279541016, 1807.4505615234, -1676.6506347656, 566.50939941406},
        [3] = {-1553.6662597656, -1547.2840576172, 76.449432373047, -1653.0958251953, -1555.7768554688, 69.997413635254},
}
originalStartCam = {
        [0] = {1309.4599609375, -2123.7509765625, 106.98361206055, 1309.53515625, -1818.5615234375, 76.211189270 },
        [1] = {2637.0703125, -1719.1510009766, 90.978698730469, 2636.2329101563, -1718.8670654297, 90.511764526367},
        [2] = {1862.1447753906, -1743.5769042969, 616.80279541016, 1807.4505615234, -1676.6506347656, 566.50939941406},
        [3] = {-1553.6662597656, -1547.2840576172, 76.449432373047, -1653.0958251953, -1555.7768554688, 69.997413635254},
}

local function getSelectionScreenID()
	local hasThisPerk, thisPerkValue = exports.donators:hasPlayerPerk(localPlayer, 24) --Groove St
	if hasThisPerk and tonumber(thisPerkValue) == 1 then
		return 1
	end

	hasThisPerk, thisPerkValue = exports.donators:hasPlayerPerk(localPlayer, 25) --Star Tower
	if hasThisPerk and tonumber(thisPerkValue) == 1 then
		return 2
	end

	hasThisPerk, thisPerkValue = exports.donators:hasPlayerPerk(localPlayer, 26) --Mount Chiliad
	if hasThisPerk and tonumber(thisPerkValue) == 1 then
		return 3
	end

	return 0
end

characterPanelGUI = {
	window = {},
	button = {},
	label = {},
	image = {},
	edit = {},
	checkbox = {},
	scrollpane = {},
	detectarea = {},
	
}

selectedCharacterKey = 1
loadedCharacters = false
characterPanelLoaded = false
dummyCharactersPed = false
objCharactersPrev = false
rotatePedTimer = false
local sx, sy = guiGetScreenSize()

function showSelectCharacterScreen()
	local characters = getElementData(localPlayer, "account:characters")
	
	if characters and #characters > 0 then
		destroyLoginPanel()
		
		setTimer(function(characters)
			openCharacterPanel(characters)
		end, 2000, 1, characters)
	else
		-- go to char creation
		newCharacter_init()
	end
end

function openCharacterPanel(characterTable)
	if characterPanelLoaded then
		return
	end
	
	selectedCharacterKey = 1
	
	loadedCharacters = characterTable
	
	characterPanelLoaded = true
	showCursor(true)
	showChat(false)
	
	--[[if (loginPanelGUI.image["background"] and not isElement(loginPanelGUI.image["background"])) or not loginPanelGUI.image["background"] then
		loginPanelGUI.image["background"] = dgsCreateImage(0,0,sx,sy, "files/background.png", false, nil, tocolor(255,255,255,0))
		dgsSetProperty(loginPanelGUI.image["background"], "changeOrder", false)
		
		dgsSetAlpha(loginPanelGUI.image["background"], 0)
		dgsAlphaTo(loginPanelGUI.image["background"], 1, "OutQuad", 2000)
	end]]
	
	local guiWidth = 400
	--local guiHeight = 600
	local guiHeight = 500
	local logoSize = 100
	local sizeModifierForLogo = sy/3
	
	if loadedCharacters and #loadedCharacters > 0 then
		characterPanelGUI.window["main"] = dgsCreateWindow(0, sy/2 - guiHeight/2 + logoSize/2 - 27.5, guiWidth, guiHeight, "", false)
		dgsWindowSetCloseButtonEnabled(characterPanelGUI.window["main"], false)
		dgsWindowSetSizable(characterPanelGUI.window["main"], false)
		dgsWindowSetMovable(characterPanelGUI.window["main"], false)
		dgsCenterElement(characterPanelGUI.window["main"], false, true)
		dgsSetProperty(characterPanelGUI.window["main"],"titleHeight",75)
		dgsSetAlpha(characterPanelGUI.window["main"], 0)
		
		characterPanelGUI.image["logo"] = dgsCreateImage(0, -logoSize-55, logoSize, logoSize, "new-login-panel/logo.png", false, characterPanelGUI.window["main"])
		dgsCenterElement(characterPanelGUI.image["logo"], false, true)
		
		
		characterPanelGUI.label[1] = dgsCreateLabel(0, -60, guiWidth-10, 20, "Contador de personajes: "..#characterTable.."", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label[1], "right", false)
		dgsSetProperty(characterPanelGUI.label[1],"textSize",{1,1})
		--dgsLabelSetColor(characterPanelGUI.label[1], 255, 255, 255)
		
		characterPanelGUI.label[2] = dgsCreateLabel(0, -30, guiWidth, 20, "Selecciona un personaje para jugar!", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label[2], "center", false)
		
		local greetings = {
        "¡Hola!",
        "¡Bienvenido!",
        "Hola",
        "¡Ey!",
        "Hola",
		}
		
		local username = getElementData(localPlayer, "account:username")
		greeting = greetings[math.random(#greetings)]
		
		characterPanelGUI.label[3] = dgsCreateLabel(10, -60, guiWidth, 20, greeting..", "..username..".", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label[3], "left", false)
		
		characterPanelGUI.button["spawnchar"] = dgsCreateButton(5, 380, guiWidth-40, 35, "Seleccionar personaje", false, characterPanelGUI.window["main"])
		dgsSetProperty(characterPanelGUI.button["spawnchar"], "changeOrder", false)
		addEventHandler("onDgsMouseClickDown", characterPanelGUI.button["spawnchar"], function()
			closeCharacterPanel(characterTable[selectedCharacterKey][1])
		end, false)
		dgsCenterElement(characterPanelGUI.button["spawnchar"], false, true)
		
		characterPanelGUI.label["charactername"] = dgsCreateLabel(0, 5, guiWidth, 20, "", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label["charactername"], "center", false)
		dgsSetProperty(characterPanelGUI.label["charactername"],"textSize",{1,1})
		dgsLabelSetColor(characterPanelGUI.label["charactername"], 255, 255, 255)
		
		-- preview obj start
		dgsLocateObjectPreviewResource("object_preview")

		local int = getElementInterior(localPlayer)
		local dim = getElementDimension(localPlayer)
		
		dummyCharactersPed = createPed(1,0,0,1)  -- Create a vehicle
		setElementInterior(dummyCharactersPed, int)
		setElementDimension(dummyCharactersPed, dim)
		objCharactersPrev = dgsCreateObjectPreviewHandle(dummyCharactersPed,0,0,0)  -- Create object preview handle, remember to destroy this
		charactersImage = dgsCreateImage(50,25,300,300,_,false,characterPanelGUI.window["main"])  -- Create an image
		dgsAttachObjectPreviewToImage(objCharactersPrev,charactersImage)  -- Apply
		exports.object_preview:setRotation(objCharactersPrev,0,0,180)
		rotatePedTimer = setTimer(function()
			exports.object_preview:setRotation(objCharactersPrev, 0, 0, 180+math.sin(getTickCount() / 3000) * 90)
		end,50,0)
		-- preview obj end
		
		characterPanelGUI.label["characterinfo"] = dgsCreateLabel(0, 350, guiWidth, 25, "", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label["characterinfo"], "center", false)
		dgsSetProperty(characterPanelGUI.label["characterinfo"],"textSize",{1,1})
		dgsLabelSetColor(characterPanelGUI.label["characterinfo"], 255, 255, 255)
		
		createCharacterPreview(selectedCharacterKey)
		
		characterPanelGUI.button["nextchar"] = dgsCreateButton(sx-(sizeModifierForLogo)-20, sy-80, sizeModifierForLogo, 35, "Siguiente personaje", false)
		dgsSetProperty(characterPanelGUI.button["nextchar"], "changeOrder", false)
		addEventHandler("onDgsMouseClickDown", characterPanelGUI.button["nextchar"], function()
			if selectedCharacterKey + 1 > #characterTable then
				selectedCharacterKey = 1
			else
				selectedCharacterKey = selectedCharacterKey + 1
			end
			
			createCharacterPreview(selectedCharacterKey)
		end, false)
		
		characterPanelGUI.button["prevchar"] = dgsCreateButton(20, sy-80, sizeModifierForLogo, 35, "Personaje anterior", false)
		dgsSetProperty(characterPanelGUI.button["prevchar"], "changeOrder", false)
		addEventHandler("onDgsMouseClickDown", characterPanelGUI.button["prevchar"], function()
			if selectedCharacterKey - 1 == 0 then
				selectedCharacterKey = #characterTable
			else
				selectedCharacterKey = selectedCharacterKey - 1
			end
			
			createCharacterPreview(selectedCharacterKey)
		end, false)
		
		--[[characterPanelGUI.button["logout"] = dgsCreateButton(20, 80-35, sizeModifierForLogo, 35, "Logout", false)
		dgsSetProperty(characterPanelGUI.button["logout"], "changeOrder", false)
		addEventHandler("onDgsMouseClickDown", characterPanelGUI.button["logout"], function()
			closeCharacterPanel(false)
			
			setTimer(function()
				triggerServerEvent("playerRequestedLogoutEvent", localPlayer, localPlayer)
			end, 2000, 1)
		end, false)]]
	else
		characterPanelGUI.window["main"] = dgsCreateWindow(0, sy/2 - guiHeight/2 + logoSize/2 - 27.5, guiWidth, guiHeight, "", false)
		dgsWindowSetCloseButtonEnabled(characterPanelGUI.window["main"], false)
		dgsWindowSetSizable(characterPanelGUI.window["main"], false)
		dgsWindowSetMovable(characterPanelGUI.window["main"], false)
		dgsCenterElement(characterPanelGUI.window["main"], false, true)
		dgsSetProperty(characterPanelGUI.window["main"],"titleHeight",75)
		dgsSetAlpha(characterPanelGUI.window["main"], 0)
		
		dgsSetSize(characterPanelGUI.window["main"], guiWidth, 0, false)
		
		characterPanelGUI.image["logo"] = dgsCreateImage(0, -logoSize-55, logoSize, logoSize, "new-login-panel/logo.png", false, characterPanelGUI.window["main"])
		dgsCenterElement(characterPanelGUI.image["logo"], false, true)
		
		characterPanelGUI.label[1] = dgsCreateLabel(0, -60, guiWidth-10, 20, "Contador de personajes: 0", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label[1], "right", false)
		dgsSetProperty(characterPanelGUI.label[1],"textSize",{1,1})
		--dgsLabelSetColor(characterPanelGUI.label[1], 255, 255, 255)
		
		characterPanelGUI.label[2] = dgsCreateLabel(0, -30, guiWidth, 20, "Debes crearte un personaje para continuar!", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label[2], "center", false)
		
		local greetings = {
        "¡Hola!",
        "¡Bienvenido!",
        "Hola",
        "¡Ey!",
        "Hola",
		}
		
		local username = getElementData(localPlayer, "account:username")
		greeting = greetings[math.random(#greetings)]
		
		characterPanelGUI.label[3] = dgsCreateLabel(10, -60, guiWidth, 20, greeting..", "..username..".", false, characterPanelGUI.window["main"])
		dgsLabelSetHorizontalAlign(characterPanelGUI.label[3], "left", false)
	end
	
	characterPanelGUI.button["createnew"] = dgsCreateButton(sx-(sizeModifierForLogo)-20, 80-35, sizeModifierForLogo, 35, "Crear nuevo personaje", false)
	dgsSetProperty(characterPanelGUI.button["createnew"], "changeOrder", false)
	addEventHandler("onDgsMouseClickDown", characterPanelGUI.button["createnew"], function()
		if characterTable then
			closeCharacterPanel()
			
			setTimer(function()
				newCharacter_init()
			end, 2000, 1)
		else
			exports.hud:sendBottomNotification(localPlayer, "Limite de personajes", "Ya tienes el límite de "..getAccountCharacterLimit(localPlayer).." personajes.")
		end
	end, false)
	
	dgsSetEnabled(characterPanelGUI.window["main"], false)
	
	if characterPanelGUI.button["nextchar"] and isElement(characterPanelGUI.button["nextchar"]) then dgsSetEnabled(characterPanelGUI.button["nextchar"], false) end
	if characterPanelGUI.button["prevchar"] and isElement(characterPanelGUI.button["prevchar"]) then dgsSetEnabled(characterPanelGUI.button["prevchar"], false) end
	
	--dgsSetEnabled(characterPanelGUI.button["logout"], false)
	
	dgsSetEnabled(characterPanelGUI.button["createnew"], false)

	if characterPanelGUI.button["spawnchar"] and isElement(characterPanelGUI.button["spawnchar"]) then dgsSetEnabled(characterPanelGUI.button["prevchar"], false) end
	
	setTimer(function()
		dgsSetEnabled(characterPanelGUI.window["main"], true)
	
		if characterPanelGUI.button["nextchar"] and isElement(characterPanelGUI.button["nextchar"]) then dgsSetEnabled(characterPanelGUI.button["nextchar"], true) end
		if characterPanelGUI.button["prevchar"] and isElement(characterPanelGUI.button["prevchar"]) then dgsSetEnabled(characterPanelGUI.button["prevchar"], true) end
		
		--dgsSetEnabled(characterPanelGUI.button["logout"], false)
		
		dgsSetEnabled(characterPanelGUI.button["createnew"], true)

		if characterPanelGUI.button["spawnchar"] and isElement(characterPanelGUI.button["spawnchar"]) then dgsSetEnabled(characterPanelGUI.button["prevchar"], true) end
	end, 2000, 1)
	
	dgsAlphaTo(characterPanelGUI.window["main"], 1, "OutQuad", 2000)
end
addEvent("openCharacterPanelEvent", true)
addEventHandler("openCharacterPanelEvent", root, openCharacterPanel)

function createCharacterPreview(characterKey)
	local skinID = loadedCharacters[characterKey][9]
	local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(skinID))	

	if mod then
		setElementModel(dummyCharactersPed, mod.base_id)
		setElementData(dummyCharactersPed, "skinID", skinID)
	else
		setElementData(dummyCharactersPed, "skinID", nil)
		setElementModel(dummyCharactersPed, skinID)
	end
	
	local status = loadedCharacters[characterKey][3]
	local statusText = ""
	if status == 0 then
		dgsSetEnabled(characterPanelGUI.button["spawnchar"], true)
		statusText = "Vivo"
	else
		dgsSetEnabled(characterPanelGUI.button["spawnchar"], false)
		statusText = "Muerto"
	end
	
	local name = loadedCharacters[characterKey][2]
	dgsSetText(characterPanelGUI.label["charactername"], tostring(name):gsub("_", " ").." - "..statusText)
	
	local descriptionText = "Tiempo total jugado: "..loadedCharacters[characterKey][4].."hr"
	dgsSetText(characterPanelGUI.label["characterinfo"], descriptionText)
	
	--[[
	
	 characters[i] = { }
	characters[i][1] = tonumber(row["id"])
	characters[i][2] = row["charactername"]
	characters[i][3] = tonumber(row["cked"])
	characters[i][4] = tonumber(row["hoursplayed"])
	characters[i][5] = tonumber(row["real_age"])
	characters[i][6] = tonumber(row["gender"])
	characters[i][7] = tonumber(row["skincolor"])
	characters[i][8] = nil
	characters[i][9] = tonumber(row["skin"])
	characters[i][11] = tonumber(row["weight"])
	characters[i][12] = tonumber(row["height"])
	characters[i][13] = nil
	characters[i][14] = nil
	characters[i][15] = tonumber(row["clothingid"])
	
	]]
end

function closeCharacterPanel(goToCharacter)
	dgsSetEnabled(characterPanelGUI.window["main"], false)
	
	if characterPanelGUI.button["nextchar"] and isElement(characterPanelGUI.button["nextchar"]) then dgsSetEnabled(characterPanelGUI.button["nextchar"], false) end
	if characterPanelGUI.button["prevchar"] and isElement(characterPanelGUI.button["prevchar"]) then dgsSetEnabled(characterPanelGUI.button["prevchar"], false) end
	
	--dgsSetEnabled(characterPanelGUI.button["logout"], false)
	
	dgsSetEnabled(characterPanelGUI.button["createnew"], false)

	if characterPanelGUI.button["spawnchar"] and isElement(characterPanelGUI.button["spawnchar"]) then dgsSetEnabled(characterPanelGUI.button["prevchar"], false) end
	
	dgsAlphaTo(characterPanelGUI.window["main"], 0, "OutQuad", 2000)
	--dgsAlphaTo(loginPanelGUI.image["background"], 0, "OutQuad", 2000)
	if characterPanelGUI.button["nextchar"] and isElement(characterPanelGUI.button["nextchar"]) then dgsAlphaTo(characterPanelGUI.button["nextchar"], 0, "OutQuad", 2000) end
	if characterPanelGUI.button["prevchar"] and isElement(characterPanelGUI.button["prevchar"]) then dgsAlphaTo(characterPanelGUI.button["prevchar"], 0, "OutQuad", 2000) end
	--dgsAlphaTo(characterPanelGUI.button["logout"], 0, "OutQuad", 2000)
	dgsAlphaTo(characterPanelGUI.button["createnew"], 0, "OutQuad", 2000)
	if characterPanelGUI.button["spawnchar"] and isElement(characterPanelGUI.button["spawnchar"]) then dgsAlphaTo(characterPanelGUI.button["spawnchar"], 0, "OutQuad", 2000) end
	
	characterPanelLoaded = false
	
	if rotatePedTimer and isTimer(rotatePedTimer) then
		killTimer(rotatePedTimer)
	end
	
	for k, v in pairs(characterPanelGUI.detectarea) do
		if v and isElement(v) then
			destroyElement(v)
		end
	end
	
	for k, v in pairs(characterPanelGUI.button) do
		if v and isElement(v) then
			destroyElement(v)
		end
	end
	
	if objCharactersPrev and isElement(objCharactersPrev) then destroyElement(objCharactersPrev) end
	if dummyCharactersPed and isElement(dummyCharactersPed) then destroyElement(dummyCharactersPed) end
	if charactersImage and isElement(charactersImage) then destroyElement(charactersImage) end
	
	if goToCharacter then
		sendMeToCharacter(goToCharacter)
	else
		setTimer(function()
			if characterPanelGUI.window["main"] and isElement(characterPanelGUI.window["main"]) then
				destroyElement(characterPanelGUI.window["main"]) 
			end
		end, 2050, 1)
	end
end
addEvent("closeCharacterPanelEvent", true)
addEventHandler("closeCharacterPanelEvent", root, openCharacterPanel)

function sendMeToCharacter(characterID)
	if characterPanelGUI.window["main"] and isElement(characterPanelGUI.window["main"]) then
		dgsSetEnabled(characterPanelGUI.window["main"], false)
		dgsAlphaTo(characterPanelGUI.window["main"], 0, "OutQuad", 2000)
	end
	
	if loginPanelGUI.image["background"] and isElement(loginPanelGUI.image["background"]) then
		dgsSetEnabled(loginPanelGUI.image["background"], false)
		dgsAlphaTo(loginPanelGUI.image["background"], 0, "OutQuad", 2000)
	end
	
	setTimer(function(characterID)
		triggerServerEvent("accounts:characters:spawn", localPlayer, characterID)
		
		-- any gui's that may possibly be there, put them here to get rid of them
		if loginPanelGUI.image["background"] and isElement(loginPanelGUI.image["background"]) then
			destroyElement(loginPanelGUI.image["background"]) 
		end
		
		if characterPanelGUI.window["main"] and isElement(characterPanelGUI.window["main"]) then
			destroyElement(characterPanelGUI.window["main"]) 
		end
		
		showCursor(false)
		showChat(true)
		
		killLoginIntro()
	end, 2000, 1, characterID)
end

local characterControls = {
	controlsTitle = "Más Controles",
	
	controls = {
		[1] = {key="I", name="Inventario", tooltip="Alternar el inventario de tu personaje."},
		[2] = {key="TAB", name="Marcador", tooltip="Mostrar el marcador de jugadores actuales."},
		[3] = {key="F1", name="Centro de Ayuda", tooltip="Alternar el centro de ayuda."},
		[4] = {key="F3", name="Facciones", tooltip="Alternar ventana de facciones."},
		[5] = {key="F6", name="Idiomas", tooltip="Alternar ventana de idiomas."},
		[6] = {key="F10", name="Opciones", tooltip="Alternar ventana de opciones."},
		[7] = {key="T", name="IC Local", tooltip="Abrir chat local en personaje."},
		[8] = {key="Y", name="IC Radio", tooltip="Abrir chat de radio en personaje."},
		[9] = {key="B", name="OOC Local", tooltip="Abrir chat local fuera de personaje."},
		[10] = {key="U", name="Respuesta Rápida", tooltip="Abrir Respuesta Rápida para responder a tu mensaje privado más reciente."},
		[11] = {key="O", name="Panel de Amigos", tooltip="Alternar el panel de amigos."},
		[12] = {key="M", name="Alternar Ratón", tooltip="Alternar tu ratón para permitir la entrada de ratón."},
	}
}
	
function characters_onSpawn(fixedName, adminLevel, location)
	clearChat()
	showChat(true)
	guiSetInputEnabled(false)
	showCursor(false)
	--outputChatBox("You are now playing as '" .. fixedName .. "'.", 0, 255, 0)
	--exports.hud:sendBottomNotification(localPlayer, "Bienvenido, estás jugando ahora con '"..fixedName.."'.")
	exports.hud:sendBottomNotification(localPlayer, "Bienvenido!", "Estás jugando ahora como '"..fixedName.."'.")

	setElementData(localPlayer, "admin_level", adminLevel, false)

	-- TMTMTL
	options_enable()
	
	local characterControlsTimer = false

	if not exports["tm_controls"]:areControlsImported("character-controls") then
		exports["tm_controls"]:importControlPack("character-controls", characterControls, "account")
	end
	
	exports["tm_controls"]:showControlPack("character-controls")
	
	if characterControlsTimer and isTimer(characterControlsTimer) then killTimer(characterControlsTimer) end
	
	characterControlsTimer = setTimer(function()
		exports["tm_controls"]:removeControlPack("character-controls")
	end, 10000, 1)
	
	local _, element = exports["interior_system"]:findProperty(localPlayer)
	if element then
		local interiorStatus = getElementData(element, "status")
		for i = 0, 4 do
			setInteriorFurnitureEnabled(i, interiorStatus.furniture and true or false)
		end
	end

	setTimer(function(expectedLocation)
		local currentPositionX, currentPositionY = getElementPosition(localPlayer)
		local expectedPositionX, expectedPositionY = expectedLocation[1], expectedLocation[2]
		if getDistanceBetweenPoints2D( currentPositionX, currentPositionY, unpack( defaultCharacterSelectionSpawnPosition ) ) < 20 and getDistanceBetweenPoints2D( expectedPositionX, expectedPositionY, unpack( defaultCharacterSelectionSpawnPosition ) ) > 20 then -- but we shouldn't actually be near angel pine
			outputDebugString('Nos quedamos atascados en un río cerca de Angel Pine, ¡oooh!', 2)
			triggerServerEvent('accounts:characters:fixCharacterSpawnPosition', localPlayer, expectedLocation)
		end
	end, 5000, 1, location)
end
addEvent("accounts:characters:spawn", true)
addEventHandler("accounts:characters:spawn", root, characters_onSpawn)