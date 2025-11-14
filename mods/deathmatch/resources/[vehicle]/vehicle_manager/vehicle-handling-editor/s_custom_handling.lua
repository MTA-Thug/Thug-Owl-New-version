--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

function createUniqueVehicle(data, existed)
	if not data then
		outputDebugString("VEHICLE MANAGER / createUniqueVehicle / NO DATA RECIEVED FROM CLIENT")
		return false
	end

	data.doortype = getRealDoorType(data.doortype) or 'NULL'
	
	local vehicle = exports.pool:getElement("vehicle", tonumber(data.id))
	
	if not existed then
		dbExec( exports.mysql:getConn('mta_owl'), "REPLACE INTO vehicles_custom SET id=?, brand=?, model=?, year=?, price=?, tax=?, createdby=?, handling=(SELECT s.handling FROM vehicles_shop s WHERE s.id=?), doortype="..data.doortype..", fueltype="..data.fueltype, data.id, data.brand, data.model, data.year, data.price, data.tax, getElementData(client, "account:id"), getElementData( vehicle, 'vehicle_shop_id' ) )
		outputChatBox("[VEHICLE MANAGER] Unique vehicle created.", client, 0,255,0)
		exports.logs:dbLog(client, 6, { client }, " Created unique vehicle #"..data.id..".")
		exports.global:sendMessageToAdmins("[VEHICLE-MANAGER]: "..getElementData(client, "account:username").." Ha creado un nuevo vehículo único #"..data.id..".")
		exports.vehicle:reloadVehicle(tonumber(data.id))

		addVehicleLogs(tonumber(data.id), 'editveh: ' .. (topicLink or "DB error"), client)
		return true
	else
		dbExec( exports.mysql:getConn('mta_owl'), "UPDATE vehicles_custom SET brand=?, model=?, year=?, price=?, tax=?, updatedby=?, updatedate=NOW(), doortype="..data.doortype..", fueltype="..data.fueltype.." WHERE id=?", data.brand, data.model, data.year, data.price, data.tax, getElementData(client, "account:id"), data.id )
		outputChatBox("[VEHICLE MANAGER] Has actualizado un vehículo único #"..data.id..".", client, 0,255,0)
		exports.logs:dbLog(client, 6, { client }, " Vehículo único actualizado #"..data.id..".")
		exports.global:sendMessageToAdmins("[VEHICLE-MANAGER]: "..getElementData(client, "account:username").." Se ha actualizado el vehículo único #"..data.id..".")
		exports.vehicle:reloadVehicle(tonumber(data.id))

		addVehicleLogs(tonumber(data.id), 'editveh: ' .. (topicLink or "DB Error"), client)
		return true
	end
end
addEvent("vehlib:handling:createUniqueVehicle", true)
addEventHandler("vehlib:handling:createUniqueVehicle", root, createUniqueVehicle)

function resetUniqueVehicle(vehID)
	if not vehID or not tonumber(vehID) then
		outputDebugString("VEHICLE MANAGER / resetUniqueVehicle / NO DATA RECIEVED FROM CLIENT")
		return false
	end
	
	local mQuery1 = mysql:query_free("DELETE FROM `vehicles_custom` WHERE `id`='"..toSQL(vehID).."' ")
	if not mQuery1 then
		outputDebugString("VEHICLE MANAGER / VEHICLE LIB / resetUniqueVehicle / DATABASE ERROR")
		outputChatBox("[VEHICLE MANAGER] Remove unique vehicle #"..vehID.." failed.", client, 255,0,0)
		return false
	end
	outputChatBox("[VEHICLE MANAGER] Tu removiste un vehiculo unico #"..vehID..".", client, 0,255,0)
	exports.logs:dbLog(client, 6, { client }, " Removed unique vehicle #"..vehID..".")
	exports.global:sendMessageToAdmins("[VEHICLE-MANAGER]: "..getElementData(client, "account:username").." Se ha removido el vehículo único #"..vehID..".")
	exports.vehicle:reloadVehicle(tonumber(vehID))

	local vehicle = exports.pool:getElement("vehicle", tonumber(vehID))
	addVehicleLogs(tonumber(vehID), 'editveh reset: ' .. ( topicLink or "DB Error"), client)
	return true
end
addEvent("vehlib:handling:resetUniqueVehicle", true)
addEventHandler("vehlib:handling:resetUniqueVehicle", root, resetUniqueVehicle)

---HANDLINGS
function openUniqueHandling(vehdbid, existed)
	if exports.integration:isPlayerHeadVMT(client) or exports.integration:isPlayerLeadAdmin(client) then
		local theVehicle = getPedOccupiedVehicle(client) or false
		if not theVehicle then
			outputChatBox( "Debes estar en un vehículo.", client, 255, 194, 14)
			return false
		end
		
		local vehID = getElementData(theVehicle, "dbid") or false
		if not vehID or vehID < 0 then	
			outputChatBox("Este vehículo no puede tener propiedades personalizadas.", client, 255, 194, 14)
			return false
		end
		
		if existed then
			local row = mysql:query_fetch_assoc("SELECT `handling` FROM `vehicles_custom` WHERE `id` = '" .. mysql:escape_string(vehdbid) .. "' LIMIT 1" ) or false
			if not row then
				outputChatBox( "[VEHICLE-MANAGER] Failed to retrieve current handlings from SQL.", client, 255, 194, 14)
				outputDebugString("VEHICLE MANAGER / openUniqueHandling / DATABASE ERROR")
				return false
			end
			triggerClientEvent(client, "veh-manager:handling:edithandling", client, 1)
		else
			triggerClientEvent(client, "veh-manager:handling:edithandling", client, 1)
		end
		
		return true
	end
end
addEvent("vehlib:handling:openUniqueHandling", true)
addEventHandler("vehlib:handling:openUniqueHandling", root, openUniqueHandling)
