--------------- SETUP -----------------------------
local packageBlip, packageDeliveryBlip
local restockMarker, packageRestockTimer
local finishMarker
local packageDeliveryMarker, packageDoorMarker
local packageDeliveryStopTimer
local jobState = 0
local packageReady = false
local packageRoutes = false
local currentPackageRoute = false
local currentPackageRouteID = -1
local oldPackageRouteID = false
local oldPackageRoute = -1

function outputTruckLevels()
	local myLevel = exports["job-system-xp"]:getPlayerJobLevel(localPlayer, 1)
	outputChatBox("Niveles de trabajo de Camionero (actualmente estás en el Nivel "..myLevel.."):", 255, 194, 14)
	for level, data in ipairs(TRUCK_LEVELS) do
		local vehicleName = getVehicleNameFromModel(data.model)
		local color = myLevel >= data.level and "#00FF00" or "#FF0000"
		outputChatBox(color.."  Nivel " .. data.level .. ": " .. vehicleName .. " (" .. data.max_deliveries .. " Paquetes Máx.)", 255, 255, 255, true)
	end
end
addCommandHandler("trucks", outputTruckLevels)
addCommandHandler("camiones", outputTruckLevels)

function stopPackageDeliveryJob()
	jobState = 0
	
	packageRoutes = false
	currentPackageRoute = false
	oldPackageRouteID = false
	packageReady = false
	
	if packageBlip and isElement(packageBlip) then
		destroyElement(packageBlip)
		packageBlip = nil
	end
	
	if packageDeliveryBlip and isElement(packageDeliveryBlip) then
		destroyElement(packageDeliveryBlip)
		packageDeliveryBlip = nil
	end
	
	if restockMarker and isElement(restockMarker) then
		destroyElement(restockMarker)
		restockMarker = nil
	end
	
	if finishMarker and isElement(finishMarker) then
		destroyElement(finishMarker)
		finishMarker = nil
	end
	
	if packageDeliveryMarker and isElement(packageDeliveryMarker) then
		destroyElement(packageDeliveryMarker)
		packageDeliveryMarker = nil
	end
	
	if packageDoorMarker and isElement(packageDoorMarker) then
		destroyElement(packageDoorMarker)
		packageDoorMarker = nil
	end
end
addEventHandler("onClientChangeChar", root, stopPackageDeliveryJob)
addEvent("stopPackageDeliveryJob", true)
addEventHandler("stopPackageDeliveryJob", root, stopPackageDeliveryJob)

function displayPackageDeliveryJob(newJob)
	if (jobState == 0) then
		jobState = 1
		
		packageBlip = createBlip(-64.187576293945, -1130.919921875, 1.109375, 51, 2, 255, 255, 255)
		
		if (newJob) then
			exports["notifications"]:addNotification("Acércate al blip en tu radar y usa el Vehículo de Entrega para comenzar tu trabajo. \nEscribe /trucks para saber qué vehículos puedes usar.", "info")
		else
			--exports["notifications"]:addNotification("Recuerda que puedes aceptar trabajo como repartidor cuando necesites dinero!", "money")
		end
	end
end
addEvent("displayPackageDeliveryJob", true)
addEventHandler("displayPackageDeliveryJob", root, displayPackageDeliveryJob)


function receivePackageRoutes(routes)
	if routes then
		packageRoutes = routes
		
		checkCurrentPackageDeliveryStatus()
	end
end
addEvent("receivePackageRoutes", true)
addEventHandler("receivePackageRoutes", root, receivePackageRoutes)
--------------- SETUP -----------------------------

function onPackageVehicleEnter(thePlayer, seat)
	if thePlayer == localPlayer and seat == 0 and isPackageVehicle(source, thePlayer) then
		if restockMarker then
			setElementAlpha(restockMarker, 255)
		end
		if finishMarker then
			setElementAlpha(finishMarker, 255)
		end
		
		checkCurrentPackageDeliveryStatus()
	else
		if thePlayer == localPalyer then
			if restockMarker then
				destroyElement(restockMarker)
				restockMarker = nil
			end
			if finishMarker then
				destroyElement(finishMarker)
				finishMarker = nil
			end
		end
	end
end
addEventHandler("onClientVehicleEnter", root, onPackageVehicleEnter)

function onPackageVehicleExit(thePlayer, seat)
	if thePlayer == localPlayer and seat == 0 and isPackageVehicle(source, thePlayer) then
		if restockMarker then
			setElementAlpha(restockMarker, 0)
		end
		if finishMarker then
			setElementAlpha(finishMarker, 0)
		end
		
		if packageReady then
			triggerServerEvent("carryPackageBox", localPlayer, localPlayer, source)
			packageReady = false
		end
	end
end
addEventHandler("onClientVehicleExit", root, onPackageVehicleExit)

function checkCurrentPackageDeliveryStatus()
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle then
		if getElementData(localPlayer, "job") == 1 then
			local currentPackageCount = getElementData(vehicle, "packagecount")
			if currentPackageCount and currentPackageCount > 0 then
				if jobState == 1 then
					if packageRoutes and #packageRoutes > 0 then
						if currentPackageRoute then
							local x, y, z = currentPackageRoute[1], currentPackageRoute[2], currentPackageRoute[3]
							
							packageDeliveryBlip = createBlip(x, y, z, 0, 2, 255, 200, 0)
							packageDeliveryMarker = createMarker(x, y, z, "checkpoint", 25, 255, 200, 0, 150)
							addEventHandler("onClientMarkerHit", packageDeliveryMarker, arriveAtPackageDelivery)
							addEventHandler("onClientMarkerLeave", packageDeliveryMarker, arriveAtPackageDelivery)
									
							if not oldPackageRouteID then
								outputChatBox("["..deliveryCompanyName.."] Conduce hasta el blip para completar tu primera entrega en la dirección: "..currentPackageRoute[4]..".", 255, 255, 255, true)
							else
								outputChatBox("["..deliveryCompanyName.."] Conduce hasta el siguiente blip para completar tu próxima entrega en la dirección: "..currentPackageRoute[4]..".", 255, 255, 255, true)
							end
							
							jobState = 2
							oldPackageRouteID = currentPackageRouteID
						else
							local rand = false
							
							repeat
								rand = math.random(1, #packageRoutes)
							until oldPackageRouteID ~= rand
							currentPackageRouteID = rand
							currentPackageRoute = packageRoutes[rand]
							
							checkCurrentPackageDeliveryStatus()
						end
					else
						triggerServerEvent("getPackageDeliveryLocations", localPlayer, localPlayer)
					end
				elseif jobState == 2 then
					outputChatBox("["..deliveryCompanyName.."] No te olvides de tu entrega en la dirección: "..currentPackageRoute[4].."!", 255, 255, 255, true)
				end
			else
				outputChatBox("["..deliveryCompanyName.."] Este vehículo no tiene paquetes, ¡necesita reabastecimiento!", 255, 255, 255)
				createRestockPackagesMarker()
			end
			
			createRemoveFinishPackagesMarker()
		end
	end
end

function createRestockPackagesMarker()
	if jobState > 0 then
		if not restockMarker then
			restockMarker = createMarker(-29.858423233032, -1123.4520263672, 1, "checkpoint", 5, 255, 200, 0, 150)
			addEventHandler("onClientMarkerHit", restockMarker, restockPackageVehicle)
		end
	end
end

function restockPackageVehicle(thePlayer)
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle and localPlayer == thePlayer and isPackageVehicle(vehicle, localPlayer) and getElementAlpha(source) > 0 then
		packageRestockTimer = setTimer(function()
			if restockMarker and isElement(restockMarker) then destroyElement(restockMarker) end
			restockMarker = false
			
			if vehicle and isElement(vehicle) then
				triggerServerEvent("restockMyPackageVehicle", localPlayer, localPlayer, vehicle)
			end
		end, 5000, 1)
		outputChatBox("["..deliveryCompanyName.."] Espera un momento mientras se reabastece tu vehículo de entrega.", 255, 255, 255, true )
		if not isEventHandlerAdded("onClientMarkerLeave", restockMarker, checkWaitAtPackageRestock) then
			addEventHandler("onClientMarkerLeave", restockMarker, checkWaitAtPackageRestock)
		end
	end
end

function checkWaitAtPackageRestock(thePlayer)
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle and thePlayer == localPlayer and getVehicleController(vehicle) == localPlayer and isPackageVehicle(vehicle, localPlayer) then
		if getElementData(vehicle, "packagecount") and getElementData(vehicle, "packagecount") < 1 then
			outputChatBox("["..deliveryCompanyName.."] No esperaste en el punto de reabastecimiento.", 255, 0, 0)
			if packageRestockTimer then
				if isTimer(packageRestockTimer) then
					killTimer(packageRestockTimer)
				end
				packageRestockTimer = nil
			end
		end
	end
end

function createRemoveFinishPackagesMarker()
	if jobState == 1 then
		if not finishMarker then
			finishMarker = createMarker(-63.062629699707, -1110.8634033203, 1, "checkpoint", 5, 255, 0, 0, 150)
			setMarkerIcon(finishMarker, "finish")
			addEventHandler("onClientMarkerHit", finishMarker, endPackageDelivery)
		end
	end
end

function endPackageDelivery(thePlayer)
	if thePlayer == localPlayer then
		if jobState > 0 then
			local vehicle = getPedOccupiedVehicle(localPlayer)
			if vehicle and getVehicleController(vehicle) == localPlayer and isPackageVehicle(vehicle, localPlayer) then
				-- añade una verificación de salud para la bicicleta aquí
				triggerServerEvent("finishPackageDelivery", localPlayer, localPlayer, vehicle)
				stopPackageDeliveryJob()
			else			
				outputChatBox("["..deliveryCompanyName.."] Debes estar ocupando un vehículo de entrega para completar tu entrega.", 255, 0, 0, true ) -- Tipo de vehículo incorrecto
			end
		end
	end
end

function arriveAtPackageDelivery(thePlayer)
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if thePlayer == localPlayer and vehicle and getVehicleController(vehicle) == localPlayer and isPackageVehicle(vehicle, localPlayer) then		
		if not isEventHandlerAdded("onClientMarkerHit", packageDoorMarker, waitAtPackageDeliveryInterior) then
			outputChatBox("["..deliveryCompanyName.."] Entrega el paquete en el interior marcado.", 255, 255, 255, true )
			local x, y, z = currentPackageRoute[1], currentPackageRoute[2], currentPackageRoute[3]
			packageDoorMarker = createMarker(x, y, z, "checkpoint", 1, 0, 0, 255, 150)
			jobState = 3
			addEventHandler("onClientMarkerHit", packageDoorMarker, waitAtPackageDeliveryInterior)
			
			packageReady = true
		end
	end
end

function waitAtPackageDeliveryInterior(thePlayer)
	if packageDoorMarker and thePlayer == localPlayer then
		if getPedOccupiedVehicle(thePlayer) then
			outputChatBox("¡Debes estar a pie para entregar el paquete!", 255, 0, 0)
		else
			packageDeliveryStopTimer = setTimer(nextPackageDeliveryCheckpoint, 5000, 1)
			outputChatBox("["..deliveryCompanyName.."] Espera un momento mientras se procesa tu paquete.", 255, 255, 255, true )
			addEventHandler("onClientMarkerLeave", packageDoorMarker, checkWaitAtPackageDelivery)
		end
	end
end

function checkWaitAtPackageDelivery(thePlayer)
	if thePlayer == localPlayer then
		outputChatBox("["..deliveryCompanyName.."] No esperaste en la puerta para entregar el paquete.", 255, 255, 255)
		if packageDeliveryStopTimer then
			killTimer(packageDeliveryStopTimer)
			packageDeliveryStopTimer = nil
		end
		removeEventHandler("onClientMarkerLeave", source, checkWaitAtPackageDelivery)
	end
end

function nextPackageDeliveryCheckpoint()
	packageDeliveryStopTimer = nil
	if jobState == 3 then
		if packageDeliveryMarker and packageDoorMarker and packageDeliveryBlip and isElement(packageDeliveryMarker) and isElement(packageDeliveryBlip) and isElement(packageDoorMarker) then
			destroyElement(packageDeliveryMarker)
			packageDeliveryMarker = false
			
			destroyElement(packageDoorMarker)
			packageDoorMarker = false
			
			destroyElement(packageDeliveryBlip)
			packageDeliveryBlip = false
			
			currentPackageRoute = false
			oldPackageRouteID = currentPackageRouteID
		end
		
		jobState = 1
		
		triggerServerEvent("savePackageDeliveryProgress", localPlayer, localPlayer)
	end
end

function loadNewCheckpointPackageJob()	
	checkCurrentPackageDeliveryStatus()
end
addEvent("loadNewCheckpointPackageJob", true)
addEventHandler("loadNewCheckpointPackageJob", root, loadNewCheckpointPackageJob)
