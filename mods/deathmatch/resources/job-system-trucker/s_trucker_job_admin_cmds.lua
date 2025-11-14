--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * Todos los derechos reservados. Este programa y los materiales acompañantes son propiedad privada de Owl Gaming Community
 * La copia no autorizada de este archivo, por cualquier medio, está estrictamente prohibida
 * Propietario y confidencial
 * ***********************************************************************************************************************
 ]]

function getJobTitleFromID(jobID)
	return exports["job-system"]:getJobTitleFromID(jobID)
end

function givePlayerJob(thePlayer, commandName, targetPlayer, jobID, jobLevel, jobProgress)
	jobID = tonumber(jobID)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local jobTitle = getJobTitleFromID(jobID)
		if not targetPlayer then
			printSetJobSyntax(thePlayer, commandName)
			return
		else
			if jobTitle == "Unemployed" then
				jobID = 0
			end
			
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				local username = getPlayerName(thePlayer)
				
				if logged == 0 then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				else
					if jobID == 4 then -- CITY MAINTENANCE
						exports.global:giveItem(targetPlayer, 115, "41:1:Spraycan", 2500)
						outputChatBox("Usa esta pintura para cubrir los grafitis que encuentres.", targetPlayer, 255, 194, 14)
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "tag", 9, true)
						mysql:query_free("UPDATE characters SET tag=9 WHERE id = " .. mysql:escape_string(getElementData(targetPlayer, "dbid")) )
					end
					
					mysql:query_free("UPDATE `characters` SET `job`='" .. mysql:escape_string(jobID) .. "' WHERE `id`='"..tostring(getElementData(targetPlayer, "dbid")).."' " )
					
					exports["job-system"]:fetchJobInfoForOnePlayer(targetPlayer)
					
					if jobID == 7 then
						triggerClientEvent(targetPlayer, "displayPizzaDeliveryJob", targetPlayer, true)
					else
						triggerClientEvent(targetPlayer, "stopPizzaDeliveryJob", targetPlayer)
					end

					if jobID == 8 then
						triggerClientEvent(targetPlayer, "displayMinerJob", targetPlayer, true)
					else
						triggerEvent("stopMinerWorkingEvent", targetPlayer, targetPlayer, true)
					end
					
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
					if hiddenAdmin == 0 then
						outputChatBox("Tu trabajo ha sido establecido en '" .. jobTitle .. "' por "..tostring(adminTitle) .. " " .. getPlayerName(thePlayer):gsub("_", " ") ..".", targetPlayer, 0, 255,0)
					else
						outputChatBox("Tu trabajo ha sido establecido en '" .. jobTitle .. "' por un administrador oculto.", targetPlayer, 0, 255,0)
					end
					outputChatBox("Has establecido el trabajo de " .. targetPlayerName .. " en '"..jobTitle.."'.", thePlayer)
				end
			end
		end
	end
end
addCommandHandler("setjob", givePlayerJob, false, false)

function printSetJobSyntax(thePlayer, commandName)
	outputChatBox("SINTAXIS: /" .. commandName .. " [Nick parcial del jugador / ID] [ID del Trabajo, 0 = Desempleado]", thePlayer, 255, 194, 14)
	outputChatBox("ID#1: Conductor de Entregas", thePlayer)
	outputChatBox("ID#2: Conductor de Taxi", thePlayer)
	outputChatBox("ID#3: Conductor de Autobús", thePlayer)
	outputChatBox("ID#4: Mantenimiento de Ciudad", thePlayer)
	outputChatBox("ID#5: Mecánico", thePlayer)
	outputChatBox("ID#6: Cerrajero", thePlayer)
	outputChatBox("ID#7: Conductor de Entregas de Pizza", thePlayer)
	outputChatBox("ID#8: Minero", thePlayer)
end

function setjobLevel(thePlayer, commandName, target, level, progress)
	if exports.integration:isPlayerLeadAdmin(thePlayer) then
		if not target or not tonumber(level) or (tonumber(level) < 1) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [ID o Nombre del jugador] [Nivel] [Progreso, opcional]", thePlayer, 255, 194, 14)
			return false
		end
		
		if not tonumber(progress) or (tonumber(progress) < 0) then
			progress = 0
		end
		
		level = math.floor(tonumber(level))
		local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			
		if not targetPlayer then
			outputChatBox("Jugador '"..target.."' no encontrado.", thePlayer, 255,0,0)
			return false
		end
		
		jobID = getElementData(targetPlayer, "job")
		
		if jobID <= 0 then
			outputChatBox("El jugador está desempleado actualmente, por favor usa /setjob primero.", thePlayer, 255,0,0)
			return false
		end
		
		local success, msg = setPlayerJobLevel(targetPlayer, jobID, level, progress)
		if getPlayerName(thePlayer) ~= getPlayerName(targetPlayer) then
			outputChatBox(msg, thePlayer, 255, 194, 14)
			outputChatBox(msg, targetPlayer, 255, 194, 14)
		else
			outputChatBox(msg, targetPlayer, 255, 194, 14)
		end
		
		if success then
			return true
		else
			return false
		end
	end
end
addCommandHandler("setjoblevel", setjobLevel, false, false)

function setPlayerJobLevel(targetPlayer, jobID, level, progress)
	if mysql:query_free("UPDATE `jobs` SET `jobLevel`='"..level.."', `jobProgress`='"..progress.."' WHERE `jobCharID`='"..getElementData(targetPlayer, "dbid").."' AND `jobID`='"..jobID.."' " ) then
		exports["job-system"]:fetchJobInfoForOnePlayer(targetPlayer)
		return true, getPlayerName(targetPlayer):gsub("_", " ").." ahora tiene el trabajo de '"..getJobTitleFromID(jobID).."' (Nivel: "..level..", Progreso: "..progress..")"
	else
		return false, "Error en la base de datos, por favor reporta como un bug"
	end
end

function delJob(thePlayer, commandName, targetPlayerName)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if targetPlayerName then
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayerName)
			if targetPlayer then
				if getElementData(targetPlayer, "loggedin") == 1 then
					local result = mysql:query_free("UPDATE `characters` SET `job`='0' WHERE `id`='"..tostring(getElementData(targetPlayer, "dbid")).."' ")
					
					exports["job-system"]:fetchJobInfoForOnePlayer(targetPlayer)
					if result then
						outputChatBox("Trabajo eliminado para " .. targetPlayerName..".", thePlayer)
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						if hiddenAdmin == 0 then
							local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
							outputChatBox("Tu trabajo ha sido eliminado por "..tostring(adminTitle) .. " " .. getPlayerName(thePlayer)..". Por favor, vuelve a ingresar (F10) para que surta efecto.", targetPlayer, 0, 255,0)
						else
							outputChatBox("Tu trabajo ha sido eliminado por un administrador oculto.", targetPlayer, 0, 255,0)
						end
					else
						outputChatBox("Error al eliminar el trabajo.", thePlayer, 255, 0, 0)
					end
				else
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				end
			end
		else
			outputChatBox("SINTAXIS: /" .. commandName .. " [jugador]", thePlayer, 255, 194, 14)
		end
	end
end
addCommandHandler("deljob", delJob, false, false)

function adminRespawnAllTrucks(thePlayer, commandName)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		outputChatBox("Se han reaparado " .. tostring(respawnAllTrucks()) .. " camiones.", thePlayer)
	else
		outputChatBox("Solo Administradores y superiores pueden acceder a /"..commandName..".", thePlayer, 255,0,0)
	end
end
addCommandHandler("respawntrucks", adminRespawnAllTrucks, false, false)

function scripterSkipRoute(thePlayer, commandName, target)
	if not exports.integration:isPlayerTrialAdmin(thePlayer) then
		outputChatBox("Solo Super Administradores y superiores pueden acceder a /"..commandName..".", thePlayer, 255,0,0)
		return false
	end
	if not target then
		outputChatBox("SINTAXIS: /" .. commandName .. " [Jugador/ID]", thePlayer, 255, 194, 14)
		return
	end
	local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
	if targetPlayer then
		spawnRoute(targetPlayer, true)
	end
end
addCommandHandler("skiproute", scripterSkipRoute, false, false)
