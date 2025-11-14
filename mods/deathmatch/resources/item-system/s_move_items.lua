local function canAccessElement( player, element )
	if isPedDead ( player ) then
		return false
	end

	if getElementDimension( player ) ~= getElementDimension( element ) then
		return getElementType(element) == 'interior' and getElementID(element) == getElementDimension(player)
	end

	if getElementType( element ) == "vehicle" then
		if not isVehicleLocked( element ) then
			return true
		else
			local veh = getPedOccupiedVehicle( player )
			local inVehicle = getElementData( player, "realinvehicle" )

			if veh == element and inVehicle == 1 then
				return true
			elseif veh == element and inVehicle == 0 then
				outputDebugString( "canAcccessElement failed (hack?): " .. getPlayerName( player ) .. " on Vehicle " .. getElementData( element, "dbid" ) )
				return false
			else
				outputDebugString( "canAcccessElement failed (locked): " .. getPlayerName( player ) .. " on Vehicle " .. getElementData( element, "dbid" ) )
				return false
			end
		end
	else
		return true
	end
end

--

local function openInventory( element, ax, ay )
	if canAccessElement( source, element ) then
		triggerEvent( "subscribeToInventoryChanges", source, element )
		triggerClientEvent( source, "openElementInventory", element, ax, ay )
	end
end

addEvent( "openFreakinInventory", true )
addEventHandler( "openFreakinInventory", root, openInventory )

--

local function closeInventory( element )
	triggerEvent( "unsubscribeFromInventoryChanges", source, element )
end

addEvent( "closeFreakinInventory", true )
addEventHandler( "closeFreakinInventory", root, closeInventory )

--

local function output(from, to, itemID, itemValue, evenIfSamePlayer, metadata)
	if from == to and not evenIfSamePlayer then
		return false
	end

	-- De jugador a jugador
	if getElementType(from) == "player" and getElementType(to) == "player" then
		exports.global:sendLocalMeAction(from, "da " .. getPlayerName(to):gsub("_", " ") .. " un/a " .. getItemName(itemID, itemValue, metadata) .. ".")
	-- De jugador a objeto
	elseif getElementType(from) == "player" then
		local name = getName(to)
		if itemID == 134 then
			triggerEvent('sendAme', from, "coloca "..currencyCharacter.." " .. exports.global:formatMoney(itemValue) .. " dentro de " .. name .. ".")
		elseif itemID == 150 then -- Tarjeta de cajero automático / MAXIME
			triggerEvent('sendAme', from, "coloca una tarjeta de cajero automático en " .. name .. ".")
		else
			triggerEvent('sendAme', from, "coloca un/a " .. getItemName(itemID, itemValue, metadata) .. " dentro de " .. name .. ".")
		end
	-- De objeto a jugador
	elseif getElementType(to) == "player" then
		local name = getName(from)
		if itemID == 134 then
			triggerEvent('sendAme', to, "toma "..currencyCharacter.." " .. exports.global:formatMoney(itemValue) .. " de " .. name .. ".")
		elseif itemID == 150 then -- Tarjeta de cajero automático / MAXIME
			triggerEvent('sendAme', to, "toma un/a tarjeta de cajero automático de " .. name .. ".")
		else
			triggerEvent('sendAme', to, "toma un/a " .. getItemName(itemID, itemValue, metadata) .. " de " .. name .. ".")
		end
	end

	return true
end

function x_output_wrapper( ... ) return output( ... ) end

--



local function moveToElement(element, slot, ammo, event)
	if not canAccessElement(source, element) then
		outputChatBox("No puedes acceder a este inventario en este momento.", source, 255, 0, 0)
		triggerClientEvent(source, event or "finishItemMove", source)
		return
	end

	local name = getName(element)

	if not ammo then
		local item = getItems(source)[slot]
		if item then
			-- ANTI ALT-ALT PARA OBJETOS QUE NO SON MUNICIÓN, REVISA ESTA FUNCIÓN PARA EL ÍTEM DE MUNICIÓN ABAJO Y PARA EL ÍTEM DEL MUNDO REVISA s_world_items.lua / MAXIME
			-- 31 -> 43  = DROGAS
			if ((item[1] >= 31 and item[1] <= 43) or itemBannedByAltAltChecker[item[1]]) and not (getElementModel(element) == 2942 and item[1] == 150) then
				local hoursPlayedFrom = getElementData(source, "hoursplayed")
				local hoursPlayedTo = 99
				if isElement(element) and getElementType(element) == "player" then
					hoursPlayedTo = getElementData(element, "hoursplayed")
				end

				if not exports.global:isStaffOnDuty(source) and not exports.global:isStaffOnDuty(element) then
					if hoursPlayedFrom < 2 then
						outputChatBox("Necesitas 2 horas de juego para mover un(a) "..getItemName(item[1]).." a un(a) "..name..".", source, 255, 0, 0)
						triggerClientEvent(source, event or "finishItemMove", source)
						return false
					end

					if hoursPlayedTo < 2 then
						outputChatBox(string.gsub(getPlayerName(element), "_", " ").." necesita 2 horas de juego para recibir un(a) "..getItemName(item[1]).." de tu parte.", source, 255, 0, 0)
						outputChatBox("Necesitas 2 horas de juego para recibir un(a) "..getItemName(item[1]).." de "..string.gsub(getPlayerName(source), "_", " ")..".", element, 255, 0, 0)
						triggerClientEvent(source, event or "finishItemMove", source)
						return false
					end
				end
				--outputDebugString(hoursPlayedFrom.." "..hoursPlayedTo)
			end
			
			-- Intento de poner un ítem EN el vehículo de sus personajes alternos (no hay mucha necesidad de advertir, siempre y cuando se evite)
			if getElementType(element) == "vehicle" and getElementData(element, "faction") < 0 then 
				local accountID = exports.cache:getAccountFromCharacterId(getElementData(source, "account:character:id"))
				local vehicleAccountID = exports.cache:getAccountFromCharacterId(getElementData(element, "owner"))
				if vehicleAccountID and accountID.id == vehicleAccountID.id and getElementData(source, "account:character:id") ~= getElementData(element, "owner") then
					--exports.global:sendWrnToStaff(getPlayerName(source):gsub("_", " ") .. " (" .. getElementData(source, "account:username") .. ") ha intentado colocar un(a) " .. getItemName(item[1]) .. " en el vehículo de sus personajes alternos (#" .. getElementData(element, "dbid") .. ").", "ALT>ALT")
					outputChatBox("¡No puedes poner ítems en el vehículo de tus personajes alternos!", source, 255, 0, 0)
					triggerClientEvent(source, event or "finishItemMove", source)
					return false
				end
			end
		
			if (getElementType(element) == "ped") and getElementData(element,"shopkeeper") then
				--[[if item[1] == 121 and not getElementData(element,"customshop") then-- supplies box
					triggerEvent("shop:handleSupplies", source, element, slot, event)
					return true
				end]] -- Eliminado por MAXIME
				if getElementData(element,"customshop") then
					if item[1] == 134 then -- dinero
						triggerClientEvent(source, event or "finishItemMove", source)
						return false
					end
					local restricted = {[27] = true, [29] = true, [177] = true, [76] = true, [219] = true, [221] = true, [220] = true, [126] = true, [217] = true, [162] = true, [137] = true}
					if restricted[item[1]] then
						outputChatBox('No puedes vender este ítem en la tienda.', source, 255, 100, 100)
						triggerClientEvent(source, event or "finishItemMove", source)
						return false
					end

					triggerEvent("shop:addItemToCustomShop", source, element, slot, event)
					return true
				end
				triggerClientEvent(source, event or "finishItemMove", source)
				return false
			end
			--outputDebugString(tostring(hasSpaceForItem(element, item[1], item[2]))	)
			if not (getElementModel(element) == 2942) and not hasSpaceForItem(element, item[1], item[2]) then -- Excepto para máquina de cajero automático
				outputChatBox("El inventario está lleno.", source, 255, 0, 0)
			elseif (getElementModel(element) == 2942) and getElementData(element, "robbed") then -- cajero automático roto
				exports.hud:sendBottomNotification(source,"ATM Roto", "¡El cajero automático está roto!")
			else
				if (item[1] == 115) then -- Armas
					local itemCheckExplode = exports.global:explode(":", item[2])
					-- itemCheckExplode: [1] = id de arma gta, [2] = número de serie, [3] = nombre del arma
					local weaponDetails = exports.global:retrieveWeaponDetails(itemCheckExplode[2])
					if tonumber(weaponDetails[2]) then
						local gun_source = tonumber(weaponDetails[2])
						-- arma de servicio
						if gun_source == 2  then
							outputChatBox("No puedes poner tu arma de servicio en " .. name .. ".", source, 255, 0, 0)
							triggerClientEvent(source, event or "finishItemMove", source)
							return
						-- comprada en ammunation, está bien, deja que la muevan / almacenen. Lo bloqueamos cuando otra persona lo está recogiendo.
						--[[
						elseif gun_source == 3 then
							outputChatBox("(( Esta "..itemCheckExplode[3].." fue comprada ))", source, 255, 0, 0)
							triggerClientEvent(source, event or "finishItemMove", source)
							return
						end
						]]
						end
					end
				--[[elseif (item[1] == 179 and getElementType(element) == "vehicle") then -- textura de vehículo
					outputDebugString("textura de vehículo")
					local vehID = getElementData(element, "dbid")
					local veh = element
					if(exports.global:isStaffOnDuty(source) or exports.integration:isPlayerScripter(source) or exports.global:hasItem(source, 3, tonumber(vehID)) or (getElementData(veh, "faction") > 0 and exports.factions:isPlayerInFaction(source, getElementData(veh, "faction"))) ) then
						outputDebugString("acceso concedido")
						local itemExploded = exports.global:explode(";", item[2])
						local url = itemExploded[1]
						local texName = itemExploded[2]
						if url and texName then
							local res = exports["item-texture"]:addVehicleTexture(source, veh, texName, url)
							if res then
								takeItemFromSlot(source, slot)
								outputDebugString("éxito")
								outputChatBox("éxito", source)
							else
								outputDebugString("item-system/s_move_items: Error al agregar textura de vehículo")
							end
							triggerClientEvent(source, event or "finishItemMove", source)
							return
						end
					end
				--]]
				end

				if (item[1] == 137 or item[1] == 162 or item[1] == 219 or item[1] == 220 or item[1] == 221 or item[1] == 262 or item[1] == 263) then -- Cámara serpiente y armaduras
					outputChatBox("No puedes mover este ítem.", source, 255, 0, 0)
					triggerClientEvent(source, event or "finishItemMove", source)
					return
				elseif item[1] == 138 then
					if not exports.integration:isPlayerTrialAdmin(source) and getElementType(element) == "vehicle" then
						outputChatBox("Solo un administrador puede instalar este ítem.", source, 255, 0, 0)
						triggerClientEvent(source, event or "finishItemMove", source)
						return
					end
				elseif item[1] == 139 then
					if not exports.integration:isPlayerTrialAdmin(source) then
						outputChatBox("Se requiere un administrador en prueba para mover este ítem.", source, 255, 0, 0)
						triggerClientEvent(source, event or "finishItemMove", source)
						return
					end
				end

				if (item[1] == 134) then -- Dinero
					if not exports.global:isStaffOnDuty(source) and not exports.global:isStaffOnDuty(element) then
						local hoursPlayedFrom = getElementData(source, "hoursplayed") or 99
						local hoursPlayedTo = getElementData(element, "hoursplayed") or 99
						if (getElementType(element) == "player") and (getElementType(source) == "player") then
							if hoursPlayedFrom < 2 or hoursPlayedTo < 2 then
								outputChatBox("Necesitas 2 horas de juego para dar dinero a otro jugador.", source, 255, 0, 0)
								outputChatBox(exports.global:getPlayerName(source).." necesita 2 horas de juego para darte dinero.", element, 255, 0, 0)
								triggerClientEvent(source, event or "finishItemMove", source)

								outputChatBox("Necesitas 2 horas de juego para recibir dinero de otro jugador.", element, 255, 0, 0)
								outputChatBox(exports.global:getPlayerName(element).." necesita 2 horas de juego para recibir dinero de ti.", source, 255, 0, 0)
								triggerClientEvent(source, event or "finishItemMove", source)
								return false
							end
						elseif (getElementType(element) == "vehicle") and (getElementType(source) == "player") then
							if hoursPlayedFrom < 10 then
								outputChatBox("Necesitas 10 horas de juego para almacenar dinero en un vehículo.", source, 255, 0, 0)
								triggerClientEvent(source, event or "finishItemMove", source)
								return false
							end
						elseif (getElementType(element) == "object") and (getElementType(source) == "player") then
							if hoursPlayedFrom < 10 then
								outputChatBox("Necesitas 10 horas de juego para almacenar dinero en eso.", source, 255, 0, 0)
								triggerClientEvent(source, event or "finishItemMove", source)
								return false
							end
						end
					end

					if exports.global:takeMoney(source, tonumber(item[2])) then
						if getElementType(element) == "player" then
							if exports.global:giveMoney(element, tonumber(item[2])) then
								triggerEvent('sendAme', source, "le da "..currencyCharacter.."" .. exports.global:formatMoney(item[2]) .. " a ".. exports.global:getPlayerName(element) .."." )
							end
						else
							if exports.global:giveItem(element, 134, tonumber(item[2])) then
								triggerEvent('sendAme', source, "coloca "..currencyCharacter.."" .. exports.global:formatMoney(item[2]) .. " dentro de "..  name .."." )
							end
						end
					end
				else -- no es dinero
					if getElementType( element ) == "object" then
						local elementModel = getElementModel(element)
						local elementItemID = getElementData(element, "itemID")
						if elementItemID then
							if elementItemID == 166 then --reproductor de video
								if item[1] ~= 165 then --si el ítem que se está moviendo al reproductor de video no es un disco válido
									exports.hud:sendBottomNotification(source, "Reproductor de Video", "Este no es un disco válido.")
									triggerClientEvent( source, event or "finishItemMove", source )
									return
								end
							end
						end
						if ( getElementDimension( element ) < 19000 and ( item[1] == 4 or item[1] == 5 ) and getElementDimension( element ) == item[2] ) or ( getElementDimension( element ) >= 20000 and item[1] == 3 and getElementDimension( element ) - 20000 == item[2] ) then -- llaves para esa caja fuerte también
							if countItems( source, item[1], item[2] ) < 2 then
								outputChatBox("No puedes colocar tu única llave de esa caja fuerte en la caja fuerte.", source, 255, 0, 0)
								triggerClientEvent( source, event or "finishItemMove", source )
								return
							end
						end
					end

					local success, reason = moveItem( source, element, slot )
					if not success then
						if not elementItemID then elementItemID = getElementData(element, "itemID") end
						local fakeReturned = false
						if elementItemID then
							if elementItemID == 166 then --sistema de video
								exports.hud:sendBottomNotification(source, "Reproductor de Video", "Ya hay un disco adentro. Saca el disco viejo primero.")
								fakeReturned = true
							end
						end
						if not fakeReturned then --solo verifica por IDs de modelo si no encontramos una coincidencia en itemID
							if getElementModel(element) == 2942 then
								exports.hud:sendBottomNotification(source, "Máquina de ATM", "Hay otro ATM atascado dentro de la ranura de la máquina ATM. Haz clic derecho para interactuar.")
							end
						end
						outputDebugString( "Falló el movimiento del ítem: " .. tostring( reason ))
					else
						if getElementModel(element) == 2942 then
							exports.bank:playAtmInsert(element)
						elseif item[1] == 165 then --disco de video
							if exports.clubtec:isVideoPlayer(element) then
								--triggerEvent("sendAme",  source, "expulsa un disco del reproductor de video." )
								for key, value in ipairs(getElementsByType("player")) do
									if getElementDimension(value)==getElementDimension(element) then
										triggerEvent("fakevideo:loadDimension", value)
									end
								end
							end
						end
						--exports.logs:dbLog(source, 39, source, getPlayerName( source ) .. "->" .. name .. " #" .. getElementID(element) .. " - " .. getItemName( item[1] ) .. " - " .. item[2] )
						doItemGiveawayChecks( source, item[1] )
						output(source, element, item[1], item[2], nil, item[5])
					end
				end
				exports.logs:dbLog(source, 39, source, getPlayerName( source ) .. "->" .. name .. " #" .. getElementID(element) .. " - ID del ítem: " .. item[1] .. " - " .. getItemName(item[1], item[2], item[5]) .. " @ "..getCoordinates( element ))
			end
		end
	else -- SI ES MUNICIÓN
		if not ( ( slot == -100 and hasSpaceForItem( element, slot ) ) or ( slot > 0 and hasSpaceForItem( element, -slot ) ) ) then
			outputChatBox( "El inventario está lleno.", source, 255, 0, 0 )
		else
			if tonumber(getElementData(source, "duty")) > 0 then
				outputChatBox("No puedes poner tus armas en un " .. name .. " mientras estás de servicio.", source, 255, 0, 0)
			elseif tonumber(getElementData(source, "job")) == 4 and slot == 41 then
				outputChatBox("No puedes colocar esta lata de spray en un " .. name .. ".", source, 255, 0, 0)
			else
				if slot == -100 then
					local ammo = math.ceil( getPedArmor( source ) )
					if ammo > 0 then
						setPedArmor( source, 0 )
						giveItem( element, slot, ammo )
						exports.logs:dbLog(source, 39, source, getPlayerName(source) .. " movió " .. getItemName(slot) " - " .. ammo .. " #" .. getElementID(element) )
						output(source, element, -100)
					end
				else
					local getCurrentMaxAmmo = exports.global:getWeaponCount(source, slot)
					if ammo > getCurrentMaxAmmo then
						exports.global:sendMessageToAdmins("[items\moveToElement] Posible duplicación de arma de '"..getPlayerName(source).."' // " .. getItemName( -slot ) )
						exports.logs:dbLog(source, 39, source, getPlayerName(source) .. " movió " .. getItemName(-slot) " -  #" .. getElementID(element) .. " - BLOQUEADO POR POSIBLE DUPLICACIÓN" )
						triggerClientEvent( source, event or "finishItemMove", source )
						return
					end
					exports.global:takeWeapon( source, slot )
					if ammo > 0 then
						giveItem( element, -slot, ammo )
						exports.logs:dbLog(source, 39, source, getPlayerName(source) .. " movió " .. getItemName(-slot) " - " .. ammo .. " #" .. getElementID(element) )
						output(source, element, -slot)
					end
				end
			end
		end
	end
	--outputDebugString("moveToElement")
	triggerClientEvent( source, event or "finishItemMove", source )
end


addEvent( "moveToElement", true )
addEventHandler( "moveToElement", root, moveToElement )

--

local function moveWorldItemToElement( item, element )
	if false then
		return outputDebugString("[ITEM] moveWorldItemToElement / Desactivado ")
	end

	if not isElement( item ) or not isElement( element ) or not canAccessElement( source, element ) then
		return
	end

	local id = tonumber(getElementData( item, "id" ))
	if not id then
		outputChatBox("Error: No hay ID de ítem del mundo. Notifica a un scripter. (s_move_items)", source, 255, 0, 0)
		destroyElement(element)
		return
	end
	local itemID = getElementData( item, "itemID" )
	local itemValue = getElementData( item, "itemValue" ) or 1
	local metadata = getElementData( item, "metadata" )
	local name = getName(element)

	-- ANTI ALT-ALT  MAXIME
	--31 -> 43  = DROGAS
	if ((itemID >= 31) and (itemID <= 43)) or itemBannedByAltAltChecker[itemID] or itemID == 223 then
		outputChatBox(getItemName(itemID).." solo puede moverse directamente desde tu inventario a este "..name..".", source, 255, 0, 0)
		return false
	end


	if (getElementType(element) == "ped") and getElementData(element,"shopkeeper") then
		return false
	end

	if not canPickup(source, item) then
		outputChatBox("No puedes mover este ítem. Contacta a un admin a través de F1.", source, 255, 0, 0)
		return
	end

	if itemID == 138 then
		if not exports.integration:isPlayerTrialAdmin(source) and getElementType(element) == "Vehicle" then
			outputChatBox("Solo un admin puede instalar este ítem.", source, 255, 0, 0)
			return
		end
	end

	if itemID == 169 or itemID == 262 or itemID == 263 then
		--outputChatBox("Nay.")
		return
	end

	if giveItem( element, itemID, itemValue, false, false, metadata ) then
		--[[
		if itemID == 166 then --reproductor de video
			local videoplayerDisc = exports.clubtec:getVideoPlayerCurrentVideoDisc(item) or 2
			local videoplayerObject = nil
			local dimensionPlayers = {}
			for key, value in ipairs(getElementsByType("player")) do
				if getElementDimension(value)==getElementDimension(item) then
					table.insert(dimensionPlayers,value)
				end
			end
			triggerClientEvent(dimensionPlayers, "fakevideo:removeOne", source, videoplayerDisc, itemValue, videoplayerObject)
		end
		--]]

		output(source, element, itemID, itemValue, true, metadata)
		exports.logs:dbLog( source, 39, source, getPlayerName( source ) .. " colocó ítem #" .. id .. " (" .. itemID .. ":" .. getItemName( itemID ) .. ") - " .. itemValue .. " en " .. name .. " #" .. getElementID(element))
		mysql:query_free("DELETE FROM worlditems WHERE id='" .. id .. "'")

		while #getItems( item ) > 0 do
			moveItem( item, element, 1 )
		end
		destroyElement( item )

		if itemID == 166 then --reproductor de video
			for key, value in ipairs(getElementsByType("player")) do
				if getElementDimension(value)==getElementDimension(source) then
					triggerEvent("fakevideo:loadDimension", value)
				end
			end
		end
	else
		outputChatBox( "El inventario está lleno.", source, 255, 0, 0 )
	end
end

addEvent( "moveWorldItemToElement", true )
addEventHandler( "moveWorldItemToElement", root, moveWorldItemToElement )


--


--

local function moveWorldItemToElement( item, element )
	if false then
		return outputDebugString("[ITEM] moveWorldItemToElement / Desactivado ")
	end

	if not isElement( item ) or not isElement( element ) or not canAccessElement( source, element ) then
		return
	end

	local id = tonumber(getElementData( item, "id" ))
	if not id then
		outputChatBox("Error: No hay ID de ítem del mundo. Notifica a un scripter. (s_move_items)", source, 255, 0, 0)
		destroyElement(element)
		return
	end
	local itemID = getElementData( item, "itemID" )
	local itemValue = getElementData( item, "itemValue" ) or 1
	local metadata = getElementData( item, "metadata" )
	local name = getName(element)

	-- ANTI ALT-ALT  MAXIME
	--31 -> 43  = DROGAS
	if ((itemID >= 31) and (itemID <= 43)) or itemBannedByAltAltChecker[itemID] or itemID == 223 then
		outputChatBox(getItemName(itemID).." solo puede moverse directamente desde tu inventario a este "..name..".", source, 255, 0, 0)
		return false
	end


	if (getElementType(element) == "ped") and getElementData(element,"shopkeeper") then
		return false
	end

	if not canPickup(source, item) then
		outputChatBox("No puedes mover este ítem. Contacta a un admin a través de F1.", source, 255, 0, 0)
		return
	end

	if itemID == 138 then
		if not exports.integration:isPlayerTrialAdmin(source) and getElementType(element) == "Vehicle" then
			outputChatBox("Solo un admin puede instalar este ítem.", source, 255, 0, 0)
			return
		end
	end

	if itemID == 169 or itemID == 262 or itemID == 263 then
		--outputChatBox("Nay.")
		return
	end

	if giveItem( element, itemID, itemValue, false, false, metadata ) then
		--[[
		if itemID == 166 then --reproductor de video
			local videoplayerDisc = exports.clubtec:getVideoPlayerCurrentVideoDisc(item) or 2
			local videoplayerObject = nil
			local dimensionPlayers = {}
			for key, value in ipairs(getElementsByType("player")) do
				if getElementDimension(value)==getElementDimension(item) then
					table.insert(dimensionPlayers,value)
				end
			end
			triggerClientEvent(dimensionPlayers, "fakevideo:removeOne", source, videoplayerDisc, itemValue, videoplayerObject)
		end
		--]]

		output(source, element, itemID, itemValue, true, metadata)
		exports.logs:dbLog( source, 39, source, getPlayerName( source ) .. " colocó ítem #" .. id .. " (" .. itemID .. ":" .. getItemName( itemID ) .. ") - " .. itemValue .. " en " .. name .. " #" .. getElementID(element))
		mysql:query_free("DELETE FROM worlditems WHERE id='" .. id .. "'")

		while #getItems( item ) > 0 do
			moveItem( item, element, 1 )
		end
		destroyElement( item )

		if itemID == 166 then --reproductor de video
			for key, value in ipairs(getElementsByType("player")) do
				if getElementDimension(value)==getElementDimension(source) then
					triggerEvent("fakevideo:loadDimension", value)
				end
			end
		end
	else
		outputChatBox( "El inventario está lleno.", source, 255, 0, 0 )
	end
end

addEvent( "moveWorldItemToElement", true )
addEventHandler( "moveWorldItemToElement", root, moveWorldItemToElement )

local function moveFromElement( element, slot, ammo, index )
	if false then
		return outputDebugString("[ITEM] moveFromElement / Disabled ")
	end

	if not canAccessElement( source, element ) then
		return false
	end
	local item = getItems( element )[slot]
	if not canPickup(source, item) then
		outputChatBox("No puedes mover este item, llama a un admin.", source, 255, 0, 0)
		return
	end


	local name = getName(element)

	if item and tonumber(item[3]) == tonumber(index) then
		-- ANTI ALT-ALT FOR NON AMMO ITEMS, CHECK THIS FUNCTION FOR AMMO ITEM BELOW AND FOR WORLD ITEM CHECK s_world_items.lua
		--31 -> 43  = DRUGS
		if ( (item[1] >= 31 and item[1] <= 43) or itemBannedByAltAltChecker[item[1]]) and not (getElementModel(element) == 2942 and item[1] == 150) then
			local hoursPlayedTo = nil

			if isElement(source) and getElementType(source) == "player" then
				hoursPlayedTo = getElementData( source, "hoursplayed" )
			end

			if not exports.global:isStaffOnDuty(source) and not exports.global:isStaffOnDuty(element) then
				if hoursPlayedTo < 2 then
					if not (item[1] == 3 and getElementData(exports.pool:getElement("vehicle", item[2]), "owner") == getElementData(source, "dbid")) then -- Checks if they own the vehicle for the key
						outputChatBox("Requieres 2 horas de juego para tomar un "..getItemName( item[1] ).." de "..name..".", source, 255, 0, 0)
						triggerClientEvent( source, "forceElementMoveUpdate", source )
						triggerClientEvent( source, "finishItemMove", source )
						return false
					end
				end
			end
		end

		-- Attempted to take an item FROM their alternate characters vehicle
		if getElementType(element) == "vehicle" and getElementData(element, "faction") < 0 then 
			local accountID = exports.cache:getAccountFromCharacterId(getElementData(source, "account:character:id"))
			local vehicleAccountID = exports.cache:getAccountFromCharacterId(getElementData(element, "owner"))
			if vehicleAccountID and accountID.id == vehicleAccountID.id and getElementData(source, "account:character:id") ~= getElementData(element, "owner") then
				exports.global:sendWrnToStaff(getPlayerName(source):gsub("_", " ") .. " (" .. getElementData(source, "account:username") .. ") has attempted to take a " .. getItemName(item[1]) .. " from their alternate characters vehicle (#" .. getElementData(element, "dbid") .. ").", "ALT>ALT")
				outputChatBox(" No se te permite tomar objetos de tu vehículo de personajes alternativos!", source, 255, 0, 0)
				triggerClientEvent( source, event or "finishItemMove", source )
				return false
			end
		end
		
		-- now check if it's duty weapon or bought from ammunation and if player is authorized
		if item[1] == 115 or item[1] == 116 then
			local can, why = exports.weapon:canRetrieve(source, item[1], item[2])
			if not can then
				outputChatBox(why, source, 255,0,0)
				triggerClientEvent( source, "finishItemMove", source )
				return false
			end
		end

		if not hasSpaceForItem( source, item[1], item[2] ) then
			outputChatBox( "El inventario está lleno.", source, 255, 0, 0 )
		elseif not exports.integration:isPlayerTrialAdmin( source ) and getElementType( element ) == "vehicle" and ( item[1] == 61 or item[1] == 85  or item[1] == 117 or item[1] == 140) then
			outputChatBox( "Este item requiere que un admin lo mueva.", source, 255, 0, 0 )
		elseif not exports.integration:isPlayerAdmin(source) and (item[1] == 138) then
			outputChatBox("Este item requiere que un admin lo mueva.", source, 255, 0, 0)
		elseif not exports.integration:isPlayerTrialAdmin(source) and (item[1] == 139) then
			outputChatBox("Este item requiere que un admin lo mueva.", source, 255, 0, 0)
		elseif item[1] > 0 then
			if moveItem( element, source, slot ) then
				output( element, source, item[1], item[2], nil, item[5])
				exports.logs:dbLog(source, 39, source, name .. " #" .. getElementID(element) .. "->" .. getPlayerName( source ) .. " - " .. getItemName( item[1], item[2], item[5] ) .. " - " .. item[2])
				doItemGivenChecks(source, tonumber(item[1]))
				if getElementType(element) == "vehicle" then
					if item[1] == 3 then
						if getVehicleEngineState(element) and tonumber(item[2]) == tonumber(getElementData(element, "dbid")) then
							setVehicleEngineState(element, false)
							exports.anticheat:setEld(element, 'engine', 0)
						end
					end
				end
			end
		elseif item[1] == -100 then
			local faction = getElementData( source, "faction" )
			local armor = math.max( 0, ( ( faction[1] or ( faction[3] and ( (faction[1].rank == 4 or faction[3].rank == 4) or (faction[1].rank == 5 or faction[3].rank == 5) or (faction[1].rank == 13 or faction[3].rank == 13) ) ) ) and 100 or 50 ) - math.ceil( getPedArmor( source ) ) )

			if armor == 0 then
				outputChatBox( "No puedes usar más chaleco.", source, 255, 0, 0 )
			else
				output( element, source, item[1], nil, nil, item[5])
				takeItemFromSlot( element, slot )

				local leftover = math.max( 0, item[2] - armor )
				if leftover > 0 then
					giveItem( element, item[1], leftover )
				end

				setPedArmor( source, math.ceil( getPedArmor( source ) + math.min( item[2], armor ) ) )
				exports.logs:dbLog(source, 39, source, name .. " #" .. getElementID(element) .. "->" .. getPlayerName( source ) .. " - " .. getItemName( item[1], item[2], item[5] ) .. " - " .. ( math.min( item[2], armor ) ))
			end
			triggerClientEvent( source, "forceElementMoveUpdate", source )
		else
			takeItemFromSlot( element, slot )
			output( element, source, item[1], nil, nil, item[5])
			if ammo < item[2] then
				exports.global:giveWeapon( source, -item[1], ammo )
				giveItem( element, item[1], item[2] - ammo )
				exports.logs:dbLog(source, 39, source, name .. " #" .. getElementID(element) .. "->" .. getPlayerName( source ) .. " - " .. getItemName( item[1], item[2], item[5] ) .. " - " .. ( item[2] - ammo ))
			else
				exports.global:giveWeapon( source, -item[1], item[2] )
				exports.logs:dbLog(source, 39, {source, element}, name .. " #" .. getElementID(element) .. "->" .. getPlayerName( source ) .. " - " .. getItemName( item[1], item[2], item[5] ) .. " - " .. item[2])
			end
			triggerClientEvent( source, "forceElementMoveUpdate", source )
		end
	else
		outputDebugString( "Index mismatch: " .. tostring( item and item[3] or "nil" ) .. " " .. tostring( index ) )
	end

	--outputDebugString("moveFromElement")
	triggerClientEvent( source, "finishItemMove", source )
end
addEvent( "moveFromElement", true )
addEventHandler( "moveFromElement", root, moveFromElement )

function getName(element)
	local elementType = getElementType(element)
	if elementType == "vehicle" then
		return exports.global:getVehicleName(element)
	elseif elementType == "interior" then
		return getElementData(element, "name").." | Buzón"
	elseif elementType == "player" then
		return "player"
	elseif elementType == "object" then
		local model = getElementModel(element)
		if model == 2942 then
			return "ATM Machine"
		elseif model == 2147 then
			return "fridge"
		elseif model == 3761 then
			return "shelf"
		elseif model == 2332 then
			return "safe"
		elseif getElementParent(getElementParent(element)) == getResourceRootElement(getResourceFromName("item-world")) then
			local itemID = tonumber(getElementData(element, "itemID")) or 0
			local itemValue = getElementData(element, "itemValue")
			if itemID == 166 then --video player
				return "video player"
			else
				return getItemName(itemID, itemValue):lower()
			end
		else
			return "storage"
		end
	else
		return "storage"
	end
end

function getCoordinates( element )
	if isElement( element ) then
		local x, y, z = getElementPosition( element )
		local int = getElementInterior( element )
		local dim = getElementDimension( element )
		return "("..x..", "..y..", "..z..") in (int "..int..", dim "..dim..")"
	else
		return ""
	end
end
