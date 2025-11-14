function getNearbyItems(thePlayer, commandName)
	if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.global:isStaffOnDuty(thePlayer) or exports.global:isPlayerScripter(thePlayer) then
		local posX, posY, posZ = getElementPosition(thePlayer)
		outputChatBox("Objetos cercanos:", thePlayer, 255, 126, 0)
		local count = 0
		
		for k, theObject in ipairs(getElementsByType("object", getResourceRootElement(getResourceFromName("item-world")))) do
			local dbid = getElementData(theObject, "id")
			
			if dbid then
				local x, y, z = getElementPosition(theObject)
				local distance = getDistanceBetweenPoints3D(posX, posY, posZ, x, y, z)
				
				if distance <= 10 and getElementDimension(theObject) == getElementDimension(thePlayer) and getElementInterior(theObject) == getElementInterior(thePlayer) and getElementData(theObject, "itemID") ~= 169 then
					outputChatBox("   #" .. dbid .. (getElementData(theObject, "protected") and ("(" .. getElementData(theObject, "protected").. ")") or "") .. " por " .. ( exports['cache']:getCharacterName( getElementData(theObject, "creator"), true ) or "?" ) .. " - " .. ( getItemName( getElementData(theObject, "itemID"), getElementData(theObject, "itemValue"), getElementData(theObject, "metadata") ) or "?" ) .. "(" .. getElementData(theObject, "itemID") .. "): " .. tostring( getElementData(theObject, "itemValue") or 1 ), thePlayer, 255, 126, 0)
					count = count + 1
				end
			end
		end
		
		if (count==0) then
			outputChatBox("   Ninguno.", thePlayer, 255, 126, 0)
		end
	end
end
addCommandHandler("nearbyitems", getNearbyItems, false, false)

function delItem(thePlayer, commandName, targetID)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetID) then
			outputChatBox("SINTAXIS: " .. commandName .. " [ID]", thePlayer, 255, 194, 14)
		else
			local object = nil
			targetID = tonumber( targetID )
			
			for key, value in ipairs(getElementsByType("object", getResourceRootElement(getResourceFromName("item-world")))) do
				local dbid = getElementData(value, "id")
				if dbid and dbid == targetID then
					object = value
					break
				end
			end
			
			if object and getElementData(object, "itemID") ~= 169 then
				local id = getElementData(object, "id")
				local result = mysql:query_free("DELETE FROM worlditems WHERE id='" .. id .. "'")
						
				outputChatBox("Item #" .. id .. " eliminado.", thePlayer)
				destroyElement(object)
			else
				outputChatBox("ID de objeto inválido.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("delitem", delItem, false, false)

function delNearbyItems(thePlayer, commandName)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		local posX, posY, posZ = getElementPosition(thePlayer)
		outputChatBox("Objetos cercanos:", thePlayer, 255, 126, 0)
		local count = 0
		
		for k, theObject in ipairs(getElementsByType("object", getResourceRootElement(getResourceFromName("item-world")))) do
			local dbid = getElementData(theObject, "id")
			
			if dbid then
				local x, y, z = getElementPosition(theObject)
				local distance = getDistanceBetweenPoints3D(posX, posY, posZ, x, y, z)
				
				if distance <= 10 and getElementDimension(theObject) == getElementDimension(thePlayer) and getElementInterior(theObject) == getElementInterior(thePlayer) and getElementData(theObject, "itemID") ~= 169 then
					local id = getElementData(theObject, "id")
					mysql:query_free("DELETE FROM worlditems WHERE id='" .. id .. "'")
					destroyElement(theObject)
					count = count + 1
				end
			end
		end
		
		outputChatBox( count .. " objetos eliminados.", thePlayer, 255, 126, 0)
	end
end
addCommandHandler("delnearbyitems", delNearbyItems, false, false)

function setItemForMovement(thePlayer, commandName, targetID)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) or getElementData(thePlayer, "admin:tempmove") then
		if not (targetID) then
			outputChatBox("SINTAXIS: " .. commandName .. " [ID]", thePlayer, 255, 194, 14)
		else
			local object = nil
			targetID = tonumber( targetID )
			
			for key, value in ipairs(getElementsByType("object", getResourceRootElement(getResourceFromName("item-world")))) do
				local dbid = getElementData(value, "id")
				if dbid and dbid == targetID then
					object = value
					break
				end
			end
			
			if object and getElementData(object, "itemID") ~= 169 then
				triggerClientEvent(thePlayer, 'item:move', root, object)
			else
				outputChatBox("ID de objeto inválido.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("moveitem", setItemForMovement, false, false)

function delAllItemInstances(thePlayer,commandName, itemID, itemValue )
	if exports.integration:isPlayerLeadAdmin( thePlayer ) then
		if not tonumber(itemID) or tonumber(itemID)%1 ~=0 then
			outputChatBox( "SINTAXIS: /" .. commandName .. " [ID del Objeto] [Valor del Objeto]", thePlayer, 255, 194, 14 )
			outputChatBox( "Elimina todas las instancias del objeto en todo el juego.", thePlayer, 150, 150, 50 )
		else
			local deleted = deleteAll( itemID, itemValue )
			if deleted and deleted > 0 then
				exports.global:sendMessageToAdmins("[OBJETO] "..exports.global:getPlayerFullIdentity( thePlayer ).." ha eliminado "..exports.global:formatMoney( deleted ).." instancias del objeto (ID del Objeto #"..itemID..( itemValue and ( ", Valor del Objeto: "..itemValue ) or "" )..") en todo el juego.")
			end
		end
	end
end
addCommandHandler("delallitems", delAllItemInstances, false, false)

function deleteAllItemsFromAnInterior(thePlayer, commandName, intID , dayOld, restartRes)
	if exports.integration:isPlayerTrialAdmin( thePlayer ) then
		if not tonumber(intID) or tonumber(intID) < 0 or tonumber(intID)%1 ~=0 or  not tonumber(dayOld) or tonumber(dayOld) < 0 or tonumber(dayOld)%1 ~=0 then
			outputChatBox( "SINTAXIS: /" .. commandName .. " [ID del Interior] [Días Antiguos de los Objetos]", thePlayer, 255, 194, 14 )
			outputChatBox( "Elimina todos los objetos dentro de un interior especificado que tengan más de un cierto número de días de antigüedad.", thePlayer, 150, 150, 50 )
			if exports.integration:isPlayerLeadAdmin( thePlayer ) then
				outputChatBox( "SINTAXIS: /" .. commandName .. " [ID del Interior] [Días Antiguos de los Objetos]", thePlayer, 255, 194, 14 )
				outputChatBox( "Elimina todos los objetos dentro de un interior especificado o del mapa mundial que tengan más de un cierto número de días de antigüedad.", thePlayer, 150, 150, 50 )
			end
		else
			if tonumber(intID) == 0 and not exports.integration:isPlayerLeadAdmin( thePlayer ) then
				outputChatBox("Solo los administradores principales pueden eliminar todas las instancias de objetos del mapa mundial.", thePlayer, 255, 0, 0)
				return false
			end
			
			-- if tonumber(intID) == 0 and exports.integration:isPlayerLeadAdmin( thePlayer ) then
				-- restartRes = 1
			-- end
			
			if deleteAllItemsWithinInt(intID, dayOld) then
				local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
				local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
				outputChatBox( "Todas las instancias de objetos que tienen más de "..dayOld.." días dentro del interior ID #"..intID.." han sido eliminadas.", thePlayer, 0, 255, 0)
				--outputChatBox( " Sin embargo, los objetos aún existen temporalmente en el juego. Es recomendable bloquear o eliminar este interior lo antes posible después de ejecutar este comando.", thePlayer, 255, 255, 0)
				if restartRes == 1 and getResourceFromName("item-world") then
					executeCommandHandler("saveall", thePlayer)
					setTimer(function () 
						outputChatBox( "El servidor está limpiando los objetos del mundo, por favor espere!", root)
						restartResource(getResourceFromName("item-world"))
					end, 10000, 1)
				end
				
				if hiddenAdmin == 0 then
					exports.global:sendMessageToAdmins(""..adminTitle.." ".. getPlayerName(thePlayer):gsub("_", " ") .. " ha eliminado todas las instancias de objetos que tienen más de "..dayOld.." días dentro del interior ID #"..intID..".")
				else
					exports.global:sendMessageToAdmins("Un administrador oculto ha eliminado todas las instancias de objetos que tienen más de "..dayOld.." días dentro del interior ID #"..intID..".")
				end
				return true
			else
				outputChatBox( "Error al eliminar los objetos dentro del interior especificado ID #"..intID..".", thePlayer, 255, 0, 0)
				return false
			end
		end
	end
end
addCommandHandler("delitemsfromint", deleteAllItemsFromAnInterior, false, false)

-- por Express
function gotoItem(thePlayer, commandName, itemID)
	if exports.integration:isPlayerTrialAdmin(thePlayer, true) and getElementData(thePlayer, 'loggedin') == 1 then
		if not (itemID) then
			outputChatBox("SINTAXIS: /gotoitem [ID del objeto]", thePlayer, 255, 194, 14)
			return
		end

		local objects = getElementsByType("object")
		for k, theObject in ipairs( objects ) do
			if (getElementData(theObject, "id") == tonumber(itemID)) then
				local x, y, z = getElementPosition(theObject)
				setElementPosition(thePlayer, x, y, z, true )
				setElementDimension(thePlayer, getElementDimension(theObject))
				setElementInterior(thePlayer, getElementInterior(theObject))
				
				exports.logs:dbLog(thePlayer, 4, thePlayer,commandName.." #"..itemID)
				return
			end
		end
		outputChatBox("ID del objeto inválido.", thePlayer, 255, 0, 0)
	end
end
addCommandHandler("gotoitem", gotoItem, false, false)
