local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())
------------------------------------------

function state_settings()
	local width = 400
	local height = getMDCAccountRank() > 0 and 260 or 210
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2

	MDCGUI.window["statesettings"] = dgsCreateWindow(x, y, width, height, "Configuración del Estado MDT", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["statesettings"], "top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["statesettings"], false)
	dgsWindowSetMovable(MDCGUI.window["statesettings"], false)
	dgsCenterElement(MDCGUI.window["statesettings"], false, false)
	dgsSetProperty(MDCGUI.window["statesettings"], "titleHeight", 25)
	dgsSetProperty(MDCGUI.window["statesettings"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["statesettings"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["statesettings"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["statesettings"], "textColor", tocolor(0, 0, 0, 255))
	
	--MDCGUI.licenseCheck = dgsCreateCheckBox(10, 10, width - 20, 30, "Solicitudes de Licencia de Armas - [ON/OFF]", false, false, MDCGUI.window["statesettings"])
	
	MDCGUI.button["tollsButton"] = dgsCreateButton(10, height - 120, width - 20, 40, "Configuración de Peajes", false, MDCGUI.window["statesettings"])
	dgsSetProperty(MDCGUI.button["tollsButton"], "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.button["tollsButton"], "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.button["tollsButton"], "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.button["tollsButton"], function ()
		if source == MDCGUI.button["tollsButton"] then
			dgsCloseWindow(MDCGUI.window["statesettings"])
			
			triggerServerEvent(resourceName .. ":tolls", localPlayer)
		end
	end, false)
	
	MDCGUI.button["closeButton"] = dgsCreateButton(10, height - 70, width - 20, 40, "Atrás", false, MDCGUI.window["statesettings"])
	dgsSetProperty(MDCGUI.button["closeButton"], "color", {tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200), tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.button["closeButton"], "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.button["closeButton"], "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.button["closeButton"], function ()
		if source == MDCGUI.button["closeButton"] then
			dgsCloseWindow(MDCGUI.window["statesettings"])
			
			triggerServerEvent(resourceName .. ":main", localPlayer)
		end
	end, false)
end
