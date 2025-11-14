--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * ***********************************************************************************************************************
 ]]

local width, height = 286,105
local sx, sy = guiGetScreenSize()

-- dx stuff
local jobName = ""
local jobLevel = ""
local jobProgress = ""
local jobCurrentProgress = ""
local loadedSupplies = ""
local truckCap = ""

local nextLocation = ""
local nextDropStopRequires = ""
local r,b,g = 255,255,255
local r2, b2, g2 = 0, 255, 0
local timeoutClock = 0
local showTimeoutClock = false
timerCountDown = nil
local show = false
local display_distance = nil

function getJobTitleFromID(jobID)
	return exports["job-system"]:getJobTitleFromID(jobID)
end

-- update the labels
local function updateGUI(data)
	if show then
		local trabajo = getElementData(localPlayer, "job") or 0
		local vehiculo = getPedOccupiedVehicle(localPlayer) or false
		local trabajoVehiculo = vehiculo and getElementData(vehiculo, "job") or 0

		if trabajo == 1 and trabajoVehiculo == 1 then -- RS Haul
			wipeAdditionalInfo()
			local nivelTrabajo = getElementData(localPlayer, "jobLevel") or 0
			local progreso = getElementData(localPlayer, "jobProgress") or 0
			local recorridosParaSiguienteNivel = level[nivelTrabajo] or false
			local recorridosCamion = getElementData(localPlayer, "job-system-trucker:truckruns") or 0

			jobLevel = "Certificado: Nivel de conductor " .. nivelTrabajo
			if recorridosParaSiguienteNivel then
				jobProgress = "Progreso: " .. progreso .. "/" .. recorridosParaSiguienteNivel .. " (" .. math.floor(progreso / recorridosParaSiguienteNivel * 100) .. "%)"
			else
				jobProgress = "Progreso: " .. progreso .. " (Dominaste este trabajo)"
			end
			jobCurrentProgress = "Recorridos de camión: " .. recorridosCamion

			if vehiculo and trabajoVehiculo == 1 then
				height = 175
				local modelo = getElementModel(vehiculo)
				local suministrosManuales = exports['item-system']:getCarriedWeight(vehiculo, 121)
				local capacidadCamion = truckerJobVehicleInfo[modelo][2]
				truckCap = "Capacidad del camión: " .. getVehicleNameFromModel(modelo) .. " - " .. exports.global:formatWeight(capacidadCamion)
				local suministrosCargados = data and data.carried or suministrosManuales
				loadedSupplies = "Suministros cargados: " .. exports.global:formatWeight(suministrosCargados) .. " (" .. math.floor(suministrosCargados / capacidadCamion * 100) .. "%)"
				local rutaActual = getElementData(localPlayer, "job-system-trucker:currentRoute") or false
				if rutaActual then
					height = 175
					nextLocation = "Destino: " .. (rutaActual[6] or "Desconocido")
					if rutaActual[4] then
						local suministrosRequeridos = rutaActual[4]
						if type(suministrosRequeridos) == 'table' then
							suministrosRequeridos = 50
						end
						if tonumber(suministrosRequeridos) >= suministrosCargados then
							nextDropStopRequires = "Suministros requeridos: " .. exports.global:formatWeight(suministrosRequeridos) .. " - NO SUFICIENTES"
							display_distance = rutaActual[9]
							r, b, g = 255, 0, 0
						else
							nextDropStopRequires = "Suministros requeridos: " .. exports.global:formatWeight(suministrosRequeridos) .. " - SUFICIENTES"
							display_distance = rutaActual[9]
							r, b, g = 0, 255, 0
						end
					else
						nextDropStopRequires = ""
						display_distance = nil
						r, b, g = 255, 255, 255
					end
				else
					height = 130
					nextDropStopRequires = ""
					display_distance = nil
					r, b, g = 255, 255, 255
				end
				showTimeoutClock = true
			else
				wipeAdditionalInfo()
			end
		elseif trabajo == 2 and trabajoVehiculo == 2 then -- Taxi
			wipeAdditionalInfo()
			local nivelTrabajo = getElementData(localPlayer, "jobLevel") or 0
			local progreso = getElementData(localPlayer, "jobProgress") or 0
			local recorridosCamion = getElementData(localPlayer, "job-system-trucker:truckruns") or 0

			jobLevel = "Certificado: Nivel de conductor " .. nivelTrabajo
			if recorridosParaSiguienteNivel then
				jobProgress = "Progreso: " .. progreso .. "/" .. recorridosParaSiguienteNivel .. " (" .. math.floor(progreso / recorridosParaSiguienteNivel * 100) .. "%)"
			else
				jobProgress = "Progreso: " .. progreso .. " (Dominaste este trabajo)"
			end
			jobCurrentProgress = "Tarifas servidas: " .. recorridosCamion
		elseif trabajo == 3 and trabajoVehiculo == 3 then -- Bus Driver
			wipeAdditionalInfo()
			local nivelTrabajo = getElementData(localPlayer, "jobLevel") or 0
			local progreso = getElementData(localPlayer, "jobProgress") or 0
			local recorridosCamion = getElementData(localPlayer, "job-system-trucker:truckruns") or 0

			jobLevel = "Certificado: Nivel de conductor " .. nivelTrabajo
			if recorridosParaSiguienteNivel then
				jobProgress = "Progreso: " .. progreso .. "/" .. recorridosParaSiguienteNivel .. " (" .. math.floor(progreso / recorridosParaSiguienteNivel * 100) .. "%)"
			else
				jobProgress = "Progreso: " .. progreso .. " (Dominaste este trabajo)"
			end
			jobCurrentProgress = "Tarifas servidas: " .. recorridosCamion
		elseif trabajo == 4 and trabajoVehiculo == 4 then -- Citi Maintenance
			wipeAdditionalInfo()
			local nivelTrabajo = getElementData(localPlayer, "jobLevel") or 0
			local progreso = getElementData(localPlayer, "jobProgress") or 0
			local recorridosCamion = getElementData(localPlayer, "job-system-trucker:truckruns") or 0

			jobLevel = "Certificado: Nivel de trabajador " .. nivelTrabajo
			if recorridosParaSiguienteNivel then
				jobProgress = "Progreso: " .. progreso .. "/" .. recorridosParaSiguienteNivel .. " (" .. math.floor(progreso / recorridosParaSiguienteNivel * 100) .. "%)"
			else
				jobProgress = "Progreso: " .. progreso .. " (Dominaste este trabajo)"
			end
			jobCurrentProgress = "Turnos de limpieza: " .. recorridosCamion
		elseif trabajo == 5 and trabajoVehiculo == 5 then -- Mechanic
			wipeAdditionalInfo()
			local nivelTrabajo = getElementData(localPlayer, "jobLevel") or 0
			local progreso = getElementData(localPlayer, "jobProgress") or 0
			local recorridosCamion = getElementData(localPlayer, "job-system-trucker:truckruns") or 0

			jobLevel = "Certificado: Nivel " .. nivelTrabajo
			if recorridosParaSiguienteNivel then
				jobProgress = "Progreso: " .. progreso .. "/" .. recorridosParaSiguienteNivel .. " (" .. math.floor(progreso / recorridosParaSiguienteNivel * 100) .. "%)"
			else
				jobProgress = "Progreso: " .. progreso .. " (Dominaste este trabajo)"
			end
			jobCurrentProgress = "Vehículos reparados: " .. recorridosCamion
		elseif trabajo == 6 and trabajoVehiculo == 6 then -- Locksmith
			wipeAdditionalInfo()
			local nivelTrabajo = getElementData(localPlayer, "jobLevel") or 0
			local progreso = getElementData(localPlayer, "jobProgress") or 0
			local recorridosCamion = getElementData(localPlayer, "job-system-trucker:truckruns") or 0

			jobLevel = "Certificado: Nivel " .. nivelTrabajo
			if recorridosParaSiguienteNivel then
				jobProgress = "Progreso: " .. progreso .. "/" .. recorridosParaSiguienteNivel .. " (" .. math.floor(progreso / recorridosParaSiguienteNivel * 100) .. "%)"
			else
				jobProgress = "Progreso: " .. progreso .. " (Dominaste este trabajo)"
			end
			jobCurrentProgress = "Llaves manipuladas: " .. recorridosCamion
		else
			show = false
			return false
		end
	end
end


function wipeAdditionalInfo()
	height = 90
	loadedSupplies = ""
	truckCap = ""
	nextLocation = ""
	nextDropStopRequires = ""
	showTimeoutClock = false
	timeoutClock = ""
	display_distance = nil
end
addEvent( "job-system:trucker:wipeAdditionalInfo", true )
addEventHandler( "job-system:trucker:wipeAdditionalInfo", localPlayer, wipeAdditionalInfo)

-- create the gui
function createGUI(data)
	show = false
	local logged = getElementData(localPlayer, "loggedin")
	local job = getElementData( localPlayer, "job" ) or 0
	if logged == 1 and (job == 1 or job == 2 or job == 3 or job == 4 or job == 5 or job == 6) then
		show = true
		updateGUI(type(data)=='table' and data)
	end
end
addEvent( "job-system:trucker:UpdateOverLay", true )
addEventHandler( "job-system:trucker:UpdateOverLay", localPlayer, createGUI)

addEventHandler( "onClientResourceStart", getResourceRootElement(), createGUI, false )

addEventHandler( "onClientElementDataChange", localPlayer, 
	function(n)
		if n == "job" or n == "jobProgress" or n=="jobLevel" or n == "job-system-trucker:truckruns" or n == "job-system-trucker:currentRoute" or n == "job-system:trucker:updateOverLay" then
			createGUI()
		end
	end, false
)

addEvent( "job-system:trucker:startTimeoutClock", true )
--addEventHandler( "job-system:trucker:startTimeoutClock", localPlayer,
--	function( distance )
--		if distance > 0 then
--			-- display distance to HUD
--			display_distance = distance
--
--			-- get an appropriate time inteveral based on distance.
--			local seconds = math.ceil(distance/4)
--
--			-- if it's too close, set min timer too 1 minute.
--			if seconds < 60 then
--				seconds = 60
--			end
--
--			killTimerCountDown()
--			timerCountDown = setTimer(function()
--				if seconds >=20 then
--					r2, b2, g2 = 0, 255, 0
--				elseif seconds >= 10 then
--					r2, b2, g2 = 255, 255, 0
--				elseif seconds > 0 then
--					r2, b2, g2 = 255, 0, 0
--				else
--					r2, b2, g2 = 255, 0, 0
--					killTimerCountDown()
--					triggerServerEvent("job-system:trucker:spawnRoute", localPlayer, localPlayer, true)
--				end
--				timeoutClock = "Deadline: "..seconds.." second(s)"
--				seconds = seconds - 1
--			end, 1000, 0)
--		end
--	end, false
--)

function killTimerCountDown()
	if timerCountDown then
		killTimer(timerCountDown)
		timerCountDown = nil
	end
end
addEvent( "job-system:trucker:killTimerCountDown", true )
--addEventHandler("job-system:trucker:killTimerCountDown", localPlayer,killTimerCountDown)

local function formatLength(meters)
	meters = tonumber(meters) or 0
	if meters >=1000 then
		return exports.global:round(meters/1000, 2).." kms"
	elseif meters == 1000 then
		return exports.global:round(meters/1000, 2).." km"
	else
		-- round to nearest 10 meters
		meters = math.ceil(meters)
		return meters.." metros"
	end
end

function drawText()
    if show and not getElementData(localPlayer, "integration:previewPMShowing") then
        if (getPedWeapon(localPlayer) ~= 43 or not getPedControlState(localPlayer, "aim_weapon")) then
            local sx, sy = guiGetScreenSize() -- Obtén el tamaño de la pantalla
            local xOffset = 195 -- Ajusta este valor para mover todo hacia la izquierda. Puedes cambiarlo según sea necesario.
            --local yOffset = (getElementData(localPlayer, "hud:whereToDisplayY") or 0) +
                            --(getElementData(localPlayer, "report-system:dxBoxHeight") or 0) +
                            --(getElementData(localPlayer, "hud:overlayTopRight") or 0) + 0

            dxDrawRectangle(sx - width - 5 - xOffset, 5, width, height, tocolor(0, 0, 0, 150), false)
            
            dxDrawText(jobName or "", sx - width + 10 - xOffset, 10, width - 5, 20, tocolor(255, 255, 255, 255), 1, "default-bold")
            dxDrawText(jobLevel or "", sx - width + 10 - xOffset, 30, width - 5, 15, tocolor(255, 255, 255, 255), 1, "default")
            dxDrawText(jobProgress or "", sx - width + 10 - xOffset, 45, width - 5, 15, tocolor(255, 255, 255, 255), 1, "default")
            dxDrawText(jobCurrentProgress or "", sx - width + 10 - xOffset, 60, width - 5, 15, tocolor(255, 255, 255, 255), 1, "default")
            dxDrawText(truckCap or "", sx - width + 10 - xOffset, 80, width - 5, 15, tocolor(255, 255, 255, 255), 1, "default")
            dxDrawText(loadedSupplies or "", sx - width + 10 - xOffset, 95, width - 5, 15, tocolor(255, 255, 255, 255), 1, "default")
            dxDrawText(nextLocation or "", sx - width + 10 - xOffset, 115, width - 5, 15, tocolor(0, 255, 0, 255), 1, "default")
            dxDrawText(nextDropStopRequires or "", sx - width + 10 - xOffset, 130, width - 5, 15, tocolor(r, b, g, 255), 1, "default")
            
            if tonumber(display_distance) then
                local px, py = getElementPosition(localPlayer)
                local route = getElementData(localPlayer, "job-system-trucker:currentRoute")
                local rx, ry = route and route[1], route and route[2]
                local current_distance = rx and getDistanceBetweenPoints2D(px, py, rx, ry)
                dxDrawText(current_distance and ("Distancia: " .. formatLength(current_distance) .. "/" .. formatLength(display_distance)) or "", 
                           sx - width + 10 - xOffset, 145 , width - 5, 15, tocolor(r2, b2, g2, 255), 1, "default")
            end
--          dxDrawText(timeoutClock or "", sx - width + 10 - xOffset, 160 + yOffset, width - 5, 15, tocolor(r2, b2, g2, 255), 1, "default")
        end
    end
end

addEventHandler("onClientRender",root, drawText)