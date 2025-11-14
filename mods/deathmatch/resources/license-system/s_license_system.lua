mysql = exports.mysql
local currencyCharacter = exports["global"]:getCurrencyCharacter()

function recoveryLicense(licensetext, cost, itemID, npcName)
	if not exports.global:takeMoney(client, cost) then
		exports.hud:sendBottomNotification(client, npcName, "¿Puedo cobrarte "..currencyCharacter..""..exports.global:formatMoney(cost).." como tarifa para recuperar el "..licensetext.." por favor?")
		return false
	end

	if exports.global:giveItem(client, itemID, getPlayerName(client):gsub("_", " ")) then
		exports.hud:sendBottomNotification(client, npcName, "Has pagado "..currencyCharacter..""..exports.global:formatMoney(cost).." como tarifa para recuperar el "..licensetext..".")
	end
end
addEvent("license:recover", true)
addEventHandler("license:recover", root, recoveryLicense)

function onLicenseServer()
	local gender = getElementData(source, "gender")
	if (gender == 0) then
		exports.global:sendLocalText(source, "Carla Cooper dice: Hola Señor, ¿desea solicitar una licencia?", 255, 255, 255, 10)
	else
		exports.global:sendLocalText(source, "Carla Cooper dice: Hola Señora, ¿desea solicitar una licencia?", 255, 255, 255, 10)
	end
end
addEvent("onLicenseServer", true)
addEventHandler("onLicenseServer", root, onLicenseServer)

function payFee(amount, reason)
	if exports.global:takeMoney(source, amount) then
		if not reason then
			reason = "una licencia"
		end
		exports.hud:sendBottomNotification(source, "Departamento de Vehículos Motorizados", "Has pagado "..currencyCharacter..""..exports.global:formatMoney(amount).." como tarifa para "..reason..".")
	end
end
addEvent("payFee", true)
addEventHandler("payFee", root, payFee)

function showLicenses(thePlayer, commandName, targetPlayer)
	local loggedin = getElementData(thePlayer, "loggedin")
	if (loggedin == 1) then
		if not (targetPlayer) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Partial Nick / ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged == 0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				elseif (logged == 1) then
					local x, y, z = getElementPosition(thePlayer)
					local tx, ty, tz = getElementPosition(targetPlayer)

					if (getDistanceBetweenPoints3D(x, y, z, tx, ty, tz) > 5) then -- ¿Están al lado uno del otro?
						outputChatBox("Estás demasiado lejos para mostrar tu licencia de armas a '".. targetPlayerName .."'.", thePlayer, 255, 0, 0)
					else
						outputChatBox("Has mostrado tus licencias de armas a " .. targetPlayerName .. ".", thePlayer, 255, 194, 14)
						outputChatBox(getPlayerName(thePlayer) .. " te ha mostrado sus licencias de armas.", targetPlayer, 255, 194, 14)

						local gunlicense = getElementData(thePlayer, "license.gun")
						local gun2license = getElementData(thePlayer, "license.gun2")
						local carlicense = getElementData(thePlayer, "license.car")
						local bikelicense = getElementData(thePlayer, "license.bike")
						local boatlicense = getElementData(thePlayer, "license.boat")
						local pilotlicense = getElementData(thePlayer, "license.pilot")
						local fishlicense = getElementData(thePlayer, "license.fish")

						local guns = (gunlicense > 0) and "Sí" or "No"
						local guns2 = (gun2license > 0) and "Sí" or "No"
						local cars = (carlicense > 0) and ((carlicense == 3) and "Prueba de teoría aprobada" or "Sí") or "No"
						local bikes = (bikelicense > 0) and ((bikelicense == 3) and "Prueba de teoría aprobada" or "Sí") or "No"
						local boats = (boatlicense > 0) and "Sí" or "No"
						local pilots = (pilotlicense > 0) and (
							(pilotlicense == 1) and "ROT" or
							(pilotlicense == 2) and "SER" or
							(pilotlicense == 3) and "ROT+SER" or
							(pilotlicense == 4) and "MER" or
							(pilotlicense == 5) and "TER" or
							(pilotlicense == 6) and "ROT+MER" or
							(pilotlicense == 7) and "ROT+TER" or "No"
						) or "No"
						local fishs = (fishlicense > 0) and "Sí" or "No"

						outputChatBox("----- Licencias de " .. getPlayerName(thePlayer) .. " -----", targetPlayer, 255, 194, 14)
						outputChatBox("        Licencia de Armas Tier 1: " .. guns, targetPlayer, 255, 194, 14)
						outputChatBox("        Licencia de Armas Tier 2: " .. guns2, targetPlayer, 255, 194, 14)
						outputChatBox("        Licencia de Conducir: " .. cars, targetPlayer, 255, 194, 14)
						outputChatBox("        Licencia de Motocicleta: " .. bikes, targetPlayer, 255, 194, 14)
						outputChatBox("        Licencia de Barco: " .. boats, targetPlayer, 255, 194, 14)
						outputChatBox("        Licencia de Piloto: " .. pilots, targetPlayer, 255, 194, 14)
						outputChatBox("        Permiso de Pesca: " .. fishs, targetPlayer, 255, 194, 14)
					end
				end
			end
		end
	end
end
addCommandHandler("licencias", showLicenses, false, false)
