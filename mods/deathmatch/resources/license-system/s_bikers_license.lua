mysql = exports.mysql

function giveBikeLicense(usingGC)
	if usingGC then
		local perk = exports.donators:getPerks(22)
		local success, reason = exports.donators:takeGC(client, perk[2])
		if success then
			exports.donators:addPurchaseHistory(client, perk[1], -perk[2])
		else
			exports.hud:sendBottomNotification(source, "Departamento de Vehículos Motorizados", "No se pudo retirar GCs de tu cuenta. Razón: "..reason..".")
			return false
		end
	end
	
	local theVehicle = getPedOccupiedVehicle(client)
	exports.anticheat:changeProtectedElementDataEx(client, "realinvehicle", 0, false)
	removePedFromVehicle(client)
	if theVehicle then
		respawnVehicle(theVehicle)
		exports.anticheat:changeProtectedElementDataEx(theVehicle, "handbrake", 1, false)
		setElementFrozen(theVehicle, true)
	end
	
	exports.anticheat:changeProtectedElementDataEx(client, "license.bike", 1)
	dbExec(exports.mysql:getConn('mta_owl'), "UPDATE characters SET bike_license='1' WHERE id = ?", getElementData(client, 'dbid'))
	exports.hud:sendBottomNotification(client, "Departamento de Vehículos Motorizados", "¡Felicidades! ¡Has aprobado tu examen de motocicleta!")
	exports.global:giveItem(client, 153, getPlayerName(client):gsub("_"," "))
	executeCommandHandler("stats", client, getPlayerName(client))
end
addEvent("acceptBikeLicense", true)
addEventHandler("acceptBikeLicense", root, giveBikeLicense)

addEvent("theoryBikeComplete", true)
addEventHandler("theoryBikeComplete", root, function(skipSQL)
	exports.anticheat:changeProtectedElementDataEx(client, "license.bike.cangetin", true, false)
	exports.anticheat:changeProtectedElementDataEx(client, "license.bike", 3) -- Set data to "theory passed"

	if not skipSQL then
		dbExec(exports.mysql:getConn('mta_owl'), "UPDATE characters SET bike_license='3' WHERE id=?", getElementData(client, 'dbid'))
		if exports.global:giveItem(client, 90, 1) then
			outputChatBox("Has recibido un casco del DMV para la prueba práctica.", client)
		end
	end
end)

function checkDoLBikes(player, seat)
	if getElementData(player, "owner") == -2 and getElementData(player, "faction") == -1 and getElementModel(player) == 468 then
		if getElementData(player, "license.bike") == 3 then
			if getElementData(player, "license.bike.cangetin") then
				exports.hud:sendBottomNotification(player, "Departamento de Vehículos Motorizados", "Puedes usar 'J' para encender el motor y /kickstand antes de conducir.")
			else
				exports.hud:sendBottomNotification(player, "Departamento de Vehículos Motorizados", "Este vehículo es solo para la prueba de manejo, por favor consulta con el NPC dentro primero.")
				cancelEvent()
			end
		elseif seat > 0 then
			exports.hud:sendBottomNotification(player, "Departamento de Vehículos Motorizados", "Este vehículo es solo para la prueba de manejo.")
			--cancelEvent()
		else
			exports.hud:sendBottomNotification(player, "Departamento de Vehículos Motorizados", "Este vehículo es solo para la prueba de manejo.")
			cancelEvent()
		end
	end
end
addEventHandler("onVehicleStartEnter", root, checkDoLBikes)

addEvent("takeBackHelmet", true)
addEventHandler("takeBackHelmet", root, function()
	if getElementData(client, "helmet") then
		exports.global:sendLocalMeAction(client, "se quita un casco de la cabeza.")
		exports.anticheat:changeProtectedElementDataEx(client, "helmet", false, true)
	end

	exports.global:takeItem(client, 90, 1)

	exports['item-system']:doItemGiveawayChecks(client, 90)
end)