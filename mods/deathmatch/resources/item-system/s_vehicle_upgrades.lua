function addUpgrade(source, vehicle, itemSlot, itemID, itemValue)
	-- verifica las mejoras existentes
	local old_upgrades = getVehicleUpgrades(vehicle)
	local old_upgrade = nil
	for key, value in ipairs(old_upgrades) do
		if value == itemValue then
			outputChatBox("Esta mejora ya está instalada.", source, 255, 0, 0)
			return
		elseif getVehicleUpgradeSlotName(value) == getVehicleUpgradeSlotName(itemValue) then
			old_upgrade = value
		end
	end
	
	if getElementData(vehicle, "job") ~= 0 or getElementData(vehicle, "owner") == -2 then
		outputChatBox("¡No puedes instalar mejoras en vehículos civiles!", source, 255, 0, 0)
		return
	end
	
	-- la mejora aún no está agregada, intenta agregarla
	if takeItemFromSlot(source, itemSlot) then
		if addVehicleUpgrade(vehicle, itemValue) then
			local data = getElementData(source, "v:mods") or {}
			
			if old_upgrade then
				giveItem(source, itemID, old_upgrade)
				exports.logs:dbLog(source, 6, { vehicle }, "MODIFICANDO AUTOREMOVERMEJORA ".. itemValue .. " " .. getItemDescription(itemID, itemValue))
				if data[vehicle] then
					data[vehicle][old_upgrade] = nil
				end
			end
			exports.logs:dbLog(source, 6, { vehicle }, "MODIFICANDO AGREGARMEJORA ".. itemValue .. " " .. getItemDescription(itemID, itemValue))
			exports.global:sendLocalMeAction(source, "agrega " .. getItemDescription(itemID, itemValue) .. " a su " .. exports.global:getVehicleName(vehicle).."("..getVehicleName(vehicle) .. ").")
			exports.vehicle:saveVehicleMods(vehicle)
			
			if not data[vehicle] then
				data[vehicle] = {}
			end
			data[vehicle][itemValue] = getRealTime().timestamp
			if isElement(source) then
				exports.anticheat:changeProtectedElementDataEx(source, "v:mods", data, true)
			else
				outputDebugString("Error de AntiCheat en la línea 35", 2)
			end
		else
			outputChatBox("Esta mejora no es compatible con este " .. exports.global:getVehicleName(vehicle) .. ".", source, 255, 194, 14)
			giveItem(source, itemID, itemValue)
		end
	else
		outputChatBox("Fallo al tomar el ítem.", source, 255, 194, 14)
	end
end

--
function moveUpgradeFromElement(upgrade)
	if isVehicleLocked(source) and getPedOccupiedVehicle(client) ~= source then
		triggerClientEvent(client, "finishItemMove", client)
		return
	end
	
	local data = getElementData(client, "v:mods")
	local admin = false
	if not data or not data[source] or not data[source][upgrade] then
		if not exports.integration:isPlayerTrialAdmin(client) then
			triggerClientEvent(client, "finishItemMove", client)
			return
		else
			admin = true
		end
	end

	if hasSpaceForItem(client, 114, upgrade) then
		if removeVehicleUpgrade(source, upgrade) then
			if not admin then
				data[source][upgrade] = nil
				if isElement(source) then
					exports.anticheat:changeProtectedElementDataEx(source, "v:mods", data, true)
				else
					outputDebugString("Error de AntiCheat en la línea 70", 2)
				end
			end
			
			giveItem(client, 114, upgrade)
			exports.logs:dbLog(client, 6, { client, source }, "ELIMINARMEJORA ".. upgrade .. " " .. getVehicleUpgradeSlotName(upgrade) .. " | Solo por ser administrador = " .. tostring(admin))
			x_output_wrapper(source, client, 114, upgrade)
			triggerClientEvent(client, "forceElementMoveUpdate", client)
			
			exports.vehicle:saveVehicleMods(source)
		else
			outputChatBox("¿La mejora del vehículo no existe?", client, 255, 0, 0)
		end
	else
		outputChatBox("Tu inventario está lleno.", client, 255, 0, 0)
	end
	triggerClientEvent(client, "finishItemMove", client)
end
addEvent("item:vehicle:removeUpgrade", true)
addEventHandler("item:vehicle:removeUpgrade", root, moveUpgradeFromElement)

setTimer(
	function() -- limpieza
		for _, player in ipairs(getElementsByType("player")) do
			local data = getElementData(player, "v:mods")
			if data then
				local anyAtAll = false
				local changed = false
				for vehicle, mods in pairs(data) do
					local anyForVehicle = false
					
					for km, vm in pairs(mods) do
						if getRealTime().timestamp - vm < 5 * 60000 then
							-- añadido hace más de cinco minutos
							data[vehicle][km] = nil
							changed = true
						else
							anyForVehicle = true
							anyAtAll = true
						end
					end
					
					if not anyForVehicle then
						data[vehicle] = nil
						changed = true
					end
				end
				
				if not anyAtAll then
					if isElement(player) then
						exports.anticheat:changeProtectedElementDataEx(player, "v:mods", data, true)
					else
						outputDebugString("Error de AntiCheat en la línea 123", 2)
					end
				elseif changed then
					if isElement(player) then
						exports.anticheat:changeProtectedElementDataEx(player, "v:mods", data, true)
					else
						outputDebugString("Error de AntiCheat en la línea 130", 2)
					end
				end
			end
		end
	end,
	5 * 60000,
	0
)
