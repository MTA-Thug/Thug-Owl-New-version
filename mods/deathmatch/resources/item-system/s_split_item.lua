function resetFrame(player, itemID, itemValue)
	if exports.global:takeItem(player, itemID, itemValue) and exports.global:giveItem(player, 147, 1) then
		outputChatBox("Información de textura formateada.", player, 0, 255, 0)
	end
end
addEvent("resetFrame", true)
addEventHandler("resetFrame", root, resetFrame)

function splitItem(itemID, amount)
	local player = source
	local itemID = tonumber(itemID)
	local amount = tonumber(amount)
	if itemID and amount then
		if (itemID % 1 ~= 0) or (amount % 1 ~= 0) then
			outputChatBox("El ID del ítem y la cantidad deben ser enteros, como 1, 2, 3, ...", player, 255, 0, 0, false)
			return false
		end
		if itemID > 0 and splittableItems[itemID] then
			local isPlayerHasItem, itemSlot, itemValue, noIdeaWhatItis = hasItem(player, itemID)
			if isPlayerHasItem then
				-- paquete de municiones
				if itemID == 116 then 
					local pack = exports.global:explode(':', itemValue)
					local ammo = tonumber(pack[2]) or 0
					if ammo > 0 then
						if ammo > amount then
							local itemRemaining = ammo - amount
							if takeItem(player, itemID, itemValue) and giveItem(player, itemID, exports.weapon:modifyWeaponValue(itemValue, 2, itemRemaining), false, true) then
								-- ahora necesitamos crear otro serial para él, ya que el paquete de municiones se dividirá en 2 ítems diferentes. El serial no puede ser el mismo.
								local serial = pack[3] and exports.global:retrieveWeaponDetails(pack[3])
								local gun_source = 1
								local gun_creator = getElementData(player, 'dbid')
								if serial then
									if serial[2] and tonumber(serial[2]) then
										gun_source = tonumber(serial[2])
									end
									if serial[3] and tonumber(serial[3]) then
										gun_creator = tonumber(serial[3])
									end
								end
								local new_serial = exports.global:createWeaponSerial(gun_source, gun_creator, getElementData(player, 'dbid'))
								-- actualizar itemValue y dárselo al jugador.
								local new_value = exports.weapon:modifyWeaponValue(itemValue, 3, new_serial)
								return giveItem(player, itemID, exports.weapon:modifyWeaponValue(new_value, 2, amount), false, true)
							else
								outputChatBox("Hubo un error al intentar dividir tu ítem. Por favor, reporta esto a los administradores.", player, 255, 0, 0, false)
								return false
							end
						else
							outputChatBox("La cantidad a dividir debe ser menor que lo que tienes en tu inventario.", player, 255, 0, 0, false)
						end
					end
				else
					local itemValue_ = tonumber((tostring(itemValue):match("%d+")))
					if not itemValue_ then
						outputChatBox("Tu ítem está fallado. Por favor, reporta esto a un administrador para que te den uno nuevo.", player, 255, 0, 0)
						return false
					end
					if amount > 0 then
						if amount < itemValue_ then
							local itemRemaining = itemValue_ - amount
							if takeItem(player, itemID, itemValue) and giveItem(player, itemID, amount, false, true) and giveItem(player, itemID, itemRemaining, false, true) then
								-- Todo está bien
								return true
							else
								outputChatBox("Hubo un error al intentar dividir tu ítem. Por favor, reporta esto a los administradores.", player, 255, 0, 0, false)
								return false
							end
						else
							outputChatBox("La cantidad a dividir debe ser menor que lo que tienes en tu inventario.", player, 255, 0, 0, false)
						end
					else
						outputChatBox("La cantidad debe ser mayor que cero.", player, 255, 0, 0, false)
					end
				end
			else
				outputChatBox("No tienes ese ítem en tu inventario.", player, 255, 0, 0, false)
			end
		end
	end
end
addEvent("splitItem", true)
addEventHandler("splitItem", root, splitItem)

function listSplittable(thePlayer, commandName)
	outputChatBox("Lista de nombres e IDs de ítems divisibles:", thePlayer, 255, 194, 14)
	for itemID = 1, 150 do
		local itemName = false
		itemName = getItemName(itemID)
		if itemName and splittableItems[itemID] then
			outputChatBox("ID #"..tostring(itemID).." - "..itemName..".", thePlayer, 0, 255, 0)
		end
	end
end
addCommandHandler("dividibles", listSplittable, false, false)
