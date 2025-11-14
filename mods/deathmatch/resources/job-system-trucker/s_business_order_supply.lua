--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * ***********************************************************************************************************************
 ]]

profitRate = tonumber(get( getResourceName( getResourceFromName("npc") ).. '.profitRate' ))
oneSupply = tonumber(get( getResourceName( getResourceFromName("npc") ).. '.oneSupply' ))

local function SmallestID() -- finds the smallest ID in the SQL instead of auto increment
	local result1 = mysql:query_fetch_assoc("SELECT MIN(e1.orderID+1) AS nextID FROM jobs_trucker_orders AS e1 LEFT JOIN jobs_trucker_orders AS e2 ON e1.orderID +1 = e2.orderID WHERE e2.orderID IS NULL")
	if result1 then
		return result1["nextID"] ~= mysql_null() and result1["nextID"] or "1"
	end
	return false
end

local function findRootInteriorMarker(dim)
	local foundRootInterior = false
	for key, interior in pairs(getElementsByType("interior")) do
		if dim == getElementData(interior, "dbid") then
			local marker = getElementData(interior, "entrance")
			if marker.int == 0 and marker.dim == 0 then
				return marker.x, marker.y, marker.z, getElementData(interior, "name") or "Desconocido"
			else
				return false, marker.dim
			end
			break
		end
	end
end

function orderSupplies(thePlayer, commandName, money)
	money = tonumber(money) or 0
	if money % 1 ~= 0 or money <= 0 then
		outputChatBox("SINTAXIS: /" .. commandName .. " [Dinero gastado en suministros] - Realiza un pedido de suministros a RS Haul para mantener tu negocio.", thePlayer, 255, 194, 14)
		return false
	end
	local done, why = remoteOrderSupplies(thePlayer, money, string.lower(commandName) == "aordersupplies")
	outputChatBox(why, thePlayer, 255, 194, 14)
	return done
end
addCommandHandler("ordersupplies", orderSupplies, false, false)

function adminOrderSupplies(thePlayer, commandName, money)
	if exports.integration:isPlayerAdmin(thePlayer) then
		orderSupplies(thePlayer, commandName, tonumber(money) > 5000 and 5000 or money) -- Nadie debería poder pedir demasiados suministros ya que es muy caro actualmente.
	end
end
addCommandHandler("aordersupplies", adminOrderSupplies, false, false)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
local function canOrderSupplies(player, is_admin, money)
	if money % 1 ~= 0 or money <= 0 then
		return false, "Entrada de dinero inválida."
	end

	-- Obtener información
	local dim = getElementDimension(player)
	local interior = exports.pool:getElement('interior', dim)
	local status = interior and getElementData(interior, 'status')
	local faction_owned = status and status.faction
	local owner = status and status.owner
	local int_type = status and status.type

	if dim <= 0 then
		return false, "Debes estar dentro del negocio y tener un par de llaves para poder ordenar más suministros."
	end

	-- No es negocio
	if int_type ~= 1 then
		return false, "No puedes hacer un pedido de suministros para una propiedad que no es un negocio."
	end

	-- Si es propiedad de facción
	if faction_owned and faction_owned > 0 then
		local is_faction_leader = exports.factions:hasMemberPermissionTo(player, faction_owned, "manage_finance")
		local faction = exports.pool:getElement('team', faction_owned)
		if is_faction_leader or is_admin then
			if exports.bank:hasBankMoney(faction, money) then
				return true, faction
			else
				return false, "No tienes " .. currencyCharacter .. "" .. exports.global:formatMoney(money) .. " en el banco de " .. getTeamName(faction) .. "."
			end
		else
			return false, "Debes ser líder de " .. getTeamName(faction) .. " para hacer un pedido de suministros para este negocio."
		end
	end

	-- Si es propiedad del jugador
	if is_admin or owner == getElementData(player, 'dbid') or exports.global:hasItem(player, 4, dim) or exports.global:hasItem(player, 5, dim) then
		if is_admin or exports.global:hasMoney(player, money) then
			return true
		else
			return false, "No tienes " .. currencyCharacter .. "" .. exports.global:formatMoney(money) .. "."
		end
	else
		return false, "Debes ser el propietario de esta propiedad o poseer un par de llaves para poder ordenar más suministros."
	end
end

function remoteOrderSupplies(thePlayer, supplies, money, isAdmin)
	if source then thePlayer = source end

	-- Encontrar el interior más cercano en el mapa mundial.
	local safeCount = 0 -- Para prevenir el bloqueo del servidor en el peor de los casos.
	local x, y, z, name = findRootInteriorMarker(getElementDimension(thePlayer))
	while not x do
		x, y, z, name = findRootInteriorMarker(y)
		safeCount = safeCount + 1
		if safeCount >= 100 then
			break
		end
	end

	if not x then
		return false, "Tu interior no tiene entrada desde el mapa mundial. Por lo tanto, el conductor de RS Haul no podrá llegar aquí. Presiona F1 para asistencia."
	end

	local done, why = addOrder(getElementDimension(thePlayer), supplies, x, y, z, name)
	if done then
		if isAdmin then
			exports["interior-manager"]:addInteriorLogs(getElementDimension(thePlayer), "aordersupplies ~ " .. currencyCharacter .. "" .. money, thePlayer)
		else
			local gender = getElementData(thePlayer, 'gender')
			local customerName = exports.global:getPlayerName(thePlayer)
			notifyTruckers("RS Haul Operator: " .. (gender == 0 and "Sr. " or "Sra. ") .. customerName .. " ordenó suministros para " .. name .. ". Por favor, entréguelos lo antes posible.", true)
			if faction then
				if exports.bank:takeBankMoney(faction, money) then
					exports.bank:addBankTransactionLog(-getElementData(faction, 'id'), 0, money, 15, "Pedido de RS Haul para " .. name .. " (" .. customerName .. ")", "RS Haul")
				end
			end
			exports["interior-manager"]:addInteriorLogs(getElementDimension(thePlayer), "ordersupplies ~ " .. currencyCharacter .. "" .. money, thePlayer)
		end
		return true, "La mitad de tu pedido ha sido enviado a los conductores de RS Haul."
	else
		return false, why
	end
end
