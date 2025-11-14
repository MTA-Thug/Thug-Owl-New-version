-- configs
local npcmodel = 161 -- skin ID of the ped
local x, y, z =  1471.9091796875, -1936.6123046875, 290.70001220703 -- location of the ped
local rot = 0 -- rotation of the ped
local int = 1 -- interior of the ped
local dim = 9 -- dimension of the ped
local name = "Georgio Dupont" -- first and last name of the ped
local cost = 50 -- cost in dollars per key
-- end of configs

local localPlayer = getLocalPlayer()
local inprocess = false
local factionInteriors = {}
function createLocksmithNPC()
	local ped = createPed(npcmodel, x, y, z)
	setElementFrozen(ped, true)
	setElementRotation(ped, 0, 0, rot)
	setElementDimension(ped, dim)
	setElementInterior(ped, int)

	setElementData(ped, 'name', name, false)
	setElementData(ped, "talk", 1, true)

	addEventHandler('onClientPedWasted', ped,
		function()
			setTimer(
				function()
					destroyElement(ped)
					createShopPed()
				end, 30000, 1)
		end, false)

	addEventHandler('onClientPedDamage', ped, cancelEvent, false)
end

--addEventHandler('onClientResourceStart', resourceRoot, createLocksmithNPC)

local GUIEditor = {
    edit = {},
    button = {},
    window = {},
    label = {},
    combobox = {}
}

function createGUI()
	if GUIEditor.window[1] and isElement(GUIEditor.window[1]) then destroyElement(GUIEditor.window[1]) end

	triggerServerEvent("locksmithNPC:getFactionInts", resourceRoot)

	GUIEditor.window[1] = guiCreateWindow(656, 279, 272, 180, "Duplicador de Llaves", false)
	guiWindowSetSizable(GUIEditor.window[1], false)

	GUIEditor.label[1] = guiCreateLabel(0.03, 0.12, 0.93, 0.09, "¡Hola! ¿Qué te gustaría copiar hoy?", true, GUIEditor.window[1])
	GUIEditor.combobox[1] = guiCreateComboBox(0.03, 0.27, 0.47, 0.69, "", true, GUIEditor.window[1])
	guiComboBoxAddItem(GUIEditor.combobox[1], "Llave de Casa")
	guiComboBoxAddItem(GUIEditor.combobox[1], "Llave de Negocio")
	guiComboBoxAddItem(GUIEditor.combobox[1], "Llave de Vehículo")
	guiComboBoxAddItem(GUIEditor.combobox[1], "Control Remoto de Garaje")
	guiComboBoxAddItem(GUIEditor.combobox[1], "Control Remoto de Ascensor")

	GUIEditor.edit[1] = guiCreateEdit(0.52, 0.41, 0.43, 0.13, "ID de Llave", true, GUIEditor.window[1])
	GUIEditor.label[2] = guiCreateLabel(0.53, 0.29, 0.40, 0.12, "ID de Llave", true, GUIEditor.window[1])
	GUIEditor.label[3] = guiCreateProgressBar(0.53, 0.60, 0.42, 0.10, true, GUIEditor.window[1])
	GUIEditor.button[1] = guiCreateButton(0.53, 0.75, 0.23, 0.18, "Duplicar", true, GUIEditor.window[1])
	addEventHandler("onClientGUIClick", GUIEditor.button[1], function ()
			if not inprocess then
				local type = guiGetText(GUIEditor.combobox[1]) or "Error"
				local id = guiGetText(GUIEditor.edit[1]) or "ID Error"
				duplicateKey(type, id)
			end
		end, false)

	GUIEditor.button[2] = guiCreateButton(0.76, 0.75, 0.19, 0.18, "Cerrar", true, GUIEditor.window[1])
	addEventHandler("onClientGUIClick", GUIEditor.button[2], function ()
			destroyElement(GUIEditor.window[1])
			guiSetInputEnabled(false)
		end, false)
		
	guiSetInputEnabled(true)
	
	triggerEvent("hud:convertUI", localPlayer, GUIEditor.window[1])
end

addEvent("locksmithGUI", true)
addEventHandler("locksmithGUI", localPlayer, createGUI)

function setFactionInteriors(data)
	factionInteriors = data
end

addEvent("locksmithNPC:setFactionInteriors", true)
addEventHandler("locksmithNPC:setFactionInteriors", localPlayer, setFactionInteriors)

function duplicateKey(type, id)
	local keytype = nil
	local factionKey = false
	
	for k, v in pairs(factionInteriors) do 
		if v == tonumber(id) then
			factionKey = true
		end
	end

	if not tonumber(id) then -- Verifica si es un número real
		guiSetText(GUIEditor.label[1], "La ID que has ingresado es incorrecta.")
		guiLabelSetColor(GUIEditor.label[1], 255, 0, 0)
		setTimer(function ()
				if isElement(GUIEditor.label[1]) then
					guiSetText(GUIEditor.label[1], "¡Hola! ¿Qué te gustaría copiar hoy?")
					guiLabelSetColor(GUIEditor.label[1], 255, 255, 255)
				end
			end, 2000, 1)
		return
	end

	if type == "Llave de Casa" then keytype = 4 end
	if type == "Llave de Negocio" then keytype = 5 end
	if type == "Llave de Vehículo" then keytype = 3 end
	if type == "Control Remoto de Garaje" then keytype = 98 end
	if type == "Control Remoto de Ascensor" then keytype = 73 end
	if not tonumber(keytype) then -- Si no se ha elegido ningún tipo de llave del menú desplegable
		guiSetText(GUIEditor.label[1], "No has elegido un tipo de llave.")
		guiLabelSetColor(GUIEditor.label[1], 255, 0, 0)
		setTimer(function ()
				if isElement(GUIEditor.label[1]) then
					guiSetText(GUIEditor.label[1], "¡Hola! ¿Qué te gustaría copiar hoy?")
					guiLabelSetColor(GUIEditor.label[1], 255, 255, 255)
				end
			end, 2000, 1)
		return
	end

	if not exports.global:hasItem(getLocalPlayer(), tonumber(keytype), tonumber(id)) then -- Verifica si el jugador realmente tiene la llave
		if not factionKey then -- Verifica si no es una llave de facción
			guiSetText(GUIEditor.label[1], "No estás autorizado para duplicar esta llave.")
			guiLabelSetColor(GUIEditor.label[1], 255, 0, 0)
			setTimer(function ()
					if isElement(GUIEditor.label[1]) then
						guiSetText(GUIEditor.label[1], "¡Hola! ¿Qué te gustaría copiar hoy?")
						guiLabelSetColor(GUIEditor.label[1], 255, 255, 255)
					end
				end, 2000, 1)
			return
		end
	end

	if not exports.global:hasMoney(getLocalPlayer(), cost) then -- Verifica si el jugador tiene suficiente dinero para duplicar la llave
		guiSetText(GUIEditor.label[1], "Necesitas al menos 50$ para duplicar una llave.")
		guiLabelSetColor(GUIEditor.label[1], 255, 0, 0)
		setTimer(function ()
				if isElement(GUIEditor.label[1]) then
					guiSetText(GUIEditor.label[1], "¡Hola! ¿Qué te gustaría copiar hoy?")
					guiLabelSetColor(GUIEditor.label[1], 255, 255, 255)
				end
			end, 2000, 1)
		return
	end

	guiSetText(GUIEditor.label[1], "Duplicando...")
	guiLabelSetColor(GUIEditor.label[1], 0, 255, 0)

	guiProgressBarSetProgress(GUIEditor.label[3], 0)
	inprocess = true
	setTimer(function()
		if isElement(GUIEditor.label[3]) then
			guiProgressBarSetProgress(GUIEditor.label[3], guiProgressBarGetProgress(GUIEditor.label[3]) + 5)
		end
	end, 500, 20)
	setTimer(function()
		if isElement(GUIEditor.window[1]) then
			guiSetText(GUIEditor.label[1], "¡Duplicado!")
			inprocess = false

			triggerServerEvent("locksmithNPC:givekey", resourceRoot, getLocalPlayer(), keytype, id, cost)
		end
	end, 10000, 1)
end
