--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

-- Item protection
function isProtected(player, item)
	if not isElement(item) then
		if item then
			local team = getPlayerTeam(player)
			if item[4] ~= 0 and (not exports.factions:isPlayerInFaction(player, item[4])) then
				return true
			end
			return false
		end
	else
		local protected = getElementData(item, "protected")
		if not protected or exports.factions:isPlayerInFaction(player, protected) then
			return false
		end
		return true
	end
end

function canPickup(player, item)
	if isWatchingTV(player) then
		return false
	elseif isProtected(player, item) then
		return false
	else
		if isElement(item) then
			if exports['item-world']:can(player, "pickup", item) then
				return true
			else
				return false
			end
		end
	end
	return true
end

function canMove(player, item)
	if isWatchingTV(player) then
		return false
	elseif isProtected(player, item) then
		return false
	else
		if isElement(item) then
			if exports['item-world']:can(player, "move", item) then
				return true
			else
				return false
			end
		end
	end
	return true
end

function protectItem(faction, item, slot)
	--[[if getElementParent(getElementParent(source)) ~= getResourceRootElement(getResourceFromName("item-world")) then
		return
	end]]
	if getElementData(source, "itemID") then
		local itemID = getElementData(source, "itemID")
		local index = getElementData(source, "id")
	    if itemID == 169 then -- Desactivar para cerraduras de teclado / maxime
	      	return false
	    end

		if type(faction) == "number" and exports.global:isStaffOnDuty(client) then
			local protected = getElementData(source, "protected")
			local out = 0
			if protected then
				exports.anticheat:changeProtectedElementDataEx(source, "protected", false)
				outputChatBox("Desprotegido", client, 0, 255, 0)
				out = 0
			else
				exports.anticheat:changeProtectedElementDataEx(source, "protected", faction)
				outputChatBox("Protegido para " .. faction .. " - si quieres una facción diferente, usa /itemprotect [id de facción o -100]", client, 255, 0, 0)
				out = faction
			end
			result = mysql:query_free("UPDATE worlditems SET protected = " .. faction .. " WHERE id = " .. index )
		end
	else

		if type(faction) == "number" and exports.global:isStaffOnDuty(client) then
			local protected = item[4]
			if protected ~= 0 and protected ~= nil then
				updateProtection(item, 0, slot, source)
				outputChatBox("Desprotegido", client, 0, 255, 0)
				out = 0
			else
				updateProtection(item, faction, slot, source)
				outputChatBox("Protegido para " .. faction .. " - si quieres una facción diferente, usa /itemprotect [id de facción o -100]", client, 255, 0, 0)
				out = faction
			end
			result = mysql:query_free("UPDATE items SET `protected` = " .. out .. " WHERE `index` = " .. tonumber(item[3]) )
		end
	end
end
addEvent("protectItem", true)
addEventHandler("protectItem", root, protectItem)



-- This is simply to MANAGE world items. Not to create them.
local badges = getBadges()
local masks = getMasks()

function dropItemOnDead(itemID,itemValue, x, y, z, ammo, keepammo)

end
addEvent("dropItemOnDead", true)
addEventHandler("dropItemOnDead", root, dropItemOnDead)

disableCanDropPick = false
function toggleDropPick(player, cmd, state)
	if exports.integration:isPlayerScripter(player) then
		disableCanDropPick = not disableCanDropPick
		outputChatBox("Droppick is "..(disableCanDropPick and "Disabled." or "Enabled."), player)
	end
end
addCommandHandler("togpick" ,toggleDropPick)

function dropItem(itemID, x, y, z, ammo, keepammo, cancelAnim)
	if disableCanDropPick then
		outputChatBox("La caída de objetos está deshabilitada actualmente. Mientras nuestros scripters investigan el problema.", source, 255, 0, 0)
		triggerClientEvent(source, "finishItemDrop", source)
		return
	end

	if isWatchingTV(source) or isPedDead(source) or getElementData(source, "injuriedanimation") then
		triggerClientEvent( source, "finishItemDrop", source )
		return false
	end




	local interior = getElementInterior(source)
	local dimension = getElementDimension(source)

	local rz2 = getPedRotation(source)

	if not ammo then
		local itemSlot = itemID
		local itemID, itemValue, itemIndex, itemProtected, metadata = unpack( getItems( source )[ itemSlot ] )

		--ANTI ALT-ALT
		if not exports.global:isStaffOnDuty(source) then
			if ((itemID >= 31) and (itemID <= 43)) or itemBannedByAltAltChecker[itemID] then
				local hoursPlayedFrom = getElementData( source, "hoursplayed" )
				if hoursPlayedFrom < 10 then
					outputChatBox("Requieres de 10 horas de juego para tirar "..getItemName( itemID )..".", source, 255, 0, 0)
					triggerClientEvent( source, "finishItemDrop", source )
					return
				end
			end
		end

		local weaponBlock = false

		-- armors
		if itemID == 220 or itemID == 221 or itemID == 219 or itemID == 162 or itemID == 171 or itemID == 163 or itemID == 164 or itemID == 160 then
			outputChatBox("No puedes tirar este objeto.", source, 255, 0, 0)
			triggerClientEvent( source, "finishItemDrop", source )
			return
		end

if itemID == 223 then
	local v = split(itemValue, ":")
	if not v or not v[1] or not v[2] or not v[3] then
		outputChatBox("¡Rompeste este objeto! Asegúrate de que se cree correctamente la próxima vez.", source, 255, 0, 0)
		return
	end
end

if itemID == 115 or itemID == 116 then -- Armas
    local itemCheckExplode = exports.global:explode(":", itemValue)
    local serial = itemCheckExplode[itemID == 115 and 2 or 3]
    local weaponDetails = serial and exports.global:retrieveWeaponDetails(serial)
    if weaponDetails and weaponDetails[2] and tonumber(weaponDetails[2]) and tonumber(weaponDetails[2]) == 2 then -- /duty
        outputChatBox("No puedes soltar tu arma de deber, lo siento.", source, 255, 0, 0)
        weaponBlock = true
    end
end

if itemID == 60 or itemID == 137 or itemID == 138 or itemID == 175 and not exports.integration:isPlayerAdmin(source) then
    outputChatBox("Este artículo no puede ser soltado.", source, 255, 0, 0)
elseif (itemID == 81 or itemID == 103 or itemID == 223) and dimension == 0 then
    outputChatBox("Necesitas soltar este artículo en un interior.", source)
elseif (weaponBlock) then
    -- No hacer nada
elseif itemID == 139 or itemID == 262 or itemID == 263 then
    outputChatBox("Este artículo no puede ser soltado.", source, 255, 0, 0)
else
    local keypadDoorInterior = nil
    if itemID == 48 and countItems(source, 48) == 1 then
        if getCarriedWeight(source) > 10 - getItemWeight(48, 1) then
            triggerClientEvent(source, "finishItemDrop", source)
            return
        end
    elseif itemID == 134 then
        if not exports.global:takeMoney(source, itemValue) then
            outputDebugString(getPlayerName(source) .. ' (' .. getPlayerSerial(source) .. ') intentó soltar dinero que no tiene')
					while exports['item-system']:takeItem(source, 134) do
					end

					local amount = exports.global:getMoney(source)
					if amount > 0 then
						exports.global:giveItem(source, 134, amount)
					end

					triggerClientEvent( source, "finishItemDrop", source )
					return
				end
			elseif (itemID == 147) then -- Picture Frame
				local dimension = getElementDimension(source)
				if dimension > 0 or (exports.integration:isPlayerLeadAdmin(source) and exports.global:isAdminOnDuty(source)) or exports.integration:isPlayerScripter(source) then
					local split = exports.global:explode(";", itemValue)
					local url = split[1]
					local texture = split[2]
					if url and texture then
						if exports['texture-system']:newTexture(source, url, texture) then
							takeItem ( source, 147, itemValue )
						end
						triggerClientEvent( source, "finishItemDrop", source )
						return
					end
				end
			elseif itemID == 169 then --Keypad Door Lock
				local maxRange = 10
				local doorOutside = nil
				local doorInside = nil
				local validInterior = false
				local validDropper = false
				local interiorName = "Unknown"
				local isIntLocked = true
				--check if int is existed and int is owned by dropper
				for key, interior in ipairs(getElementsByType("interior")) do
					if isElement(interior) and getElementData(interior, "dbid") == tonumber(itemValue) then
						validInterior = true
						interiorName = getElementData(interior, "name")
						local status = getElementData(interior, "status")
						isIntLocked = status.locked
						if status.owner == getElementData(source, "dbid") then
							validDropper = true
							doorOutside = getElementData(interior, "entrance")
							doorInside = getElementData(interior, "exit")
							keypadDoorInterior = interior
							break
						end
					end
				end

				if not validInterior then
					exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "El interior para el que este dispositivo fue creado ya no existe. Por lo tanto, este dispositivo ya no es utilizable.")
					triggerClientEvent(source, "finishItemDrop", source)
					return false
				end

				if not validDropper then
					exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "El interior '"..interiorName.."' ya no te pertenece. Por lo tanto, este dispositivo ya no es utilizable.")
					triggerClientEvent(source, "finishItemDrop", source)
					return false
				end

				-- Verificar si el interior está bloqueado / maxime
				if isIntLocked then
					exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "El interior '"..interiorName.."' está bloqueado, desbloquéalo primero.")
					triggerClientEvent(source, "finishItemDrop", source)
					return false
				end

				-- Asegurarse de que la puerta del interior sea válida / maxime
				if not doorOutside or not doorInside then
					exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "El interior '"..interiorName.."' está defectuoso, notifica a los scripters.")
					triggerClientEvent(source, "finishItemDrop", source)
					return false
				end

				-- Verificar si el dispositivo está colocado fuera dentro del rango máximo / maxime
				if interior == doorOutside.int and dimension == doorOutside.dim then
					if getDistanceBetweenPoints3D(x, y, z, doorOutside.x, doorOutside.y, doorOutside.z) > maxRange then
						exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "Este dispositivo solo se puede instalar dentro de "..math.floor(maxRange/2).." metros desde su puerta exterior.")
						triggerClientEvent(source, "finishItemDrop", source)
						return false
					end
				-- Verificar si el dispositivo está colocado dentro dentro del rango máximo / maxime
				elseif interior == doorInside.int and dimension == tonumber(itemValue) then
					if getDistanceBetweenPoints3D(x, y, z, doorInside.x, doorInside.y, doorInside.z) > maxRange then
						exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "Este dispositivo solo se puede instalar dentro de "..math.floor(maxRange/2).." metros desde su puerta interior.")
						triggerClientEvent(source, "finishItemDrop", source)
						return false
					end
				else
					exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue), "Este dispositivo solo se puede instalar dentro de "..math.floor(maxRange/2).." metros desde su puerta.")
					triggerClientEvent(source, "finishItemDrop", source)
					return false
				end
			end

			-- Restringir items texturizados en el mundo exterior. /Exciter 2016-06-27
			if getItemTexture(itemID, itemValue, metadata) then -- Si el item tiene textura
				local dimension = getElementDimension(source)
				local exceptions = { -- Items permitidos para ser soltados en exterior incluso si tienen textura
					--[itemID] = true, -- Nombre del item
				}
				if dimension ~= 0 or exceptions[itemID] or (exports.integration:isPlayerTrialAdmin(source) and exports.global:isStaffOnDuty(source)) or exports.integration:isPlayerScripter(source) then
					-- TODO: Verificar tamaño de archivo.
					-- Todo está bien
				else
					exports.hud:sendBottomNotification(source, getItemName(itemID, itemValue, metadata), "Solo los administradores pueden soltar items texturizados en el mundo exterior. Úsalo en tu interior en su lugar.")
					triggerClientEvent(source, "finishItemDrop", source)
					return false
				end
			end

			local insert = mysql:query("INSERT INTO worlditems SET itemid='" .. itemID .. "', itemvalue='" .. mysql:escape_string( itemValue) .. "', creationdate = NOW(), x = " .. x .. ", y = " .. y .. ", z= " .. z .. ", dimension = " .. dimension .. ", interior = " .. interior .. ", rz = " .. rz2 .. ", creator=" .. getElementData(source, "dbid") .. ", metadata = " .. (metadata and ("'" .. mysql:escape_string(toJSON(metadata)) .. "'") or "NULL"))
			if insert then
				local id = mysql:insert_id()
				mysql:free_result(insert)

				-- Animation
				if (not cancelAnim) then
					exports.global:applyAnimation(source, "CARRY", "putdwn", 500, false, false, true)
				end

				if getPedOccupiedVehicle(source) then
					if getElementModel(getPedOccupiedVehicle(source)) == 490 then
					end
				else
					toggleAllControls( source, true, true, true )
				end

				-- Create Object
				local modelid = getItemModel(tonumber(itemID), itemValue, metadata)

				if (itemID==178) then
					local yup = split(itemValue, ":")
					name = ("book titled ".. yup[1].." by ".. yup[2])
				end

				if itemID == 134 then
					outputChatBox("You dropped "..currencyCharacter.."" .. exports.global:formatMoney(itemValue) .. ".", source, 255, 194, 14)
				elseif (not cancelAnim) then
					outputChatBox("You dropped a " .. getItemName( itemID, itemValue, metadata ) .. ".", source, 255, 194, 14)
				end


				local rx, ry, rz, zoffset = getItemRotInfo(itemID, itemValue)
				local obj = exports['item-world']:createItem(id, itemID, itemValue, modelid, x, y, z + zoffset - 0.05, rx, ry, rz+rz2)
				exports.pool:allocateElement(obj)

				setElementInterior(obj, interior)
				setElementDimension(obj, dimension)

				if (itemID==76) then
					moveObject(obj, 200, x, y, z + zoffset, 90, 0, 0)
				else
					moveObject(obj, 200, x, y, z + zoffset)
				end

				local objScale = getItemScale(tonumber(itemID), itemValue, metadata)
				if objScale then
					setObjectScale(obj, objScale)
				end
				local objDoubleSided = getItemDoubleSided(tonumber(itemID), itemValue)
				if objDoubleSided then
					setElementDoubleSided(obj, objDoubleSided)
				end
				local objTexture = getItemTexture(tonumber(itemID), itemValue, metadata)
				if objTexture then
					for objTexKey, objTexVal in ipairs(objTexture) do
						exports['item-texture']:addTexture(obj, objTexVal[2], objTexVal[1])
					end
				end

				exports.anticheat:changeProtectedElementDataEx(obj, "creator", getElementData(source, "dbid"), false)
				exports.anticheat:changeProtectedElementDataEx(obj, "createdTimestamp", exports.datetime:now(), false)

				local permissions = { use = 1, move = 1, pickup = 1, useData = {}, moveData = {}, pickupData = {} }
				exports.anticheat:changeProtectedElementDataEx(obj, "worlditem.permissions", permissions)

				exports.anticheat:changeProtectedElementDataEx(obj, "metadata", metadata)

				--TAKE WAY WHAT HAS DROPPED
				if itemID ~= 134 then
					takeItemFromSlot( source, itemSlot )
				end

				exports.logs:dbLog(source, 39, source, getPlayerName(source) .. " -> ~World #" .. getElementID(obj) .. " - " .. getItemName( itemID, itemValue, metadata ) .. " - " .. itemValue .. " @ ("..x..", "..y..", "..z..") in (int "..interior..", dim "..dimension..")" )
				doItemGiveawayChecks(source, itemID, itemValue)

				--misc post-spawn itemID conditionals
				if itemID == 166 then --video player
					--local dimensionPlayers = {}
					for key, value in ipairs(getElementsByType("player")) do
						if getElementDimension(value)==getElementDimension(obj) then
							--table.insert(dimensionPlayers,value)
							triggerEvent("fakevideo:loadDimension", value)
						end
					end
					--triggerClientEvent(dimensionPlayers, "fakevideo:addOne", source, 2, itemValue, nil, "clubtec_load.png")
				end

				if itemID == 169 then --Keypad Door Lock / maxime
					triggerEvent("installKeypad", source, obj, keypadDoorInterior)
				end

				-- ENVÍAME POR LO QUE SE HA DEJADO CAER
				if itemID == 134 then
					triggerEvent('sendAme', source, "dejó caer "..currencyCharacter.."" .. exports.global:formatMoney(itemValue) .. ".")
				elseif (itemID == 178) and tostring(itemValue):find(":") then
					triggerEvent('sendAme', source, "dejó caer un " .. name .. ".")
				elseif (not cancelAnim) then
					triggerEvent('sendAme', source, "dejó caer un " .. getItemName(itemID, itemValue, metadata) .. ".")
				end
			end
		end
	else
		if tonumber(getElementData(source, "duty")) > 0 then
			outputChatBox("No puedes soltar tus armas mientras estás de servicio.", source, 255, 0, 0)
		elseif tonumber(getElementData(source, "job")) == 4 and itemID == 41 then
			outputChatBox("No puedes soltar esta lata de spray.", source, 255, 0, 0)
		else


			if ammo <= 0 then
				triggerClientEvent(source, "finishItemDrop", source)
				return
			end

			outputChatBox("Has soltado un/a " .. (getWeaponNameFromID(itemID) or "Chaleco antibalas") .. ".", source, 255, 194, 14)

			-- Animación
			exports.global:applyAnimation(source, "CARRY", "putdwn", 500, false, false, true)

			if getPedOccupiedVehicle(source) then
				if getElementModel(getPedOccupiedVehicle(source)) == 490 then
				end
			else
				toggleAllControls(source, true, true, true)
			end

			if itemID == 100 then
				z = z + 0.1
				setPedArmor(source, 0)
			end

			local query = mysql:query("INSERT INTO worlditems SET itemid=" .. -itemID .. ", itemvalue=" .. ammo .. ", creationdate=NOW(), x=" .. x .. ", y=" .. y .. ", z=" .. z+0.1 .. ", dimension=" .. dimension .. ", interior=" .. interior .. ", rz = " .. rz2 .. ", creator=" .. getElementData(source, "dbid").. ", metadata = " .. (metadata and ("'" .. mysql:escape_string(toJSON(metadata)) .. "'") or "NULL"))
			if query then
				local id = mysql:insert_id()
				mysql:free_result(query)

				exports.global:takeWeapon(source, itemID)
				if keepammo then
					exports.global:giveWeapon(source, itemID, keepammo)
				end

				local modelid = 2969
				-- MODEL ID
				if (itemID==100) then
					modelid = 1242
				elseif (itemID==42) then
					modelid = 2690
				else
					modelid = weaponmodels[itemID]
				end

				local obj = exports['item-world']:createItem(id, -itemID, ammo, modelid, x, y, z - 0.4, 75, -10, rz2)
				exports.pool:allocateElement(obj)

				setElementInterior(obj, interior)
				setElementDimension(obj, dimension)

				moveObject(obj, 200, x, y, z+0.1)

				exports.anticheat:changeProtectedElementDataEx(obj, "creator", getElementData(source, "dbid"), false)

				exports.anticheat:changeProtectedElementDataEx(obj, "metadata", metadata)

				triggerEvent('sendAme', source, "tiró un/a " .. getItemName( -itemID, nil, metadata ) .. ".")

				triggerClientEvent(source, "saveGuns", source, getPlayerName(source))

				exports.logs:dbLog(source, 39, source, getPlayerName(source).. " -> ~World #" .. getElementID(obj) .. " - " .. getItemName( -itemID ) .. " - " .. ammo.." @ ("..x..", "..y..", "..z..") in (int "..interior..", dim "..dimension..")" )
			end
		end
	end

	triggerClientEvent( source, "finishItemDrop", source )
end
addEvent("dropItem", true)
addEventHandler("dropItem", root, dropItem)

function doItemGiveawayChecks(player, itemID, itemValue)
	local source = player
	local mask = masks[itemID]
	if mask and getElementData(source, mask[1]) and not hasItem(source, itemID) then
		triggerEvent('sendAme', source, mask[3] .. ".")
		exports.anticheat:changeProtectedElementDataEx(source, mask[1])
	end
	if itemID == 270 and getElementData(source, "gloves") and not hasItem(source, itemID) then
		triggerEvent('sendAme', source, "saca un par de guantes de sus manos.")
		exports.anticheat:changeProtectedElementDataEx(source, "gloves", false, true)
	end
	
	if itemID == 299 and getElementData(source, "equipped") and getElementData(source, "equipped") == "grapplinghook" and not hasItem(source, itemID) then
		exports["tm_rope"]:destroyGrapplingHook(source)
	end

	-- Ropa
	local requiredClothesValue = getElementModel(source) .. (getElementData(source, 'clothing:id') and (':' .. getElementData(source, 'clothing:id')) or '')
	if itemID == 16 and not hasItem(source, 16, tonumber(requiredClothesValue) or requiredClothesValue) then
	--if itemID == 16 and not hasItem(source, 16, getPedSkin(source)) then
		local gender = getElementData(source,"gender")
		local race = getElementData(source,"race")
		local result = mysql:query_fetch_assoc("SELECT skincolor, gender FROM characters WHERE id='" .. getElementData(source, "dbid") .. "' LIMIT 1")
		local skincolor = tonumber(result["skincolor"])
		local gender = tonumber(result["gender"])

		if (gender==0) then -- HOMBRE
			if (skincolor==0) then -- NEGRO
				setElementModel(source, 80)
			elseif (skincolor==1 or skincolor==2) then -- BLANCO
				setElementModel(source, 252)
			end
		elseif (gender==1) then -- MUJER
			if (skincolor==0) then -- NEGRO
				setElementModel(source, 139)
			elseif (skincolor==1) then -- BLANCO
				setElementModel(source, 138)
			elseif (skincolor==2) then -- ASIÁTICO
				setElementModel(source, 140)
			end
		end
		--exports.mysql:query_free( "UPDATE characters SET skin = '" .. exports.mysql:escape_string(getElementModel(source)) .. "' WHERE id = '" .. exports.mysql:escape_string(getElementData( source, "dbid" )).."'" )
		exports.anticheat:changeProtectedElementDataEx(source, 'clothing:id', nil, true)
		exports.mysql:query_free( "UPDATE characters SET skin = '" .. exports.mysql:escape_string(getElementModel(source)) .. "', clothingid = NULL WHERE id = '" .. exports.mysql:escape_string(getElementData( source, "dbid" )).."'" )
	end

	-- Insignias
	local badge = badges[itemID]
	if badge and getElementData(source, badge[1]) and not hasItem(source, itemID, removeOOC(getElementData(source, badge[1]))) then
		triggerEvent('sendAme', source, "se quita una " .. badge[2] .. ".")
		exports.anticheat:changeProtectedElementDataEx(source, badge[1])
		exports.global:updateNametagColor(source)
	end


	-- Riot Shield
	if itemID == 76 and shields[source] and not hasItem(source, 76) then
		destroyElement(shields[source])
		shields[source] = nil
	end

	-- MP3-player
	if itemID == 19 and not hasItem(source, itemID) then
		triggerClientEvent(source, "realism:mp3:off", source)
	end

	if itemID == 77 and not hasItem(source, 77, itemValue) then
		triggerEvent("cards:leave_session_if_host", source, itemValue)
	end

	if itemID == 90 then -- Helmet
		triggerEvent("artifacts:remove", source, source, "helmet")
	elseif itemID == 26 then -- Gas mask
		triggerEvent("artifacts:remove", source, source, "gasmask")
	elseif itemID == 160 then -- briefcase
		triggerEvent("artifacts:remove", source, source, "briefcase")
	elseif itemID == 48 then --backpack
		triggerEvent("artifacts:remove", source, source, "backpack")
	elseif itemID == 145 then --flashlight
		triggerClientEvent( source, 'flashlight:toggleFlashLight', source, false )
	elseif itemID == 162 then --body armour
		triggerEvent("artifacts:remove", source, source, "kevlar")
	elseif itemID == 163 then --duffle bag
		triggerEvent("artifacts:remove", source, source, "dufflebag")
	elseif itemID == 164 then --medical bag
		triggerEvent("artifacts:remove", source, source, "medicbag")
	elseif itemID == 111 then
		triggerClientEvent(source, "item:updateclient", source)
	elseif itemID == 171 then -- Biker Helmet
		triggerEvent("artifacts:remove", source, source, "bikerhelmet")
	elseif itemID == 172 then -- Full Face Helmet
		triggerEvent("artifacts:remove", source, source, "fullfacehelmet")
	elseif itemID == 240 then --christmas hat
		triggerEvent("artifacts:remove", source, source, "christmashat")
	elseif itemID == 268 then --surfboard
		triggerEvent("artifacts:remove", source, source, "surfboard")
		triggerEvent("activities:surf:unlaunchSurfboard", source, source)
	end
end

function doItemGivenChecks(player, itemID, itemValue)
	if itemID == 48 then --backpack
		triggerEvent("artifacts:add", player, player, "backpack")
	elseif itemID == 162 then --body armour
		triggerEvent("artifacts:add", player, player, "kevlar")
	elseif itemID == 163 then --duffle bag
		triggerEvent("artifacts:add", player, player, "dufflebag")
	elseif itemID == 164 then --medical bag
		triggerEvent("artifacts:add", player, player, "medicbag")
	elseif itemID == 111 then
		--setPlayerHudComponentVisible( player, 'radar', true )
	elseif itemID == 268 then --surfboard
		triggerEvent("artifacts:add", player, player, "surfboard")
	end
end

local function moveItem(item, x, y, z)
	if false then
		return outputDebugString("[ITEM] moveItem / Desactivado")
	end

	if not item or not isElement(item) or getElementType(item) ~= 'object' then
		outputChatBox("Se produjeron errores al mover este objeto. Por favor, reporta en http://bugs."..exports["global"]:getServerWebLink().."", source, 255, 0, 0)
		outputDebugString('[ITEM] El objeto no se encontró o no es un elemento válido')
		return false
	end

	if isWatchingTV(source) or isPedDead(source) or getElementData(source, "injuriedanimation") then
		return false
	end

	local itemID = getElementData(item, "itemID")

	if itemID == 169 then -- Bloqueo de puerta con teclado / maxime
		return false
	end

	-- Anti Alt-Alt / MAXIME
	if not exports.global:isStaffOnDuty(source) then
		if ((itemID >= 31) and (itemID <= 43)) or itemBannedByAltAltChecker[itemID] then
			outputChatBox(getItemName(itemID).." no puede ser movido de esta manera.", source, 255, 0, 0)
			return false
		end
	end

	local id = getElementData(item, "id")
	if not z then
		destroyElement(item)
		exports.mysql:query_free("DELETE FROM worlditems WHERE id = " .. exports.mysql:escape_string(id))
		return
	end

	if not canMove(source, item) then
		outputChatBox("No puedes mover este objeto. Contacta a un administrador a través de F1.", source, 255, 0, 0)
		return
	end

	-- Los frigoríficos y estantes no pueden ser movidos
	if not exports.integration:isPlayerTrialAdmin(source) and (itemID == 81 or itemID == 103) then
		return
	end

	if itemID == 138 or itemID == 143 or itemID == 261 or itemID == 269 or itemID == 85 or itemID == 61 or itemID == 140 then
		if not exports.integration:isPlayerAdmin(source) then
			outputChatBox("Solo un administrador principal puede mover este objeto.", source, 255, 0, 0)
			return
		end
	end

	if itemID == 139 and not exports.integration:isPlayerTrialAdmin(source) then
		outputChatBox("Solo un superadministrador puede mover este objeto.", source, 255, 0, 0)
		return
	end

	-- Verificar si nadie está parado sobre el objeto (debería cancelarse en el lado del cliente), pero por si acaso
	local oldx, oldy, oldz = getElementPosition(item)
	for key, value in ipairs(getElementsByType("player")) do
		if getPedContactElement(value) == item then
			return
		end
		if getDistanceBetweenPoints3D(oldx, oldy, oldz, getElementPosition(value)) < 1 then
			outputChatBox("Alguien está tratando de mover el elemento sobre el que estás parado (o muy cerca de ti). ¡Muévete!", value, 255, 0, 0)
			return
		end
	end



	local result = mysql:query_free("UPDATE worlditems SET x = " .. x .. ", y = " .. y .. ", z = " .. z .. " WHERE id = " .. getElementData( item, "id" ) )
	if result then
		if itemID > 0 then
			local rx, ry, rz, zoffset = getItemRotInfo(itemID)
			z = z + zoffset
		elseif itemID == 100 then
			z = z + 0.1
		end

		local playerX, playerY, playerZ = getElementPosition(source)
		local playerVehicle = getElementPosition(source)

		setElementPosition(item, x, y, z)

		-- reset the player position if he was on foot (#673, #725)
		if not playerVehicle then
			setElementPosition(source, playerX, playerY, playerZ)
		end
	end
end
addEvent("moveItem", true)
addEventHandler("moveItem", root, moveItem)

addEvent('item:move:save', true)
addEventHandler('item:move:save', root,
	function(x, y, z, rx, ry, rz)
		local reset = function()
			setElementPosition(source, getElementPosition(source))
			setElementRotation(source, getElementRotation(source))
		end

		-- Obtener dimensión e interior del objeto
		local dimension = getElementDimension(source)
		local interior = getElementInterior(source)
		--old method: if (exports.global:isStaffOnDuty(client) or exports.integration:isPlayerTrialAdmin(client) or exports.integration:isPlayerScripter(client)) or (getElementDimension(client) ~= 0 and hasItem(client, 4, getElementDimension(client)) or hasItem(client, 5, getElementDimension(client))) then
		if (dimension < 20000 and interior > 0 and hasItem(client, 4, dimension)) or (dimension < 20000 and interior > 0 and hasItem(client, 5, dimension)) or (dimension > 20000 and interior > 0 and hasItem(client, 3, dimension-20000)) or (exports.integration:isPlayerTrialAdmin(client) and exports.global:isAdminOnDuty(client)) or (exports.integration:isPlayerScripter(client) and exports.global:isStaffOnDuty(client)) or (dimension == 0) or (interior == 0) then
				if not canMove(client, source) then
				outputChatBox("No puedes mover este objeto. Contacta a un administrador a través de F1.", client, 255, 0, 0)
				reset()
				return
			end

			local itemID = getElementData(source, "itemID")
			if itemID == 138 and not exports.integration:isPlayerAdmin(client) then
				outputChatBox("Solo un administrador jefe o superior puede mover este objeto.", client, 255, 0, 0)
				reset()
				return
			end

			if itemID == 139 and not exports.integration:isPlayerTrialAdmin(client) then
				outputChatBox("Solo un superadministrador puede mover este objeto.", client, 255, 0, 0)
				reset()
				return
			end


			if mysql:query_free("UPDATE worlditems SET x = " .. x .. ", y = " .. y .. ", z = " .. z .. ", rx = " .. rx .. ", ry = " .. ry .. ", rz = " .. rz .. ", useExactValues = 1 WHERE id = " .. getElementData( source, "id" ) ) then
			setElementPosition(source, x, y, z)
				setElementData(source, "useExactValues", true)
				setElementRotation(source, rx, ry, rz)

				outputChatBox('Posición del objeto guardada para el objeto #' .. getElementData(source, 'id') .. '.', client, 0, 255, 0)
			end
		else
			reset()
		end
	end)

local function rotateItem(item, rz)
	if not exports.integration:isPlayerTrialAdmin(source) then
		return
	end

	local id = getElementData(item, "id")
	if not rz then
		destroyElement(item)
		exports.mysql:query_free("DELETE FROM worlditems WHERE id = " .. exports.mysql:escape_string(id))
		return
	end

	local rx, ry, rzx = getElementRotation(item)
	rz = rz + rzx
	local result = mysql:query_free("UPDATE worlditems SET rz = " .. rz .. " WHERE id = " .. exports.mysql:escape_string(id))
	if result then
		setElementRotation(item, rx, ry, rz)
	end
end
addEvent("rotateItem", true)
addEventHandler("rotateItem", root, rotateItem)

function pickupItem(object, leftammo)
	if disableCanDropPick then
		outputChatBox("Recoger objetos está deshabilitado actualmente. Nuestros programadores están investigando el problema.", source, 255, 0, 0)
		return outputDebugString("[ITEM] pickupItem / deshabilitado ")
	end

	if not isElement(object) then
		return outputDebugString("[ITEM] pickupItem / el objeto no es válido.")
	end

	local x, y, z = getElementPosition(source)
	local ox, oy, oz = getElementPosition(object)

	if not (getDistanceBetweenPoints3D(x, y, z, ox, oy, oz) < 10) then
		outputDebugString("La distancia entre el jugador y el objeto a recoger es demasiado grande.")
		return false
	end

	if getElementData(object, "transfering") then
		return outputDebugString("[ITEM] pickupItem / cancelado / el objeto está siendo transferido.")
	end

	exports.anticheat:setEld(object, "transfering", true, 'all')

	-- Animación

	local id = tonumber(getElementData(object, "id"))
	if not id then
		outputChatBox("Error: No se encontró ID del objeto. Notifica a un scripter. (s_world_items)", source, 255, 0, 0)
		destroyElement(object)
		return
	end

	local itemID = getElementData(object, "itemID")
	if not canPickup(source, object) then
		outputChatBox("No puedes recoger este objeto. Contacta a un administrador a través de F1.", source, 255, 0, 0)
		exports.anticheat:setEld(object, "transfering", nil, 'all')
		return
	end
	local itemValue = getElementData(object, "itemValue") or 1
	local metadata = getElementData(object, "metadata") or nil
	-- Anti Alt-Alt
	if ((itemID >= 31) and itemID <= 43) or itemBannedByAltAltChecker[itemID] then
		local hoursPlayedTo = getElementData(source, "hoursplayed")
		if hoursPlayedTo and hoursPlayedTo < 10 and not exports.global:isStaffOnDuty(source) then
			outputChatBox("Necesitas tener 10 horas de juego para recoger un(a) "..getItemName(itemID)..".", source, 255, 0, 0)
			exports.anticheat:setEld(object, "transfering", nil, 'all')
			return false
		end

		local creator = getElementData(object, "creator") or 0
		local picker = getElementData(source, "dbid")
		if creator ~= picker then
			local accountCreator = exports.cache:getAccountFromCharacterId(creator)
			if tonumber(accountCreator.id) == getElementData(source, "account:id") then
				outputChatBox("¡Transferir activos entre personajes de la misma cuenta o entre múltiples cuentas propiedad de un jugador está estrictamente prohibido!", source, 255, 0, 0)
				exports.global:sendMessageToAdmins("[ANTI-ALT->ALT]: Detectado intento ilegal de transferencia de activos en la cuenta '"..getElementData(source, "account:username").."'.")
				exports.global:sendMessageToAdmins("[ANTI-ALT->ALT]: El sospechoso está intentando transferir un(a) "..getItemName(itemID).." entre alternativas.")
				exports.logs:dbLog(source, 5, {object}, "INTENTÓ ALT-ALT " .. getItemName(itemID) .. " entre alternativas.")
				exports.anticheat:setEld(object, "transfering", nil, 'all')
				return false
			end
		end
	end

	if itemID == 115 or itemID == 116 then

		-- now check if it's duty weapon or bought from ammunation and if player is authorized
		local can, why = exports.weapon:canRetrieve(source, itemID, itemValue)
		if not can then
			outputChatBox(why, source, 255,0,0)
			if getElementData(object, 'transfering') then
				exports.anticheat:setEld(object, "transfering", false, 'all')
			end
			return false
		end
	end

	if itemID == 138 then
		if not exports.integration:isPlayerAdmin(source) then
			outputChatBox("Only a full admin can pickup this item.", source, 255, 0, 0)
			exports.anticheat:setEld(object, "transfering", nil, 'all')
			return false
		end
	end

	if itemID == 139 and not exports.integration:isPlayerTrialAdmin(source) then
		outputChatBox("Only admin can pickup this item.", source, 255, 0, 0)
		exports.anticheat:setEld(object, "transfering", nil, 'all')
		return false
	end

	if itemID == 223 or itemID == 103 then
		SpecialclearItems(object)
	end

	exports.global:applyAnimation(source, "CARRY", "liftup", 600, false, true, true)
	if itemID > 0 then
		mysql:query_free("DELETE FROM worlditems WHERE id='" .. id .. "'")
		while #getItems(object) > 0 do -- This one is suspicious / maxime
			moveItem2(object, source, 1)
			outputDebugString("Moved something, atleast trying to")
		end
	else
		if itemID == -100 then
			mysql:query_free( "DELETE FROM worlditems WHERE id='" .. id .. "'")
			setPedArmor(source, itemValue)
		else
			if leftammo and itemValue > leftammo then
				itemValue = itemValue - leftammo
				exports.anticheat:changeProtectedElementDataEx(object, "itemValue", itemValue)
				mysql:query_free("UPDATE worlditems SET itemvalue=" .. itemValue .. " WHERE id=" .. id)
				itemValue = leftammo
			else
				mysql:query_free("DELETE FROM worlditems WHERE id='" .. id .. "'")
			end
			exports.global:giveWeapon(source, -itemID, itemValue, true)
		end
	end

	
	exports.logs:dbLog(source, 39, {object}, "~World #" ..getElementID(object) .. " @ ("..ox..", "..oy..", "..oz..") in (int "..getElementInterior( object )..", dim "..getElementDimension( object )..") ->" .. getPlayerName(source) .. " - " ..getItemName(itemID).. " - " ..itemValue)
	destroyElement(object)

	if itemID == 134 then -- money
		exports.global:giveMoney(source, itemValue)
		outputChatBox("Recogiste "..currencyCharacter.."" .. exports.global:formatMoney(itemValue) .. ".", source, 255, 194, 14)
		triggerEvent('sendAme', source, "se inclina y recoge "..currencyCharacter.."" .. exports.global:formatMoney(itemValue) .. ".")
	elseif itemID == 178 then
		local yup = split(itemValue, ":")
		giveItem(source, itemID, itemValue)
		triggerEvent('sendAme', source, "se inclina y recoge " .. getItemDescription( itemID, itemValue ) .. ".")
	else
		giveItem(source, itemID, itemValue, nil, nil, metadata)
		outputChatBox("Recogiste " .. getItemName( itemID, itemValue, metadata ) .. ".", source, 255, 194, 14)
		triggerEvent('sendAme', source, "se inclina y recoge " .. getItemName( itemID, itemValue, metadata ) .. ".")
	end
	doItemGivenChecks(source, itemID, itemValue)
	triggerClientEvent(source, "item:updateclient", source)

end
addEvent("pickupItem", true)
addEventHandler("pickupItem", root, pickupItem)

function removeItemTransferingState()
	for i, object in pairs(exports.pool:getPoolElementsByType("object")) do
		exports.anticheat:setEld(object, "transfering", nil, 'all')
	end
end
addEventHandler("onResourceStop", resourceRoot, removeItemTransferingState)
