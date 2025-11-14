function restoreJobsOnRestart()
	setTimer(function()
		for k, v in pairs(getElementsByType("player")) do
			local job = getElementData(v, "job")
			if job and job == 7 then
				triggerClientEvent("displayPizzaDeliveryJob", v)
			end
		end
	end, 1000, 1)
end
addEventHandler("onResourceStart", resourceRoot, restoreJobsOnRestart)

function getPizzaDeliveryLocations(thePlayer)
	local locations = {}
	local locationcount = 0
	for k, v in pairs(getElementsByType("interior")) do
		local status = getElementData(v, "status")
		local entrance = getElementData(v, "entrance")
		local dbid = getElementData(v, "dbid")
		local name = getElementData(v, "name")
		
		if status then
			if not status.disabled and status.faction == 0 and status.owner == -1 and (status.type == 0 or status.type == 3) and not string.find(string.lower(name), "garage") then
				locationcount = locationcount + 1
				
				local x, y, z = getElementPosition(v)
				locations[locationcount] = {}
				locations[locationcount] = {entrance.x, entrance.y, entrance.z, name}
			end
		end
	end
	
	if locationcount > 0 then
		triggerClientEvent(thePlayer, "receivePizzaRoutes", thePlayer, locations)
	else
		exports.hud:sendBottomNotification(thePlayer, "Repartidor de pizzas", "No hay ubicaciones disponibles para entregar, lo siento.", "error")
	end
end
addEvent("getPizzaDeliveryLocations", true)
addEventHandler("getPizzaDeliveryLocations", root, getPizzaDeliveryLocations)

function restorePizzaDeliveryJob()
	if getElementData(source, "job") == 7 then
		triggerClientEvent(source, "displayPizzaDeliveryJob", source)
	end
end
addEvent("restorePizzaDeliveryJobEvent", true)
addEventHandler("restorePizzaDeliveryJobEvent", root, restorePizzaDeliveryJob)

local pizzaBoxes = {}
function carryPizzaBox(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		if not pizzaBoxes[thePlayer] then
			setPedAnimation(thePlayer, "CARRY", "crry_prtial", 1, false, false, false, true, 250, false)
			pizzaBoxes[thePlayer] = createObject(1582, 0, 0, 0)
			setElementData(pizzaBoxes[thePlayer], "objectID", 60078, true)
			setElementCollisionsEnabled(pizzaBoxes[thePlayer], false)
			exports.pAttach:attach(pizzaBoxes[thePlayer], thePlayer, "backpack", 0.0, 0.55, 0, 0, 90, 0)
			
			local currentCount = getElementData(theVehicle, "pizzacount") or 1
			setElementData(theVehicle, "pizzacount", currentCount - 1, true)
		end
	end
end
addEvent("carryPizzaBox", true)
addEventHandler("carryPizzaBox", root, carryPizzaBox)

function removePizzaBox(thePlayer)
	if thePlayer and pizzaBoxes[thePlayer] then
		setPedAnimation(thePlayer, "CARRY", "crry_prtial", 1, false, true, true, false, 250, true)
		if isElement(pizzaBoxes[thePlayer]) then destroyElement(pizzaBoxes[thePlayer]) end
		pizzaBoxes[thePlayer] = nil
	end
end
addEvent("removePizzaBox", true)
addEventHandler("removePizzaBox", root, removePizzaBox)

function restockMyPizzaVehicle(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		local randomPizzas = math.random(5, 14) -- cantidad aleatoria de pizzas
		outputChatBox("¡Tu vehículo de entrega de pizzas ha sido cargado con "..randomPizzas.." pizzas!", thePlayer, 0, 255, 0)
		 
		if setElementData(theVehicle, "pizzacount", randomPizzas, true) then
			getPizzaDeliveryLocations(thePlayer)
		end
	end
end
addEvent("restockMyPizzaVehicle", true)
addEventHandler("restockMyPizzaVehicle", root, restockMyPizzaVehicle)

local pizzaRuns = {}
local pizzaTips = {}
local pizzaWages = {}

function savePizzaDeliveryProgress(thePlayer, pay, tip)
	if not pizzaRuns[thePlayer] and not pizzaWages[thePlayer] and not pizzaTips[thePlayer] then
		pizzaRuns[thePlayer] = 0
		pizzaWages[thePlayer] = 0
		pizzaTips[thePlayer] = 0
	end
	
	if tip > 0 then
		outputChatBox("¡Recibiste una propina de $"..tip.."!", thePlayer, 0, 255, 0)
	end
	
	pizzaRuns[thePlayer] = pizzaRuns[thePlayer] + 1
	pizzaWages[thePlayer] = tonumber(pizzaWages[thePlayer]) + tonumber(pay)
	pizzaTips[thePlayer] = tonumber(pizzaTips[thePlayer]) + tonumber(tip)
	
	removePizzaBox(thePlayer)
	
	outputChatBox("[Just Pizzas] Has completado " .. pizzaRuns[thePlayer] .. " entregas de pizza.", thePlayer, 0, 255, 0)
	
	triggerClientEvent(thePlayer, "loadNewCheckpointPizzaJob",  thePlayer)
end
addEvent("savePizzaDeliveryProgress", true)
addEventHandler("savePizzaDeliveryProgress", root, savePizzaDeliveryProgress)

function finishPizzaDelivery(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		if pizzaRuns[thePlayer] and pizzaWages[thePlayer] then
			if tonumber(pizzaWages[thePlayer]) > 0 then
				local cut = .65
				local wage = tonumber(pizzaWages[thePlayer])
				local factionTake = math.floor( wage * cut )
				local playerTake = wage - factionTake
				
				outputChatBox("[Just Pizzas] Has recogido $"..exports.global:formatMoney(wage).." por "..pizzaRuns[thePlayer].." entregas de pizza.", thePlayer, 255, 255, 255)
				outputChatBox("[Just Pizzas] Después de los gastos del negocio, has ganado: #00FF00$"..exports.global:formatMoney(playerTake)..".", thePlayer, 255, 255, 255, true)
				if pizzaTips[thePlayer] and pizzaTips[thePlayer] > 0 then
					outputChatBox("[Just Pizzas] ¡También recibiste $"..pizzaTips[thePlayer].." en propinas!", thePlayer, 255, 255, 255, true)
				end
				exports.global:giveMoney(thePlayer, playerTake + pizzaTips[thePlayer] or 0)
				
				--exports["job-system-xp"]:givePlayerJobXP(thePlayer, 8, pizzaRuns[thePlayer] * 5)
				
				local thefaction = exports.pool:getElement("team", 65)
				if thefaction then
					if exports["bank"]:giveBankMoney(thefaction, factionTake) then
						outputDebugString("[BANK] Enviado "..exports["global"]:formatMoney(factionTake).." al banco de la facción de pizza.")
						exports["bank"]:addBankTransactionLog(getElementData(thePlayer,"dbid"), -65, factionTake, 5, "Pago de Entrega de Pizza - "..pizzaRuns[thePlayer].."")
						
						mQuery1 = mysql:query_free("UPDATE settings SET value = value + "..pizzaRuns[thePlayer].." WHERE name='pizzasDelivered'")
					end
				end
			end
		end
		
		exports['anticheat']:changeProtectedElementDataEx(thePlayer, "realinvehicle", 0, false)
		exports['anticheat']:changeProtectedElementDataEx(thePlayer, "seatbelt", false, false)
		local _, vehType = isPizzaVehicle(theVehicle, thePlayer)
		if vehType == "job" then
			respawnVehicle(theVehicle)
		end
		
		removePedFromVehicle(thePlayer, theVehicle)
		setVehicleLocked(theVehicle, false)
		setElementVelocity(theVehicle,0,0,0)
		
		setElementData(theVehicle, "pizzacount", 0, true)
		
		triggerClientEvent(thePlayer, "displayPizzaDeliveryJob", thePlayer)
		
		pizzaRuns[thePlayer] = nil
		pizzaWages[thePlayer] = nil
		pizzaTips[thePlayer] = nil
	end
end
addEvent("finishPizzaDelivery", true)
addEventHandler("finishPizzaDelivery", root, finishPizzaDelivery)
