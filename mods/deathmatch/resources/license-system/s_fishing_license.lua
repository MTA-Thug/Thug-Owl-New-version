mysql = exports.mysql

function giveFishLicense(usingGC)
	if usingGC then
		local perk = exports.donators:getPerks(22)
		local success, reason = exports.donators:takeGC(client, perk[2])
		if success then
			exports.donators:addPurchaseHistory(client, perk[1], -perk[2])
		else
			exports.hud:sendBottomNotification(client, "Departamento de Vehículos Motorizados", "No se pudo retirar GCs de tu cuenta. Razón: "..reason..".")
			return false
		end
	end

	dbExec(exports.mysql:getConn('mta_owl'), "UPDATE characters SET fish_license='1' WHERE id = ?", getElementData(client, 'dbid'))
	exports.anticheat:changeProtectedElementDataEx(client, "license.fish", 1)
	exports.hud:sendBottomNotification(source, "Departamento de Vehículos Motorizados", "¡Felicidades! Ahora tienes un permiso para pescar en las aguas de San Andreas.")
	exports.global:giveItem(client, 154, getPlayerName(client):gsub("_"," "))
	executeCommandHandler("stats", client, getPlayerName(client))
end
addEvent("acceptFishLicense", true)
addEventHandler("acceptFishLicense", root, giveFishLicense)