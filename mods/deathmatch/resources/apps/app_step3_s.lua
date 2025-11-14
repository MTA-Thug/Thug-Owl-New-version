--MAXIME
function startStep3(newApp)
	if source and isElement(source) and getElementType(source) == "player" then
		client = source
	end
	
	if newApp or not getElementData(client, "apps:notified") then
		local applicantName = getElementData(client, "account:username")
		local count = 0
		local staffNames = ""
		local players = getElementsByType("player")
		for i, player in pairs(players) do
			if exports.global:isStaffOnDuty(player) then
				if getElementData(player, "loggedin") == 1 then
					local staffName = getElementData(player, "account:username")
					local msg = "[APLICACIÓN] El jugador '"..applicantName.."' ha enviado una solicitud y está a la espera de ingresar al juego, por favor presiona F7 para revisar."
					if getElementData(player, "report_panel_mod") == "2" then
						exports['report']:showToAdminPanel(msg, player, 255,0,0)
					else
						--[[if getElementData(player, "wrn:style") == 1 then
							triggerClientEvent(player, "sendWrnMessage", player, msg)
						else]]
							outputChatBox(msg, player, 255, 0, 0)
						--end
					end
					
					count = count + 1
					if staffNames == "" then
						staffNames = staffName
					else
						staffNames = staffNames..", "..staffName
					end
				end
			end
		end
		triggerEvent("apps:requestApps", getResourceRootElement())
		if count > 0 then
			triggerClientEvent(client, "apps:startStep3", client, "¡Hola "..applicantName.."!\n\n"..count.." de nuestros miembros del personal ("..staffNames..") han sido alertados sobre tu solicitud.\nUno de ellos se encargará de tu solicitud en breve, por favor, espera.")
		else
			triggerClientEvent(client, "apps:startStep3", client, "Actualmente no hay miembros del staff en linea.\nSin embargo, tu solicitud ha sido enviada exitosamente y puedes desconectarte.\nPodras unirte al juego tan pronto como un miembro del personal maneje tu solicitud.\nLamentamos profundamente la demora que esto pueda haber causado.")
		end
		setElementData(client, "apps:notified", true) 
	else
		triggerClientEvent(client, "apps:startStep3", client)
	end
end
addEvent("apps:startStep3", true)
addEventHandler("apps:startStep3", root, startStep3)


function retakeApplicationPart2()
	if source and isElement(source) and getElementType(source) == "player" then
		client = source
	end
	triggerEvent("apps:finishStep1", client)
end
addEvent("apps:retakeApplicationPart2", true)
addEventHandler("apps:retakeApplicationPart2", root, retakeApplicationPart2)