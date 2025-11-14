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
function display_property (id, interiorType, owner, cost, name, district)
	
	local width = 400
	local height = 220
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	
	MDCGUI.window["displayproperty"] = dgsCreateWindow(x, y, width, height, "Búsqueda MDT - Propiedad: ".. id, false, MDCGUI.window["bezel"])
	dgsSetLayer(MDCGUI.window["displayproperty"],"top")
	dgsWindowSetCloseButtonEnabled(MDCGUI.window["displayproperty"], false)
	dgsWindowSetMovable (MDCGUI.window["displayproperty"], false)
	dgsCenterElement(MDCGUI.window["displayproperty"], false, false)
	dgsSetProperty(MDCGUI.window["displayproperty"], "color", tocolor(24, 40, 65, 255))
	dgsSetProperty(MDCGUI.window["displayproperty"], "titleColor", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["displayproperty"], "titleColorBlur", tocolor(227, 208, 79, 255))
	dgsSetProperty(MDCGUI.window["displayproperty"], "textColor", tocolor(0, 0, 0, 255))
	
	MDCGUI.zipLabel		= dgsCreateLabel(10, 10, 180, 20, "Código Postal: ", false, MDCGUI.window["displayproperty"])
	MDCGUI.typeLabel 	= dgsCreateLabel(10, 30, 180, 20, "Tipo: ", false, MDCGUI.window["displayproperty"])
	MDCGUI.ownerLabel	= dgsCreateLabel(10, 50, 180, 20, "Propietario: ", false, MDCGUI.window["displayproperty"])
	MDCGUI.costLabel	= dgsCreateLabel(10, 70, 180, 20, "Costo: ", false, MDCGUI.window["displayproperty"])
	MDCGUI.nameLabel	= dgsCreateLabel(10, 90, 180, 20, "Nombre: ", false, MDCGUI.window["displayproperty"])
	MDCGUI.districtLabel= dgsCreateLabel(10, 110, 220, 20, "Distrito: ", false, MDCGUI.window["displayproperty"])
	
	MDCGUI.zipLabel		= dgsCreateLabel(105, 10, 180, 20, tostring(id), false, MDCGUI.window["displayproperty"])
	MDCGUI.typeLabel 	= dgsCreateLabel(105, 30, 180, 20, interiorType, false, MDCGUI.window["displayproperty"])
	
	MDCGUI.ownerButton	= dgsCreateButton(105, 48, 180, 20, owner, false, MDCGUI.window["displayproperty"])
	dgsSetProperty(MDCGUI.ownerButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.ownerButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.ownerButton, "font", "default-bold")
	
	MDCGUI.costLabel	= dgsCreateLabel(105, 70, 180, 20, "$"..exports["global"]:formatMoney(cost), false, MDCGUI.window["displayproperty"])
	MDCGUI.nameLabel	= dgsCreateLabel(105, 90, 180, 20, name, false, MDCGUI.window["displayproperty"])
	MDCGUI.districtLabel= dgsCreateLabel(105, 110, 220, 20, district, false, MDCGUI.window["displayproperty"])
	
	if hasFactionMDCPermission(getMDCAccountFaction(), getMDCAccountRank(), "searchcharacter") then
		addEventHandler("onDgsMouseClickDown", MDCGUI.ownerButton, function ()
			destroyElement(MDCGUI.window["displayproperty"])
			
			triggerServerEvent(resourceName .. ":search", localPlayer, owner, 1)
		end, false)
	else
		dgsSetEnabled(MDCGUI.ownerButton, false)
	end
	
	MDCGUI.closeButton = dgsCreateButton(10, height - 70, width - 20, 40, "Volver", false, MDCGUI.window["displayproperty"])
	dgsSetProperty(MDCGUI.closeButton, "color",{tocolor(63, 90, 132, 255), tocolor(63, 90, 132, 200) , tocolor(63, 90, 132, 230)})
	dgsSetProperty(MDCGUI.closeButton, "textColor", tocolor(255, 255, 255))
	dgsSetProperty(MDCGUI.closeButton, "font", "default-bold")
	addEventHandler("onDgsMouseClickDown", MDCGUI.closeButton, 
		function ()
			dgsCloseWindow(MDCGUI.window["displayproperty"])
			
			if getElementData(localPlayer, "mdc_close_to") then
				triggerServerEvent(resourceName .. ":search", localPlayer, getElementData(localPlayer, "mdc_close_to"), getElementData(localPlayer, "mdc_close_type"))
				setElementData(localPlayer, "mdc_close_to", nil)
			else
				triggerServerEvent(resourceName..":main", localPlayer)
			end
		end
	, false)
end
------------------------------------------
addEvent(resourceName .. ":display_property", true)
addEventHandler(resourceName .. ":display_property", root, display_property)
