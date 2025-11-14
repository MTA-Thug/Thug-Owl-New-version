addEvent("cityhall:makeIdCard", true)
addEventHandler("cityhall:makeIdCard", root,
	function ()
		local nombrePersonaje = getPlayerName(client)
		local genero = getElementData(client, "gender")
		local mes = getElementData(client, "month")
		local dia = getElementData(client, "day")
		local ano = getElementData(client, "year")
		local huella = getElementData(client, "fingerprint")
		if nombrePersonaje and genero and mes and dia and ano and huella and exports.global:takeMoney(client, 50) then
			exports.global:giveItem(client, 152, nombrePersonaje..";" .. (genero == 0 and "Masculino" or "Femenino")..";"..exports.global:numberToMonth(mes or 1).." "..exports.global:formatDate(dia or 1)..", "..ano..";"..huella)
			outputChatBox("Se ha creado una nueva Tarjeta de Identificación y se ha entregado en tu inventario por $50.", client)
		else
			outputChatBox("Necesitas $50 para una nueva tarjeta de identificación.", client)
		end
	end
)
