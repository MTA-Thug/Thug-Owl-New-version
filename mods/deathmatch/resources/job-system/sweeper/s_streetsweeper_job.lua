function giveTruckingMoney(wage)
	exports.global:giveMoney(source, wage)
end
addEvent("giveTruckingMoney", true)
addEventHandler("giveTruckingMoney", root, giveTruckingMoney)

function respawnTruck(vehicle)
	removePedFromVehicle(source, vehicle)
	respawnVehicle(vehicle)
	setVehicleLocked(vehicle, false)
end
addEvent("respawnTruck", true)
addEventHandler("respawnTruck", root, respawnTruck)

function playerQuitJob()
	exports.anticheat:changeProtectedElementDataEx(source, "job", 0, true)
end
addEvent("quitjob", true)
addEventHandler("quitjob", root, playerQuitJob)