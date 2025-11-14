local endScooterRentalsTimers = {}
local currentTempCount = 90000

function spawnRentedScooter(hours)
	if not client then return end
	
	if not exports["global"]:takeMoney(client, hours*hourlyPrice) then
		outputChatBox(outputNotEnoughMoneyText, client, 255, 0, 0)
		return
	end
	
	if isTimer(endScooterRentalsTimers[client]) then
		outputChatBox(alreadyRentingText, client, 255, 0, 0)
		return
	end
	
	local x, y, z = getElementPosition(client)
	local _, _, r = getElementRotation(client)
	local scooter = createVehicle(448, x, y, z, 0, 0, r-180, "RENTAL")
	if not scooter then		
		outputChatBox(errorText, client, 255, 0, 0)
		return
	end

	setVehicleColor(scooter, 0, 3, 0, 0)
	
	currentTempCount = currentTempCount + 1
	local dbid = (-currentTempCount)
	exports.pool:allocateElement(scooter, dbid)
	
	setVehicleEngineState(scooter, true)
	setVehicleFuelTankExplodable(scooter, false)
	setVehicleOverrideLights(scooter, 1)
	
	if scooterShopID then
		exports[anticheatRes]:changeProtectedElementDataEx(scooter, "vehicle_shop_id", scooterShopID, true)
		exports[vehicleRes]:loadCustomVehProperties(dbid, scooter)
	end
	
	-- determines that it's a rental e-scooter
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "rental_scooter", client)

	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "dbid", dbid)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "odometer", 0, true)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "oldx", x, false)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "oldy", y, false)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "oldz", z, false)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "fuel", 100, true)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "Impounded", 0)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "engine", 1, false)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "faction", -1)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "owner", -1, false)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "job", 0, true)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "handbrake", 0, false)
	exports[anticheatRes]:changeProtectedElementDataEx(scooter, "haskeys", 0, true)
	
	warpPedIntoVehicle(client, scooter, 0)
	exports[anticheatRes]:changeProtectedElementDataEx(client, "realinvehicle", 1, false)
	
	outputChatBox(string.format(rentScooterText1, hours), client, 0, 255, 0)
	outputChatBox(rentScooterText2, client, 0, 255, 0)
	exports["item-system"]:giveItem(client, 171, dbid)
	
	exports.bank:giveBankMoney(exports.factions:getFactionFromID(SAPTFactionID), hours*hourlyPrice)
	exports.bank:addBankTransactionLog(getElementData(client, "dbid"), -SAPTFactionID, hours*hourlyPrice, 2, "Scooter Rental")
	
	-- return automatically after x hours
	endScooterRentalsTimers[client] = setTimer(function(veh, player)
		local helmetCharge = false
		if player and isElement(player) and exports["item-system"]:takeItem(player, 171, dbid) then
			-- all good
		else
			exports["bank"]:takeBankMoney(player, 50)
			helmetCharge = true
		end
		
		destroyElement(veh)
		endScooterRentalsTimers[player]= nil
		outputChatBox(autoPickupText, player, 222, 120, 31)
		
		if helmetCharge then
			outputChatBox(noReturnHelmetText, player, 255, 0, 0)
		end
	end, (1000 * 60 * 60) * hours, 1, scooter, client)
end
addEvent("spawnRentedScooter", true)
addEventHandler("spawnRentedScooter", root, spawnRentedScooter)

addEventHandler("onElementDestroy", root, function()
	if getElementType(source) ~= "vehicle" then return end
	local rentalScooterOwner = getElementData(source, "rental_scooter")
	if not rentalScooterOwner then return end

	if isTimer(endScooterRentalsTimers[rentalScooterOwner]) then
		killTimer(endScooterRentalsTimers[rentalScooterOwner])
		endScooterRentalsTimers[rentalScooterOwner] = nil
	end
end)

function returnRentedScooter(scooterVehicle)
	if not client then return end
	if not isElement(scooterVehicle) then return end
	if getPedOccupiedVehicle(client) ~= scooterVehicle then
		return outputChatBox(notOnScooterText, client, 255, 0, 0)
	end

	local rentalScooterOwner = getElementData(scooterVehicle, "rental_scooter")
	if not rentalScooterOwner then
		return outputChatBox(scooterNotRentalText, client, 255, 0, 0)
	end

	if rentalScooterOwner ~= client then
		return outputChatBox(notRenterText, client, 255, 0, 0)
	end
	
	if client and isElement(client) and exports["item-system"]:takeItem(client, 171, dbid) then
		-- all good
	else
		exports["bank"]:takeBankMoney(client, 50)
		helmetCharge = true
	end
	
	destroyElement(scooterVehicle)
	outputChatBox(returnScooterText, client, 0, 255, 0)
	
	if helmetCharge then
		outputChatBox(noReturnHelmetText, player, 255, 0, 0)
	end
end
addEvent("returnRentedScooter", true)
addEventHandler("returnRentedScooter", root, returnRentedScooter)

function deleteRentedScooterQuit()
	-- find scooter rented by player (max 1)
	for _, scooter in pairs(getElementsByType("vehicle")) do
		local rentalScooter = getElementData(scooter, "rental_scooter")
		if rentalScooter == source then
			destroyElement(scooter)
			
			if source and exports["item-system"]:takeItem(source, 171, dbid) then
				-- all good
			else
				exports["bank"]:takeBankMoney(source, 50)
			end
	
			break
		end
	end
end
addEventHandler("onPlayerQuit", root, deleteRentedScooterQuit)
addEventHandler("onPlayerChangeCharacter", root, deleteRentedScooterQuit)

function despawnRentedScooterCommand(player)
    local rentedScooter = nil
    local scooterDBID = nil
    for _, vehicle in pairs(getElementsByType("vehicle")) do
        local rentalScooterOwner = getElementData(vehicle, "rental_scooter")
        if rentalScooterOwner == player then
            rentedScooter = vehicle
            scooterDBID = getElementData(vehicle, "dbid")
            break
        end
    end

    if not rentedScooter then
        outputChatBox(notRenterText, player, 255, 0, 0)
        return
    end

    if isTimer(endScooterRentalsTimers[player]) then
        killTimer(endScooterRentalsTimers[player])
        endScooterRentalsTimers[player] = nil
    end
    local itemRemoved = exports["item-system"]:takeItem(player, 171, scooterDBID)
    if not itemRemoved then
        exports["bank"]:takeBankMoney(player, 50)
        outputChatBox(noReturnHelmetText, player, 255, 0, 0)
    end

    destroyElement(rentedScooter)
    outputChatBox(returnScooterText, player, 0, 255, 0)
end

addCommandHandler("desre", despawnRentedScooterCommand)