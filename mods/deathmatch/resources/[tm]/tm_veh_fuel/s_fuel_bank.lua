local mysql = exports.mysql

function checkPINCode(enteredCode, theATM)
	local playerName = getPlayerName(source)
	local playerGender = (getElementData(source,"gender") == 0) and "sir" or "madam"
	
	local foundAnATMCard = getATMCardFromPlayer(source)
	if not foundAnATMCard then
		exports.hud:sendBottomNotification(source,"Tarjeta banco requerida", "¡Parece que no tienes una tarjeta bancaria!")
		return false
	end
	
	local cardOwner, cardNumber, cardOwnerCharID = getCardInfo(foundAnATMCard)
	--outputDebugString(cardOwner.." - "..cardNumber.." - "..cardOwnerCharID)
	local check = mysql:query_fetch_assoc("SELECT `card_locked`, `card_pin`, `card_number` FROM `atm_cards` WHERE `card_number`='"..cardNumber.."' AND `card_pin`='"..enteredCode.."' ")
	if not check or not check["card_number"] then
			triggerClientEvent(source, "fuel:respondToATMInterfacePIN", source, "Acceso Denegado", 255,0,0, "failedLessThan3")
		return false
	end
	
	if check["card_locked"] == "1" then
		triggerClientEvent(source, "fuel:respondToATMInterfacePIN", source, "ERROR: Esta tarjeta ATM no se puede utilizar.", 255,0,0, "locked", cardNumber)
		return false
	end
	
	triggerClientEvent(source, "fuel:respondToATMInterfacePIN", source, "Acceso Concedido!", 70,255,14, "success", theATM)
end
addEvent( "fuel:checkPINCode", true )
addEventHandler( "fuel:checkPINCode", root, checkPINCode )