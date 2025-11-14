RCCars = {
	[1] = {
		id = 1,
		col = createColSphere(RCCarsInfo[1]["col"][1], RCCarsInfo[1]["col"][2], RCCarsInfo[1]["col"][3], RCCarsInfo[1]["col"][4]),
		car = createVehicle(RCCarsInfo[1]["car"][1], RCCarsInfo[1]["car"][2], RCCarsInfo[1]["car"][3], RCCarsInfo[1]["car"][4], RCCarsInfo[1]["car"][5], RCCarsInfo[1]["car"][6], RCCarsInfo[1]["car"][7]),
		player = false,
		ped = false,
		remote = false,
		colour = {RCCarsInfo[1]["colour"][1], RCCarsInfo[1]["colour"][2], RCCarsInfo[1]["colour"][3]},
	},
	[2] = {
		id = 2,
		col = createColSphere(RCCarsInfo[2]["col"][1], RCCarsInfo[2]["col"][2], RCCarsInfo[2]["col"][3], RCCarsInfo[2]["col"][4]),
		car = createVehicle(RCCarsInfo[2]["car"][1], RCCarsInfo[2]["car"][2], RCCarsInfo[2]["car"][3], RCCarsInfo[2]["car"][4], RCCarsInfo[2]["car"][5], RCCarsInfo[2]["car"][6], RCCarsInfo[2]["car"][7]),
		player = false,
		ped = false,
		remote = false,
		colour = {RCCarsInfo[2]["colour"][1], RCCarsInfo[2]["colour"][2], RCCarsInfo[2]["colour"][3]},
	},
	[3] = {
		id = 3,
		col = createColSphere(RCCarsInfo[3]["col"][1], RCCarsInfo[3]["col"][2], RCCarsInfo[3]["col"][3], RCCarsInfo[3]["col"][4]),
		car = createVehicle(RCCarsInfo[3]["car"][1], RCCarsInfo[3]["car"][2], RCCarsInfo[3]["car"][3], RCCarsInfo[3]["car"][4], RCCarsInfo[3]["car"][5], RCCarsInfo[3]["car"][6], RCCarsInfo[3]["car"][7]),
		player = false,
		ped = false,
		remote = false,
		colour = {RCCarsInfo[3]["colour"][1], RCCarsInfo[3]["colour"][2], RCCarsInfo[3]["colour"][3]},
	},
}

function setUpRCCar(carID)
	if carID then
		local carDetails = RCCars[carID]
		
		if carDetails then
			setVehicleDamageProof(carDetails.car, true)
			setVehicleHandling(carDetails.car, "driveType", "rwd")
			setVehicleHandling(carDetails.car, "maxVelocity", 25)
			setVehicleHandling(carDetails.car, "engineAcceleration", 5)
			setVehicleHandling(carDetails.car, "engineInertia", 3)
			
			setElementData(carDetails.car, "fuel", 100, true)
			setElementData(carDetails.car, "engine", 1, true)
			setElementData(carDetails.car, "database:id", -5000-carID, true)
			setElementData(carDetails.car, "job", 0, true)
			setElementData(carDetails.car, "owner", -1, true)
			
			setVehicleColor(carDetails.car, unpack(carDetails.colour))
			
			addEventHandler("onColShapeHit", carDetails.col, function(thePlayer, matchingDim)
				if not carDetails.player then
					RCCars[carID].player = thePlayer
					
					setElementFrozen(thePlayer, true)
					setElementPosition(thePlayer, Vector3(getElementPosition(source)))
					setElementRotation(thePlayer, 0, 0, 316)
					
					triggerClientEvent(thePlayer, "openRCGUI", thePlayer, carID)
				end
			end, false)
		end
	end
end

function enterPlayerRCFunction(thePlayer, carID)
	if thePlayer then
		if not exports["global"]:takeMoney(thePlayer, rcRacePrice) then
			outputChatBox(notEnoughMoneyText, thePlayer, 255, 0, 0)
			return
		end
		
		local carDetails = RCCars[carID]
		
		if carDetails then
			if fairFactionID then
				exports.bank:giveBankMoney(exports.factions:getFactionFromID(fairFactionID), rcRacePrice)
				exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -fairFactionID, rcRacePrice, 2, "RC Car Use")
			end
			
			setElementFrozen(carDetails.car, false)
			setElementFrozen(thePlayer, false)
						
			local playerSkin = getElementModel(thePlayer)
			local playerRotation = getPedRotation(thePlayer)
			local playerX, playerY, playerZ = getElementPosition(thePlayer)
			
			RCCars[carID].ped = createPed(playerSkin, playerX, playerY, playerZ, playerRotation)
			setElementData(RCCars[carID].ped, "name", getPlayerName(thePlayer):gsub("_", " "), true)
			setElementData(RCCars[carID].ped, "remoteControl", true, true)
			setElementInterior(RCCars[carID].ped, getElementInterior(thePlayer))
			setElementDimension(RCCars[carID].ped, getElementDimension(thePlayer))
			setPedAnimation(RCCars[carID].ped, "ped", "drive_boat", -1, true, false, false, true, 250, false)
			
			setElementData(thePlayer, "rc:ped", RCCars[carID].ped, true)
			setElementData(thePlayer, "rc:id", carID, true)
			
			setElementAlpha(thePlayer, 0)
			warpPedIntoVehicle(thePlayer, carDetails.car)
			setVehicleEngineState(carDetails.car, true)
			setElementFrozen(carDetails.car, false)
			setVehicleEngineState(carDetails.car, true)
		
			exports.global:hideAttached(thePlayer)
		end
	end
end
addEvent("enterPlayerRC", true)
addEventHandler("enterPlayerRC", root, enterPlayerRCFunction)

function removeFromRCFunction(thePlayer, carID)
	if thePlayer then
		local carDetails = RCCars[carID]
		
		if carDetails then
			respawnVehicle(carDetails.car)
			removePedFromVehicle(thePlayer)
			setElementAlpha(thePlayer, 255)
			
			setElementPosition(thePlayer, Vector3(getElementPosition(carDetails.ped)))
			setElementRotation(thePlayer, Vector3(getElementRotation(carDetails.ped)))

			setElementFrozen(thePlayer, false)
			
			destroyElement(carDetails.ped)
			--destroyElement(carDetails.remote)
			RCCars[carID].ped = nil
			--RCCars[carID].remote = nil
			RCCars[carID].player = nil
			
			setElementData(thePlayer, "rc:ped", false, true)
			setElementData(thePlayer, "rc:id", false, true)
			
			exports.global:showAttached(thePlayer)
		end
	end
end
addEvent("removeFromRC", true)
addEventHandler("removeFromRC", root, removeFromRCFunction)

function playerQuitRC()
	local rcID = getElementData(source, "rc:id")
	if rcID then
		removeFromRCFunction(source, rcID)
	end
end
addEventHandler("onCharacterChange", root, playerQuitRC)
addEventHandler("onPlayerQuit", root, playerQuitRC)

function removeFromRCCancelFunction(thePlayer, carID)
	if thePlayer then
		local carDetails = RCCars[carID]
		
		if carDetails then
			setElementPosition(thePlayer, Vector3(getElementPosition(source)))
			setElementRotation(thePlayer, 0, 0, 316)
			setElementFrozen(thePlayer, false)
			
			RCCars[carID].player = nil
		end
	end
end
addEvent("removeFromRCCancel", true)
addEventHandler("removeFromRCCancel", root, removeFromRCCancelFunction)

function initializeCars()
	for k, v in pairs(RCCars) do
		setUpRCCar(k)
	end
end
addEventHandler("onResourceStart", resourceRoot, initializeCars)

function tryEnterRC(thePlayer, seat, jacked) 
	if getElementModel(source) == 441 then
		cancelEvent()
	end
end
addEventHandler("onVehicleStartEnter", root, tryEnterRC)