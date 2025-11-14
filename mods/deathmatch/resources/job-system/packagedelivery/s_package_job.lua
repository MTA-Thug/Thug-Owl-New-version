function getPackageDeliveryLocations(thePlayer)
	local locations = {}
	local locationcount = 1
	for k, v in pairs(getElementsByType("interior")) do
		local status = getElementData(v, "status")
		local entrance = getElementData(v, "entrance")
		local dbid = getElementData(v, "dbid")
		local name = getElementData(v, "name")
		
		if status then
			--if status[1] and (tonumber(status[1]) == 0 or tonumber(status[1]) == 3) and status[4] ~= 0 and status[4] ~= -1 and getElementDimension(v) == 0 then
			if status[1] and (tonumber(status[1]) == 0 or tonumber(status[1]) == 1 or tonumber(status[1]) == 3) and status[4] ~= 0 and status[4] ~= -1 and (entrance[5] == 0) and getElementData(v, "related") == 0 then
				local x, y, z = getElementPosition(v)
				locations[locationcount] = {}
				locations[locationcount] = {entrance[1], entrance[2], entrance[3], name}
				
				locationcount = locationcount + 1
			end
		end
	end
	
	--outputDebugString(inspect(locations))
	
	triggerClientEvent(thePlayer, "receivePackageRoutes", thePlayer, locations)
end
addEvent("getPackageDeliveryLocations", true)
addEventHandler("getPackageDeliveryLocations", root, getPackageDeliveryLocations)

function restorePackageDeliveryJob()
	if getElementData(source, "job") == 1 then
		triggerClientEvent(source, "displayPackageDeliveryJob", source)
	end
end
addEvent("restoreJob", true)
addEventHandler("restoreJob", root, restorePackageDeliveryJob)

local packageBoxes = {}
function carryPackageBox(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		if not packageBoxes[thePlayer] then
			setPedAnimation(thePlayer, "CARRY", "crry_prtial", 1, false, false, false, true, 250, false)
			packageBoxes[thePlayer] = createObject(1271, 0, 0, 0)

			setElementCollisionsEnabled(packageBoxes[thePlayer], false)
			exports.pAttach:attach(packageBoxes[thePlayer], thePlayer, "backpack", 0.3, 0.55, 0, 0, 90, 0)
			
			local currentCount = getElementData(theVehicle, "packagecount") or 1
			setElementData(theVehicle, "packagecount", currentCount - 1, true)
		end
	end
end
addEvent("carryPackageBox", true)
addEventHandler("carryPackageBox", root, carryPackageBox)

function removePackageBox(thePlayer)
	if thePlayer and packageBoxes[thePlayer] then
		setPedAnimation(thePlayer, "CARRY", "crry_prtial", 1, false, true, true, false, 250, true)
		destroyElement(packageBoxes[thePlayer])
		packageBoxes[thePlayer] = nil
	end
end
addEvent("removePackageBox", true)
addEventHandler("removePackageBox", root, removePackageBox)

function restockMyPackageVehicle(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		local randomPackages = math.random(getVehicleMaxDeliveries(theVehicle)/2, getVehicleMaxDeliveries(theVehicle)) -- cantidad aleatoria de paquetes
		
		outputChatBox("["..deliveryCompanyName.."] ¡Tu vehículo de entrega ha sido cargado con "..randomPackages.." paquetes!", thePlayer, 0, 255, 0)
		 
		if setElementData(theVehicle, "packagecount", randomPackages, true) then
			getPackageDeliveryLocations(thePlayer)
		end
	end
end
addEvent("restockMyPackageVehicle", true)
addEventHandler("restockMyPackageVehicle", root, restockMyPackageVehicle)

local packageRuns = {}
local packageWages = {}

local packagePay = 30

function savePackageDeliveryProgress(thePlayer)
	if not packageRuns[thePlayer] and not packageWages[thePlayer] then
		packageRuns[thePlayer] = 0
		packageWages[thePlayer] = 0
	end
	
	packageRuns[thePlayer] = packageRuns[thePlayer] + 1
	packageWages[thePlayer] = tonumber(packageWages[thePlayer]) + packagePay
	removePackageBox(thePlayer)
	
	outputChatBox("["..deliveryCompanyName.."] Has completado " .. packageRuns[thePlayer] .. " entregas de paquetes.", thePlayer, 0, 255, 0)
	
	triggerClientEvent(thePlayer, "loadNewCheckpointPackageJob",  thePlayer)
end
addEvent("savePackageDeliveryProgress", true)
addEventHandler("savePackageDeliveryProgress", root, savePackageDeliveryProgress)

function finishPackageDelivery(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		if packageRuns[thePlayer] and packageWages[thePlayer] then
			if tonumber(packageWages[thePlayer]) > 0 then
				local wage = tonumber(packageWages[thePlayer])
				
				outputChatBox("["..deliveryCompanyName.."] Has completado "..packageRuns[thePlayer].." entregas de paquetes.", thePlayer, 255, 255, 255)
				outputChatBox("["..deliveryCompanyName.."] Has ganado: #00FF00$"..exports.global:formatMoney(wage)..".", thePlayer, 255, 255, 255, true)

				exports.global:giveMoney(thePlayer, wage or 0)
				
				exports["job-system-xp"]:givePlayerJobXP(thePlayer, 1, packageRuns[thePlayer] * 5)
				
				local thefaction = exports.pool:getElement("team", 27)
				if thefaction then
					local factionTake = packageRuns[thePlayer] * 60
					if exports["bank"]:giveBankMoney(thefaction, factionTake) then
						outputDebugString("[BANK] Enviado "..exports["global"]:formatMoney(factionTake).." al banco de la facción de entrega.")
						exports["bank"]:addBankTransactionLog(getElementData(thePlayer,"dbid"), -27, factionTake, 5, "Pago por entrega - "..packageRuns[thePlayer].."")
						
						mQuery1 = mysql:query_free("UPDATE settings SET value = value + "..packageRuns[thePlayer].." WHERE name='packagesDelivered'")
					end
				end
			end
		end
		
		exports['anticheat']:changeProtectedElementDataEx(thePlayer, "realinvehicle", 0, false)
		exports['anticheat']:changeProtectedElementDataEx(thePlayer, "seatbelt", false, false)
		local _, vehType = isPackageVehicle(theVehicle, thePlayer)
		if vehType == "job" then
			respawnVehicle(theVehicle)
		end
		
		removePedFromVehicle(thePlayer, theVehicle)
		setVehicleLocked(theVehicle, false)
		setElementVelocity(theVehicle,0,0,0)
		
		setElementData(theVehicle, "packagecount", 0, true)
		
		triggerClientEvent(thePlayer, "displayPackageDeliveryJob", thePlayer)
		
		packageRuns[thePlayer] = nil
		packageWages[thePlayer] = nil
	end
end
addEvent("finishPackageDelivery", true)
addEventHandler("finishPackageDelivery", root, finishPackageDelivery)
