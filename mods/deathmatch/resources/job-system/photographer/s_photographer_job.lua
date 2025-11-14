function getPaid(collectionValue)
	exports.global:giveMoney(exports.factions:getFactionFromID(20), tonumber(collectionValue))

	local gender = getElementData(source, "gender")
	local genderm = "su"
	if (gender == 1) then
		genderm = "su"
	end

	triggerEvent("sendAme", source, "le entrega a la mujer detrás del escritorio una colección de fotografías.")
	exports.global:sendLocalText(source, "Victoria Greene dice: Gracias. Estas deberían aparecer en la edición matutina. Sigue así.", nil, nil, nil, 10)
	outputChatBox("#SAN ganó "..exports["global"]:getCurrencyCharacter().."".. exports.global:formatMoney(collectionValue) .." con las fotografías.", source, 255, 104, 91, true)
	updateCollectionValue(0)
end
addEvent("submitCollection", true)
addEventHandler("submitCollection", root, getPaid)


function info()
	exports.global:sendLocalText(source, "Victoria Greene dice: Hola. Estoy revisando las fotos de nuestros fotógrafos de SAN -", nil, nil, nil, 10)
	exports.global:sendLocalText(source, "pero parece que no eres uno de ellos. ¡No dudes en postularte para SAN en cualquier momento ((En el Discord @ "..exports["global"]:getServerDiscordLink().."))!", nil, nil, nil, 10)
end
addEvent("sellPhotosInfo", true)
addEventHandler("sellPhotosInfo", root, info)

function updateCollectionValue(value)
	mysql:query_free("UPDATE characters SET photos = " .. mysql:escape_string((tonumber(value) or 0)) .. " WHERE id = " .. mysql:escape_string(getElementData(source, "dbid")) )
end
addEvent("updateCollectionValue", true)
addEventHandler("updateCollectionValue", root, updateCollectionValue)

addEvent("getCollectionValue", true)
addEventHandler("getCollectionValue", root,
	function()
		if getElementData(source, "loggedin") == 1 then
			local result = mysql:query_fetch_assoc("SELECT photos FROM characters WHERE id = " .. mysql:escape_string(getElementData(source, "dbid")) )
			if result then
				triggerClientEvent(source, "updateCollectionValue", source, tonumber(result["photos"]))
			end
		end
	end
)

function sanAD()
	exports['global']:sendLocalText(source, "Victoria Greene dice: Puedes llamar a nuestro centro de llamadas para colocar un anuncio. El número es 7331.", 255, 255, 255, 10)
end
addEvent("cSANAdvert", true)
addEventHandler("cSANAdvert", root, sanAD)

function photoHeli(thePlayer)
	if exports.factions:isInFactionType(thePlayer, 6) then
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		if theVehicle then
			local vehicleModel = getElementModel(theVehicle)
			if vehicleModel == 488 or vehicleModel == 487 then
				triggerClientEvent(thePlayer, "job:photo:heli", thePlayer)
			end
		end
	end
end
addCommandHandler("photoheli", photoHeli)
addCommandHandler("fotoheli", photoHeli)
