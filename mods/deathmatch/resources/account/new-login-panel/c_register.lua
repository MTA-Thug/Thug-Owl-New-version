function isEmail(str)
	if not str or str == "" or string.len(str) < 1 then
		return false, "El correo electrónico no debe estar vacío."
	end

	local _,nAt = str:gsub('@','@') -- Cuenta el número de símbolos '@'

	if nAt ~= 1 then
		return false, "El correo electrónico debe contener solo una '@'."
	end

	if str:len() > 100 then
		return false, "El correo electrónico debe tener menos de 100 caracteres."
	end

	local text = exports.global:explode('@', str)
	local localPart = text[1]
	local domainPart = text[2]
	if not localPart or not domainPart then
		return false, "Falta la parte del dominio del correo electrónico."
	end

	if hasSpecialChars(localPart) then
		return false, "La parte local del correo electrónico es inválida."
	end

	if hasSpecialChars(domainPart) then
		return false, "La parte del dominio del correo electrónico es inválida."
	end

	if not string.find(domainPart, ".") then
		return false, "No es un correo electrónico válido."
	end

	text = exports.global:explode('.', domainPart)
	if not text[2] or string.len(tostring(text[2])) < 2 then
		return false, "No es un correo electrónico válido."
	end

	return true, "¡La dirección de correo electrónico es válida!"
end

-- Tabla de caracteres alfanuméricos permitidos
local alphanumberics = {
	['1'] = true,
	['2'] = true,
	['3'] = true,
	['4'] = true,
	['5'] = true,
	['6'] = true,
	['7'] = true,
	['8'] = true,
	['9'] = true,
	['0'] = true,
	['q'] = true,
	['w'] = true,
	['e'] = true,
	['r'] = true,
	['t'] = true,
	['y'] = true,
	['u'] = true,
	['i'] = true,
	['o'] = true,
	['p'] = true,
	['a'] = true,
	['s'] = true,
	['d'] = true,
	['f'] = true,
	['g'] = true,
	['h'] = true,
	['j'] = true,
	['k'] = true,
	['l'] = true,
	['z'] = true,
	['x'] = true,
	['c'] = true,
	['v'] = true,
	['b'] = true,
	['n'] = true,
	['m'] = true,
	['-'] = true,
	['_'] = true,
	['.'] = true,
}

-- Función para verificar caracteres especiales en una cadena
function hasSpecialChars(str)
	for i = 1, string.len(str) do
		local char = string.lower(string.sub(str, i, i))
		if not alphanumberics[char] then
			return true
		end
	end
	return false
end

function createRegisterPanel()
	local sizeModifierForLogo = sy/3
	loginPanelGUI.image["registerserverlogo"] = dgsCreateImage(0,0, sizeModifierForLogo, sizeModifierForLogo, "new-login-panel/logo.png", false, loginPanelGUI.image["backgrounddummy"], tocolor(255,255,255,255))
	dgsCenterElement(loginPanelGUI.image["registerserverlogo"])
	dgsSetProperty(loginPanelGUI.image["registerserverlogo"], "changeOrder", false)
	local logoX, logoY = dgsGetPosition(loginPanelGUI.image["registerserverlogo"])
	dgsSetPosition(loginPanelGUI.image["registerserverlogo"], logoX, logoY-sizeModifierForLogo)
	local logoX, logoY = dgsGetPosition(loginPanelGUI.image["registerserverlogo"])
	logoY = logoY + sizeModifierForLogo
	
	loginPanelGUI.label["registerusername"] = dgsCreateLabel(0, logoY, sizeModifierForLogo, 20, "Nombre de usuario:", false, loginPanelGUI.image["backgrounddummy"])
	dgsLabelSetHorizontalAlign(loginPanelGUI.label["registerusername"], "left", false)
	dgsCenterElement(loginPanelGUI.label["registerusername"], false, true)
	dgsSetProperty(loginPanelGUI.label["registerusername"], "textSize", {0.75, 0.75})
	dgsSetProperty(loginPanelGUI.label["registerusername"],"textColor",tocolor(255, 255, 255))
	dgsSetProperty(loginPanelGUI.label["registerusername"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetFont(loginPanelGUI.label["registerusername"], zendaFont)
	dgsSetProperty(loginPanelGUI.label["registerusername"], "changeOrder", false)
	
	logoY = logoY + 30
	loginPanelGUI.edit["registerusername"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
	dgsCenterElement(loginPanelGUI.edit["registerusername"], false, true)
	dgsSetProperty(loginPanelGUI.edit["registerusername"], "changeOrder", false)
	
	logoY = logoY + 40
	loginPanelGUI.label["registeremailaddress"] = dgsCreateLabel(10, logoY, sizeModifierForLogo, 20, "Dirección de correo electrónico:", false, loginPanelGUI.image["backgrounddummy"])
	dgsLabelSetHorizontalAlign(loginPanelGUI.label["registeremailaddress"], "left", false)
	dgsCenterElement(loginPanelGUI.label["registeremailaddress"], false, true)
	dgsSetProperty(loginPanelGUI.label["registeremailaddress"],"textSize",{0.75, 0.75})
	dgsSetProperty(loginPanelGUI.label["registeremailaddress"],"textColor",tocolor(255, 255, 255))
	dgsSetProperty(loginPanelGUI.label["registeremailaddress"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetFont(loginPanelGUI.label["registeremailaddress"], zendaFont)
	dgsSetProperty(loginPanelGUI.label["registeremailaddress"], "changeOrder", false)
	
	logoY = logoY + 30
	loginPanelGUI.edit["registeremailaddress"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
	dgsCenterElement(loginPanelGUI.edit["registeremailaddress"], false, true)
	dgsSetProperty(loginPanelGUI.edit["registeremailaddress"], "changeOrder", false)
	
	logoY = logoY + 40
	loginPanelGUI.label["registerpassword"] = dgsCreateLabel(10, logoY, sizeModifierForLogo, 20, "Contraseña:", false, loginPanelGUI.image["backgrounddummy"])
	dgsLabelSetHorizontalAlign(loginPanelGUI.label["registerpassword"], "left", false)
	dgsCenterElement(loginPanelGUI.label["registerpassword"], false, true)
	dgsSetProperty(loginPanelGUI.label["registerpassword"],"textSize",{0.75, 0.75})
	dgsSetProperty(loginPanelGUI.label["registerpassword"],"textColor",tocolor(255, 255, 255))
	dgsSetProperty(loginPanelGUI.label["registerpassword"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetFont(loginPanelGUI.label["registerpassword"], zendaFont)
	dgsSetProperty(loginPanelGUI.label["registerpassword"], "changeOrder", false)
	
	logoY = logoY + 30
	loginPanelGUI.edit["registerpassword"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
	dgsEditSetMasked(loginPanelGUI.edit["registerpassword"], true)
	dgsCenterElement(loginPanelGUI.edit["registerpassword"], false, true)
	dgsSetProperty(loginPanelGUI.edit["registerpassword"], "changeOrder", false)
	
	logoY = logoY + 40
	loginPanelGUI.label["registerconfirmpassword"] = dgsCreateLabel(10, logoY, sizeModifierForLogo, 20, "Confirmar contraseña:", false, loginPanelGUI.image["backgrounddummy"])
	dgsLabelSetHorizontalAlign(loginPanelGUI.label["registerconfirmpassword"], "left", false)
	dgsCenterElement(loginPanelGUI.label["registerconfirmpassword"], false, true)
	dgsSetProperty(loginPanelGUI.label["registerconfirmpassword"],"textSize",{0.75, 0.75})
	dgsSetProperty(loginPanelGUI.label["registerconfirmpassword"],"textColor",tocolor(255, 255, 255))
	dgsSetProperty(loginPanelGUI.label["registerconfirmpassword"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetFont(loginPanelGUI.label["registerconfirmpassword"], zendaFont)
	dgsSetProperty(loginPanelGUI.label["registerconfirmpassword"], "changeOrder", false)
	
	logoY = logoY + 30
	loginPanelGUI.edit["registerconfirmpassword"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
	dgsEditSetMasked(loginPanelGUI.edit["registerconfirmpassword"], true)
	dgsCenterElement(loginPanelGUI.edit["registerconfirmpassword"], false, true)
	dgsSetProperty(loginPanelGUI.edit["registerconfirmpassword"], "changeOrder", false)
	
	logoY = logoY + 40
	loginPanelGUI.label["registereferrer"] = dgsCreateLabel(10, logoY, sizeModifierForLogo, 20, "Referente:", false, loginPanelGUI.image["backgrounddummy"])
	dgsLabelSetHorizontalAlign(loginPanelGUI.label["registereferrer"], "left", false)
	dgsCenterElement(loginPanelGUI.label["registereferrer"], false, true)
	dgsSetProperty(loginPanelGUI.label["registereferrer"],"textSize",{0.75, 0.75})
	dgsSetProperty(loginPanelGUI.label["registereferrer"],"textColor",tocolor(255, 255, 255))
	dgsSetProperty(loginPanelGUI.label["registereferrer"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetFont(loginPanelGUI.label["registereferrer"], zendaFont)
	dgsSetProperty(loginPanelGUI.label["registereferrer"], "changeOrder", false)
	
	logoY = logoY + 30
	loginPanelGUI.edit["registereferrer"] = dgsCreateEdit(10, logoY, sizeModifierForLogo, 35, "", false, loginPanelGUI.image["backgrounddummy"])
	dgsCenterElement(loginPanelGUI.edit["registereferrer"], false, true)
	dgsSetProperty(loginPanelGUI.edit["registereferrer"], "changeOrder", false)
	
	logoY = logoY + 40
	loginPanelGUI.button["registerbutton"] = dgsCreateButton(20, logoY, sizeModifierForLogo, 35, "Registrarse", false, loginPanelGUI.image["backgrounddummy"])
	dgsCenterElement(loginPanelGUI.button["registerbutton"], false, true)
	dgsSetFont(loginPanelGUI.button["registerbutton"], zendaFont)
	dgsSetProperty(loginPanelGUI.button["registerbutton"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetProperty(loginPanelGUI.button["registerbutton"], "changeOrder", false)
	addEventHandler("onDgsMouseClickDown", loginPanelGUI.button["registerbutton"], function()
		local username = dgsGetText(loginPanelGUI.edit["registerusername"])
		local password = dgsGetText(loginPanelGUI.edit["registerpassword"])
		local confirmPassword = dgsGetText(loginPanelGUI.edit["registerconfirmpassword"])
		local email = dgsGetText(loginPanelGUI.edit["registeremailaddress"])
		local referrer = dgsGetText(loginPanelGUI.edit["registereferrer"])
		
		if username and password and confirmPassword and email then
			if string.len(username) < 4 then
				authen_msg("Registrarse", "¡El nombre de usuario es demasiado corto! Debe tener al menos 4 caracteres.")
				return
			end
			
			if string.len(password) < 6 then
				authen_msg("Registrarse", "¡La contraseña es demasiado corta! Debe tener al menos 6 caracteres.")
				return
			end
			
			if not isEmail(email) then
				authen_msg("Registrarse", "¡La dirección de correo electrónico es inválida!")
				return
			end
			
			triggerServerEvent("accounts:register:attempt", localPlayer, username, password, confirmPassword, email, referrer)
		end
	end, false)
	
	loginPanelGUI.button["registercancel"] = dgsCreateButton(20, sy-45, sizeModifierForLogo, 35, "Cancelar", false, loginPanelGUI.image["backgrounddummy"])
	dgsSetProperty(loginPanelGUI.button["registercancel"], "changeOrder", false)
	dgsCenterElement(loginPanelGUI.button["registercancel"], false, true)
	dgsSetFont(loginPanelGUI.button["registercancel"], zendaFont)
	dgsSetProperty(loginPanelGUI.button["registercancel"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
	addEventHandler("onDgsMouseClickDown", loginPanelGUI.button["registercancel"], function()
		destroyRegisterPanel()
	end, false)

	dgsSetAlpha(loginPanelGUI.image["registerserverlogo"], 0)
	dgsSetAlpha(loginPanelGUI.button["registerbutton"], 0)
	dgsSetAlpha(loginPanelGUI.button["registercancel"], 0)
	dgsSetAlpha(loginPanelGUI.label["registerusername"], 0)
	dgsSetAlpha(loginPanelGUI.edit["registerusername"], 0)
	dgsSetAlpha(loginPanelGUI.label["registerpassword"], 0)
	dgsSetAlpha(loginPanelGUI.edit["registerpassword"], 0)
	dgsSetAlpha(loginPanelGUI.label["registerconfirmpassword"], 0)
	dgsSetAlpha(loginPanelGUI.edit["registerconfirmpassword"], 0)
	dgsSetAlpha(loginPanelGUI.label["registeremailaddress"], 0)
	dgsSetAlpha(loginPanelGUI.edit["registeremailaddress"], 0)
	dgsSetAlpha(loginPanelGUI.label["registereferrer"], 0)
	dgsSetAlpha(loginPanelGUI.edit["registereferrer"], 0)
	
	dgsAlphaTo(loginPanelGUI.image["registerserverlogo"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.button["registerbutton"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.button["registercancel"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registerusername"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registerusername"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registerpassword"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registerpassword"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registerconfirmpassword"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registerconfirmpassword"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registeremailaddress"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registeremailaddress"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registereferrer"], 1, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registereferrer"], 1, "OutQuad", 2000)
end

function destroyRegisterPanel(username, password)
	dgsAlphaTo(loginPanelGUI.image["registerserverlogo"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.button["registerbutton"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.button["registercancel"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registerusername"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registerusername"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registerpassword"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registerpassword"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registerconfirmpassword"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registerconfirmpassword"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registeremailaddress"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registeremailaddress"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.label["registereferrer"], 0, "OutQuad", 2000)
	dgsAlphaTo(loginPanelGUI.edit["registereferrer"], 0, "OutQuad", 2000)
	
	setTimer(function(username, password)
		destroyElement(loginPanelGUI.image["registerserverlogo"])
		destroyElement(loginPanelGUI.label["registerusername"])
		destroyElement(loginPanelGUI.label["registerpassword"])
		destroyElement(loginPanelGUI.label["registerconfirmpassword"])
		destroyElement(loginPanelGUI.label["registeremailaddress"])
		destroyElement(loginPanelGUI.label["registereferrer"])
		destroyElement(loginPanelGUI.edit["registerusername"])
		destroyElement(loginPanelGUI.edit["registerpassword"])
		destroyElement(loginPanelGUI.edit["registerconfirmpassword"])
		destroyElement(loginPanelGUI.edit["registeremailaddress"])
		destroyElement(loginPanelGUI.edit["registereferrer"])
		destroyElement(loginPanelGUI.button["registerbutton"])
		destroyElement(loginPanelGUI.button["registercancel"])
		
		if not username and not password then
			openLoginPanel()
		else
			triggerServerEvent("accounts:login:attempt", localPlayer, username, password, true)
		end
	end, 2001, 1, username, password)
end

addEvent("destroyRegisterPanelEvent", true)
addEventHandler("destroyRegisterPanelEvent", root, destroyRegisterPanel)