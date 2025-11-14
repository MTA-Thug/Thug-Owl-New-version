local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
local resourceName = getResourceName(getThisResource())

------------------------------------------
function tolls (locked)
	local width = 500
	local height = 570
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	-- Si ya existe una ventana de peajes, destrúyela
	if MDCGUI.window["displaytolls"] and isElement(MDCGUI.window["displaytolls"]) then destroyElement(MDCGUI.window["displaytolls"]) end
	
	-- Crear la ventana de peajes
	MDCGUI.window["displaytolls"] = dgsCreateWindow(x, y, width, height, "Sistema de Peajes MDC", false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["displaytolls"], "top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["displaytolls"], false)
	dgsWindowSetMovable(MDCGUI.window["displaytolls"], false)
	dgsCenterElement(MDCGUI.window["displaytolls"], false, false)
	dgsSetProperty(MDCGUI.window["displaytolls"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["displaytolls"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["displaytolls"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["displaytolls"], "textColor", tocolor(0, 0, 0, 255))
	
	-- Crear la imagen del mapa
	MDCGUI.image["tollimage"] = dgsCreateImage(0, 0, 500, 500, ":gps/map.jpg", false, MDCGUI.window["displaytolls"])
	
	-- Crear los puntos de peaje
	MDCGUI.image["toll1"] = dgsCreateImage(22, 132, 10, 10, (locked[1] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll1"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 1)
		end
	, false)
	MDCGUI.image["toll2"] = dgsCreateImage(150, 154, 10, 10, (locked[2] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll2"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 2)
		end
	, false)
	MDCGUI.image["toll3"] = dgsCreateImage(231, 213, 10, 10, (locked[3] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll3"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 3)
		end
	, false)
	MDCGUI.image["toll4"] = dgsCreateImage(286, 202, 10, 10, (locked[4] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll4"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 4)
		end
	, false)
	MDCGUI.image["toll5"] = dgsCreateImage(390, 198, 10, 10, (locked[5] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll5"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 5)
		end
	, false)
	MDCGUI.image["toll6"] = dgsCreateImage(118, 313, 10, 10, (locked[6] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll6"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 6)
		end
	, false)
	MDCGUI.image["toll7"] = dgsCreateImage(125, 352, 10, 10, (locked[7] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll7"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 7)
		end
	, false)
	MDCGUI.image["toll8"] = dgsCreateImage(118, 372, 10, 10, (locked[8] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll8"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 8)
		end
	, false)
	
	MDCGUI.image["toll9"] = dgsCreateImage(33, 425, 10, 10, (locked[9] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll9"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 9)
		end
	, false)
	MDCGUI.image["toll10"] = dgsCreateImage(250, 375, 10, 10, (locked[10] and "img/red.png" or "img/green.png"), false, MDCGUI.image["tollimage"])
	addEventHandler("onDgsMouseClickDown", MDCGUI.image["toll10"],
		function()
			triggerServerEvent(resourceName..":toggle_toll", localPlayer, 10)
		end
	, false)
	
	-- Crear el botón de cerrar
	MDCGUI.button["closetolls"] = dgsCreateButton(10, height - 65, width - 20, 40, "Cerrar", false, MDCGUI.window["displaytolls"])
	dgsSetProperty(MDCGUI.button["closetolls"], "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.button["closetolls"], "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.button["closetolls"], "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.button["closetolls"], 
		function ()
			dgsCloseWindow(MDCGUI.window["displaytolls"])
			
			state_settings()
		end
	, false)
end

------------------------------------------
addEvent(resourceName..":tolls", true)
addEventHandler(resourceName..":tolls", root, tolls)
