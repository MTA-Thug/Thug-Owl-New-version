local line, route, m_number, curCpType = nil

local busMarker, busNextMarker = nil
local busBlip, busNextBlip = nil
local busStopColShape = nil

local bus = { [431]=true, [437]=true }

local blip

function resetBusJob()
	if (isElement(blip)) then
		destroyElement(blip)
		removeEventHandler("onClientVehicleEnter", root, startBusJob)
		blip = nil
	end
	
	if isElement(busMarker) then
		destroyElement(busMarker)
		busMarker = nil
	end
	
	if isElement(busBlip) then
		destroyElement(busBlip)
		busBlip = nil
	end
	
	if isElement(busNextMarker) then
		destroyElement(busNextMarker)
		busNextMarker = nil
	end
	
	if isElement(busNextBlip) then
		destroyElement(busNextBlip)
		busNextBlip = nil
	end
	
	m_number = 0
	triggerServerEvent("payBusDriver", localPlayer, line, -1)
end

function displayBusJob()
	blip = createBlip(1787.1259765625, -1903.591796875, 13.394536972046, 0, 4, 255, 255, 0)  -- Coordenadas para el blip
	exports.hud:sendBottomNotification(localPlayer, "Operador de Autobús", "Acércate al blip amarillo en tu radar y entra a un autobús para comenzar a trabajar.")
end

function startBusJob()
	local job = getElementData(localPlayer, "job")
	if (job == 3) then
		if blip then
			destroyElement(blip)
			blip = nil
		end
		if busMarker then
			exports.hud:sendBottomNotification(localPlayer, "Operador de Autobús", "Ya has comenzado una ruta de autobús.")
		else
			local vehicle = getPedOccupiedVehicle(localPlayer)
			if vehicle and getVehicleController(vehicle) == localPlayer and bus[getElementModel(vehicle)] then
				line = math.random(1, #g_bus_routes)
				route = g_bus_routes[line]
				curCpType = 0
				
				local x, y, z = 1811, -1890, 13 -- Punto de inicio del depósito
				busBlip = createBlip(x, y, z, 0, 3, 255, 200, 0, 255)
				busMarker = createMarker(x, y, z, "checkpoint", 4, 255, 200, 0, 150) -- marcador de inicio.
				busStopColShape = createColSphere(0, 0, 0, 5)
				
				addEventHandler("onClientMarkerHit", busMarker, updateBusCheckpointCheck)
				addEventHandler("onClientMarkerLeave", busMarker, checkWaitAtStop)
				addEventHandler("onClientColShapeHit", busStopColShape,
					function(element)
						if getElementType(element) == "vehicle" and bus[getElementModel(element)] then
							setVehicleLocked(vehicle, false)
						end
					end
				)
				addEventHandler("onClientColShapeLeave", busStopColShape,
					function(element)
						if getElementType(element) == "vehicle" and bus[getElementModel(element)] then
							setVehicleLocked(vehicle, true)
						end
					end
				)
				
				local nx, ny, nz = route.points[1][1], route.points[1][2], route.points[1][3]
				if (route.points[1][4] == true) then
					busNextMarker = createMarker(nx, ny, nz, "checkpoint", 2.5, 255, 0, 0, 150) -- marcador pequeño rojo
					busNextBlip = createBlip(nx, ny, nz, 0, 2, 255, 0, 0, 255) -- blip pequeño rojo
				else
					busNextMarker = createMarker(nx, ny, nz, "checkpoint", 2.5, 255, 200, 0, 150) -- marcador pequeño amarillo
					busNextBlip = createBlip(nx, ny, nz, 0, 2, 255, 200, 0, 255) -- blip pequeño amarillo
				end
				
				m_number = 0
				triggerServerEvent("payBusDriver", localPlayer, line, 0)
				
				setVehicleLocked(vehicle, true)
				
				exports.hud:sendBottomNotification(localPlayer, "Operador de Autobús", "Sigue la ruta del autobús, deteniéndote en las paradas del autobús (marcador rojo).")
			else
				exports.hud:sendBottomNotification(localPlayer, "Operador de Autobús", "Debes estar en un autobús o coach para comenzar una ruta de autobús.")
			end
		end
	else
		exports.hud:sendBottomNotification(localPlayer, "Notificación", "No eres un operador de autobús. Ve al Ayuntamiento para obtener este trabajo.")
	end
end
addCommandHandler("iniciarbus", startBusJob, false, false)
addCommandHandler("startbus", startBusJob, false, false)

function updateBusCheckpointCheck(thePlayer)
	if thePlayer == localPlayer then
		local vehicle = getPedOccupiedVehicle(thePlayer)
		if vehicle and bus[getElementModel(vehicle)] then
			if curCpType == 3 then
				busStopTimer = setTimer(updateBusCheckpointAfterStop, 5000, 1, true)
				triggerEvent("hudOverlay:drawOverlayTopRight", thePlayer, { {"Operador de Autobús"}, {""}, {"Espera en la parada del autobús hasta que el marcador desaparezca."}, }, false, false, false, 5)
				triggerServerEvent("busAdNextStop", localPlayer, line, route.points[m_number][5])
			elseif curCpType == 2 then
				endOfTheLine()
			elseif curCpType == 1 then
				busStopTimer = setTimer(updateBusCheckpointAfterStop, 5000, 1, false)
				triggerEvent("hudOverlay:drawOverlayTopRight", thePlayer, { {"Operador de Autobús"}, {""}, {"Espera en la parada del autobús hasta que el marcador desaparezca."}, }, false, false, false, 5)
				triggerServerEvent("busAdNextStop", localPlayer, line, route.points[m_number][5])
			else
				updateBusCheckpoint()
			end
		else
			exports.hud:sendBottomNotification(localPlayer, "Operador de Autobús", "Debes estar en un autobús o coach para conducir la ruta del autobús.") -- Tipo de coche incorrecto.
		end
	end
end

function updateBusCheckpoint()
	-- Descubrir cuál marcador es el siguiente.
	local max_number = #route.points
	local newnumber = m_number + 1
	local nextnumber = m_number + 2
	local x, y, z = nil
	local nx, ny, nz = nil
	
	x = route.points[newnumber][1]
	y = route.points[newnumber][2]
	z = route.points[newnumber][3]
	
	if (tonumber(max_number - 1) == tonumber(m_number)) then
		setElementPosition(busMarker, x, y, z)
		setElementPosition(busBlip, x, y, z)
		
		if (route.points[newnumber][4] == true) then
			curCpType = 3
			setMarkerColor(busMarker, 255, 0, 0, 150)
			setBlipColor(busBlip, 255, 0, 0, 255)
			setElementPosition(busStopColShape, x, y, z)
		else
			curCpType = 2
			setMarkerColor(busMarker, 255, 200, 0, 150)
			setBlipColor(busBlip, 255, 200, 0, 255)
		end
		
		nx, ny, nz = 1811, -1890, 13
		setElementPosition(busNextMarker, nx, ny, nz)
		setElementPosition(busNextBlip, nx, ny, nz)
		setMarkerColor(busNextMarker, 255, 0, 0, 150)
		setBlipColor(busNextBlip, 255, 0, 0, 255)
		setMarkerIcon(busNextMarker, "finish")
	else
		nx = route.points[nextnumber][1]
		ny = route.points[nextnumber][2]
		nz = route.points[nextnumber][3]
		
		setElementPosition(busMarker, x, y, z)
		setElementPosition(busBlip, x, y, z)
		
		setElementPosition(busNextMarker, nx, ny, nz)
		setElementPosition(busNextBlip, nx, ny, nz)
		
		if (route.points[newnumber][4] == true) then
			curCpType = 1
			setMarkerColor(busMarker, 255, 0, 0, 150)
			setBlipColor(busBlip, 255, 0, 0, 255)
			setElementPosition(busStopColShape, x, y, z)
		else
			curCpType = 0
			setMarkerColor(busMarker, 255, 200, 0, 150)
			setBlipColor(busBlip, 255, 200, 0, 255)
		end
		
		if (route.points[nextnumber][4] == true) then
			setMarkerColor(busNextMarker, 255, 0, 0, 150)
			setBlipColor(busNextBlip, 255, 0, 0, 255)
		else
			setMarkerColor(busNextMarker, 255, 200, 0, 150)
			setBlipColor(busNextBlip, 255, 200, 0, 255)
		end
	end
	
	m_number = newnumber
	triggerServerEvent("payBusDriver", localPlayer, line, m_number)
end

function updateBusCheckpointAfterStop(stop)
	curCpType = 0
	updateBusCheckpoint()
	triggerEvent("hudOverlay:drawOverlayTopRight", localPlayer, false)
end

function checkWaitAtStop(thePlayer)
	if thePlayer == localPlayer and isTimer(busStopTimer) then
		killTimer(busStopTimer)
	end
end

function endOfTheLine()
	exports.hud:sendBottomNotification(localPlayer, "Operador de Autobús", "Has terminado la línea de autobús. Regresa al depósito para comenzar otra ruta.")
	resetBusJob()
	displayBusJob()
end

function enterBus(thePlayer, seat, jacked)
	if(thePlayer == localPlayer) then
		local vehID = getElementModel(source)
		if(bus[vehID]) then
			if(seat ~= 0) then
				local driver = getVehicleOccupant(source)
				if driver then
					if not exports.global:hasMoney(localPlayer, 5) then
						triggerServerEvent("removePlayerFromBus", localPlayer)
						outputChatBox("No puedes permitirte la tarifa de "..currencyCharacter.."5 del autobús.", 255, 0, 0)
					else
						triggerServerEvent("payBusFare", localPlayer, driver)
						outputChatBox("Has pagado "..currencyCharacter.."5 para viajar en el autobús", 0, 255, 0)
					end
				end
			elseif not busMarker and getElementData(localPlayer, "job") == 3 then
				startBusJob()
			end
		end
	end
end
addEventHandler("onClientVehicleEnter", root, enterBus)
