-- Interior settings //Exciter

local interiorSettings = {
	-- label, id, type
	{"Establecer horario", "time", "options", options={"Transcurso automatico", "Horario de día", "Horario nocturno"}},
	{"Deshabilitar el chat local OOC", "ooc", "bool"},
}

function openSettingsGui(element, playerInterior, interiorID, data)
	if window then destroySettingsGui() end
	local localPlayerInterior = getElementInterior(localPlayer)
	local localPlayerDimension = getElementDimension(localPlayer)
	if localPlayerInterior == playerInterior and localPlayerDimension == interiorID then
		if playerInterior > 0 and interiorID > 0 then -- doublecheck valid interior
			if interiorID > 20000 then
				isVehicleInterior = true
			end
			local sx, sy = guiGetScreenSize()
			local w, h = 200, 10
			for k, v in ipairs(interiorSettings) do
				h = h + 30
			end

			window = guiCreateWindow(223, 185, 324, 503, "Ajustes de la propiedad", false)
			guiWindowSetSizable(window, false)
			guiWindowSetCloseButtonEnabled(window, false)

			options = {}
			local y = 5
			for k, v in ipairs(interiorSettings) do
				if v[3] == "bool" then
					local selected = data[v[2]] or false
					options[v[2]] = guiCreateCheckBox(10, y, w-20, 20, tostring(v[1]), selected, false, window)
					y = y + 30
					h = h + 30
				elseif v[3] == "options" then
					local label = guiCreateLabel(10, y, w-20, 20, tostring(v[1]), false, window)
					y = y + 20
					local comboHeight = 20
					h = h + comboHeight + 10
					local combo = guiCreateComboBox(10, y, w-20, comboHeight, "", false, window)
					y = y + comboHeight + 10
					options[v[2]] = combo
					for k, vOption in ipairs(v.options) do
						guiComboBoxAddItem(combo, vOption)
						comboHeight = comboHeight + 20
					end
					--guiSetSize(combo, w-20, comboHeight, false)
					local currentValue = tonumber(data[v[2]])
					if currentValue then
						currentValue = currentValue + 1
					else
						currentValue = 0 -- valor predeterminado si data[v[2]] es nil
					end
					guiComboBoxSetSelectedItem(combo, currentValue)
				end
			end

			local btn = guiCreateButton(10, h-30-20, w-20, 20, "Guardar y cerrar", false, window)
			addEventHandler("onguiMouseClickDown", btn, function()
				local newData = {}
				for k, v in ipairs(interiorSettings) do
					if v[3] == "bool" then
						newData[v[2]] = guiCheckBoxGetSelected(options[v[2]])
					elseif v[3] == "options" then
						newData[v[2]] = guiComboBoxGetSelectedItem(options[v[2]]) - 1
					end
				end
				destroySettingsGui()
				triggerServerEvent("interior:saveSettings", resourceRoot, element, interiorID, isVehicleInterior, newData)
			end, false)

			guiSetSize(window, w, h, false)
			wx = (sx / 2) - (w / 2)
			wy = (sy / 2) - (h / 2)
			guiSetPosition(window, wx, wy, false)
		end
	end
end
addEvent("interior:settingsGui", true)
addEventHandler("interior:settingsGui", localPlayer, openSettingsGui)

function destroySettingsGui()
	if window then
		destroyElement(window)
		window = nil
	end
end
