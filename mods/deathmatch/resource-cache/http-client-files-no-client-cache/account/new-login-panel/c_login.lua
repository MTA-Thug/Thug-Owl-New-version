loadstring(exports.dgs:dgsImportFunction())()-- load functions

loginPanelGUI = {
	window = {},
	button = {},
	label = {},
	image = {},
	edit = {},
	checkbox = {},
}

loginPanelLoaded = false
sx, sy = guiGetScreenSize()
zendaFont = "default-bold"

if not dgsEasingFunctionExists("colorChange") then
	dgsAddEasingFunction("colorChange",[[
	--Predefined variable
	-- progress: from 0 to 1 , indicates the progress of the whole animation
	-- setting: a table {propertyName,targetValue,initialValue}
	-- self: the dgs element
	-- propertyTable: property table of the dgs element
		local _b,_g,_r,_a = bitExtract(setting[3],0,8),bitExtract(setting[3],8,8),bitExtract(setting[3],16,8),bitExtract(setting[3],24,8)
		local b,g,r,a = bitExtract(setting[2],0,8),bitExtract(setting[2],8,8),bitExtract(setting[2],16,8),bitExtract(setting[2],24,8)
		return tocolor(_r+(r-_r)*progress,_g+(g-_g)*progress,_b+(b-_b)*progress,_a+(a-_a)*progress)
	]])
end

--[[addEventHandler( "onClientResourceStart", resourceRoot, function()
	openLoginPanel()
end)]]

function openLoginPanel()
	if loginPanelLoaded then
		return
	end
	
	loginPanelLoaded = true
	showCursor(true)
	
	if not loginPanelGUI.image["background"] or not isElement(loginPanelGUI.image["background"]) then
		loginPanelGUI.image["background"] = dgsCreateImage(0,0,sx,sy, false, false, false, tocolor(255,255,255,0))
		dgsSetProperty(loginPanelGUI.image["background"], "changeOrder", false)
	end
	
	dgsAnimTo(loginPanelGUI.image["background"], "color", tocolor(255,255,255,0), "colorChange", 5000)
	
	loginPanelGUI.image["backgrounddummy"] = dgsCreateImage(0,0,sx,sy, false, false, loginPanelGUI.image["background"], tocolor(0,0,0,0))
	dgsSetProperty(loginPanelGUI.image["backgrounddummy"], "changeOrder", false)
	local sizeModifierForLogo = sy/3
	
	-- resolution is too small
	--[[if sx < 1280 or sy < 720 then
		loginPanelGUI.image["serverlogo"] = dgsCreateImage(0,0, sizeModifierForLogo, sizeModifierForLogo, "new-login-panel/logo.png", false, loginPanelGUI.image["backgrounddummy"], tocolor(255,255,255,255))
		dgsCenterElement(loginPanelGUI.image["serverlogo"])
		dgsSetProperty(loginPanelGUI.image["serverlogo"], "changeOrder", false)
		
		dgsSetAlpha(loginPanelGUI.image["serverlogo"], 0)
		dgsAlphaTo(loginPanelGUI.image["serverlogo"], 1, "OutQuad", 2000)
		
		local logoX, logoY = dgsGetPosition(loginPanelGUI.image["serverlogo"])
		logoY = logoY + sizeModifierForLogo
			
		loginPanelGUI.label["username"] = dgsCreateLabel(0, logoY+30, sizeModifierForLogo, 20, "Sorry, it's recommended to play '"..exports["global"]:getServerFullName().."' in a minimum of 1280x720 resolution!", false, loginPanelGUI.image["backgrounddummy"])
		dgsLabelSetHorizontalAlign(loginPanelGUI.label["username"], "center", false)
		dgsCenterElement(loginPanelGUI.label["username"], false, true)
		dgsSetProperty(loginPanelGUI.label["username"], "textSize", {0.75, 0.75})
		dgsSetProperty(loginPanelGUI.label["username"],"textColor",tocolor(255, 0, 0))
		dgsSetFont(loginPanelGUI.label["username"], zendaFont)
		dgsSetProperty(loginPanelGUI.label["username"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
		dgsSetProperty(loginPanelGUI.label["username"], "changeOrder", false)

		return
	end]]
	
	--setTimer(function()
		loginPanelGUI.image["serverlogo"] = dgsCreateImage(0,0, sizeModifierForLogo, sizeModifierForLogo, "new-login-panel/logo.png", false, loginPanelGUI.image["backgrounddummy"], tocolor(255,255,255,255))
		dgsCenterElement(loginPanelGUI.image["serverlogo"])
		dgsSetProperty(loginPanelGUI.image["serverlogo"], "changeOrder", false)
		
		if loginPanelGUI.image["serverlogo"] and isElement(loginPanelGUI.image["serverlogo"]) then
			local logoX, logoY = dgsGetPosition(loginPanelGUI.image["serverlogo"])
			dgsSetPosition(loginPanelGUI.image["serverlogo"], logoX, logoY-sizeModifierForLogo/2)
			local logoX, logoY = dgsGetPosition(loginPanelGUI.image["serverlogo"])
			logoY = logoY + sizeModifierForLogo
			
			loginPanelGUI.label["username"] = dgsCreateLabel(0, logoY, sizeModifierForLogo, 20, "Usuario:", false, loginPanelGUI.image["backgrounddummy"])
			dgsLabelSetHorizontalAlign(loginPanelGUI.label["username"], "left", false)
			dgsCenterElement(loginPanelGUI.label["username"], false, true)
			dgsSetProperty(loginPanelGUI.label["username"], "textSize", {0.9, 0.9})
			dgsSetProperty(loginPanelGUI.label["username"],"textColor",tocolor(255, 255, 255))
			dgsSetProperty(loginPanelGUI.label["username"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
			dgsSetFont(loginPanelGUI.label["username"], zendaFont)
			dgsSetProperty(loginPanelGUI.label["username"], "changeOrder", false)
			
			logoY = logoY + 30
			loginPanelGUI.edit["username"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
			dgsCenterElement(loginPanelGUI.edit["username"], false, true)
			dgsSetProperty(loginPanelGUI.edit["username"], "changeOrder", false)
			
			logoY = logoY + 40
			loginPanelGUI.label["password"] = dgsCreateLabel(10, logoY, sizeModifierForLogo, 20, "Contraseña:", false, loginPanelGUI.image["backgrounddummy"])
			dgsLabelSetHorizontalAlign(loginPanelGUI.label["password"], "left", false)
			dgsCenterElement(loginPanelGUI.label["password"], false, true)
			dgsSetProperty(loginPanelGUI.label["password"],"textSize",{0.9, 0.9})
			dgsSetProperty(loginPanelGUI.label["password"],"textColor",tocolor(255, 255, 255))
			dgsSetProperty(loginPanelGUI.label["password"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
			dgsSetFont(loginPanelGUI.label["password"], zendaFont)
			dgsSetProperty(loginPanelGUI.label["password"], "changeOrder", false)
			
			logoY = logoY + 30
			loginPanelGUI.edit["password"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
			dgsEditSetMasked(loginPanelGUI.edit["password"], true)
			dgsCenterElement(loginPanelGUI.edit["password"], false, true)
			dgsSetProperty(loginPanelGUI.edit["password"], "changeOrder", false)
			
			logoY = logoY + 30
			loginPanelGUI.checkbox["rememberme"] = dgsCreateCheckBox(10, logoY, sizeModifierForLogo, 35, "Recordarme?", false, false, loginPanelGUI.image["backgrounddummy"])
			dgsCheckBoxSetHorizontalAlign(loginPanelGUI.checkbox["rememberme"], "center")
			dgsCenterElement(loginPanelGUI.checkbox["rememberme"], false, true)
			dgsSetProperty(loginPanelGUI.checkbox["rememberme"],"textSize",{0.8,0.8})
			dgsSetProperty(loginPanelGUI.checkbox["rememberme"],"textColor",tocolor(255, 255, 255))
			dgsSetProperty(loginPanelGUI.checkbox["rememberme"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
			dgsSetFont(loginPanelGUI.checkbox["rememberme"], zendaFont)
			dgsSetProperty(loginPanelGUI.checkbox["rememberme"], "changeOrder", false)
			
			logoY = logoY + 30
			loginPanelGUI.button["login"] = dgsCreateButton(20, logoY, sizeModifierForLogo, 35, "Iniciar sesión", false, loginPanelGUI.image["backgrounddummy"])
			dgsCenterElement(loginPanelGUI.button["login"], false, true)
			dgsSetFont(loginPanelGUI.button["login"], zendaFont)
			dgsSetProperty(loginPanelGUI.button["login"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
			dgsSetProperty(loginPanelGUI.button["login"], "changeOrder", false)
			addEventHandler("onDgsMouseClickDown", loginPanelGUI.button["login"], function()
				if isTransferBoxActive () then
					outputChatBox("Espere hasta que se complete la descarga.", 255, 0, 0)
					return
				end
				
				username = dgsGetText(loginPanelGUI.edit["username"])
				password = dgsGetText(loginPanelGUI.edit["password"])
				
				if dgsCheckBoxGetSelected(loginPanelGUI.checkbox["rememberme"]) == true then
					checksave = true
				else
					checksave = false
				end
				
				playSoundFrontEnd(6)
				dgsSetEnabled(loginPanelGUI.image["backgrounddummy"], false)
				dgsSetEnabled(loginPanelGUI.image["serverlogo"], false)
				
				triggerServerEvent("accounts:login:attempt", localPlayer, username, password, checksave)
			end, false)
			
			loginPanelGUI.button["register"] = dgsCreateButton(20, sy-45, sizeModifierForLogo, 35, "Registrarse", false, loginPanelGUI.image["backgrounddummy"])
			dgsSetProperty(loginPanelGUI.button["register"], "changeOrder", false)
			dgsCenterElement(loginPanelGUI.button["register"], false, true)
			dgsSetFont(loginPanelGUI.button["register"], zendaFont)
			dgsSetProperty(loginPanelGUI.button["register"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
			addEventHandler("onDgsMouseClickDown", loginPanelGUI.button["register"], function()
				if isTransferBoxActive () then
					outputChatBox("Por favor, espera hasta que se complete la descarga.", 255, 0, 0)
					return
				end
				
				playSoundFrontEnd(6)
				
				destroyLoginPanel()
				
				setTimer(function()
					createRegisterPanel()
				end, 2001, 1)
			end, false)
			
			--[[loginPanelGUI.button["forgottenpassword"] = dgsCreateButton(sx-(sizeModifierForLogo)-20, logoY, sizeModifierForLogo, 35, "Forgotten Password", false, loginPanelGUI.image["backgrounddummy"])
			dgsSetProperty(loginPanelGUI.button["forgottenpassword"], "changeOrder", false)
			addEventHandler("onDgsMouseClickDown", loginPanelGUI.button["forgottenpassword"], function()
				
			end, false)
			dgsSetEnabled(loginPanelGUI.button["forgottenpassword"], false)]]
			
			--[[loginPanelGUI.window["newspanel"] = dgsCreateWindow(20, 20, sizeModifierForLogo, sizeModifierForLogo*2, "News Panel", false, loginPanelGUI.image["backgrounddummy"])
			dgsWindowSetCloseButtonEnabled(loginPanelGUI.window["newspanel"], false)]]
			
			local username, password = loadLoginFromXML()
	
			if not( username == "" or password == "") then
				dgsCheckBoxSetSelected(loginPanelGUI.checkbox["rememberme"], true)
				dgsSetText(loginPanelGUI.edit["username"], tostring(username))
				dgsSetText(loginPanelGUI.edit["password"], tostring(password))
			else
				dgsCheckBoxSetSelected(loginPanelGUI.checkbox["rememberme"], false)
				dgsSetText(loginPanelGUI.edit["username"], tostring(username))
				dgsSetText(loginPanelGUI.edit["password"], tostring(password))
			end
			
			--dgsSetAlpha(loginPanelGUI.window["newspanel"], 0)
			dgsSetAlpha(loginPanelGUI.image["serverlogo"], 0)
			dgsSetAlpha(loginPanelGUI.button["register"], 0)
			--dgsSetAlpha(loginPanelGUI.button["forgottenpassword"], 0)
			dgsSetAlpha(loginPanelGUI.button["login"], 0)
			dgsSetAlpha(loginPanelGUI.checkbox["rememberme"], 0)
			dgsSetAlpha(loginPanelGUI.label["username"], 0)
			dgsSetAlpha(loginPanelGUI.edit["username"], 0)
			dgsSetAlpha(loginPanelGUI.label["password"], 0)
			dgsSetAlpha(loginPanelGUI.edit["password"], 0)
			
			--dgsAlphaTo(loginPanelGUI.window["newspanel"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.image["serverlogo"], 1, "OutQuad", 2000)
			--dgsAlphaTo(loginPanelGUI.button["forgottenpassword"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.button["register"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.button["login"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.checkbox["rememberme"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.label["username"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.edit["username"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.label["password"], 1, "OutQuad", 2000)
			dgsAlphaTo(loginPanelGUI.edit["password"], 1, "OutQuad", 2000)
		end
	--end, 5000, 1)
end
addEvent("openLoginPanelEvent", true)
addEventHandler("openLoginPanelEvent", root, openLoginPanel)

function reactivateLoginPanel()
	if loginPanelGUI.image["backgrounddummy"] and isElement(loginPanelGUI.image["backgrounddummy"]) then
		dgsSetEnabled(loginPanelGUI.image["backgrounddummy"], true)
	end
	
	if loginPanelGUI.image["serverlogo"] and isElement(loginPanelGUI.image["serverlogo"]) then
		dgsSetEnabled(loginPanelGUI.image["serverlogo"], true)
	end
end
addEvent("reactivateLoginPanelEvent", true)
addEventHandler("reactivateLoginPanelEvent", root, reactivateLoginPanel)

function destroyLoginPanel()
	if not loginPanelLoaded then return end
	
	--dgsAlphaTo(loginPanelGUI.window["newspanel"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.image["serverlogo"], 0, "OutQuad", 2000)
	--dgsAlphaTo(loginPanelGUI.button["forgottenpassword"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.button["register"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.button["login"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.checkbox["rememberme"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["username"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["username"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["password"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["password"], 0, "OutQuad", 2000)

	setTimer(function()
		if loginPanelGUI.image["backgrounddummy"] and isElement(loginPanelGUI.image["backgrounddummy"]) then
			destroyElement(loginPanelGUI.image["backgrounddummy"])
		end
		
		loginPanelLoaded = false
		
		--[[if loginPanelGUI.window["newspanel"] and isElement(loginPanelGUI.window["newspanel"]) then
			destroyElement(loginPanelGUI.window["newspanel"])
		end]]
	end, 2000, 1)
end
addEvent("destroyLoginPanelEvent", true)
addEventHandler("destroyLoginPanelEvent", root, destroyLoginPanel)

function loadLoginFromXML()
	local xml_save_log_File = xmlLoadFile ("@lcr_rememberme.xml")
    if not xml_save_log_File then
        xml_save_log_File = xmlCreateFile("@lcr_rememberme.xml", "login")
    end
    local usernameNode = xmlFindChild (xml_save_log_File, "username", 0)
    local passwordNode = xmlFindChild (xml_save_log_File, "password", 0)
    local username, password = usernameNode and exports.global:decryptString(xmlNodeGetValue(usernameNode), localPlayer) or "", passwordNode and exports.global:decryptString(xmlNodeGetValue(passwordNode), localPlayer) or ""
    xmlUnloadFile ( xml_save_log_File )
    return username, password
end

function saveLoginToXML(username, password)
    local xml_save_log_File = xmlLoadFile ("@lcr_rememberme.xml")
    if not xml_save_log_File then
        xml_save_log_File = xmlCreateFile("@lcr_rememberme.xml", "login")
    end
	if (username ~= "") then
		local usernameNode = xmlFindChild (xml_save_log_File, "username", 0)
		local passwordNode = xmlFindChild (xml_save_log_File, "password", 0)
		if not usernameNode then
			usernameNode = xmlCreateChild(xml_save_log_File, "username")
		end
		if not passwordNode then
			passwordNode = xmlCreateChild(xml_save_log_File, "password")
		end
		xmlNodeSetValue (usernameNode, exports.global:encryptString(username, localPlayer))
		xmlNodeSetValue (passwordNode, exports.global:encryptString(password, localPlayer))
	end
    xmlSaveFile(xml_save_log_File)
    xmlUnloadFile (xml_save_log_File)
end
addEvent("saveLoginToXML", true)
addEventHandler("saveLoginToXML", root, saveLoginToXML)

function resetSaveXML()
	local xml_save_log_File = xmlLoadFile ("@lcr_rememberme.xml")
    if xml_save_log_File then
		local username, password = xmlFindChild(xml_save_log_File, "username", 0), xmlFindChild (xml_save_log_File, "password", 0)
		if username and password then 
			xmlDestroyNode(username)
			xmlDestroyNode(password)
			xmlSaveFile(xml_save_log_File)
			xmlUnloadFile(xml_save_log_File)
		end
	end
end
addEvent("resetSaveXML", true)
addEventHandler("resetSaveXML", root, resetSaveXML)

function authen_msg(Tab, Text, reenable)
	exports.hud:sendBottomNotification(localPlayer, Tab, Text)
	
	if reenable then
		if loginPanelGUI.image["backgrounddummy"] and isElement(loginPanelGUI.image["backgrounddummy"]) then
			dgsSetEnabled(loginPanelGUI.image["backgrounddummy"], true)
		end
		
		if loginPanelGUI.image["serverlogo"] and isElement(loginPanelGUI.image["serverlogo"]) then
			dgsSetEnabled(loginPanelGUI.image["serverlogo"], true)
		end
	end	
end
addEvent("set_authen_text",true)
addEventHandler("set_authen_text",root,authen_msg)

addEvent("accounts:login:attempt:client", true)
addEventHandler("accounts:login:attempt:client", root, function(statusCode, additionalData)
	if (statusCode == 0) then
		if additionalData then
			for _, theValue in ipairs(additionalData) do
				setElementData(localPlayer, theValue[1], theValue[2], false)
			end
		end

		showSelectCharacterScreen()
	elseif (statusCode > 0) and (statusCode < 5) then
		LoginScreen_showWarningMessage(additionalData)
	elseif (statusCode == 5) then
		LoginScreen_showWarningMessage(additionalData)
		-- TODO: show make app screen?
	end
end)