--------------- SETUP -----------------------------
local pizzaBlip, pizzaDeliveryBlip
local restockMarker, pizzaRestockTimer
local finishMarker
local pizzaDeliveryMarker, pizzaDoorMarker
local pizzaDeliveryStopTimer
local jobState = 0
local pizzaReady = false
local pizzaRoutes = false
local currentPizzaRoute = false
local currentPizzaRouteID = -1
local oldPizzaRouteID = false
local oldPizzaRoute = -1

function stopPizzaDeliveryJob()
	jobState = 0
	
	pizzaRoutes = false
	currentPizzaRoute = false
	oldPizzaRouteID = false
	pizzaReady = false
	
	if pizzaBlip and isElement(pizzaBlip) then
		destroyElement(pizzaBlip)
		pizzaBlip = nil
	end
	
	if pizzaDeliveryBlip and isElement(pizzaDeliveryBlip) then
		destroyElement(pizzaDeliveryBlip)
		pizzaDeliveryBlip = nil
	end
	
	if restockMarker and isElement(restockMarker) then
		destroyElement(restockMarker)
		restockMarker = nil
	end
	
	if finishMarker and isElement(finishMarker) then
		destroyElement(finishMarker)
		finishMarker = nil
	end
	
	if pizzaDeliveryMarker and isElement(pizzaDeliveryMarker) then
		destroyElement(pizzaDeliveryMarker)
		pizzaDeliveryMarker = nil
	end
	
	if pizzaDoorMarker and isElement(pizzaDoorMarker) then
		destroyElement(pizzaDoorMarker)
		pizzaDoorMarker = nil
	end
end
addEventHandler("onClientChangeChar", root, stopPizzaDeliveryJob)
addEvent("stopPizzaDeliveryJob", true)
addEventHandler("stopPizzaDeliveryJob", root, stopPizzaDeliveryJob)

function displayPizzaDeliveryJob(newJob)
	if (jobState==0) then
		jobState = 1
		
		pizzaBlip = createBlip(1315.3779296875, -897.6826171875, 39.578125, 29, 15, 255, 255, 255)
		
		if (newJob) then
			exports.hud:sendBottomNotification(localPlayer, "Repartidor de Pizzas", "Acércate al blip en tu radar y utiliza el vehículo de entrega de pizzas para comenzar tu trabajo.", "info")
		else
			exports.hud:sendBottomNotification(localPlayer, "Repartidor de Pizzas", "Recuerda que puedes recoger trabajo como repartidor de pizzas siempre que necesites dinero.", "money")
		end
	end
end
addEvent("displayPizzaDeliveryJob", true)
addEventHandler("displayPizzaDeliveryJob", root, displayPizzaDeliveryJob)

function receivePizzaRoutes(routes)
	if routes then
		pizzaRoutes = routes
		
		checkCurrentPizzaDeliveryStatus()
	end
end
addEvent("receivePizzaRoutes", true)
addEventHandler("receivePizzaRoutes", root, receivePizzaRoutes)
--------------- CONFIGURACIÓN -----------------------------

function onPizzaVehicleEnter(thePlayer, seat)
	if thePlayer == localPlayer and seat == 0 and isPizzaVehicle(source, thePlayer) then
		if restockMarker then
			setElementAlpha(restockMarker, 255)
		end
		if finishMarker then
			setElementAlpha(finishMarker, 255)
		end
		
		checkCurrentPizzaDeliveryStatus()
	end
end
addEventHandler("onClientVehicleEnter", root, onPizzaVehicleEnter)

function onPizzaVehicleExit(thePlayer, seat)
	if thePlayer == localPlayer and seat == 0 and isPizzaVehicle(source, thePlayer) then
		if restockMarker then
			setElementAlpha(restockMarker, 0)
		end
		if finishMarker then
			setElementAlpha(finishMarker, 0)
		end
		
		if pizzaReady then
			triggerServerEvent("carryPizzaBox", localPlayer, localPlayer, source)
			pizzaReady = false
		end
	end
end
addEventHandler("onClientVehicleExit", root, onPizzaVehicleExit)

function checkCurrentPizzaDeliveryStatus()
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle then
		if getElementData(localPlayer, "job") == 7 then
			local currentPizzaCount = getElementData(vehicle, "pizzacount")
			if currentPizzaCount and currentPizzaCount > 0 then
				if jobState == 1 then
					if pizzaRoutes and #pizzaRoutes > 0 then
						if currentPizzaRoute then
							local x, y, z = currentPizzaRoute[1], currentPizzaRoute[2], currentPizzaRoute[3]
							
							pizzaDeliveryBlip = createBlip(x, y, z, 0, 2, 255, 200, 0)
							pizzaDeliveryMarker = createMarker(x, y, z, "checkpoint", 25, 255, 200, 0, 150)
							addEventHandler("onClientMarkerHit", pizzaDeliveryMarker, arriveAtPizzaDelivery)
							addEventHandler("onClientMarkerLeave", pizzaDeliveryMarker, arriveAtPizzaDelivery)
									
							if not oldPizzaRouteID then
								outputChatBox("[Just Pizzas] Conduce hasta el blip para completar tu primera entrega en la dirección: "..currentPizzaRoute[4]..".", 255, 255, 255, true)
							else
								outputChatBox("[Just Pizzas] Conduce hasta el siguiente blip para completar tu próxima entrega en la dirección: "..currentPizzaRoute[4]..".", 255, 255, 255, true)
							end
							
							jobState = 2
							oldPizzaRouteID = currentPizzaRouteID
						else
							local rand = false
							
							local attempts = 0
							repeat
								attempts = attempts + 1
								rand = math.random(1, #pizzaRoutes)
							until oldPizzaRouteID ~= rand or attempts == 10 
							
							if attempts == 10 then
								outputChatBox("[Just Pizzas] Parece que se acabaron las direcciones, ¡es hora de regresar a la tienda!", 255, 255, 255, true)
								return
							end
							
							currentPizzaRouteID = rand
							currentPizzaRoute = pizzaRoutes[rand]
							
							checkCurrentPizzaDeliveryStatus()
						end
					else
						triggerServerEvent("getPizzaDeliveryLocations", localPlayer, localPlayer)
					end
				elseif jobState == 2 then
					outputChatBox("[Just Pizzas] No olvides tu entrega en la dirección: "..currentPizzaRoute[4].."!", 255, 255, 255, true)
				end
			else
				outputChatBox("[Just Pizzas] Este vehículo no tiene pizzas y necesita reabastecimiento!", 255, 255, 255)
				createRestockPizzasMarker()
			end
			
			createRemoveFinishPizzasMarker()
		end
	end
end

function createRestockPizzasMarker()
	if jobState > 0 then
		if not restockMarker then
			restockMarker = createMarker(1316.0732421875, -874.451171875, 39.578125, "checkpoint", 5, 255, 200, 0, 150)
			addEventHandler("onClientMarkerHit", restockMarker, restockPizzaVehicle)
		end
	end
end

function restockPizzaVehicle(thePlayer)
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle and localPlayer == thePlayer and isPizzaVehicle(vehicle, localPlayer) and  getElementAlpha(source) > 0 then
		pizzaRestockTimer = setTimer(function()
			if restockMarker and isElement(restockMarker) then destroyElement(restockMarker) end
			restockMarker = false
			
			if vehicle and isElement(vehicle) then
				triggerServerEvent("restockMyPizzaVehicle", localPlayer, localPlayer, vehicle)
			end
		end, 5000, 1)
		outputChatBox("[Just Pizzas] Espera un momento mientras tu vehículo de entrega de pizzas es reabastecido.", 255, 255, 255, true )
		if not isEventHandlerAdded("onClientMarkerLeave", restockMarker, checkWaitAtPizzaRestock) then
			addEventHandler("onClientMarkerLeave", restockMarker, checkWaitAtPizzaRestock)
		end
	end
end

function checkWaitAtPizzaRestock(thePlayer)
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle and thePlayer == localPlayer and getVehicleController(vehicle) == localPlayer and isPizzaVehicle(vehicle, localPlayer) then
		if getElementData(vehicle, "pizzacount") and getElementData(vehicle, "pizzacount") < 1 then
			outputChatBox("[Just Pizzas] No esperaste en el punto de reabastecimiento.", 255, 0, 0)
			if pizzaRestockTimer then
				if isTimer(pizzaRestockTimer) then
					killTimer(pizzaRestockTimer)
				end
				pizzaRestockTimer = nil
			end
		end
	end
end

function createRemoveFinishPizzasMarker()
	if jobState == 1 then
		if not finishMarker then
			finishMarker = createMarker(1307.9091796875, -873.744140625, 39.578125, "checkpoint", 5, 255, 0, 0, 150)
			setMarkerIcon(finishMarker, "finish")
			addEventHandler("onClientMarkerHit", finishMarker, endPizzaDelivery)
		end
	end
end

function endPizzaDelivery(thePlayer)
	if thePlayer == localPlayer then
		if jobState > 0 then
			local vehicle = getPedOccupiedVehicle(localPlayer)
			if vehicle and getVehicleController(vehicle) == localPlayer and isPizzaVehicle(vehicle, localPlayer) then
				-- agrega una verificación de salud para la bicicleta aquí
				triggerServerEvent("finishPizzaDelivery", localPlayer, localPlayer, vehicle)
				stopPizzaDeliveryJob()
			else			
				outputChatBox("[Just Pizzas] Debes estar en un vehículo de entrega de pizzas para completar tu entrega de pizzas.", 255, 0, 0, true ) -- Tipo de vehículo incorrecto
			end
		end
	end
end

function arriveAtPizzaDelivery(thePlayer)
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if thePlayer == localPlayer and vehicle and getVehicleController(vehicle) == localPlayer and isPizzaVehicle(vehicle, localPlayer) then		
		if not isEventHandlerAdded("onClientMarkerHit", pizzaDoorMarker, waitAtPizzaDeliveryInterior) then
			outputChatBox("[Just Pizzas] Entrega la pizza en el interior marcado.", 255, 255, 255, true )
			local x, y, z = currentPizzaRoute[1], currentPizzaRoute[2], currentPizzaRoute[3]
			pizzaDoorMarker = createMarker(x, y, z, "checkpoint", 1, 0, 0, 255, 150)
			jobState = 3
			addEventHandler("onClientMarkerHit", pizzaDoorMarker, waitAtPizzaDeliveryInterior)
			
			pizzaReady = true
		end
	end
end

function waitAtPizzaDeliveryInterior(thePlayer)
	if pizzaDoorMarker and thePlayer == localPlayer then
		if getPedOccupiedVehicle(thePlayer) then
			outputChatBox("¡Debes estar a pie para entregar la pizza!", 255, 0, 0)
		else
			pizzaDeliveryStopTimer = setTimer(nextPizzaDeliveryCheckpoint, 5000, 1)
			outputChatBox("[Just Pizzas] Espera un momento mientras se procesa tu pizza.", 255, 255, 255, true )
			addEventHandler("onClientMarkerLeave", pizzaDoorMarker, checkWaitAtPizzaDelivery)
		end
	end
end

function checkWaitAtPizzaDelivery(thePlayer)
	if thePlayer == localPlayer then
		outputChatBox("[Just Pizzas] No esperaste en la puerta para entregar la pizza.", 255, 255, 255)
		if pizzaDeliveryStopTimer then
			killTimer(pizzaDeliveryStopTimer)
			pizzaDeliveryStopTimer = nil
		end
		removeEventHandler("onClientMarkerLeave", source, checkWaitAtPizzaDelivery)
	end
end

function nextPizzaDeliveryCheckpoint()
	pizzaDeliveryStopTimer = nil
	if jobState == 3 then
		if pizzaDeliveryMarker and pizzaDoorMarker and pizzaDeliveryBlip and isElement(pizzaDeliveryMarker) and isElement(pizzaDeliveryBlip) and isElement(pizzaDoorMarker) then
			destroyElement(pizzaDeliveryMarker)
			pizzaDeliveryMarker = false
			
			destroyElement(pizzaDoorMarker)
			pizzaDoorMarker = false
			
			destroyElement(pizzaDeliveryBlip)
			pizzaDeliveryBlip = false
			
			currentPizzaRoute = false
			oldPizzaRouteID = currentPizzaRouteID
		end
		
		local pay = math.random(30, 135) -- cantidad aleatoria para pizza entre 30 y 125
		local tipAmount = 0
		local chanceOfTip = math.random(2,5) -- 1/5 de probabilidad de propina
		if chanceOfTip == 1 then
			tipAmount = math.random(10, 60)
		end
		
		jobState = 1
		
		triggerServerEvent("savePizzaDeliveryProgress", localPlayer, localPlayer, pay, tipAmount)
	end
end

function loadNewCheckpointPizzaJob()	
	checkCurrentPizzaDeliveryStatus()
end
addEvent("loadNewCheckpointPizzaJob", true)
addEventHandler("loadNewCheckpointPizzaJob", root, loadNewCheckpointPizzaJob)
