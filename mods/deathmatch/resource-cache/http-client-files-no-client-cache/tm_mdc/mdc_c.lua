loadstring(exports.dgs:dgsImportFunction())() --Importar funciones antes

MDCGUI = {
	window = {},
	label = {},
	gridlist = {},
	button = {},
	image = {},
}

local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())
local filePath = ":"..resourceName.."/account.xml"

------------------------------------------
function hasMDCPermissions(theElement)
	if exports["item-system"]:hasItem(theElement, 143) then
		return true
	else
		return false
	end
end

function saveAccountData(username, password)
	local file = xmlLoadFile(filePath)
	if not file then
		file = xmlCreateFile(filePath, "account")
	end
	xmlNodeSetValue(xmlFindChild(file, "username", 0) or xmlCreateChild(file, "username"), username) 
	xmlNodeSetValue(xmlFindChild(file, "password", 0) or xmlCreateChild(file, "password"), password) 
	
	xmlSaveFile(file)
	xmlUnloadFile(file)
end

function getAccountData()
	local file = xmlLoadFile(filePath)
	if not file then
		return { username = "Usuario", password = "Clave" }
	end
	local username = xmlNodeGetValue(xmlFindChild(file, "username", 0)) or "Usuario"
	local password = xmlNodeGetValue(xmlFindChild(file, "password", 0)) or "Clave"
	
	xmlSaveFile(file)
	xmlUnloadFile(file)
	
	return { username = username, password = password }
end

------------------------------------------
setElementData(localPlayer, "mdc", false, true)

if not dgsEasingFunctionExists("colorChange") then
	DGS:dgsAddEasingFunction("colorChange",[[
	--Variable predefinida
	-- progress: de 0 a 1, indica el progreso de toda la animación
	-- setting: una tabla {propertyName, targetValue, initialValue}
	-- self: el elemento dgs
	-- propertyTable: tabla de propiedades del elemento dgs
		local _b,_g,_r,_a = bitExtract(setting[3],0,8),bitExtract(setting[3],8,8),bitExtract(setting[3],16,8),bitExtract(setting[3],24,8)
		local b,g,r,a = bitExtract(setting[2],0,8),bitExtract(setting[2],8,8),bitExtract(setting[2],16,8),bitExtract(setting[2],24,8)
		return tocolor(_r+(r-_r)*progress,_g+(g-_g)*progress,_b+(b-_b)*progress,_a+(a-_a)*progress)
	]])
end

mdcLightState = false
mdcLightTimer = false
function login ()
	if getElementData(localPlayer, "mdc") then
		return
	end
	
	setElementData(localPlayer, "mdc", true, true)
	
	showCursor(true, true)
	
	local bezelWidth = 1197
	local bezelHeight = 711
	
	local x2 = SCREEN_X / 2 - bezelWidth / 2
	local y2 = SCREEN_Y / 2 - bezelHeight / 2
	
	if MDCGUI.window["bezel"] and isElement(MDCGUI.window["bezel"]) then destroyElement(MDCGUI.window["bezel"]) end
	MDCGUI.window["bezel"] = dgsCreateImage(x2, y2, bezelWidth, bezelHeight, "/img/bezel.png", false)
	dgsSetProperty(MDCGUI.window["bezel"], "changeOrder", false)
	MDCGUI.window["bezellights"] = dgsCreateImage(x2, y2, bezelWidth, bezelHeight, "/img/bezellights.png", false)
	dgsSetProperty(MDCGUI.window["bezellights"], "changeOrder", false)
	dgsSetEnabled(MDCGUI.window["bezellights"], false)
	
	if mdcLightTimer and isTimer(mdcLightTimer) then killTimer(mdcLightTimer) end
	mdcLightTimer = setTimer(function()
		if not mdcLightState then
			dgsAnimTo(MDCGUI.window["bezellights"],"color",tocolor(255,255,255,255),"colorChange",500)
			mdcLightState = true
		else
			dgsAnimTo(MDCGUI.window["bezellights"],"color",tocolor(255,255,255,0),"colorChange",500)
			mdcLightState = false
		end
	end, 500, 0)
	
	local width = 300
	local height = 190
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["loginwindow"] = dgsCreateWindow(x, y, width, height, "Inicio de sesión MDT", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["loginwindow"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["loginwindow"], false)
	dgsWindowSetMovable(MDCGUI.window["loginwindow"], false)
	dgsWindowSetSizable(MDCGUI.window["loginwindow"], false)
	dgsCenterElement(MDCGUI.window["loginwindow"], false, false)
	dgsSetProperty(MDCGUI.window["loginwindow"], "titleHeight", 25)
	dgsSetProperty(MDCGUI.window["loginwindow"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["loginwindow"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["loginwindow"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["loginwindow"], "textColor", tocolor(0, 0, 0, 255))
	
	--Obtener los datos de la cuenta
	local accountData = getAccountData()
	MDCGUI.userBox = dgsCreateEdit(10, 10, width - 20, 30, accountData.username, false, MDCGUI.window["loginwindow"])
	MDCGUI.passBox = dgsCreateEdit(10, 50, width - 20, 30, accountData.password, false, MDCGUI.window["loginwindow"])
	MDCGUI.rememberCheck = dgsCreateCheckBox(10, 90, width - 20, 30, "Recuérdame", accountData.username ~= "Usuario", false, MDCGUI.window["loginwindow"])
	dgsEditSetMasked(MDCGUI.passBox, true)
	
	MDCGUI.loginButton = dgsCreateButton(10, 130, (width - 20) / 2, 30, "Iniciar sesión", false, MDCGUI.window["loginwindow"])
	dgsSetProperty(MDCGUI.loginButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.loginButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.loginButton,"font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.loginButton, 
		function ()
			if source == MDCGUI.loginButton then
				local user = dgsGetText(MDCGUI.userBox)
				local pass = dgsGetText(MDCGUI.passBox)
				if dgsCheckBoxGetSelected(MDCGUI.rememberCheck) then
					saveAccountData(user, pass)
				else
					saveAccountData("Usuario", "Clave")
				end
				
				triggerServerEvent(resourceName ..":login", localPlayer, user, pass)
			end
		end
	)
	MDCGUI.exitButton = dgsCreateButton((width - 20) / 2 + 10, 130, (width - 20) / 2, 30, "Salir", false, MDCGUI.window["loginwindow"])
	dgsSetProperty(MDCGUI.exitButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.exitButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.exitButton,"font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.exitButton, 
		function ()
			if source == MDCGUI.exitButton then
				dgsSetVisible(MDCGUI.window["loginwindow"], false)
				destroyElement(MDCGUI.window["loginwindow"])
				destroyElement(MDCGUI.window["bezel"])
				destroyElement(MDCGUI.window["bezellights"])
				
				if mdcLightTimer and isTimer(mdcLightTimer) then killTimer(mdcLightTimer) end
				
				setElementData(localPlayer, "mdc", false, true)
				
				showCursor(false)
				
				if isCursorShowing() then executeCommandHandler("togglecursor") end
			end
		end
	)
end
addEvent("openTheMDC", true)
addEventHandler("openTheMDC", root, login)
------------------------------------------

function mdc_errorWin(message)
	local width = 500
	local height = 120
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	if MDCGUI.window["errorwindow"] and isElement(MDCGUI.window["errorwindow"]) then destroyElement(MDCGUI.window["errorwindow"]) end
	
	MDCGUI.window["errorwindow"] = dgsCreateWindow(x, y, width, height, "Error MDT", false)
	dgsFocus(MDCGUI.window["errorwindow"])
	dgsCenterElement(MDCGUI.window["errorwindow"])
	dgsSetLayer(MDCGUI.window["errorwindow"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["errorwindow"], false)
	dgsWindowSetMovable(MDCGUI.window["errorwindow"], false)     
	dgsCenterElement(MDCGUI.window["errorwindow"], false, false)
	
	--dgsSetProperty(MDCGUI.window["errorwindow"], "titleHeight", 0)
	dgsSetProperty(MDCGUI.window["errorwindow"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["errorwindow"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["errorwindow"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["errorwindow"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.errorLabel = dgsCreateLabel(10, 10, width - 20, 20, message, false, MDCGUI.window["errorwindow"])
	dgsLabelSetHorizontalAlign(MDCGUI.errorLabel, "center")
	MDCGUI.closeButton = dgsCreateButton(10, 50, width - 20, 40, "Regresar", false, MDCGUI.window["errorwindow"])
	dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, function ()
		dgsCloseWindow(MDCGUI.window["errorwindow"])
	end, false)
end

addEventHandler("onDgsFocus", root, function()
	-- manera fácil de cerrar la ventana de notificación si se pierde el enfoque
	if MDCGUI.window["errorwindow"] and isElement(MDCGUI.window["errorwindow"]) and source ~= MDCGUI.window["errorwindow"] then destroyElement(MDCGUI.window["errorwindow"]) end
end)
