--MAXIME
--ATM Card system
local cooldown = {}


function checkInsideATMMachine(theATM, absX, absY)
	local robbed = getElementData(theATM, "robbed")
	if robbed then
		exports.hud:sendBottomNotification(source,"ATM Dañado", "¡La máquina ATM está dañada!")
		return false
	end
	
	local foundAnATMCard = getATMCardFromATMMachine(theATM)
	if not foundAnATMCard then
		exports.hud:sendBottomNotification(source,"¡Se requiere una tarjeta ATM!", "Por favor inserta tu tarjeta ATM en la ranura de la máquina ATM.")
		return false
	end

	local cardOwner, cardNumber, cardOwnerCharID = getCardInfo(foundAnATMCard)
	if not cardOwnerCharID then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "Tu tarjeta ATM está caducada. Por favor, obtén una nueva del Banco de Los Santos.")
		ejectATMCard(theATM, source)
		return false
	end
	local atmLocationName = exports.global:getElementZoneName(theATM)
	triggerClientEvent(source,"bank:ATMCardInteractions", source, theATM, foundAnATMCard, absX, absY, atmLocationName)
end
addEvent("bank:checkInsideATMMachine", true)
addEventHandler("bank:checkInsideATMMachine", root, checkInsideATMMachine)

function isAltToAlt(source, item)
	local result = exports.mysql:query_fetch_assoc("SELECT account FROM characters WHERE id='"..exports.mysql:escape_string(item).."'")
	if result then
		if tostring(result["account"]) == tostring(getElementData(source, "account:id")) then
			return true
		end
	end
	return false
end

function takeOutATMCard(theATM, item)
	local v = split(item[2], ";")[2]
	if tonumber(v) ~= tonumber(getElementData(source, "account:character:id")) then
		if isAltToAlt(source, v) then
			outputChatBox("Denegado - Tarjeta Eliminada.", source, 255, 0, 0)
			exports["item-system"]:takeItem(theATM, item[1], item[2])
			return
		end
	end
	if exports["item-system"]:takeItem(theATM, item[1], item[2]) then
		if exports["item-system"]:giveItem(source, item[1], item[2]) then
			triggerEvent('sendAme', source, "saca una tarjeta ATM de la ranura de la máquina ATM.")
			playAtmInsert(theATM) --SoundFX
		else
			triggerEvent('sendAme', source, "intenta sacar la tarjeta ATM de la ranura de la máquina ATM pero falla.")
			exports["item-system"]:giveItem(theATM, item[1], item[2])
			exports.hud:sendBottomNotification(source,"Máquina ATM", "Tu inventario está lleno.")
		end
	else
		triggerEvent('sendAme', source, "intenta sacar la tarjeta ATM de la ranura de la máquina ATM pero falla.")
	end
end
addEvent("bank:takeOutATMCard", true)
addEventHandler("bank:takeOutATMCard", root, takeOutATMCard)


local cooldownSec = 5000
local currencyCharacter = exports["global"]:getCurrencyCharacter()

function applyForNewATMCard(replacingOldATMCard, limitType)
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "señor" or "señora"
	local charID = getElementData(source,"dbid")
	--[[
	if not replacingOldATMCard and cooldown[source] and ((getTickCount() - cooldown[source]) < 1000*cooldownSec) then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Lo siento, "..playerGender..". Nuestro sistema está actualmente ocupado, por favor vuelve más tarde'")
		return false
	end
	]]

	if not replacingOldATMCard then
		local check = mysql:query_fetch_assoc("SELECT * FROM `atm_cards` WHERE `card_type`='1' AND `card_owner`='"..charID.."' ")
		if check then
			if check["card_id"] then
				exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Lo siento,"..playerGender.." pero no permitimos múltiples tarjetas ATM'")
				triggerClientEvent(source, "atm:atmCardExisted", source)
				return false
			end
		else
			triggerClientEvent(source, "atm:chooseAtm", source)
			return false
		end
	else
		triggerEvent("bank:cancelATMCard", source, true)
	end

	local numSum = false
	while true do
		local num1 = tostring(math.random(0,9999))
		local num2 = tostring(math.random(0,9999))
		local num3 = tostring(math.random(0,9999))
		local num4 = tostring(math.random(0,9999))
		numSum = num1.." "..num2.." "..num3.." "..num4
		--outputDebugString(numSum)
		if string.len(numSum) == 19 then
			local checkNumber = mysql:query_fetch_assoc("SELECT `card_number` FROM `atm_cards` WHERE `card_number`='"..numSum.."' ")
			if (not checkNumber or checkNumber["card_number"]==mysql_null() or checkNumber["card_number"] ~= numSum) then
				break
			end
		end
	end

	if not numSum then
		exports.hud:sendBottomNotification(source, "Error SQL", "Ha ocurrido un Error SQL CODIGO01 en el Sistema Bancario. Por favor, reporta esto en http://bugs."..exports["global"]:getServerWebLink().."")
		return false
	end

	if not exports.global:hasSpaceForItem(source, 150, 1) then
		exports.hud:sendBottomNotification(source, "Inventario", "Tu inventario está lleno. Por favor, libera espacio y vuelve a intentarlo.")
		return false
	end

	if not limitType then
		limitType = 1
	end

	if limitType == 2 then
		if not exports.global:takeMoney(source, 200) then
			exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'¿Podría tener "..currencyCharacter.."200 por favor, "..playerGender.."'.")
			return false
		end
	elseif limitType == 3 then
		if not exports.global:takeMoney(source, 500) then
			exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'¿Podría tener "..currencyCharacter.."500 por favor, "..playerGender.."'.")
			return false
		end
	else
		if not exports.global:takeMoney(source, 50) then
			exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'¿Podría tener "..currencyCharacter.."50 por favor, "..playerGender.."'.")
			return false
		end
	end

	if not exports.global:giveItem(source, 150, numSum..";"..charID..";"..limitType) then
		exports.hud:sendBottomNotification(source, "Error Interno", "Ha ocurrido un Error SQL CODIGO0223 en el Sistema Bancario. Por favor, reporta esto en http://bugs."..exports["global"]:getServerWebLink()..".")
		return false
	end

	local makeNewCard = mysql:query_free("INSERT INTO `atm_cards`(`card_owner`, `card_number`, `limit_type`) VALUES ('"..tostring(charID).."', '"..numSum.."', '"..limitType.."') ")
	if not makeNewCard then
		exports.hud:sendBottomNotification(source, "Error SQL", "Ha ocurrido un Error SQL CODIGO02 en el Sistema Bancario. Por favor, reporta esto en http://bugs."..exports["global"]:getServerWebLink()..".")
		return false
	end

	triggerEvent('sendAme', source, "toma algunos billetes y se los da a Maximo Gonzalez.")
	exports.global:sendLocalText(source, "* Maximo Gonzalez le da a "..tostring(playerName):gsub("_"," ").." una tarjeta ATM de plástico elegante.", 255, 51, 102, 30, {}, true)

	exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'¡Gracias,"..playerGender.."! Aquí está tu tarjeta ATM (Número de Tarjeta: '"..numSum.."', PIN: '0000').'")

	--cooldown[source] = getTickCount()
end
addEvent("bank:applyForNewATMCard", true)
addEventHandler("bank:applyForNewATMCard", root, applyForNewATMCard)

function lockATMCard()
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "señor" or "señora"
	local charID = getElementData(source,"dbid")
	--[[
	if cooldown[source] and ((getTickCount() - cooldown[source]) < 1000*cooldownSec) then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Lo siento, "..playerGender..". Nuestro sistema está actualmente ocupado, por favor vuelve más tarde'")
		return false
	end
	]]

	local iban = ""
	local check = mysql:query_fetch_assoc("SELECT `card_id`, `card_locked`, `card_pin`, `card_number` FROM `atm_cards` WHERE `card_type`='1' AND `card_owner`='"..tostring(charID).."' ")
	if check and check["card_locked"] then
		iban = check["card_number"]
		if check["card_locked"] == "1" then
			exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Bueno, creo que tu tarjeta ATM ya está bloqueada'.")
			return false
		end
	else
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Hmm.. ¿estás seguro de que has solicitado una aquí,"..playerGender.."? Porque no puedo encontrar tu perfil en nuestra base de datos'.")
		return false
	end

	local cardID = check["card_id"]

	local lockATMCard = mysql:query_free("UPDATE `atm_cards` SET `card_locked`='1' WHERE `card_id` = '".. cardID .."' ")
	if not lockATMCard then
		exports.hud:sendBottomNotification(source, "Error SQL", "Ha ocurrido un Error SQL CODIGO03 en el Sistema Bancario. Por favor, reporta esto al admin Maxime.")
		return false
	end

	exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Tu tarjeta ATM con el número de tarjeta '"..iban.."' ha sido bloqueada, "..playerGender.."'.")
	--cooldown[source] = getTickCount()
end
addEvent("bank:lockATMCard", true)
addEventHandler("bank:lockATMCard", root, lockATMCard)

function unlockATMCard()
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "señor" or "señora"
	local charID = getElementData(source,"dbid")
	--[[
	if cooldown[source] and ((getTickCount() - cooldown[source]) < 1000*cooldownSec) then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Lo siento, "..playerGender..". Nuestro sistema está actualmente ocupado, por favor vuelve más tarde'")
		return false
	end
	]]

	local iban = ""
	local check = mysql:query_fetch_assoc("SELECT `card_id`, `card_locked`, `card_pin`, `card_number` FROM `atm_cards` WHERE `card_owner`='"..tostring(charID).."' ")
	if check and check["card_locked"] then
		iban = check["card_number"]
		if check["card_locked"] == "0" then
			exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Bueno, creo que tu tarjeta ATM no estaba bloqueada'.")
			return false
		end
	else
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Hmm.. ¿estás seguro de que has solicitado una aquí,"..playerGender.."? Porque no puedo encontrar tu perfil en nuestra base de datos'.")
		return false
	end

	local cardID = check["card_id"]

	local unlockATMCard = mysql:query_free("UPDATE `atm_cards` SET `card_locked`='0' WHERE `card_id` = '".. cardID .."' ")
	if not unlockATMCard then
		exports.hud:sendBottomNotification(source, "Error SQL", "Ha ocurrido un Error SQL CODIGO03 en el Sistema Bancario. Por favor, reporta esto al admin Maxime.")
		return false
	end

	exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Tu tarjeta ATM con el número de tarjeta '"..iban.."' ha sido desbloqueada, "..playerGender.."'.")
	--cooldown[source] = getTickCount()
end
addEvent("bank:unlockATMCard", true)
addEventHandler("bank:unlockATMCard", root, unlockATMCard)

function recoverATMCard()
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "señor" or "señora"
	local charID = getElementData(source,"dbid")
	--[[
	if cooldown[source] and ((getTickCount() - cooldown[source]) < 1000*cooldownSec) then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Lo siento, "..playerGender..". Nuestro sistema está actualmente ocupado, por favor vuelve más tarde'")
		return false
	end
	]]

	local iban = ""
	local bankPin = ""
	local check = mysql:query_fetch_assoc("SELECT `card_id`, `card_locked`, `card_pin`, `card_number`, `limit_type` FROM `atm_cards` WHERE `card_owner`='"..tostring(charID).."' ")
	if check and check["card_number"] then
		iban = check["card_number"]
		bankPin = check["card_pin"]
		-- if check["card_locked"] == "0" then
			-- exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Bueno, creo que tu tarjeta ATM no estaba bloqueada'.")
			-- return false
		-- end
	else
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Hmm.. ¿estás seguro de que has solicitado una aquí,"..playerGender.."? Porque no puedo encontrar tu perfil en nuestra base de datos'.")
		return false
	end
	local cardID = check["card_id"]

	if not exports.global:takeMoney(source, 50) then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'¿Podría tener "..currencyCharacter.."50 por favor, "..playerGender.."'.")
		return false
	end

	local recoverATMCard = mysql:query_free("UPDATE `atm_cards` SET `card_locked`='0' WHERE `card_id` = '".. cardID .."' ")
	if not recoverATMCard then
		exports.hud:sendBottomNotification(source, "Error SQL", "Ha ocurrido un Error SQL CODIGO04 en el Sistema Bancario. Por favor, reporta esto al admin Maxime.")
		return false
	end

	if not exports.global:giveItem(source, 150, iban..";"..charID..";"..check['limit_type']) then
		exports.global:giveMoney(source, 50)
		exports.hud:sendBottomNotification(source, "Inventario", "Tu inventario está lleno. Por favor, libera espacio y vuelve a intentarlo. "..currencyCharacter.."50 han sido reembolsados.")
		return false
	end

	triggerEvent('sendAme', source, "toma algunos billetes y se los da a Maximo Gonzalez.")
	exports.global:sendLocalText(source, "* Maximo Gonzalez le da a "..tostring(playerName):gsub("_"," ").." una elegante tarjeta ATM de plástico.", 255, 51, 102, 30, {}, true)

	exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'¡Gracias,"..playerGender.."! Aquí está tu tarjeta ATM (Número de Tarjeta: '"..iban.."', PIN: '"..bankPin.."').'")

	--cooldown[source] = getTickCount()
end
addEvent("bank:recoverATMCard", true)
addEventHandler("bank:recoverATMCard", root, recoverATMCard)

function cancelATMCard(replacingOldATMCard)
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "señor" or "señora"
	local charID = getElementData(source,"dbid")
	--[[
	if not replacingOldATMCard and cooldown[source] and ((getTickCount() - cooldown[source]) < 1000*cooldownSec) then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Lo siento, "..playerGender..". Nuestro sistema está actualmente ocupado, por favor vuelve más tarde.'")
		return false
	end
	]]

	local iban = ""
	local bankPin = ""
	local check = mysql:query_fetch_assoc("SELECT `card_id`, `card_locked`, `card_pin`, `card_number` FROM `atm_cards` WHERE `card_owner`='"..tostring(charID).."' ")
	if check and check["card_number"] then
		iban = check["card_number"]
		bankPin = check["card_pin"]
		-- if check["card_locked"] == "0" then
			-- exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Bueno, creo que tu tarjeta ATM no estaba bloqueada'.")
			-- return false
		-- end
	else
		if not replacingOldATMCard then
			exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'Hmm... ¿estás seguro de que has solicitado una aquí, "..playerGender.."? Porque no puedo encontrar tu perfil en nuestra base de datos'.")
			return false
		end
	end

	local cancelATMCard = mysql:query_free("DELETE FROM `atm_cards` WHERE `card_owner`='"..tostring(charID).."' ")
	if not cancelATMCard then
		exports.hud:sendBottomNotification(source, "Error SQL", "Ha ocurrido un Error SQL CODIGO05 en el Sistema Bancario. Por favor, reporta esto al admin Maxime.")
		return false
	end
	if not replacingOldATMCard then
		exports.hud:sendBottomNotification(source, "Maximo Gonzalez dice:", "'De acuerdo, acabo de cancelar tu tarjeta ATM anterior con el número '"..iban.."', "..playerGender.."!'")
	end

	--cooldown[source] = getTickCount()
end
addEvent("bank:cancelATMCard", true)
addEventHandler("bank:cancelATMCard", root, cancelATMCard)

local retryPIN = {}
function checkPINCode(theATM, enteredCode)
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "señor" or "señora"

	local foundAnATMCard = getATMCardFromATMMachine(theATM)
	if not foundAnATMCard then
		exports.hud:sendBottomNotification(source,"¡La máquina ATM no está funcionando correctamente!", "Esto es realmente raro, la tarjeta que acabas de insertar ha desaparecido mágicamente.")
		return false
	end

	local cardOwner, cardNumber, cardOwnerCharID = getCardInfo(foundAnATMCard)
	--outputDebugString(cardOwner.." - "..cardNumber.." - "..cardOwnerCharID)
	local check = mysql:query_fetch_assoc("SELECT `card_locked`, `card_pin`, `card_number` FROM `atm_cards` WHERE `card_number`='"..cardNumber.."' AND `card_pin`='"..enteredCode.."' ")
	if not check or not check["card_number"] then
		retryPIN[source] = (retryPIN[source] or 0) + 1
		if retryPIN[source] < 3 then
			triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "Acceso Denegado ("..retryPIN[source].."/3)", 255,0,0, "failedLessThan3", retryPIN[source])
		else
			triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "Acceso Denegado ("..retryPIN[source].."/3)", 255,0,0, "failedMoreThan3", retryPIN[source])
			retryPIN[source] = 0
			exports["item-system"]:clearItems(theATM)
			disableATMCard(cardNumber)
		end
		return false
	end

	if check["card_locked"] == "1" then
		triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "ERROR: Esta tarjeta ATM no es utilizable.", 255,0,0, "locked", cardNumber)
		retryPIN[source] = 0
		return false
	end

	triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "¡Acceso Concedido!", 70,255,14, "success")
	retryPIN[source] = 0

	local withdraw = true
	local deposit = ((getElementData(theATM, "depositable") == 1) and (true)) or (false)
	local limit = getElementData(theATM, "limit")
	local cardOwner, cardNumber, cardOwnerCharID, amountLimit = getCardInfo(foundAnATMCard)
	local balance = mysql:query_fetch_assoc("SELECT `bankmoney` from `characters` WHERE `id`= (SELECT `card_owner` FROM `atm_cards` WHERE `card_number`='".. cardNumber .."') ")
	if not balance or not balance["bankmoney"] then
		balance = 0
	else
		balance = tonumber(balance["bankmoney"])
	end

	local isPinCodeDefault = check["card_pin"] == "0000"
	triggerClientEvent(source, "bank:openATMGrantedGUI", root, {cardOwner, cardNumber, balance, cardOwnerCharID, amountLimit}, deposit, limit, withdraw, theATM, exports.global:getElementZoneName(theATM), isPinCodeDefault)
end
addEvent("bank:checkPINCode", true)
addEventHandler("bank:checkPINCode", root, checkPINCode)

function ejectATMCard(theATM, player)
	if player then source = player end
	local foundAnATMCard = getATMCardFromATMMachine(theATM)
	if not foundAnATMCard then
		exports.hud:sendBottomNotification(source,"¡La máquina ATM no está funcionando correctamente!", "Esto es realmente raro, la tarjeta que acabas de insertar ha desaparecido mágicamente.")
		return false
	end

	if exports["item-system"]:takeItem(theATM, foundAnATMCard[1], foundAnATMCard[2]) then
		if exports["item-system"]:giveItem(source, foundAnATMCard[1], foundAnATMCard[2]) then
			triggerEvent('sendAme',  source, "saca una tarjeta ATM del ranura de la máquina ATM.")
			playAtmInsert(theATM) --SoundFX
		else
			triggerEvent('sendAme',  source, "intenta sacar la tarjeta ATM del ranura de la máquina ATM, pero falla.")
			exports["item-system"]:giveItem(theATM, foundAnATMCard[1], foundAnATMCard[2])
			exports.hud:sendBottomNotification(source,"Máquina ATM", "Tu inventario está lleno.")
		end
	else
		triggerEvent('sendAme',  source, "intenta sacar la tarjeta ATM del ranura de la máquina ATM, pero falla.")
	end
end
addEvent("bank:ejectATMCard", true)
addEventHandler("bank:ejectATMCard", root, ejectATMCard)

function changePIN(theATM, enteredCode)
	local foundAnATMCard = getATMCardFromATMMachine(theATM)
	if not foundAnATMCard then
		exports.hud:sendBottomNotification(source,"¡La máquina ATM no está funcionando correctamente!", "Esto es realmente raro, la tarjeta que acabas de insertar ha desaparecido mágicamente.")
		return false
	end

	local cardOwner, cardNumber, cardOwnerCharID = getCardInfo(foundAnATMCard)

	if enteredCode == "0000" then
		triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "'0000' es el código PIN por defecto!\n\nPara asegurar tu cuenta, por favor cambia tu PIN a otro.", 255,0,0, "changedPIN", "failed")
		return false
	end

	if not mysql:query_free("UPDATE `atm_cards` SET `card_pin`='"..enteredCode.."' WHERE `card_number`='"..cardNumber.."' ") then
		exports.hud:sendBottomNotification(source, "Error de SQL", "Se ha producido un error SQL CODE06 en el sistema bancario. Por favor, reporta este error en http://bugs."..exports["global"]:getServerWebLink().."")
		triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "Se ha producido un error SQL CODE06 en el sistema bancario. Por favor, reporta este error en http://bugs."..exports["global"]:getServerWebLink().."", 255,0,0, "changedPIN", "failed")
		return false
	end

	triggerClientEvent(source, "bank:respondToATMInterfacePIN", source, "¡El código PIN se ha cambiado exitosamente!", 0,255,0, "changedPIN", "ok")
	exports.hud:sendBottomNotification(source, "Máquina ATM", "Has cambiado exitosamente el código PIN de tu tarjeta ATM. ("..enteredCode..")")
end
addEvent("bank:changePIN", true)
addEventHandler("bank:changePIN", root, changePIN)

function withdrawATMMoneyPersonal(amount, theATM)
	local state = tonumber(getElementData(client, "loggedin")) or 0
	if (state == 0) then
		return false
	end

	local foundAnATMCard = getATMCardFromATMMachine(theATM)
	if not foundAnATMCard then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "¡La máquina ATM no está funcionando correctamente!", "Esto es realmente raro, la tarjeta que acabas de insertar ha desaparecido mágicamente.")
		return false
	end

	local cardOwner, cardNumber, cardOwnerCharID, limitType = getCardInfo(foundAnATMCard)
	local isThisTransactionWithinLimitation, reason = isThisTransactionWithinLimitation(cardNumber, amount, limitType)
	if not isThisTransactionWithinLimitation then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, reason)
		return false
	end

	local checkingResult = areYouAltAlting(client, { cardOwner, cardNumber, cardOwnerCharID })
	if checkingResult == "between alts" then
		exports.global:sendMessageToAdmins("[BANK] ("..getElementData(client, "playerid")..") "..tostring(getPlayerName(client)):gsub("_"," ").." - "..getElementData(client, "account:username").." intentó retirar "..currencyCharacter..""..exports.global:formatMoney(amount).." de otra tarjeta ATM de su alt.")
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero entre tus propios personajes. Usar otra tarjeta ATM para este propósito puede resultar en un baneo permanente.")
		disableATMCard(cardNumber)
		exports["item-system"]:clearItems(theATM)
		return false
	end

	if checkingResult == "between chars over the same ip" then
		exports.global:sendMessageToAdmins("[BANK] ("..getElementData(client, "playerid")..") "..tostring(getPlayerName(client)):gsub("_"," ").." - "..getElementData(client, "account:username").." intentó retirar "..currencyCharacter..""..exports.global:formatMoney(amount).." de otra tarjeta ATM propiedad de un personaje en su otra cuenta en la misma dirección IP.")
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero entre tus propios personajes. Usar otra tarjeta ATM para este propósito puede resultar en un baneo permanente.")
		disableATMCard(cardNumber)
		exports["item-system"]:clearItems(theATM)
		return false
	end

	if checkingResult == "between chars over the same mtaserial" then
		exports.global:sendMessageToAdmins("[BANK] ("..getElementData(client, "playerid")..") "..tostring(getPlayerName(client)):gsub("_"," ").." - "..getElementData(client, "account:username").." intentó retirar "..currencyCharacter..""..exports.global:formatMoney(amount).." de otra tarjeta ATM propiedad de un personaje en su otra cuenta en el mismo serial de MTA.")
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero entre tus propios personajes. Usar otra tarjeta ATM para este propósito puede resultar en un baneo permanente.")
		disableATMCard(cardNumber)
		exports["item-system"]:clearItems(theATM)
		return false
	end

	local balanceCheck = mysql:query_fetch_assoc("SELECT `bankmoney`, `id` FROM `characters` LEFT JOIN `atm_cards` ON `characters`.`id`=`atm_cards`.`card_owner` WHERE `card_number`='"..cardNumber.."' AND `card_locked`='0' AND `card_type`='1' ")
	local balance = nil
	if not balanceCheck or balanceCheck["bankmoney"] == mysql_null() then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No se pudo completar la transacción. Por favor, contacta con el banco o intenta más tarde.")
		return false
	else
		balance = tonumber(balanceCheck["bankmoney"])
	end

	local charID = balanceCheck["id"]
	local cardOwnerElement = exports.pool:getElement("playerByDbid", tonumber(charID))

	local moneyTransferred = false
	local atmFee = 2 -- $2 va al banco
	local factionToDeposit = 17 -- ID de facción del banco
	money = balance - amount - atmFee
	if cardOwnerElement then
		if getElementData(cardOwnerElement, "bankmoney") ~= balance then --Esto es para aumentar la seguridad y para ralentizar al jugador. / Maxime
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No se pudo completar la transacción. Por favor, contacta con el banco o intenta más tarde.")
			return false
		end
		if takeBankMoney(cardOwnerElement, (amount + atmFee)) then
			exports.global:giveMoney(client, amount)
			dbExec(exports.mysql:getConn('mta_owl'), "UPDATE `factions` SET `bankbalance` = `bankbalance` + ? WHERE `id` = ?", atmFee, factionToDeposit)
			moneyTransferred = true
		else
			exports.hud:sendBottomNotification(client, "Máquina ATM", "La tarjeta ATM número '"..cardNumber.."' (Propietario: '"..no_(cardOwner).."') no tiene suficientes fondos.")
			return false
		end
		outputDebugString("[BANK] "..getPlayerName(client).." retiró "..currencyCharacter..""..amount.." de "..cardNumber.."/"..cardOwner.."(En línea)")
	else
		if money >= 0 then
			if updateBankMoney(client, charID, (amount + atmFee), "minus") then --Actualiza el dinero del banco del propietario de la tarjeta (ElementData y SQL)
				exports.global:giveMoney(client, amount)
				dbExec(exports.mysql:getConn('mta_owl'), "UPDATE `factions` SET `bankbalance` = `bankbalance` + ? WHERE `id` = ?", atmFee, factionToDeposit)
				moneyTransferred = true
			end
		else
			exports.hud:sendBottomNotification(client, "Máquina ATM", "La tarjeta ATM número '"..cardNumber.."' (Propietario: '"..no_(cardOwner).."') no tiene suficientes fondos.")
			return false
		end
		outputDebugString("[BANK] "..getPlayerName(client).." retiró "..currencyCharacter..""..amount.." de "..cardNumber.."/"..cardOwner.."(Desconectado)")
	end

	if moneyTransferred then
		addTransactionLimit(cardNumber, amount, limitType)
		exports.hud:sendBottomNotification(client, "Máquina ATM", "Retiraste "..currencyCharacter.."" .. exports.global:formatMoney(amount) .. " de la tarjeta ATM '"..cardNumber.."' (Propietario: '"..no_(cardOwner).."') ")
		triggerEvent("bank:ejectATMCard", client, theATM)

		local atmName = getATMName(theATM)
		addBankTransactionLog(cardOwnerCharID, nil, amount, 0, nil, "Retirado de "..atmName, cardNumber, nil)
		exports.logs:dbLog(client, 25, client, "RETIRADO "..currencyCharacter.."" .. amount.." - RESTANTE "..currencyCharacter..""..money.." DE ("..cardOwner..", "..cardNumber..")")
	end
end
addEvent("bank:withdrawATMMoneyPersonal", true)
addEventHandler("bank:withdrawATMMoneyPersonal", root, withdrawATMMoneyPersonal)

function transferATMMoneyToPersonal(theATM, amount, targetBankAccNo, reason)
	local state = tonumber(getElementData(client, "loggedin")) or 0
	if (state == 0) then
		return false
	end

	if not reason then
		reason = ""
	end

	local foundAnATMCard = getATMCardFromATMMachine(theATM)
	if not foundAnATMCard then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "¡La máquina ATM no está funcionando correctamente!", "Esto es realmente raro, la tarjeta que acabas de insertar ha desaparecido mágicamente.")
		return false
	end

	local cardOwner, cardNumber, cardOwnerCharID, limitType = getCardInfo(foundAnATMCard)
	local isThisTransactionWithinLimitation, reason2 = isThisTransactionWithinLimitation(cardNumber, amount, limitType)
	if not isThisTransactionWithinLimitation then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, reason2)
		return false
	end

	local faction = getTeamFromName(targetBankAccNo:gsub("_", " "))

	if cardNumber == targetBankAccNo then
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero a ti mismo.")
		return false
	end

	if faction then
		local target_ownerName, target_bankmoney = nil
		local sender_ownerName, sender_id, sender_bankmoney = nil
		local target_id = getElementData(faction, "id") and -getElementData(faction, "id")

		--QUITAR DINERO DE LA TARJETA ATM DEL REMITENTE
		local cardOwnerElement = nil
		local senderBankOwnerQuery = mysql:query_fetch_assoc("SELECT `bankmoney`, id, charactername FROM `characters` LEFT JOIN `atm_cards` ON `characters`.`id`=`atm_cards`.`card_owner` WHERE `card_number`='"..cardNumber.."' AND `card_locked`='0' AND card_type='1' ")
		if not senderBankOwnerQuery or not senderBankOwnerQuery["bankmoney"] then
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "Se ha producido el error código g23452, por favor, reporta en Discord @ "..exports["global"]:getServerDiscordLink()..".")
			return false
		else
			sender_ownerName = senderBankOwnerQuery["charactername"]
			sender_id = senderBankOwnerQuery["id"]
			sender_bankmoney = tonumber(senderBankOwnerQuery["bankmoney"])
			cardOwnerElement = exports.pool:getElement("playerByDbid", tonumber(sender_id))
		end

		local tookSenderMoney = false

		if cardOwnerElement then
			if getElementData(cardOwnerElement, "bankmoney") ~= sender_bankmoney then
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La transacción falló. Intenta de nuevo.", true)
				return false
			end
			if takeBankMoney(cardOwnerElement, amount) then
				tookSenderMoney = true
				outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." de "..cardNumber.."/"..sender_ownerName.." (En línea)")
			else
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La tarjeta ATM número '"..cardNumber.."' (Propietario: '"..no_(sender_ownerName).."') no tiene suficientes fondos.", true)
				return false
			end
		else
			if sender_bankmoney - amount < 0 then
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La tarjeta ATM número '"..cardNumber.."' (Propietario: '"..no_(sender_ownerName).."') no tiene suficientes fondos.", true)
				return false
			end
			if updateBankMoney(client, sender_id, amount, "minus") then
				outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." de "..cardNumber.."/"..sender_ownerName.." (Desconectado)")
				tookSenderMoney = true
			end
		end

		if tookSenderMoney then
			giveBankMoney(faction, amount)
			outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." a "..getTeamName(faction).." (En línea)")
		else
			outputDebugString("Código de error SQL GvddGh4")
			outputChatBox("Código de error SQL GvddGh4", client)
			triggerEvent("bank:ejectATMCard", client, theATM)
			return false
		end

		addTransactionLimit(cardNumber, amount, limitType)

		local teamName = getTeamName(faction):gsub("_", " ")
		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "Has transferido exitosamente "..currencyCharacter.."" .. exports.global:formatMoney(amount) .. " a '"..teamName.."'.", true)

		local atmName = getATMName(theATM)
		addBankTransactionLog(sender_id, target_id, amount, 2, reason, "Transferido desde "..atmName, cardNumber, targetBankAccNo)
		exports.logs:dbLog(client, 25, client, "TRANSFERIDO "..currencyCharacter.."" .. amount.." DE ("..no_(cardOwner)..", "..cardNumber..") A ("..teamName..") RAZÓN ("..reason..", "..atmName..")")

		triggerEvent("bank:ejectATMCard", client, theATM)

		return true
	else

		local target_ownerName, target_id, target_bankmoney = nil
		local sender_ownerName, sender_id, sender_bankmoney = nil

		--QUITAR DINERO DE LA TARJETA ATM DEL REMITENTE
		local cardOwnerElement = nil
		local senderBankOwnerQuery = mysql:query_fetch_assoc("SELECT `bankmoney`, id, charactername FROM `characters` LEFT JOIN `atm_cards` ON `characters`.`id`=`atm_cards`.`card_owner` WHERE `card_number`='"..cardNumber.."' AND `card_locked`='0' AND card_type='1' ")
		if not senderBankOwnerQuery or not senderBankOwnerQuery["bankmoney"] then
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "Se ha producido el error código g2345, por favor, reporta en Discord @ "..exports["global"]:getServerDiscordLink()..".")
			return false
		else
			sender_ownerName = senderBankOwnerQuery["charactername"]
			sender_id = senderBankOwnerQuery["id"]
			sender_bankmoney = tonumber(senderBankOwnerQuery["bankmoney"])
			cardOwnerElement = exports.pool:getElement("playerByDbid", tonumber(sender_id))
		end

		if cardOwnerElement then
			if getElementData(cardOwnerElement, "bankmoney") ~= sender_bankmoney then
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La transacción falló. Intenta de nuevo.", true)
				return false
			end
			if not hasBankMoney(cardOwnerElement, amount) then
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La tarjeta ATM número '"..cardNumber.."' (Propietario: '"..no_(sender_ownerName).."') no tiene suficientes fondos.", true)
				return false
			end
		else
			if sender_bankmoney - amount < 0 then
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La tarjeta ATM número '"..cardNumber.."' (Propietario: '"..no_(sender_ownerName).."') no tiene suficientes fondos.", true)
				return false
			end
		end

		local targetElement = nil
		local targetBankOwnerQuery = mysql:query_fetch_assoc("SELECT id, `charactername`, bankmoney FROM `characters` LEFT JOIN `atm_cards` ON `characters`.`id`=`atm_cards`.`card_owner` WHERE `atm_cards`.`card_number`='"..toSQL(targetBankAccNo).."' AND `card_locked`='0' AND card_type='1' ")
		if not targetBankOwnerQuery or not targetBankOwnerQuery["charactername"] then
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "¡El número de cuenta bancaria de destino no existe o está deshabilitado! Por favor, verifica de nuevo e inténtalo otra vez.")
			return false
		else
			target_ownerName = targetBankOwnerQuery["charactername"]
			target_id = targetBankOwnerQuery["id"]
			target_bankmoney = tonumber(targetBankOwnerQuery["bankmoney"])
			targetElement = exports.pool:getElement("playerByDbid", tonumber(target_id))
		end

		if targetElement then
			if getElementData(targetElement, "bankmoney") ~= target_bankmoney then
				triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La transacción falló. Intenta de nuevo.", true)
				return false
			end
		end

		local checkingResult = areYouAltAlting(client, {cardOwner, cardNumber, cardOwnerCharID}, target_id)
		if checkingResult == "between alts" then
			exports.global:sendMessageToAdmins("[BANK] ("..getElementData(client, "playerid")..") "..tostring(getPlayerName(client)):gsub("_"," ").." - "..getElementData(client, "account:username").." intentó transferir "..currencyCharacter..""..exports.global:formatMoney(amount).." a otra tarjeta ATM propiedad de su alt.")
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero entre tus propios personajes. Usar otra tarjeta ATM para este propósito puede resultar en un baneo permanente.", true)
			disableATMCard(cardNumber)
			exports["item-system"]:clearItems(theATM)
			return false
		end

		if checkingResult == "between chars over the same ip" then
			exports.global:sendMessageToAdmins("[BANK] ("..getElementData(client, "playerid")..") "..tostring(getPlayerName(client)):gsub("_"," ").." - "..getElementData(client, "account:username").." intentó transferir "..currencyCharacter..""..exports.global:formatMoney(amount).." a otra tarjeta ATM propiedad de un personaje en su otra cuenta en la misma dirección IP.")
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero entre tus propios personajes. Usar otra tarjeta ATM para este propósito puede resultar en un baneo permanente.", true)
			disableATMCard(cardNumber)
			exports["item-system"]:clearItems(theATM)
			return false
		end

		if checkingResult == "between chars over the same mtaserial" then
			exports.global:sendMessageToAdmins("[BANK] ("..getElementData(client, "playerid")..") "..tostring(getPlayerName(client)):gsub("_"," ").." - "..getElementData(client, "account:username").." intentó transferir "..currencyCharacter..""..exports.global:formatMoney(amount).." a otra tarjeta ATM propiedad de un personaje en su otra cuenta en el mismo MTA Serial.")
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "No puedes transferir dinero entre tus propios personajes. Usar otra tarjeta ATM para este propósito puede resultar en un baneo permanente.", true)
			disableATMCard(cardNumber)
			exports["item-system"]:clearItems(theATM)
			return false
		end

		local takeSenderMoney = false
		if cardOwnerElement then
			if takeBankMoney(cardOwnerElement, amount) then
				outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." de "..cardNumber.."/"..cardOwner.." (En línea)")
				takeSenderMoney = true
			else
				if updateBankMoney(client, sender_id, amount, "minus") then
					outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." de "..cardNumber.."/"..cardOwner.." (Desconectado)")
					takeSenderMoney = true
				end
			end
		end

		if takeSenderMoney then
			if targetElement then
				if giveBankMoney(targetElement, amount) then
					outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." a "..targetBankAccNo.."/"..target_ownerName.." (En línea)")
				end
			else
				if updateBankMoney(client, target_id, amount, "plus") then
					outputDebugString("[BANK] "..getPlayerName(client).." está transfiriendo "..currencyCharacter..""..amount.." a "..targetBankAccNo.."/"..target_ownerName.." (Desconectado)")
				end
			end
		else
			triggerClientEvent(client, "bank:respondToPendingTransfer", client, "La transacción falló. Intenta de nuevo.", true)
			return false
		end

		addTransactionLimit(cardNumber, amount, limitType)

		triggerClientEvent(client, "bank:respondToPendingTransfer", client, "Has transferido exitosamente "..currencyCharacter.."" .. exports.global:formatMoney(amount) .. " a la tarjeta ATM '"..targetBankAccNo.."' (Propietario: '"..no_(target_ownerName).."') ", true)
		triggerEvent("bank:ejectATMCard", client, theATM)

		local atmName = getATMName(theATM)
		addBankTransactionLog(sender_id, target_id, amount, 2, reason, "Transferido desde "..atmName, cardNumber, targetBankAccNo)
		exports.logs:dbLog(client, 25, client, "TRANSFERIDO "..currencyCharacter.."" .. amount.." DE ("..no_(cardOwner)..", "..cardNumber..") A ("..no_(target_ownerName)..", "..targetBankAccNo..", "..currencyCharacter.."".. (target_bankmoney + amount) ..") RAZÓN ("..reason..", "..atmName..")")
		return true
	end
end

addEvent("bank:transferATMMoneyToPersonal", true)
addEventHandler("bank:transferATMMoneyToPersonal", root, transferATMMoneyToPersonal)


function tellTransfersHistory(cardInfo)
	--outputDebugString(cardInfo[1])
	--outputDebugString(cardInfo[2])
	--outputDebugString(cardInfo[3])

end
addEvent( "tellTransfersHistory", true )
addEventHandler( "tellTransfersHistory", root, tellTransfersHistory )

function tellATMTransfers(source, cardInfo, event)
	local accountName = tostring(cardInfo[1]):gsub("'", "''")
	local where = "( `from` = '" ..accountName.. "' OR `to` = '" .. accountName .. "' )"
	--where = where .. " AND type != 4 AND type != 5"

	local query = mysql:query("SELECT w.*, a.charactername as characterfrom, b.charactername as characterto,w.`time` - INTERVAL 1 hour as 'newtime' FROM ATM_wiretransfers w LEFT JOIN characters a ON a.id = `from` LEFT JOIN characters b ON b.id = `to` WHERE " .. mysql:escape_string(where) .. " ORDER BY id DESC LIMIT 40")
	if query then
		local continue = true
		while continue do
			row = mysql:fetch_assoc(query)
			if not row then break end

			local id = tonumber(row["id"])
			local amount = tonumber(row["amount"])
			local time = row["newtime"]
			local type = tonumber(row["type"])
			local reason = row["reason"]
			if reason == mysql_null() then
				reason = ""
			end

			local from, to = "-", "-"
			if row["characterfrom"] ~= mysql_null() then
				from = row["characterfrom"]:gsub("_", " ")
			elseif tonumber(row["from"]) then
				num = tonumber(row["from"])
				if num < 0 then
					from = "-" or getTeamName(exports.pool:getElement("team", -num))
				elseif num == 0 and ( type == 6 or type == 7 ) then
					from = "Government"
				end
			end
			if row["characterto"] ~= mysql_null() then
				to = row["characterto"]:gsub("_", " ")
			elseif tonumber(row["to"]) and tonumber(row["to"]) < 0 then
				to = getTeamName(exports.pool:getElement("team", -tonumber(row["to"])))
			end

			if tostring(row["from"]) == tostring(dbid) and amount > 0 then
				amount = amount - amount - amount
			end

			triggerClientEvent(source, event, source, id, amount, time, type, from, to, reason)
		end
		mysql:free_result(query)
	else
		outputDebugString("Mysql error @ s_bank_system.lua\tellTransfers", 2)
	end
end


function cleanUp()
	for key, element in pairs(getElementsByType("object", resourceRoot)) do
		if getElementModel(element) == 2942 then
			local items = exports["item-system"]:getItems(element)
			if items and items[1] then
				exports.global:takeItem(element, items[1][1], items[1][2])
			end
		end
	end
end
addEventHandler("onResourceStop", resourceRoot, cleanUp)