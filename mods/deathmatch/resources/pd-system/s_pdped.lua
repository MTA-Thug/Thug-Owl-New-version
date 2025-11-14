addEvent("pd:ped:start", true)
function pdPedStart(pedName)
	exports['global']:sendLocalText(client, "Joe McDonald dice: Hola, ¿en qué puedo ayudarte?", 255, 255, 255, 10)
end
addEventHandler("pd:ped:start", root, pdPedStart)

addEvent("pd:ped:help", true)
function pdPedHelp(pedName)
	exports['global']:sendLocalText(client,"Joe McDonald dice: Muy bien, notificaré a cualquier unidad disponible ahora. Por favor, espere pacientemente.", 255, 255, 255, 10)
	for key, value in ipairs( exports.factions:getPlayersInFaction(1) ) do
		outputChatBox("[RADIO] Aquí despacho, tenemos un civil en el vestíbulo reportando un crimen. ((" .. getPlayerName(client):gsub("_"," ") .. "))", value, 0, 183, 239)
	end
end
addEventHandler("pd:ped:help", root, pdPedHelp)

addEvent("pd:ped:appointment", true)
function pdPedAppointment(pedName)
	exports['global']:sendLocalText(client, "Joe McDonald dice: Notificaré a cualquier Oficial disponible ahora, por favor tome asiento.", 255, 255, 255, 10)
	for key, value in ipairs( exports.factions:getPlayersInFaction(1) ) do
		outputChatBox("[RADIO] Aquí despacho, tenemos un civil en el vestíbulo solicitando hablar con un Oficial. ((" .. getPlayerName(client):gsub("_"," ") .. "))", value, 0, 183, 239)
	end
end
addEventHandler("pd:ped:appointment", root, pdPedAppointment)
