--Warning, not sure who originally made this but it's very noobish and messy. If you're about to modify this, better remake a new one :< / maxime - Sorry maxime no time for that right now
local mysql = exports.mysql
local serverRegFee = 2000

function getPlateList()
	--local allVehicles = getElementsByType("vehicle")
	local vehicleTable = { }
	local playerDBID = getElementData(client,"dbid")
	if not playerDBID then
		return
	end
	for _,vehicleElement in ipairs( exports.pool:getPoolElementsByType("vehicle") ) do
		if (getElementData(vehicleElement, "owner")) and (tonumber(getElementData(vehicleElement, "owner")) == tonumber(playerDBID)) and exports.vehicle:hasVehiclePlates(vehicleElement) then
			local vehicleID = getElementData(vehicleElement, "dbid")
			table.insert(vehicleTable, { vehicleID, vehicleElement } )
		end
	end
	triggerClientEvent(client, "vehicle-plate-system:clist", client, vehicleTable)
end
addEvent("vehicle-plate-system:list", true)
addEventHandler("vehicle-plate-system:list", root, getPlateList)

function getRegisterList()
	--local allVehicles = getElementsByType("vehicle")
	local vehicleTable = { }
	local playerDBID = getElementData(client,"dbid")
	if not playerDBID then
		return
	end
	for _,vehicleElement in ipairs( exports.pool:getPoolElementsByType("vehicle") ) do
		local faction = tonumber(getElementData(vehicleElement, "faction"))
		if (getElementData(vehicleElement, "owner") and tonumber(getElementData(vehicleElement, "owner")) == tonumber(playerDBID)) and exports.vehicle:hasVehiclePlates(vehicleElement) then
			local vehicleID = getElementData(vehicleElement, "dbid")
			table.insert(vehicleTable, { vehicleID, vehicleElement, faction = false} )
		elseif faction > 0 and exports.factions:hasMemberPermissionTo(client, faction, "respawn_vehs") then
			local vehicleID = getElementData(vehicleElement, "dbid")
			table.insert(vehicleTable, { vehicleID, vehicleElement, faction = faction } )
		end
	end
	triggerClientEvent(client, "vehicle-plate-system:rlist", client, vehicleTable)
end
addEvent("vehicle-plate-system:registerlist", true)
addEventHandler("vehicle-plate-system:registerlist", root, getRegisterList)

function getInsuranceList()
	--local allVehicles = getElementsByType("vehicle")
	local vehicleTable = { }
	local playerDBID = getElementData(client,"dbid")
	if not playerDBID then
		return
	end
	for _,vehicleElement in ipairs( exports.pool:getPoolElementsByType("vehicle") ) do
		if (getElementData(vehicleElement, "owner")) and (tonumber(getElementData(vehicleElement, "owner")) == tonumber(playerDBID)) then
			local vehicleID = getElementData(vehicleElement, "dbid")
			local insuranceData = exports.insurance:getVehicleInsuranceData(vehicleID)
			if insuranceData then
				table.insert(vehicleTable, { vehicleID, vehicleElement, insuranceData } )
			end
		end
	end
	triggerClientEvent(client, "vehicle-plate-system:ilist", client, vehicleTable)
end
addEvent("vehicle-plate-system:insurancelist", true)
addEventHandler("vehicle-plate-system:insurancelist", root, getInsuranceList)

local currencyCharacter = exports["global"]:getCurrencyCharacter()

function pedTalk(state)
	if (state == 1) then
		--exports.global:sendLocalText(source, "Gabrielle McCoy dice: ¡Bienvenido! ¿Estás aquí para cancelar, registrar o cambiar las placas de tu vehículo hoy?", 255, 255, 255, 10)
		--outputChatBox("La tarifa es de "..currencyCharacter.."".. exports.global:formatMoney(serverRegFee) .. " por vehículo.", source, 200, 200, 200)
	elseif (state == 2) then
		--exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: Lo siento, pero la tarifa para registrar nuevas placas es de "..currencyCharacter.."" .. exports.global:formatMoney(serverRegFee) .. ". Por favor regresa cuando tengas el dinero.", 255, 255, 255, 10)
		outputChatBox(source, "No tienes suficientes GCs para activar esta función.", 255,0,0)
	elseif (state == 3) then
		--exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: ¡Qué bien! Vamos a configurar todo en nuestro sistema.", 255, 255, 255, 10)
	elseif (state == 4) then
		exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: ¿No? Bueno, espero que cambies de opinión más tarde. ¡Que tengas un buen día!", 255, 255, 255, 10)
	elseif (state == 5) then
		exports.global:sendLocalText(source, " *Gabrielle McCoy comienza a ingresar la información en su computadora.", 255, 51, 102)
		exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: Muy bien, todo debería estar listo. Enviaré a alguien para encargarse de la placa de tu vehículo. ¡Que tengas un buen día!", 255, 255, 255, 10)
	elseif (state == 6) then
		exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: Hmmm. Según nuestros registros, esa ya es una placa registrada.", 255, 255, 255, 10)
	elseif (state == 7) then
		exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: Lo siento, pero tu vehículo no requiere una placa registrada o papeles.", 255, 255, 255, 10)
	elseif (state == 8) then
		exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: Lo siento, ¿eres el propietario de este vehículo en los papeles?", 255, 255, 255, 10)
	end
end
addEvent("platePedTalk", true)
addEventHandler("platePedTalk", root, pedTalk)

function setNewInfo(data, car)
	if not (data) or not (car) then
		outputChatBox("Error Interno", client, 255,0,0)
		return false
	end

	local tvehicle = exports.pool:getElement("vehicle", car)
	if not exports.vehicle:hasVehiclePlates(tvehicle) then
		triggerEvent("platePedTalk", client, 7)
		return false
	end
	if getElementData(client, "dbid") ~= getElementData(tvehicle, "owner") then
		triggerEvent("platePedTalk", client, 8)
		return false
	end

	local cquery = mysql:query_fetch_assoc("SELECT COUNT(*) as no FROM `vehicles` WHERE `plate`='".. mysql:escape_string(data).."'")
	if (tonumber(cquery["no"]) > 0) then
		triggerEvent("platePedTalk", client, 6)
		return false
	end

	local perk = exports.donators:getPerks(23)
	if exports.donators:takeGC(client, perk[2]) then
		exports.donators:addPurchaseHistory(client, perk[1].. " (Placa: '"..data.."' para '"..exports.global:getVehicleName(tvehicle).."')", -perk[2])
		mysql:query_free("UPDATE `vehicles` SET `plate`='" .. mysql:escape_string(data) .. "' WHERE `id` = '" .. mysql:escape_string(car) .. "'")
		exports.anticheat:changeProtectedElementDataEx(tvehicle, "plate", data, true)
		setVehiclePlateText(tvehicle, data)
		triggerEvent("platePedTalk", client, 5)
		return true
	else
		triggerEvent("platePedTalk", client, 2)
		return false
	end
end
addEvent("sNewPlates", true)
addEventHandler("sNewPlates", root, setNewInfo)

function setNewReg(car)
	if not (car) then
		return false
	end

	local tvehicle = exports.pool:getElement("vehicle", car)
	if getElementData(source, "dbid") ~= getElementData(tvehicle, "owner") and not exports.factions:hasMemberPermissionTo(source, getElementData(tvehicle, "faction"), "respawn_vehs") then
		triggerEvent("platePedTalk", source, 8)
		return false
	end

	if not exports.vehicle:hasVehiclePlates(tvehicle) and getElementData(tvehicle, "registered") == 0 then -- Intentando registrar un vehículo sin placas
		triggerEvent("platePedTalk", source, 7)
		return false
	end

	if getElementData(tvehicle, "registered") == 0 then
		data = 1
	else
		data = 0
	end

	if not exports.global:takeMoney(source, data == 1 and 175 or 50) then
		exports.global:sendLocalText(source, "[Inglés] Gabrielle McCoy dice: ¿Podrías darme "..currencyCharacter..""..(data == 1 and 175 or 50).." por favor?", 255, 255, 255, 10)
	end
 
	exports.anticheat:changeProtectedElementDataEx(tvehicle, "registered", data, true)
	dbExec(exports.mysql:getConn('mta_owl'), "UPDATE `vehicles` SET registered= ? WHERE id = ?", data, car)
	dbExec(exports.mysql:getConn('mta_owl'), "INSERT INTO `mdc_dmv` SET `char`=?, `vehicle`=?, `status`=? ", getElementData(source, "dbid"), car, data)
	exports.logs:dbLog(source, 6, { source, car }, "REGISTRO DE VEHÍCULO ESTABLECIDO A ".. data)

	triggerEvent("platePedTalk", source, 5)
end
addEvent("sNewReg", true)
addEventHandler("sNewReg", root, setNewReg)

function givePaperToSellVehicle(thePlayer)
	source = thePlayer
	exports.global:takeMoney(thePlayer, 100)
	exports.global:giveItem(thePlayer, 173, 1)
end
addEvent("givePaperToSellVehicle", true)
addEventHandler("givePaperToSellVehicle", getResourceRootElement(), givePaperToSellVehicle)

function grabTax(vin)
	local tax = getElementData(exports.pool:getElement("vehicle", tonumber(vin)), "carshop:taxcost")
	triggerClientEvent(client, "plate:updateTaxLabel", client, tax)
end
addEvent("plate:grabTax", true)
addEventHandler("plate:grabTax", resourceRoot, grabTax)