-- in an effort to tidy the code up lol

sx, sy = guiGetScreenSize()

phoneShowing = false

setElementData(localPlayer, "exclusiveGUI", nil)

phoneGUI = {
	image = {},
	label = {},
	gridlist = {},
	button = {},
	memo = {},
	edit = {},
	scrollpane = {},
	tabpanel = {},
	tab = {},
	rndrect = {},
	combobox = {},
	colorpicker = {},
}

scaleRatio = sy/1000
scaleRatio = scaleRatio*0.7

phoneSmallFont = dgsCreateFont("files/font.otf", 12*scaleRatio, false, "cleartype")
phoneFont = dgsCreateFont("files/font.otf", 15*scaleRatio, false, "cleartype")
phoneMidFont = dgsCreateFont("files/font.otf", 17*scaleRatio, true, "cleartype")
phoneBigBoldFont = dgsCreateFont("files/font.otf", 21*scaleRatio, true, "cleartype")

realPhoneWidth, realPhoneHeight = 417, 840 -- these are the main ones
phoneWidth, phoneHeight = (realPhoneWidth-(realPhoneWidth-369))*scaleRatio, (realPhoneHeight-(realPhoneHeight-800))*scaleRatio -- this is used for wallpapers, don't touch this.

homeIconSize = 60*scaleRatio
iconSize = 85*scaleRatio

loadedCustomWallpaper = false
wallpaperID = 2
ringtoneID = 1
messageToneID = 1
currentSoundMode = 3
loadedNotes = nil
phoneHasNewsAcess = 0
currentPhoneNumber = nil
currentAdvertUsername = nil
currentNewsUsername = nil
currentApp = nil
currentPin = nil
currentApps = nil

function createPhoneGUI(phoneData, startCallingPhoneNumber)
	if phoneShowing == false then
		if not isCursorShowing() then
			executeCommandHandler("togglecursor")
		end
		
		setElementData(localPlayer, "exclusiveGUI", 1) -- REMOVED TEMPORARILY ADD BACK IN MAYBE
		dgsSetInputMode("no_binds_when_editing")
		
		currentPhoneNumber = tonumber(phoneData.number)
		phoneShowing = true

		wallpaperID = tonumber(phoneData.wallpaper)
		wallpaperURL = tostring(phoneData.customwallpaper)
		wallpaperColor = fromJSON(phoneData.customcolor or "")
		ringtoneID = tonumber(phoneData.ringtone)
		messageToneID = tonumber(phoneData.messagetone)
		currentSoundMode = tonumber(phoneData.soundmode) or 3
		hideNumber = tonumber(phoneData.hiddennumber)
		phoneHasNewsAcess = tonumber(phoneData.newsaccess)
		
		loadedNotes2 = fromJSON(phoneData.notes)
		loadedNotes = table.reverse(loadedNotes2 or {})
		
		currentApps = fromJSON(phoneData.apps or "") or {}
		
		currentCaseColor = tonumber(phoneData.casecolor)
		
		pin = tonumber(phoneData.pin)
		
		loadedContacts = fromJSON(phoneData.contacts)
		loadedMessages = phoneData.messages
		loadedCallHistory = fromJSON(phoneData.callhistory or "")
		
		currentAdvertUsername = phoneData.adusername
		currentNewsUsername = phoneData.newsusername
		
		phonePower = tonumber(phoneData.power)
		
		phoneGUI.image["phoneframe"] = dgsCreateImage(sx-100, sy-realPhoneHeight*scaleRatio-25, realPhoneWidth*scaleRatio, realPhoneHeight*scaleRatio, "files/phoneframe.png", false, false, tocolor(255,255,255,255))
		
		if currentCaseColor > 1 then
			phoneGUI.image["phoneframecase"] = dgsCreateImage(0, 0, realPhoneWidth*scaleRatio, realPhoneHeight*scaleRatio, phoneCases[currentCaseColor].image, false, phoneGUI.image["phoneframe"])
			dgsSetEnabled(phoneGUI.image["phoneframecase"], false)
		end
		
		dgsMoveTo(phoneGUI.image["phoneframe"], sx-realPhoneWidth*scaleRatio, sy-realPhoneHeight*scaleRatio-25, false, "OutQuad", 400) --Set Animation

		if tonumber(phonePower) == 1 then
			local calling = getElementData(localPlayer, currentPhoneNumber..":calling")
			if calling then
				local caller, number, displayNumber = calling["caller"], calling["number"], calling["displayNumber"]
				phoneAppCalled(caller, number, displayNumber)
				return
			end
			
			if pin and tonumber(pin) and string.len(pin) == 4 then
				phoneAppPIN(pin, startCallingPhoneNumber)
				currentPin = pin
				return
			else
				phoneAppHome(startCallingPhoneNumber)
			end
		else
			if pin and tonumber(pin) and string.len(pin) == 4 then
				currentPin = pin
			end
			phoneAppPowerOff()
		end
	else
		if startCallingPhoneNumber and number == currentPhoneNumber then
			phoneAppHome(startCallingPhoneNumber)
		end
	end
end
addEvent("createPhoneGUI", true)
addEventHandler("createPhoneGUI", root, createPhoneGUI)

function setupPhoneApp(appType)
	if isElement(phoneGUI.image["phonewallpaper"]) then
		destroyElement(phoneGUI.image["phonewallpaper"])
	end
	
	if appType then
		currentApp = appType
		
		if appType == "home" or appType == "pin" then
			if wallpaperURL and string.len(wallpaperURL) > 1 and isURLValid(wallpaperURL) then
				if loadedCustomWallpaper then
					phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, loadedCustomWallpaper, false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
					dgsCenterElement(phoneGUI.image["phonewallpaper"])
				else
					local texture = dgsCreateRemoteImage(wallpaperURL)
					if texture then			
						local tex = dgsRemoteImageGetTexture(texture)

						phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/off.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
						dgsCenterElement(phoneGUI.image["phonewallpaper"])
						
						addEventHandler("onDgsRemoteImageLoad", texture, function()
							local tex = dgsRemoteImageGetTexture(texture) --Get the texture from remote image
							local maskTex = dxCreateTexture("files/wallpapers/mask.png")  -- Your Mask ( You'd better use black&white texture )
							loadedCustomWallpaper = dgsCreateMask(tex, maskTex)
							
							if currentApp == "home" or currentApp == "pin" then
								dgsImageSetImage(phoneGUI.image["phonewallpaper"], loadedCustomWallpaper)
							end
						end,false)
					else
						phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/"..wallpaperID..".png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
						dgsCenterElement(phoneGUI.image["phonewallpaper"])
					end
				end
			else
				phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0	, phoneWidth, phoneHeight, "files/wallpapers/"..wallpaperID..".png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
				dgsCenterElement(phoneGUI.image["phonewallpaper"])
			end
			
			if wallpaperColor then
				colorR = wallpaperColor["red"]
				colorG = wallpaperColor["green"]
				colorB = wallpaperColor["blue"]
			else
				colorR = wallpapers[wallpaperID].textColor[1]
				colorG = wallpapers[wallpaperID].textColor[2]
				colorB = wallpapers[wallpaperID].textColor[3]
			end
		elseif appType == "adverts" or appType == "postadvert" or appType == "viewadvert" or appType == "editadvert" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/greymenu.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
		elseif appType == "darkadverts" or appType == "darkregister" or appType == "postdarkadvert" or appType == "viewdarkadvert" or appType == "editdarkadvert" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/darkmarket.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
		elseif appType == "news" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/news.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			colorR = 0
			colorG = 0
			colorB = 0
		elseif appType == "postnews" or appType == "viewnews" or appType == "editnews" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/newsfull.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			colorR = 0
			colorG = 0
			colorB = 0
		elseif appType == "banking" then
			--darkmenu
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/banking.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
		elseif appType == "weather" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/weather.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			
			colorR = 0
			colorG = 0
			colorB = 0
		elseif appType == "snake" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/snake.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			
			colorR = 255
			colorG = 255
			colorB = 255
		elseif appType == "flappydino" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/flappydino.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			
			colorR = 255
			colorG = 255
			colorB = 255
		elseif appType == "appstore" or appType == "appview" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/appstore.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			
			colorR = 255
			colorG = 255
			colorB = 255
		elseif appType == "calculator" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/calculator.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
			
			colorR = 0
			colorG = 0
			colorB = 0
		elseif appType == "poweroff" then
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/off.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"])
		else
			--lightmenu
			phoneGUI.image["phonewallpaper"] = dgsCreateImage(13, 0, phoneWidth, phoneHeight, "files/wallpapers/darkmenu.png", false, phoneGUI.image["phoneframe"], tocolor(255,255,255,255))
			dgsCenterElement(phoneGUI.image["phonewallpaper"]) -- if this doesn't fix it, put , true) back on the end of these.
			colorR = 40
			colorG = 40
			colorB = 40
		end
		
		dgsSetCurrentLayerIndex(phoneGUI.image["phonewallpaper"], -100)
	end
	
	--unload these
	if appType ~= "adverts" then
		loadedAdverts = nil
	end
	
	local phoneTime = getPhoneTime()
	phoneGUI.label["timelabel"] = dgsCreateLabel(28*scaleRatio, 5*scaleRatio, 74, 10, phoneTime, false, phoneGUI.image["phonewallpaper"], nil, 0.85, 0.85)
	dgsSetFont(phoneGUI.label["timelabel"], phoneFont)
	dgsSetProperty(phoneGUI.label["timelabel"], "textColor", tocolor(colorR, colorG, colorB))
	
	phoneTimeTimer = setTimer(function()
		local phoneTime = getPhoneTime()
		if phoneGUI.label["timelabel"] and isElement(phoneGUI.label["timelabel"]) then
			dgsSetText(phoneGUI.label["timelabel"], phoneTime)
		end
	end, 1000, 0)
	
	phoneGUI.image["network"] = dgsCreateImage(275*scaleRatio, 7, 74*scaleRatio, 14*scaleRatio, "files/icons/Network.png", false, phoneGUI.image["phonewallpaper"], tocolor(colorR, colorG, colorB))
	
	if appType == "callfailed" or appType == "phonecalling" or appType == "phonecall" then
	
	else
		phoneGUI.image["closephone"] = dgsCreateButton(0, 715*scaleRatio, homeIconSize, homeIconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/Home.png", ":tm_phone/files/icons/Home.png", ":tm_phone/files/icons/Home.png", tocolor(0, 0, 0, 150), tocolor(0, 0, 0, 255), tocolor(0, 0, 0, 200))
		dgsCenterElement(phoneGUI.image["closephone"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["closephone"], phoneFunctions)
		
		dgsSetProperty(phoneGUI.image["closephone"], "color",{tocolor(0, 0, 0, 150),tocolor(0, 0, 0,255),tocolor(0, 0, 0,100)})
	end
	
	return true
end

--PHONE FUNCTIONS START
function phoneFunctions(button)
	if soundModeSound and isElement(soundModeSound) then
		destroyElement(soundModeSound)
		soundModeSound = nil
	end
			
	if button == "right" then
		if source == phoneGUI.image["closephone"] then
			if currentApp == "home" or currentApp == "pin" then
				phoneAppPowerOff()
				triggerServerEvent("phonePowerState", localPlayer, localPlayer, currentPhoneNumber, 0)
			end
		end
	end
	
	if source == phoneGUI.image["settings"] then
		phoneAppSettings()
	elseif source == phoneGUI.image["phone"] then
		phoneAppPhone()
	elseif source == phoneGUI.image["notes"] then
		phoneAppNotes()
	elseif source == phoneGUI.image["health"] then
		phoneAppHealth()
	elseif source == phoneGUI.image["weather"] then
		phoneAppWeather()
	elseif source == phoneGUI.image["poweron"] then
		if currentPin and string.len(currentPin) == 4 then
			phoneAppPIN(currentPin)
			triggerServerEvent("phonePowerState", localPlayer, localPlayer, currentPhoneNumber, 1)
		else
			phoneAppHome()
			currentPin = nil
			triggerServerEvent("phonePowerState", localPlayer, localPlayer, currentPhoneNumber, 1)
		end
	elseif source == phoneGUI.image["home"] then
		if isElement(ringtonePreview) then
			destroyElement(ringtonePreview)
		end
		phoneAppHome()
	elseif source == phoneGUI.image["contacts"] then
		phoneAppContacts()
	elseif source == phoneGUI.image["messages"] then
		phoneAppMessages()
	elseif source == phoneGUI.image["phonebook"] then
		phoneAppPhonebook()
	elseif source == phoneGUI.image["maps"] then
		phoneAppMaps()
	elseif source == phoneGUI.image["wallet"] then
		phoneAppBanking()
	elseif source == phoneGUI.image["marketplace"] then
		phoneAppAdverts()
	elseif source == phoneGUI.image["darkmarket"] then
		phoneAppDarkMarket()
	elseif source == phoneGUI.image["news"] then
		phoneAppNews()
	elseif source == phoneGUI.image["youtube"] then
		phoneAppYouTube()
	elseif source == phoneGUI.image["youtubemusic"] then
		phoneAppYouTubeMusic()
	elseif source == phoneGUI.image["google"] then
		phoneAppGoogle()
	elseif source == phoneGUI.image["calculator"] then
		phoneAppCalculator()
	elseif source == phoneGUI.image["snake"] then
		phoneAppSnake()
	elseif source == phoneGUI.image["flappydino"] then
		phoneAppFlappyDino()
	elseif source == phoneGUI.image["appstore"] then
		phoneAppStore()
	elseif source == phoneGUI.image["closephone"] then
		if onPinKeyEvent then
			removeEventHandler("onClientKey", root, onPinKey)
		end
						
		if currentApp == "home" or currentApp == "pin" or currentApp == "poweroff" then
			phoneClose()
		elseif currentApp == "editnote" then
			phoneAppNotes()
		elseif currentApp == "postadvert" or currentApp == "viewadvert" or currentApp == "editadvert" then
			phoneAppAdverts()
		elseif currentApp == "postdarkadvert" or currentApp == "viewdarkadvert" or currentApp == "editdarkadvert" or currentApp == "darkregister" then
			phoneAppDarkMarket()
		elseif currentApp == "postnews" or currentApp == "viewnews" or currentApp == "editnews" then
			phoneAppNews()
		elseif currentApp == "newmessage" or currentApp == "openmessage" then
			phoneAppMessages()
		elseif currentApp == "callhistory" then
			phoneAppPhone()
		elseif currentApp == "settingspage" then
			if ringtonePreview and isElement(ringtonePreview) then
				destroyElement(ringtonePreview)
				ringtonePreview = nil
			end
			
			phoneAppSettings()
		elseif currentApp == "pinsettingspage" then
			phoneAppSettingsSecurity()
		elseif currentApp == "customwallpaper" then
			phoneAppSettingsWallpaper()
		elseif currentApp == "editcontact" then
			phoneAppContacts()
		elseif currentApp == "appview" then
			triggerServerEvent("phoneUpdateAppsEvent", localPlayer, localPlayer, currentPhoneNumber, currentApps)
			
			phoneAppStore()
		elseif currentApp == "maps" then	
			removeEventHandler("onClientRender", root, drawDXMap)
			
			phoneAppHome()
		elseif currentApp == "youtube" then
			if webBrowser and (getBrowserURL(webBrowser) == "https://www.youtube.com/" or getBrowserURL(webBrowser) == "https://m.youtube.com/") then 
				phoneAppHome()
			else
				--loadBrowserURL(webBrowser, "https://youtube.com")
				navigateBrowserBack(webBrowser) -- better way, it actually goes back
			end
		elseif currentApp == "youtubemusic" then
			if webBrowser and getBrowserURL(webBrowser) == "https://music.youtube.com/" then
				phoneAppHome()
			else
				phoneAppYouTubeMusic()
			end
		else
			if currentApp == "darkadverts" then
				currentDarkAdvertUsername = nil
			end
			
			phoneAppHome()
		end
	end
end
--PHONE FUNCTIONS END

--BWC FUNCTIONS START
function radioDispatchBeep(soundID)
	if soundID == 1 then
		playSound("files/sounds/dispatch.mp3", false)
	end
end
addEvent("phone:radioDispatchBeep", true)
addEventHandler("phone:radioDispatchBeep", root, radioDispatchBeep)

local ringingTimer = nil
p_Sound = {}
t_Sound = {}

function startPhoneRinging(ringType, ringtone)
	if not ringtone then ringtone = 5 end
	
	if ringtone > 0 then
		local x, y, z = getElementPosition(source)
		if ringType == 1 then -- phone call
			local volume = ringtones[ringtone].volume
			if messagetone == 5 then
				volume = 1
			end
		
			p_Sound[source] = playSound3D(ringtones[ringtone].sound, x, y, z , true)
			setSoundVolume(p_Sound[source], volume)
			setSoundMaxDistance(p_Sound[source], 10)
			setElementDimension(p_Sound[source], getElementDimension(source))
			setElementInterior(p_Sound[source], getElementInterior(source))
			--[[if isTimer(ringingTimer) then
				killTimer(ringingTimer)
			end
			ringingTimer = setTimer(triggerEvent, 15000, 1, "stopRinging", source) --Timer to make sure ringing will be killed at all the exceptional cases client sided]]
		else
			--outputDebugString("Ring type "..tostring(ringType).. " doesn't exist!")
		end
		attachElements(p_Sound[source], source)
	end
end
addEvent("startRinging", true)
addEventHandler("startRinging", root, startPhoneRinging)

function playMessageTone(messagetone)
	if not messagetone then messagetone = 4 end
	
	if isElement(t_Sound[source]) then
		stopSound(t_Sound[source])
		t_Sound[source] = nil
	end
	
	if messagetone > 0 then
		local volume = messagetones[messagetone].volume / 2
		if messagetone == 4 then
			volume = 1
		end
		
		local x, y, z = getElementPosition(source)
		t_Sound[source] = playSound3D(messagetones[messagetone].sound, x, y, z)
		setSoundVolume(t_Sound[source], volume)
		setSoundMaxDistance(t_Sound[source], 10)
		setElementDimension(t_Sound[source], getElementDimension(source))
		setElementInterior(t_Sound[source], getElementInterior(source))
	end
end
addEvent("playMessageTone", true)
addEventHandler("playMessageTone", root, playMessageTone)

function stopPhoneRinging()
	if isElement(p_Sound[source]) then
		destroyElement(p_Sound[source])
	end
end
addEvent("stopRinging", true)
addEventHandler("stopRinging", root, stopPhoneRinging)
--BWC FUNCTIONS END 

function calculateButtonPosition(gridWidth, marginLeft, marginRight, buttonSize, buttonIndex)
    local column = (buttonIndex - 1) % 3
    local row = math.floor((buttonIndex - 1) / 3)
    
    -- Calculate the X position
    local spacing = (gridWidth - marginLeft - marginRight - 3 * buttonSize) / 2
    local x = marginLeft + column * (buttonSize + spacing)
    
    -- Calculate the Y position
	if buttonIndex > 15 then
		x = x + phoneWidth
		row = row - 5
	end
	
    local y = row * (buttonSize+marginLeft)
    
    return x, y
end

function isMultipleOfNumber(multi, number)
    return number % multi == 0
end