--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

addEventHandler( 'onVehicleEnter', root, function( player, seat, jacked ) 
	if seat == 0 then
		local vid = getElementData( source, 'dbid' )
		exports.anticheat:setEld( source, "lastused", exports.datetime:now(), 'all' )
		dbExec( exports.mysql:getConn('mta_owl'), "UPDATE vehicles SET lastUsed=NOW() WHERE id=? ", vid )
		-- logs
		exports.vehicle_manager:addVehicleLogs( vid , "Entró y restableció el último uso porque el vehículo no tiene motor.", player )
		exports.logs:dbLog( player, 31, source , "Entró y restableció el último uso porque el vehículo no tiene motor." )
	end
end )
