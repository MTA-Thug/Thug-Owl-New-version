mysql = exports.mysql

local smallRadius = 5 --units

-- /fingerprint
function fingerprintPlayer(thePlayer, targetPlayer)
	local logged = getElementData(thePlayer, "loggedin")

	if (logged==1) then
		if exports.factions:isInFactionType(thePlayer, 2) then
			if exports["item-system"]:hasItem(thePlayer, 300) then
				if targetPlayer then
					local x, y, z = getElementPosition(thePlayer)
					local tx, ty, tz = getElementPosition(targetPlayer)

					local distance = getDistanceBetweenPoints3D(x, y, z, tx, ty, tz)

					if (distance<=10) then
						local fingerprint = getElementData(targetPlayer, "fingerprint")
						outputChatBox("Huella dactilar de " .. targetPlayerName .. ": " .. tostring(fingerprint) .. ".", thePlayer, 255, 194, 14)
					else
						outputChatBox("Estás demasiado lejos de " .. targetPlayerName .. ".", thePlayer, 255, 0, 0)
					end
				end
			else
				outputChatBox("No tienes un escáner de huellas dactilares.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addEvent("fingerprintPlayerEvent", true)
addEventHandler("fingerprintPlayerEvent", root, fingerprintPlayer)

function tellNearbyPlayersVehicleStrobesOn()
	for _, nearbyPlayer in ipairs(exports.global:getNearbyElements(source, "player", 300)) do
		triggerClientEvent(nearbyPlayer, "forceElementStreamIn", source)
	end
end
addEvent("forceElementStreamIn", true)
addEventHandler("forceElementStreamIn", root, tellNearbyPlayersVehicleStrobesOn)

function shutdownBaitVehicle(thePlayer, vehicleID)
	if thePlayer and vehicleID then
		local faction = exports.factions:getCurrentFactionDuty(thePlayer)
		if faction then
			local faction = 1
			local leader = exports.factions:hasMemberPermissionTo(thePlayer, faction, "respawn_vehs")
			local factionTeam = exports.factions:getFactionFromID(faction)
			
			if factionTeam then
				local factionType = getElementData(factionTeam, "type")
				
				if (factionType==2) and (leader) then
					local targetVehicle = exports.pool:getElement( "vehicle", vehicleID )
					if targetVehicle then
						if exports.global:hasItem(targetVehicle, 138) then
							setVehicleEngineState(targetVehicle, false)
							exports.anticheat:changeProtectedElementDataEx(targetVehicle, "engine", 0, true)
							setElementHealth(targetVehicle, 300)
							setVehicleLocked(targetVehicle, true)
							exports.global:sendLocalDoAction(targetVehicle, "Se escucharía un silencio repentino y un leve clic mientras algunos pernos se deslizan, bloqueando la puerta en su lugar.")
						else
							outputChatBox("Este vehículo no tiene el sistema de vehículo señuelo.", thePlayer, 255, 0, 0)
						end
					else
						outputChatBox("El transmisor no encuentra un receptor de vehículo señuelo.", thePlayer, 255, 0, 0)
					end
				end
			end
		else
			outputChatBox("Debes estar en servicio policial para usar esto.", thePlayer, 255, 0, 0)
		end
	end
end
