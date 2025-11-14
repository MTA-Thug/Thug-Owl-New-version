mysql = exports.mysql

local numeroLoteria = 0
local boteLoteria = 0

function cargarBote()
	local resultado = mysql:query_fetch_assoc("SELECT value FROM settings WHERE name = 'lottery'")
	if not resultado or not resultado.value then
		mysql:query_free("INSERT INTO settings (name, value) VALUES ('lottery', 0)")
		boteLoteria = 0
	else
		boteLoteria = tonumber(resultado.value) or 0
		if boteLoteria < 0 then
			boteLoteria = 0
		end
	end

	local resultado = mysql:query_fetch_assoc("SELECT value FROM settings WHERE name = 'lotteryNumber'")
	if not resultado or not resultado.value then
		numeroLoteria = math.random(2, 48)
		mysql:query_free("INSERT INTO settings (name, value) VALUES ('lotteryNumber', " .. numeroLoteria .. ")")
	else
		numeroLoteria = tonumber(resultado.value)
	end
end
addEventHandler("onResourceStart", resourceRoot, cargarBote)

function obtenerBoteLoteria()
	return boteLoteria
end

function actualizarBoteLoteria(boteActualizado)
	boteLoteria = boteActualizado
	mysql:query_free("UPDATE settings SET value = " .. boteActualizado .. " WHERE name = 'lottery'")
end

function obtenerNumeroLoteria()
	return numeroLoteria
end

function sorteoLoteria()
	exports['item-system']:deleteAll(68)

	for clave, valor in ipairs(exports.pool:getPoolElementsByType("player")) do
		if (getElementData(valor, "loggedin") == 1) then
			outputChatBox("[NOTICIAS] ¡Se ha realizado el sorteo de la lotería! Número: " .. numeroLoteria .. ". ¡No olvides comprar tus boletos de lotería!", valor, 200, 100, 200)
			--exports['global']:giveMoney(getTeamFromName("San Andreas News Network"), 10) -- wtf, why did they even get money?
		end
	end

	numeroLoteria = math.random(2, 48) -- Elegir un número aleatorio para la lotería entre 2 y 48
	mysql:query_free("UPDATE settings SET value = " .. numeroLoteria .. " WHERE name = 'lotteryNumber'")

	actualizarBoteLoteria(0)
end
--addEventHandler("onResourceStart", getResourceRootElement(), sorteoLoteria)
setTimer(sorteoLoteria, 86400000, 0) -- Sorteo de lotería cada 24 horas
--setTimer(sorteoLoteria, 3600000, 0) -- Sorteo de lotería cada hora

function verificarBoteLoteria(jugador, nombreComando)
	if obtenerBoteLoteria() == -1 then
		outputChatBox("Lo siento, alguien ya ganó la lotería.", jugador, 255, 0, 0)
	else
		outputChatBox("Bote actual de la lotería: " .. exports["global"]:getCurrencyCharacter() .. "" .. obtenerBoteLoteria(), jugador, 0, 255, 0)
	end
end
addCommandHandler("verificarbote", verificarBoteLoteria, false, false)

function verificarNumeroLoteria(jugador, nombreComando)
	if obtenerBoteLoteria() == -1 then
		outputChatBox("Lo siento, alguien ya ganó la lotería.", jugador, 255, 0, 0)
	else
		outputChatBox("Número actual de la lotería: " .. numeroLoteria, jugador, 0, 255, 0)
	end
end
addCommandHandler("verificarnumero", verificarNumeroLoteria, false, false)


--The following codes are to prevent buying too many tickets in a short period of time to whore money - Maxime
local ticketBuyers = {}
local cooldown = 20 -- minutes
function canThisPlayerBuyTicket(theBuyer)
	if theBuyer and isElement(theBuyer) and getElementType(theBuyer) == "player" then
		local accountID = getElementType(theBuyer, "account:id")
		if ticketBuyers[accountID] then
			return false
		else
			ticketBuyers[accountID] = true
			setTimer(function()
				ticketBuyers[accountID] = nil
			end, cooldown*1000*60, 1) --
			return true
		end
	end
end