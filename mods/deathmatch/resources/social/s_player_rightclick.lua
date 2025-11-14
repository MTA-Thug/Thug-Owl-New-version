mysql = exports.mysql

addEvent("addFriend", true)
addEventHandler("addFriend", root, function(player) new_addFriend(client, player) end)

local function isPlayerNearOther(player, other)
	local x, y, z = getElementPosition(player)
	local otherX, otherY, otherZ = getElementPosition(other)

	return getDistanceBetweenPoints3D(x, y, z, otherX, otherY, otherZ) < 20
end

-- REGISTRO DE ITEMS
function friskShowItems(player)
	--local items = exports['item-system']:getItems(player)
	--triggerClientEvent(source, "friskShowItems", player, items)
	triggerEvent("subscribeToInventoryChanges", source, player)
	triggerClientEvent(source, "showInventory", source, player, "frisk")
end
addEvent("friskShowItems", true)
addEventHandler("friskShowItems", root, friskShowItems)

-- RESTRICCIÓN
function restrainPlayer(player, restrainedObj)
	if not isPlayerNearOther(client, player) then
		return
	end

	local username = getPlayerName(client)
	local targetPlayerName = getPlayerName(player)
	local dbid = getElementData(player, "dbid")
	
	outputChatBox("Has sido restringido por " .. username:gsub("_", " ") .. ".", player)
	outputChatBox("Has restringido a " .. targetPlayerName:gsub("_", " ") .. ".", client)
	exports.anticheat:changeProtectedElementDataEx(player, "restrain", 1, true)
	exports.anticheat:changeProtectedElementDataEx(player, "restrainedObj", restrainedObj, true)
	exports.anticheat:changeProtectedElementDataEx(player, "restrainedBy", getElementData(client, "dbid"), true)
	mysql:query_free("UPDATE characters SET cuffed = 1, restrainedby = " .. mysql:escape_string(getElementData(client, "dbid")) .. ", restrainedobj = " .. mysql:escape_string(restrainedObj) .. " WHERE id = " .. mysql:escape_string(dbid))
	
	exports.global:takeItem(client, restrainedObj)

	if (restrainedObj == 45) then -- Si es esposas... dar la llave
		exports['item-system']:deleteAll(47, dbid)
		exports.global:giveItem(client, 47, dbid)
	end
	exports.global:removeAnimation(player)
end
addEvent("restrainPlayer", true)
addEventHandler("restrainPlayer", root, restrainPlayer)

function unrestrainPlayer(player, restrainedObj)
	if not isPlayerNearOther(client, player) then
		return
	end

	local username = getPlayerName(client)
	local targetPlayerName = getPlayerName(player)
	
	outputChatBox("Has sido liberado por " .. username:gsub("_", " ") .. ".", player)
	outputChatBox("Has removido las restricciones de " .. targetPlayerName:gsub("_", " ") .. ".", client)
	
	exports.anticheat:changeProtectedElementDataEx(player, "restrainedBy")
	exports.anticheat:changeProtectedElementDataEx(player, "restrainedObj")
	exports.anticheat:changeProtectedElementDataEx(player, "restrain", 0)
	
	local dbid = getElementData(player, "dbid")
	if (restrainedObj == 45) then -- Si es esposas... tomar la llave
		exports['item-system']:deleteAll(47, dbid)
	end
	exports.global:giveItem(client, restrainedObj, 1)
	mysql:query_free("UPDATE characters SET cuffed = 0, restrainedby = 0, restrainedobj = 0 WHERE id = " .. mysql:escape_string(dbid))
	
	exports.global:removeAnimation(player)
end
addEvent("unrestrainPlayer", true)
addEventHandler("unrestrainPlayer", root, unrestrainPlayer)

-- ANTIFAZ
function blindfoldPlayer(player)
	if not isPlayerNearOther(client, player) or not exports.global:takeItem(client, 66) then -- tomar el antifaz
		return
	end

	local username = getPlayerName(client):gsub("_", " ")
	local targetPlayerName = getPlayerName(player):gsub("_", " ")

	outputChatBox("Has sido vendado por " .. username .. ".", player)
	outputChatBox("Has vendado a " .. targetPlayerName .. ".", client)

	exports.anticheat:changeProtectedElementDataEx(player, "blindfold", 1)
	mysql:query_free("UPDATE characters SET blindfold = 1 WHERE id = " .. mysql:escape_string(getElementData(player, "dbid")))
	fadeCamera(player, false)
end
addEvent("blindfoldPlayer", true)
addEventHandler("blindfoldPlayer", root, blindfoldPlayer)

function removeBlindfoldPlayer(player)
	local username = getPlayerName(source):gsub("_", " ")
	local targetPlayerName = getPlayerName(player):gsub("_", " ")
	
	outputChatBox("Te han quitado el antifaz por " .. username .. ".", player)
	outputChatBox("Has quitado el antifaz de " .. targetPlayerName .. ".", source)
	
	exports.global:giveItem(source, 66, 1) -- dar el antifaz al removerlo
	exports.anticheat:changeProtectedElementDataEx(player, "blindfold")
	mysql:query_free("UPDATE characters SET blindfold = 0 WHERE id = " .. mysql:escape_string(getElementData(player, "dbid")))
	fadeCamera(player, true)
end
addEvent("removeBlindfold", true)
addEventHandler("removeBlindfold", root, removeBlindfoldPlayer)

-- ESTABILIZAR
function stabilizePlayer(player)
	if not isPlayerNearOther(client, player) then
		return
	end

	local found, slot, itemValue = exports.global:hasItem(client, 70)
	if found then
		if itemValue > 1 then
			exports['item-system']:updateItemValue(client, slot, itemValue - 1)
		else
			exports.global:takeItem(client, 70, itemValue)
		end
		
		local username = getPlayerName(client)
		local targetPlayerName = getPlayerName(player)
	
		outputChatBox("Has sido estabilizado por " .. username .. ".", player)
		outputChatBox("Has estabilizado a " .. targetPlayerName .. ".", client)
		triggerEvent("onPlayerStabilize", player)
	end
end
addEvent("stabilizePlayer", true)
addEventHandler("stabilizePlayer", root, stabilizePlayer)

function snatchPlayerPhone(thePlayer, targetPlayer)
	if not client then return end
	if not thePlayer or not targetPlayer then return end
	
	local usingPhone = getElementData(targetPlayer, "using:phone")
	if usingPhone then
		local px, py, pz = getElementPosition(thePlayer)
		local tx, ty, tz = getElementPosition(targetPlayer)
		if getDistanceBetweenPoints3D(px, py, pz, tx, ty, tz) > 3 then
			outputChatBox("¡Estás demasiado lejos para robar ese teléfono!", thePlayer, 255, 0, 0)
			return
		end
		
		local hasPhone, slot, itemValue, index, metadata = exports["item-system"]:hasItem(targetPlayer, 2, tonumber(usingPhone))
		
		if hasPhone then
			if exports["item-system"]:hasSpaceForItem(thePlayer, 2) then
				exports["item-system"]:takeItemFromSlot(targetPlayer, slot)
				
				outputChatBox("¡Has robado un teléfono exitosamente!", thePlayer, 0, 255, 0)
				outputChatBox("¡Tu teléfono fue robado de tu mano!", targetPlayer, 0, 255, 0)
				
				triggerClientEvent(targetPlayer, "forceClosePhone", targetPlayer, true)
				
				triggerEvent('sendAme', thePlayer, "roba el teléfono de "..exports["global"]:getPlayerName(targetPlayer)..".")
				
				exports["item-system"]:giveItem(thePlayer, 2, usingPhone, false, false, metadata)
			else
				outputChatBox("No tienes espacio para robar un teléfono.", thePlayer, 255, 0, 0)
				return
			end
		end
	end
end
addEvent("social:snatchPlayerPhone", true)
addEventHandler("social:snatchPlayerPhone", root, snatchPlayerPhone)
