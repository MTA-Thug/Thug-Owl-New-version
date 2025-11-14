--MAXIME 
--Sistema de tarjetas ATM

function getATMCardFromATMMachine(theATM)
	local items = exports["item-system"]:getItems(theATM) 
	local foundAnATMCard = false
	
	if not items then
		return false
	end
	
	for key, item in pairs(items) do
		if tonumber(item[1]) == 150 then
			foundAnATMCard = item
			break
		end
	end
	
	if not foundAnATMCard then
		return false
	else
		return foundAnATMCard
	end
end

function getCardInfo(theCard) -- 1. nombre del propietario de la tarjeta, 2. número de tarjeta, 3. ID del propietario de la tarjeta, 4. tipo de límite
	if not theCard or not theCard[2] then
		return "?", "?", false
	end
	
	theCard = explode(";", theCard[2])
	return exports.cache:getCharacterNameFromID(theCard[2]) , theCard[1] or "?", theCard[2] or false, theCard[3] or 1
end

function isAnyOneElseAround(theAtm) 
	local ax, ay, az = getElementPosition(theAtm)
	for _, player in pairs(getElementsByType("player")) do
		if player ~= localPlayer then
			local px, py, pz = getElementPosition(player) 
			if getDistanceBetweenPoints3D(px, py, pz, ax, ay, az) < 1.3 then 
				return true
			end
		end
	end
	return false
end

function updateBankMoney(thePlayer, charID, money, transfer)
	if not charID or not tonumber(charID) or not money or not tonumber(money) then
		return false
	else
		charID = tonumber(charID)
		money = math.abs(money)
	end

	if charID < 0 then -- ID de facción
		local factionId = -charID
		local foundFaction = nil

		for _, faction in pairs(getElementsByType("team")) do
			if factionId == tonumber(getElementData(faction, "id")) then
				foundFaction = faction
				break
			end
		end

		if not foundFaction then 
			outputDebugString("banco / atm / no se encontró la facción a partir del id")
			return false
		end

		if not transfer then
			return exports.global:setMoney(foundFaction, money)
		else
			if transfer == "minus" then
				return exports.global:takeMoney(foundFaction, money)
			elseif transfer == "plus" then
				return exports.global:giveMoney(foundFaction, money)
			else
				return false
			end
		end
	else
		if not transfer then
			for _, player in pairs(getElementsByType("player")) do
				if tonumber(charID) == tonumber(getElementData(player, "dbid")) then
					setElementDataEx(player, "bankmoney", tonumber(money) or 0, true)
				end
			end
			
			if not mysql:query_free("UPDATE `characters` SET `bankmoney`='"..money.."' WHERE `id`='"..charID.."' ") then
				outputDebugString("[BANCO] ¡Error al actualizar bankmoney en SQL!")
				return false
			end
			return true
		else
			if transfer == "minus" then
				for _, player in pairs(getElementsByType("player")) do
					if tonumber(charID) == tonumber(getElementData(player, "dbid")) then
						local current = getElementData(player, "bankmoney")
						if tonumber(money) > current then
							return false
						end
						setElementDataEx(player, "bankmoney", current-tonumber(money), true)
					end
				end

				if not mysql:query_free("UPDATE `characters` SET `bankmoney`=bankmoney-"..money.." WHERE `id`='"..charID.."' ") then
					outputDebugString("[BANCO] ¡Error al actualizar bankmoney en SQL!")
					return false
				end
				return true
			elseif transfer == "plus" then
				for _, player in pairs(getElementsByType("player")) do
					if tonumber(charID) == tonumber(getElementData(player, "dbid")) then
						setElementDataEx(player, "bankmoney", getElementData(player, "bankmoney")+tonumber(money), true)
					end
				end

				if not mysql:query_free("UPDATE `characters` SET `bankmoney`=bankmoney+"..money.." WHERE `id`='"..charID.."' ") then
					outputDebugString("[BANCO] ¡Error al actualizar bankmoney en SQL!")
					return false
				end
				return true
			else
				outputDebugString("Error en g_atm_functions.lua / línea 70++")
				return false
			end
		end
	end
end

function toSQL(text)
	return tostring(text):gsub("'", "''")
end

function no_(text)
	return tostring(text):gsub("_", " ")
end

--ANTI-ALT->ALT
function areYouAltAlting(thePlayer, card1, target_id)
	local playerAccID = getElementData(thePlayer, "account:id")
	local playerCharID = getElementData(thePlayer, "dbid")
	local playerName = getPlayerName(thePlayer)
	
	if not target_id then -- SI RETIRO
		if playerCharID ~= tonumber(card1[3]) then
			local antiAltAlt = mysql:query_fetch_assoc("SELECT `charactername` FROM `characters` WHERE `characters`.`account`='"..toSQL(playerAccID).."' AND `characters`.`id`='"..toSQL(card1[3]).."' LIMIT 1") or false
			if antiAltAlt and antiAltAlt["charactername"] and string.len(antiAltAlt["charactername"]) > 0 then -- DETECTADO ALT-ALT ENTRE PERSONAJES EN LA MISMA CUENTA
				return "entre alternativos"
			end
			
			local cardOwnerSerial = mysql:query_fetch_assoc("SELECT `mtaserial` FROM account_details a LEFT JOIN characters c ON a.account_id = c.account WHERE c.id='"..toSQL(card1[3]).."' LIMIT 1") or false
			local playerSerial = getPlayerSerial(thePlayer)
			if cardOwnerSerial and playerSerial and cardOwnerSerial == playerSerial then -- DETECTADO ALT-ALT ENTRE CUENTAS CON EL MISMO SERIAL MTA
				return "entre personajes con el mismo serial de MTA"
			end
		end
	elseif target_id then -- TRANSFERENCIA
		local antiAltAlt = mysql:query_fetch_assoc("SELECT `charactername` FROM `characters` WHERE `characters`.`account`='"..toSQL(playerAccID).."' AND `characters`.`id`='"..toSQL(target_id).."' LIMIT 1") or false
		if antiAltAlt and antiAltAlt["charactername"] and string.len(antiAltAlt["charactername"]) > 0 then -- DETECTADO ALT-ALT ENTRE PERSONAJES EN LA MISMA CUENTA
			return "entre alternativos"
		end
		
		local cardOwnerSerial = mysql:query_fetch_assoc("SELECT `mtaserial` FROM account_details a LEFT JOIN characters c ON a.account_id = c.account WHERE c.id='"..toSQL(target_id).."' LIMIT 1") or false
		local playerSerial = getPlayerSerial(thePlayer)
		if cardOwnerSerial and playerSerial and cardOwnerSerial == playerSerial then -- DETECTADO ALT-ALT ENTRE CUENTAS CON EL MISMO SERIAL MTA
			return "entre personajes con el mismo serial de MTA"
		end
	end
	return false
end

function disableATMCard(carNo)
	mysql:query_free("UPDATE `atm_cards` SET `card_locked`='1' WHERE `card_number`='"..carNo.."' ")
end

function copyATMCardNumber(text)
	if setClipboard(text) then
		exports.hud:sendBottomNotification(localPlayer, "ATM Machine", "Copiado '"..text.."' al portapapeles.")
	end
end
addEvent("bank:copyATMCardNumber", true)
addEventHandler("bank:copyATMCardNumber", root, copyATMCardNumber)

------------------------FIN DEL SISTEMA DE TARJETAS ATM----------------------------
function saveBank(thePlayer)
	if getElementData(thePlayer, "loggedin") == 1 then
		mysql:query_free("UPDATE characters SET bankmoney=" .. mysql:escape_string((tonumber(getElementData(thePlayer, "bankmoney")) or 0)) .. " WHERE id=" .. mysql:escape_string(getElementData(thePlayer, "dbid")))
	end
end

function explode(div, str) -- crédito: http://richard.warburton.it
	if (div == '') then return false end
	local pos, arr = 0, {}
	
	for st, sp in function() return string.find(str, div, pos, true) end do
		table.insert(arr, string.sub(str, pos, st-1))
		pos = sp + 1
	end
	
	table.insert(arr, string.sub(str, pos))
	return arr
end

local withdraws = {} 
local limitedAmount = 10000 -- dólares
local limitedInterval = 1000 * 60 * 60 * 5 -- horas
local limits = {
	[1] = 10000,
	[2] = 50000,
	[3] = 0,
}

function isThisTransactionWithinLimitation(cardNumber, amount, limitType)
	if not cardNumber or not amount or not tonumber(amount) or not limitType or not tonumber(limitType) then
		return false, "Error interno"
	end

	amount = tonumber(amount)
	limitType = tonumber(limitType)

	if limits[limitType] == 0 then
		return true
	end

	if not withdraws[cardNumber] then
		withdraws[cardNumber] = {}
	end

	local total = 0
	local now = getTickCount()
	local start = now - limitedInterval
	for timestamp, amount in pairs(withdraws[cardNumber]) do
		if timestamp > start then
			total = total + amount
		end
	end

	total = total + amount

	if total > limits[limitType] then
		local currencyCharacter = exports["global"]:getCurrencyCharacter()
		return false, "Solo puedes retirar/transferir "..currencyCharacter..""..exports.global:formatMoney(limits[limitType]).." de esta tarjeta ATM al día ((Cada "..math.floor(limitedInterval/60/60/1000).." horas)).\n Ya has realizado un total de "..currencyCharacter..""..exports.global:formatMoney(total-amount).." en transacciones recientemente."
	end

	return true
end

function addTransactionLimit(cardNumber, amount, limitType)
	if not cardNumber or not amount or not tonumber(amount) or not limitType or not tonumber(limitType) then
		return false, "Error interno"
	end

	amount = tonumber(amount)
	limitType = tonumber(limitType)

	if limits[limitType] == 0 then
		return true
	end

	if not withdraws[cardNumber] then
		withdraws[cardNumber] = {}
	end

	local now = getTickCount()
	withdraws[cardNumber][now] = amount

	return true
end
