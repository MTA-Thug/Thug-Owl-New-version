setTimer(function()
	dgsSetRenderSetting("postGUI", false)
	dgsSetRenderSetting("renderPriority", "low")
end, 1000, 1)

local function onResourceStart()
	--clearChat()
	setPlayerHudComponentVisible("weapon", false)
	setPlayerHudComponentVisible("ammo", false)
	setPlayerHudComponentVisible("vehicle_name", false)
	setPlayerHudComponentVisible("money", false)
	setPlayerHudComponentVisible("clock", false)
	setPlayerHudComponentVisible("health", false)
	setPlayerHudComponentVisible("armour", false)
	setPlayerHudComponentVisible("breath", false)
	setPlayerHudComponentVisible("area_name", false)
	setPlayerHudComponentVisible("radar", false)
	setPlayerHudComponentVisible("crosshair", true)

	engineSetAsynchronousLoading(true, true)
	setWorldSpecialPropertyEnabled("extraairresistance", false)
	setAmbientSoundEnabled( "gunfire", false )
	setDevelopmentMode( false )
	setPedTargetingMarkerEnabled(false) -- TMTMTL
	guiSetInputMode("no_binds_when_editing")
	
	triggerServerEvent("playerJoinResourceStart", localPlayer)
end
addEventHandler( "onClientResourceStart", getResourceRootElement( ), onResourceStart )

--[[ XML STORAGE ]]--
local oldXmlFileName = "settings.xml"
local migratedSettingsFile = "@migratedsettings.empty"
local xmlFileName = "@settings.xml"
function loadSavedData(parameter, default)
	-- migrate existing settings
	if not fileExists(migratedSettingsFile) then
		if not fileExists(xmlFileName) and fileExists(oldXmlFileName) then
			fileRename(oldXmlFileName, xmlFileName)
		end
		fileClose(fileCreate(migratedSettingsFile))
	end
	local xmlRoot = xmlLoadFile( xmlFileName )
	if (xmlRoot) then
		local xmlNode = xmlFindChild(xmlRoot, parameter, 0)
		if xmlNode then
			return xmlNodeGetValue(xmlNode)
		end
	end
	return default or false
end

function appendSavedData(parameter, value)
	setElementData(localPlayer, parameter, value, false)
	local xmlFile = xmlLoadFile ( xmlFileName )
	if not (xmlFile) then
		xmlFile = xmlCreateFile( xmlFileName, "login" )
	end

	local xmlNode = xmlFindChild (xmlFile, parameter, 0)
	if not (xmlNode) then
		xmlNode = xmlCreateChild(xmlFile, parameter)
	end
	xmlNodeSetValue ( xmlNode, value )
	xmlSaveFile(xmlFile)
	xmlUnloadFile(xmlFile)
end

--MAXIME--
-- function loadSavedData3(parameter)
	-- for i = 2, 14, 2 do
		-- if loadSavedData(parameter, tostring(i*5)) then
			-- return loadSavedData(parameter, tostring(i*5))
		-- end
	-- end
	-- return "10"
-- end

--MAXIME

local BizNoteFont18 = dxCreateFont ( ":resources/BizNote.ttf" , 18 )

fontType = {-- (1)font (2)scale offset
	["default"] = {"default", 1},
	["default-bold"] = {"default-bold",1},
	["clear"] = {"clear",1.1},
	["arial"] = {"arial",1},
	["sans"] = {"sans",1.2},
	["pricedown"] = {"pricedown",3},
	["bankgothic"] = {"bankgothic",4},
	["diploma"] = {"diploma",2},
	["beckett"] = {"beckett",2},
	["BizNoteFont18"] = {"BizNoteFont18",1.1},
}

function loadSavedData2(parameter)

	for key, font in pairs(fontType) do
		local value = loadSavedData(parameter, font[1])
		if value then
			return value
		end
	end

	return false
end

--[[ END XML STORAGE ]]--

--[[ START ANIMATION STUFF ]]--
local happyAnims = {
	{ "ON_LOOKERS", "wave_loop"}
}

local idleAnims = {
	{ "PLAYIDLES", "shift"},
	{ "PLAYIDLES", "shldr"},
	{ "PLAYIDLES", "stretch"},
	{ "PLAYIDLES", "strleg"},
	{ "PLAYIDLES", "time"}
}

local danceAnims = {
	{ "DANCING", "dance_loop" },
	{ "STRIP", "strip_D" },
	{ "CASINO", "manwinb" },
	{ "OTB", "wtchrace_win" }
}

local deathAnims = {
	{ "GRAVEYARD", "mrnF_loop" },
	{ "GRAVEYARD", "mrnM_loop" }
}

function getRandomAnim( animType )
	if (animType == 1) then -- happy animations
		return happyAnims[ math.random(1, #happyAnims) ]
	elseif (animType == 2) then -- idle animations
		return idleAnims[ math.random(1, #idleAnims) ]
	elseif (animType == 3) then -- idle animations
		return danceAnims[ math.random(1, #danceAnims) ]
	elseif (animType == 4) then -- death animations
		return deathAnims[ math.random(1, #deathAnims) ]
	end
end
--[[ END ANIMATION STUFF ]]--

function clearChat()
	local lines = getChatboxLayout()["chat_lines"]
	for i=1,lines do
		outputChatBox("")
	end
end
addCommandHandler("clearchat", clearChat)



--MAXIME
function applyClientConfigSettings()

	local borderVeh = tonumber( loadSavedData("borderVeh", "1") )
	setElementData(localPlayer, "borderVeh", borderVeh, false)

	local bgVeh = tonumber( loadSavedData("bgVeh", "1") )
	setElementData(localPlayer, "bgVeh", bgVeh, false)

	local bgPro = tonumber( loadSavedData("bgPro", "1") )
	setElementData(localPlayer, "bgPro", bgPro, false)

	local borderPro = tonumber( loadSavedData("borderPro", "1") )
	setElementData(localPlayer, "borderPro", borderPro, false)

	local enableOverlayDescription = tonumber( loadSavedData("enableOverlayDescription", "1") )
	setElementData(localPlayer, "enableOverlayDescription", enableOverlayDescription or 1, false)

	local enableOverlayDescriptionVeh = tonumber( loadSavedData("enableOverlayDescriptionVeh", "1") )
	setElementData(localPlayer, "enableOverlayDescriptionVeh", enableOverlayDescriptionVeh or 1, false)

	local enableOverlayDescriptionVehPin = tonumber( loadSavedData("enableOverlayDescriptionVehPin", "1") )
	setElementData(localPlayer, "enableOverlayDescriptionVehPin", enableOverlayDescriptionVehPin, false)

	local enableOverlayDescriptionPro = tonumber( loadSavedData("enableOverlayDescriptionPro", "1") )
	setElementData(localPlayer, "enableOverlayDescriptionPro", enableOverlayDescriptionPro or 1, false)

	local enableOverlayDescriptionProPin = tonumber( loadSavedData("enableOverlayDescriptionProPin", "1") )
	setElementData(localPlayer, "enableOverlayDescriptionProPin", enableOverlayDescriptionProPin or 1, false)

	local cFontPro = loadSavedData2("cFontPro")
	setElementData(localPlayer, "cFontPro", cFontPro or "BizNoteFont18", false)

	local cFontVeh = loadSavedData2("cFontVeh")
	setElementData(localPlayer, "cFontVeh", cFontVeh or "default", false)

	-- local sVeh = tonumber( loadSavedData3("sVeh", "sVeh") )
	-- setElementData(localPlayer, "sVeh", sVeh, false)

	-- local sPro = tonumber( loadSavedData3("sPro") )
	-- setElementData(localPlayer, "sPro", sPro, false)




	local blurEnabled = tonumber( loadSavedData("motionblur", "1") )
	if (blurEnabled == 1) then
		setBlurLevel(38)
	else
		setBlurLevel(0)
	end

	local skyCloudsEnabled = tonumber( loadSavedData("skyclouds", "1") )
	if (skyCloudsEnabled == 1) then
		setCloudsEnabled ( true )
	else
		setCloudsEnabled ( false )
	end

	local streamingMediaEnabled = tonumber(loadSavedData("streamingmedia", "1"))
	if streamingMediaEnabled == 1 then
		setElementData(localPlayer, "streams", 1, true)
	else
		setElementData(localPlayer, "streams", 0, true)
	end

	local phone_anim = tonumber(loadSavedData("phone_anim", "1"))
	if phone_anim == 1 then
		setElementData(localPlayer, "phone_anim", 1, true)
	else
		setElementData(localPlayer, "phone_anim", 0, true)
	end
	--[[
	local setNametagsEnabled = tonumber( loadSavedData("shownametags", "1") )
	if (setNametagsEnabled == 1) then
		setNametagsEnabled ( true )
	else
		setNametagsEnabled ( false )
	end]]
end
--addEventHandler("accounts:settings:loadGraphicSettings", root, applyClientConfigSettings)
--addEventHandler("onClientResourceStart", root, applyClientConfigSettings)

-- For the skin selection

asianMales = {1,2,5,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,39,30,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,71,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,150,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,170,171,173,174,175,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306}

blackMales = {1,2,3,4,5,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,39,30,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,71,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,150,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,170,171,173,174,175,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306}
whiteMales = {1,2,3,4,5,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,39,30,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,71,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,150,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,170,171,173,174,175,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306}
blackFemales = {6,7,8,9,10,11,23,24,31,32,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,72,116,151,152,169,172}
whiteFemales = {6,7,8,9,10,11,23,24,31,32,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,72,116,151,152,169,172 }
asianFemales = {6,7,8,9,10,11,23,24,31,32,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,72,116,151,152,169,172}

local screenX, screenY = guiGetScreenSize( )
local label = guiCreateLabel( 0, 0, screenX, 15, ""..exports.global:getServerShortName().." "..exports.global:getScriptVersion().."", false )
guiSetSize( label, guiLabelGetTextExtent( label ) + 5, 14, false )
guiSetPosition( label, screenX - guiLabelGetTextExtent( label ) - 5, screenY - 27, false )
guiSetAlpha( label, 0.5 )

addEventHandler('onClientGUIClick', label, function()
	local url = "http://dev."..exports["global"]:getServerWebLink()..""
	--triggerEvent('debug:releases', localPlayer)
	setClipboard(url)
	outputChatBox("Copiado '".. url .. "' al portapapeles!")
end, false)

function stopNameChange(oldNick, newNick)
	if (source==localPlayer) then
		local legitNameChange = getElementData(localPlayer, "legitnamechange")

		if (oldNick~=newNick) and (legitNameChange==0) then
			triggerServerEvent("resetName", localPlayer, oldNick, newNick)
			
			outputChatBox("Da click en 'Cambiar personaje' si lo que quieres es cambiar tu nombre, crea un nuevo personaje o checa en el discord.", 255, 0, 0)
		end
	end
end
addEventHandler("onClientPlayerChangeNick", root, stopNameChange)