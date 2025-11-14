local currencyCharacter = exports["global"]:getCurrencyCharacter()
--Advertencia, no estoy seguro de quién lo hizo originalmente, pero es muy básico y desordenado. Si estás a punto de modificarlo, es mejor hacer uno nuevo :< / maxime
local gabby = createPed(150,  1103.900390625, -768, 976.52996826172)
--setPedRotation(gabby, 270.00) -- Rotación anterior
setPedRotation(gabby, 180)
setElementDimension(gabby, 4)
setElementInterior(gabby, 5)
setElementData(gabby, "talk", 1)
setElementData(gabby, "name", "Gabrielle McCoy")
setElementFrozen(gabby, true)
setPedAnimation ( gabby, "FOOD", "FF_Sit_Look", -1, true, false, false )

local plateCheck, newplates, efinalWindow, taxLabel = nil

local tonny = createPed(120, 1111.36328125, -776.4462890625, 976.80633544922)
setPedRotation(tonny, 97.98)
setElementDimension(tonny, 4)
setElementInterior(tonny, 5)
setElementData(tonny, "talk", 1)
setElementData(tonny, "name", "Tony Johnston")
setElementFrozen(tonny, true)
setPedAnimation ( tonny, "FOOD", "FF_Sit_Look", -1, true, false, false )

function getPaperFromTony(button, state, absX, absY, wx, wy, wz, element)
    if (element) and (getElementType(element)=="ped") and (button=="right") and (state=="down") then --si es un clic derecho en un objeto
		local pedName = getElementData(element, "name") or "El Encargado"
		pedName = tostring(pedName):gsub("_", " ")

        local rcMenu
        if(pedName == "Tony Johnston") then
            rcMenu = exports.rightclick:create(pedName)
            showCursor(true)
            local row = exports.rightclick:addRow("Comprar documento de transacción del DMV - "..currencyCharacter.."100")
            addEventHandler("onClientGUIClick", row,  function (button, state)
            	if exports.global:hasMoney(localPlayer, 100) and getElementData(localPlayer, "loggedin") == 1 then
                	triggerServerEvent("givePaperToSellVehicle", getResourceRootElement(), localPlayer)
					showCursor(false)
				else
					outputChatBox("No tienes "..currencyCharacter.."100.")
					showCursor(false)
                end
            end, false)

            local row2 = exports.rightclick:addRow("Cerrar")
            addEventHandler("onClientGUIClick", row2,  function (button, state)
                exports.rightclick:destroy(rcMenu)
                showCursor(false)
            end, false)
        end
    end
end
addEventHandler("onClientClick", root, getPaperFromTony, true)

function cBeginGUI()
	local lplayer = localPlayer
	triggerServerEvent("platePedTalk", lplayer, 1)

	local width, height = 150, 225 --175
	local scrWidth, scrHeight = guiGetScreenSize()
	local x = scrWidth/2 - (width/2)
	local y = scrHeight/2 - (height/2)

	--greetingWindow = guiCreateWindow(x, y, width, height, "¿Para qué estás aquí?", false)
	greetingWindow = guiCreateStaticImage(x, y, width, height, ":resources/window_body.png", false)
	local width2, height2 = 10, 10
	local x = scrWidth/2 - (width2/2)
	local y = scrHeight/2 - (height2/2)

	--Botones
	plates = guiCreateButton(0.1, 0.1, 0.75, 0.15, "Placas de Matrícula", true, greetingWindow)
	addEventHandler("onClientGUIClick", plates, fetchPlateList)

	register = guiCreateButton(0.1, 0.32, 0.75, 0.15, "Registro", true, greetingWindow)
	addEventHandler("onClientGUIClick", register, fetchRegisterList)

	insurance = guiCreateButton(0.1, 0.53, 0.75, 0.15, "Seguro", true, greetingWindow)
	addEventHandler("onClientGUIClick", insurance, fetchInsuranceList)

	neither = guiCreateButton(0.1, 0.75, 0.75, 0.15, "Ninguno", true, greetingWindow)
	addEventHandler("onClientGUIClick", neither, closeWindow)

	--Configuración Rápida
	--guiWindowSetSizable(greetingWindow, false)
	--guiWindowSetMovable(greetingWindow, true)
	guiSetVisible(greetingWindow, true)
	showCursor(true)
end
addEvent("cBeginPlate", true)
addEventHandler("cBeginPlate", root, cBeginGUI)

function fetchPlateList()
	if (source==plates) then
		destroyElement(greetingWindow)
		--triggerServerEvent("platePedTalk", localPlayer, 3)
		triggerServerEvent("vehicle-plate-system:list", localPlayer)
		showCursor(false)
	end
end

function fetchRegisterList()
	if (source==register) then
		destroyElement(greetingWindow)
		--triggerServerEvent("platePedTalk", localPlayer, 3)
		triggerServerEvent("vehicle-plate-system:registerlist", localPlayer)
		showCursor(false)
	end
end

function fetchInsuranceList()
	if (source==insurance) then
		destroyElement(greetingWindow)
		--triggerServerEvent("platePedTalk", localPlayer, 3)
		triggerServerEvent("vehicle-plate-system:insurancelist", localPlayer)
		showCursor(false)
	end
end

function PlateWindow(vehicleList)
	local lplayer = localPlayer

	local width, height = 500, 400
	local scrWidth, scrHeight = guiGetScreenSize()
	local x = scrWidth/2 - (width/2)
	local y = scrHeight/2 - (height/2)

	mainVehWindow = guiCreateWindow(x, y, width, height, "Placas de Matrícula del Vehículo: Registro", false)

	guiCreateLabel(0.03, 0.08, 2.0, 0.1, "¿Para qué vehículo te gustaría registrar placas?", true, mainVehWindow)
	vehlist = guiCreateGridList(0.03, 0.15, 1, 0.73, true, mainVehWindow)

	ovid = guiGridListAddColumn(vehlist, "ID", 0.1)
	ov = guiGridListAddColumn(vehlist, "Vehículos Propios", 0.5)
	ovcp = guiGridListAddColumn(vehlist, "Placas Actuales", 0.3)


	for i,r in ipairs(vehicleList) do
		local row = guiGridListAddRow(vehlist)
		local vid = r[1]
		local v = r[2]
		--local vm = getElementModel(v)
		guiGridListSetItemText(vehlist, row, ovid, tostring(vid), false, false)
		guiGridListSetItemText(vehlist, row, ov, exports.global:getVehicleName(v) , false, false) --tostring(getVehicleNameFromModel(vm))
		guiGridListSetItemText(vehlist, row, ovcp, tostring(getVehiclePlateText(v) or ""), false, false)
	end

	--Botones
	close = guiCreateButton(0.50, 0.90, 0.50, 0.10, "Salir de la Pantalla", true, mainVehWindow)
	addEventHandler("onClientGUIClick", close, closeWindow)

	--En Doble Clic
	addEventHandler("onClientGUIDoubleClick", vehlist, editPlateWindow)

	--Configuración Rápida
	guiWindowSetSizable(mainVehWindow, false)
	guiWindowSetMovable(mainVehWindow, true)
	guiSetVisible(mainVehWindow, true)

	showCursor(true)
end
addEvent("vehicle-plate-system:clist", true)
addEventHandler("vehicle-plate-system:clist", root, PlateWindow)

function registerWindow(vehicleList)
	local lplayer = localPlayer

	local width, height = 500, 400
	local scrWidth, scrHeight = guiGetScreenSize()
	local x = scrWidth/2 - (width/2)
	local y = scrHeight/2 - (height/2)

	mainVehWindow = guiCreateWindow(x, y, width, height, "Registro del Vehículo", false)

	guiCreateLabel(0.03, 0.08, 2.0, 0.1, "¿Para qué vehículo te gustaría registrar/anular el registro?", true, mainVehWindow)
	vehlist = guiCreateGridList(0.03, 0.15, 1, 0.73, true, mainVehWindow)

	ovid = guiGridListAddColumn(vehlist, "ID", 0.1)
	ov = guiGridListAddColumn(vehlist, "Vehículos Propios", 0.65)
	ovcp = guiGridListAddColumn(vehlist, "Estado de Registro", 0.15)


	for i,r in ipairs(vehicleList) do
		local row = guiGridListAddRow(vehlist)
		local vid = r[1]
		local v = r[2]
        local faction = r.faction
		--local vm = getElementModel(v)
		local plateState = getElementData(v, "registered")
		guiGridListSetItemText(vehlist, row, ovid, tostring(vid), false, false)
		guiGridListSetItemText(vehlist, row, ov, (faction and "Fac#"..faction.." - " or "") .. exports.global:getVehicleName(v) , false, false) --tostring(getVehicleNameFromModel(vm))
		if plateState == 0 then
		    guiGridListSetItemText(vehlist, row, ovcp, "No registrado", false, false)
		else
		    guiGridListSetItemText(vehlist, row, ovcp, "Registrado", false, false)
		end
	end

	--Botones
	close = guiCreateButton(0.50, 0.90, 0.50, 0.10, "Salir de la Pantalla", true, mainVehWindow)
	addEventHandler("onClientGUIClick", close, closeWindow)

	--En Doble Clic
	addEventHandler("onClientGUIDoubleClick", vehlist, updateRegistration)

	--Configuración Rápida
	guiWindowSetSizable(mainVehWindow, false)
	guiWindowSetMovable(mainVehWindow, true)
	guiSetVisible(mainVehWindow, true)

	showCursor(true)
end
addEvent("vehicle-plate-system:rlist", true)
addEventHandler("vehicle-plate-system:rlist", root, registerWindow)

function togMainVehWindow(state)
	if mainVehWindow and isElement(mainVehWindow) then
		guiSetEnabled(mainVehWindow, state)
	end
end

local plateCheck, submitNP = nil
function editPlateWindow()
	local cost = exports.donators:getPerks(23)[2]
	local sr, sc = guiGridListGetSelectedItem(vehlist)
	svnum = guiGridListGetItemText(vehlist, sr, 1)
	if (source == vehlist) and not (svnum == "") then
		togMainVehWindow(false)
		local width, height = 300, 210
		local scrWidth, scrHeight = guiGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		efinalWindow = guiCreateStaticImage(x, y, width, height, ":resources/window_body.png", false)
		local mainT = guiCreateLabel(0.03, 0.08, 0.96, 0.2, "Registrando placas para el vehículo con VIN: " .. svnum .. ".\nPor favor, ingresa tu nueva placa:", true, efinalWindow)
		guiLabelSetHorizontalAlign(mainT, "center", true)

		newplates = guiCreateEdit(0.1, 0.3, 0.8, 0.15, "", true, efinalWindow)
		guiEditSetMaxLength(newplates, 8)

		addEventHandler("onClientGUIChanged", newplates, checkPlateBox)

		plateCheck = guiCreateLabel(0, 0.5, 1, 0.1, "Por favor, elige una placa que te guste.", true, efinalWindow)
		guiLabelSetHorizontalAlign(plateCheck, "center", true)

		--Botones

		submitNP = guiCreateButton(0.1, 0.60, 0.8, 0.15, "Comprar (Costo: "..cost.." GCs)", true, efinalWindow)
		addEventHandler("onClientGUIClick", submitNP, function ()
			if source == submitNP then
				local data = guiGetText(newplates)
				local vehid = tonumber(svnum)
				triggerServerEvent("sNewPlates", localPlayer, data, vehid)
				guiSetInputEnabled(false)
				destroyElement(mainVehWindow)
				destroyElement(efinalWindow)
				showCursor(false)
			end
		end)
		guiSetEnabled(submitNP, false)

		finalx = guiCreateButton(0.1, 0.80, 0.8, 0.15, "Salir de la Pantalla", true, efinalWindow)
		addEventHandler("onClientGUIClick", finalx, closeWindow)

		--Configuración Rápida
		guiSetInputEnabled(true)
		guiSetVisible(efinalWindow, true)
		showCursor(true)

		--Deshabilitado, movido a beneficio de donadores
		--guiSetEnabled(submitNP,false)
	end
end

function checkPlateBox()
	local theText = string.upper(guiGetText(source))
		guiSetText(source,theText)
	if checkPlate(theText) then
		guiSetText(plateCheck, "'"..theText.."' es una placa válida!")
		guiLabelSetColor(plateCheck, 0, 255, 0)
		guiSetEnabled(submitNP, true)
	else
		guiSetText(plateCheck, "'"..theText.."' no es válido.")
		guiLabelSetColor(plateCheck, 255, 0, 0)
		guiSetEnabled(submitNP, false)
	end
end

function updateRegistration()
	local sr, sc = guiGridListGetSelectedItem(vehlist)
	svnum = guiGridListGetItemText(vehlist, sr, 1)
	local state = guiGridListGetItemText(vehlist, sr, 3)
	local carname = guiGridListGetItemText(vehlist, sr, 2)
	if (source == vehlist) and not (svnum == "") then
		togMainVehWindow(false)
		local width, height = 300, 210
		local scrWidth, scrHeight = guiGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		efinalWindow = guiCreateStaticImage(x, y, width, height, ":resources/window_body.png", false)
		local mainT = guiCreateLabel(0.03, 0.08, 0.96, 0.2, (state == "No registrado" and "Registrando" or "Anulando registro de")..(" vehículo con VIN: " .. svnum .. "."), true, efinalWindow)
		taxLabel = guiCreateLabel(0.03, 0.18, 0.96, 0.2, "Impuesto del Vehículo: Cargando...", true, efinalWindow)
		triggerServerEvent("plate:grabTax", resourceRoot, svnum)
		guiLabelSetHorizontalAlign(mainT, "center", true)
		guiLabelSetHorizontalAlign(taxLabel, "center", true)

		local second = guiCreateLabel(0.03, 0.3, 0.96, 0.2, carname, true, efinalWindow)
		guiLabelSetHorizontalAlign(second, "center", true)
		guiSetFont(second, "default-bold-small")
		--Botones

		local submitNP2 = guiCreateButton(0.1, 0.60, 0.8, 0.15, (state == "No registrado" and "Registrar (Costo: "..currencyCharacter.."175)" or "Anular registro (Costo: "..currencyCharacter.."50)") , true, efinalWindow)
		addEventHandler("onClientGUIClick", submitNP2, function ()
			if source == submitNP2 then
				triggerServerEvent("sNewReg", localPlayer,  tonumber(svnum))
				guiSetInputEnabled(false)
				destroyElement(mainVehWindow)
				destroyElement(efinalWindow)
				showCursor(false)
			end
		end)


		if exports.global:hasMoney(localPlayer,  state == "No registrado" and 175 or 50 ) then
			guiSetEnabled(submitNP2, true)
		else
			guiSetEnabled(submitNP2, false)
		end

		finalx = guiCreateButton(0.1, 0.80, 0.8, 0.15, "Salir de la Pantalla", true, efinalWindow)
		addEventHandler("onClientGUIClick", finalx, closeWindow)

		--Configuración Rápida
		guiSetInputEnabled(true)
		guiSetVisible(efinalWindow, true)
		showCursor(true)
	end
end

addEvent("plate:updateTaxLabel", true)
addEventHandler("plate:updateTaxLabel", localPlayer, function(tax)
	guiSetText(taxLabel, "Impuesto del Vehículo: "..currencyCharacter.."" .. exports.global:formatMoney(tax))
end)

function setRegValue()
	if (source==submitNP) then
		local vehid =


		guiSetInputEnabled(false)
		destroyElement(mainVehWindow)
		destroyElement(efinalWindow)
		showCursor(false)
	end
end

function closeWindow()
	if (source==close) then
		showCursor(false)
		destroyElement(mainVehWindow)
		toggleAllControls(true)
		triggerEvent("onClientPlayerWeaponCheck", localPlayer)
	elseif (source==neither) then
		showCursor(false)
		destroyElement(greetingWindow)
		toggleAllControls(true)
		triggerEvent("onClientPlayerWeaponCheck", localPlayer)
		triggerServerEvent("platePedTalk", localPlayer, 4)
	elseif (source==finalx) then
		guiSetInputEnabled(false)
		destroyElement(mainVehWindow)
		destroyElement(efinalWindow)
		showCursor(false)
		toggleAllControls(true)
		triggerEvent("onClientPlayerWeaponCheck", localPlayer)
		triggerServerEvent("platePedTalk", localPlayer, 4)
	end
end

function insuranceWindow(vehicleList)
	local lplayer = localPlayer

	local width, height = 500, 400
	local scrWidth, scrHeight = guiGetScreenSize()
	local x = scrWidth/2 - (width/2)
	local y = scrHeight/2 - (height/2)

	mainVehWindow = guiCreateWindow(x, y, width, height, "Seguros de Vehículos", false)

	local label = guiCreateLabel(0.03, 0.08, 0.94, 0.2, "Este es un resumen de tus seguros de vehículos actuales. \nPara obtener un seguro, contacta a una compañía de seguros.", true, mainVehWindow)
	guiLabelSetHorizontalAlign(label, "left", true)

	vehlist = guiCreateGridList(0.03, 0.25, 1, 0.63, true, mainVehWindow)

	ovid = guiGridListAddColumn(vehlist, "ID", 0.1)
	ov = guiGridListAddColumn(vehlist, "Vehículo", 0.5)
	ovcp = guiGridListAddColumn(vehlist, "Asegurado por", 0.3)

	insuredVehicles = {}

	for i,r in ipairs(vehicleList) do
	local row = guiGridListAddRow(vehlist)
	local vid = r[1]
	local v = r[2]
	local data = r[3]
	--local vm = getElementModel(v)
	--outputDebugString("#data = "..tostring(#data))
	local insuredBy = data.insurancecompanyname or ""
	guiGridListSetItemText(vehlist, row, ovid, tostring(vid), false, false)
	guiGridListSetItemText(vehlist, row, ov, exports.global:getVehicleName(v), false, false) --tostring(getVehicleNameFromModel(vm))
	guiGridListSetItemText(vehlist, row, ovcp, tostring(insuredBy), false, false)
	--outputDebugString("insuredVehicles["..tostring(vid).."] = {"..tostring(v)..", "..tostring(data).."#"..tostring(#data).."}")
	--outputDebugString("policyid = "..tostring(data.policyid))
	insuredVehicles[tonumber(vid)] = {v, data}
end

--Botones
close = guiCreateButton(0.50, 0.90, 0.50, 0.10, "Salir de la Pantalla", true, mainVehWindow)
addEventHandler("onClientGUIClick", close, closeWindow)

--En Doble Clic
addEventHandler("onClientGUIDoubleClick", vehlist, insuranceDetails)

--Configuración Rápida
guiWindowSetSizable(mainVehWindow, false)
guiWindowSetMovable(mainVehWindow, true)
guiSetVisible(mainVehWindow, true)

--showCursor(true)
end
addEvent("vehicle-plate-system:ilist", true)
addEventHandler("vehicle-plate-system:ilist", root, insuranceWindow)

function closeInsuranceDetails()
	if source == finalx then
		destroyElement(efinalWindow)
		efinalWindow = nil
		--togMainVehWindow(true)
		showCursor(false)
	end
end

function insuranceDetails()
	local sr, sc = guiGridListGetSelectedItem(vehlist)
	svnum = guiGridListGetItemText(vehlist, sr, 1)
	local carname = guiGridListGetItemText(vehlist, sr, 2)
	if (source == vehlist) and not (svnum == "") then
		togMainVehWindow(false)
		local width, height = 300, 210
		local scrWidth, scrHeight = guiGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		efinalWindow = guiCreateStaticImage(x, y, width, height, ":resources/window_body.png", false)

		mainT = guiCreateLabel(0.03, 0.03, 0.96, 0.57, "", true, efinalWindow)
		guiLabelSetHorizontalAlign(mainT, "left", true)

		local submitNP2 = guiCreateButton(0.1, 0.60, 0.8, 0.15, "Cancelar Seguro", true, efinalWindow)
		addEventHandler("onClientGUIClick", submitNP2, function ()
			if source == submitNP2 then
				if(guiGetText(source) == "Sí") then
					triggerServerEvent("insurance:cancel", localPlayer,  tonumber(svnum))
					guiSetInputEnabled(false)
					destroyElement(mainVehWindow)
					destroyElement(efinalWindow)
					showCursor(false)
				else
					guiSetText(mainT, "¿Estás seguro de que deseas cancelar esta póliza de seguro? Si lo haces, ya no tendrás protección.")
					guiLabelSetHorizontalAlign(mainT, "center", true)
					guiLabelSetVerticalAlign(mainT, "center")
					guiSetText(submitNP2, "Sí")
					guiSetText(finalx, "No")
				end
			end
		end)

		finalx = guiCreateButton(0.1, 0.80, 0.8, 0.15, "Salir de la Pantalla", true, efinalWindow)
		addEventHandler("onClientGUIClick", finalx, closeWindow) --closeInsuranceDetails

		--Configuración Rápida
		guiSetInputEnabled(true)
		guiSetVisible(efinalWindow, true)
		--showCursor(true)

		--outputDebugString("insuredVehicles = "..tostring(insuredVehicles))
		--outputDebugString("insuredVehicles["..tostring(svnum).."] = "..tostring(insuredVehicles[tonumber(svnum)]))
		--outputDebugString("insuredVehicles["..tostring(svnum).."][2]")
		local data = insuredVehicles[tonumber(svnum)][2]
		--outputDebugString("data = "..tostring(data))
		if not data then data = {} end
		--outputDebugString("#data = "..tostring(#data))
		--[[
		if not data or #data < 1 then
			guiSetInputEnabled(false)
			destroyElement(mainVehWindow)
			destroyElement(efinalWindow)
			showCursor(false)
		end
		--]]

		local string = ""
		string = string.."VIN: "..tostring(svnum).."\n"
		string = string.."Vehículo: "..tostring(carname).."\n"
		local insuranceFactionName = exports.factions:getFactionName(tonumber(data.insurancefaction))
		local insuranceFactionText = ""
		if insuranceFactionName then
			if insuranceFactionName ~= data.insurancecompanyname then
				insuranceFactionText = " ("..tostring(insuranceFactionName)..")"
			end
		end
		string = string.."Asegurado por: "..tostring(data.insurancecompanyname)..insuranceFactionText.."\n"
		string = string.."Cliente: "..tostring(data.customername).."\n"
		string = string.."Asegurado Desde: "..tostring(data.date).."\n"
		string = string.."Plan de Seguro: "..tostring(data.protection).."\n"
		string = string.."Prima: "..currencyCharacter..""..exports.global:formatMoney(tonumber(data.premium)).."\n"

		guiSetText(mainT, tostring(string))
	end
end
