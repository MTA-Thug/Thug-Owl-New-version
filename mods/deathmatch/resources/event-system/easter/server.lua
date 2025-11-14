local DATE = 23
local SPONSORS = {
	"Howard para CC!",
	"Los Santos Pawn®",
	"Covington Trucking LLC, Especialistas en Transporte Basados en Blueberry",
	"Last Drop Logistics, Seguro, Profesional y Seguro",
	"Partido de Trabajadores del País Racionalista",
	"RSR Corp"
}

-- aparecer el conejo en Verona Mall
addEventHandler("onResourceStart", resourceRoot, function()
	local bunny = createPed(245, 1127.5828857422, -1443.3576660156, 15.798126220703)
	exports.anticheat:changeProtectedElementDataEx(bunny, "nametag", true)
	exports.anticheat:changeProtectedElementDataEx(bunny, "name", "Conejo de Pascua")
	setElementData(bunny, "rpp.npc.type", "easter")
	setElementFrozen(bunny, true)
end)

-- crear formas de colisión alrededor de los huevos
addEventHandler("onColShapeHit", resourceRoot, function(thePlayer)
	if getElementData(source, "easterColShape") then
		local currentCount = getElementData(thePlayer, "easter:egg") or 0

		outputChatBox("¡Has encontrado un huevo de Pascua! Ahora tienes "..tonumber(currentCount + 1).." huevos. ¡Cámbialos en Verona Mall!", thePlayer)
		outputChatBox("ADVERTENCIA: Este evento especial no guarda el conteo de huevos. ¡Cámbialos antes de desconectarte!", thePlayer, 255, 0, 0)
		setElementData(thePlayer, "easter:egg", currentCount+1)
		destroyElement(getElementData(source, "eggElement"))
		destroyElement(source)
	end
end)

-- ASEGÚRATE DE DESACTIVAR EL SISTEMA DE LOTERÍA
-- dar chocolate y boletos
function exchange(ped)
	local eggCount = getElementData(client, "easter:egg")
	
	if not eggCount then
		eggCount = 0
	end

	if eggCount >= 1 then
		exports.global:sendLocalText(ped, " * El Conejo de Pascua revisa los huevos que "..string.gsub(getPlayerName(client), "_", " ").." está ofreciendo.", 255, 51, 102)
		exports.global:sendLocalText(ped, "[Español] El Conejo de Pascua dice: Aquí tienes tu chocolate y boletos para nuestro gran premio de la próxima semana!", 255, 255, 255, 10)
		outputChatBox("Te han dado "..eggCount.." chocolates y boletos. Después del " .. DATE .. " de abril, vuelve a este Conejo para canjear tu boleto de lotería si has ganado.", client)
		local file = fileOpen("easter/lottery.txt")

		removeElementData(client, "easter:egg") -- eliminar los huevos
		for i=1, eggCount do
			exports.global:giveItem(client, 89, "Un delicioso chocolate de conejo de Pascua.")

			local lotteryNumber = tostring(math.random(10000,99999))
			exports.global:giveItem(client, 68, lotteryNumber)
			fileSetPos(file, fileGetSize(file))
			fileWrite(file, lotteryNumber.."\r\n")
		end
		fileClose(file)
		exports.global:sendLocalText(ped, "[Español] El Conejo de Pascua dice: Este evento de este año fue patrocinado por " .. SPONSORS[math.random(1, 6)] .. ".", 255, 255, 255, 10)
	else
		exports.global:sendLocalText(ped, "[Español] El Conejo de Pascua dice: ¡Si quieres chocolate, quiero mis huevos!", 255, 255, 255, 10)
	end
end
addEvent("easter:exchange", true)
addEventHandler("easter:exchange", root, exchange)

-- Cambiar estos ganadores cada año basado en el archivo
local winners = {77110, 69701, 93306, 48060, 82892}
local prizeMoney = 7500 -- $$
function redeem(ped)
	local realTime = getRealTime()

	if realTime.monthday <= DATE then 
		return exports.global:sendLocalText(ped, "[Español] El Conejo de Pascua dice: Lo siento, amigo, ¡no es tiempo de canjear! Vuelve el " .. DATE .. " de abril.", 255, 255, 255, 10)	
	end

	local win = false

	for k, v in pairs(winners) do
		if exports.global:hasItem(client, 68, v) then
			win = true
			winners[k] = nil
			exports.global:takeItem(client, 68, v)
			break
		end
	end

	exports.global:sendLocalText(ped, " * El Conejo de Pascua revisa los boletos que "..string.gsub(getPlayerName(client), "_", " ").." está presentando.", 255, 51, 102)
	if win then
		exports.global:sendLocalText(ped, "[Español] El Conejo de Pascua dice: ¡FELICITACIONES, AMIGO CONEJO! ¡Aquí tienes tu premio!", 255, 255, 255, 10)	
		exports.global:giveMoney(client, prizeMoney)
	else
		exports.global:sendLocalText(ped, "[Español] El Conejo de Pascua dice: Lo siento, amigo, ¡no eres un ganador!", 255, 255, 255, 10)	
	end
end
addEvent("easter:redeem", true)
addEventHandler("easter:redeem", root, redeem)
