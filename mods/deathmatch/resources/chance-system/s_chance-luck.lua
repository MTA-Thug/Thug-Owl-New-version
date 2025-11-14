function tryLuck(thePlayer, commandName, pa1, pa2)
	local p1, p2, p3 = nil
	p1 = tonumber(pa1)
	p2 = tonumber(pa2)
	if pa1 == nil and pa2 == nil and pa3 == nil then
		exports.global:sendLocalText(thePlayer, "((Suerte OOC)) "..getPlayerName(thePlayer):gsub("_", " ").." intenta su suerte del 1 al 100 y obtiene "..math.random(100)..".", 255, 51, 102, 30, {}, true)
	elseif pa1 ~= nil and p1 ~= nil and pa2 == nil then
		exports.global:sendLocalText(thePlayer, "((Suerte OOC)) "..getPlayerName(thePlayer):gsub("_", " ").." intenta su suerte del 1 al "..p1.." y obtiene "..math.random(p1)..".", 255, 51, 102, 30, {}, true)
	else
		outputChatBox("SINTAXIS: /" .. commandName.."                  - Obtener un número aleatorio del 1 al 100", thePlayer, 255, 194, 14)
		outputChatBox("SINTAXIS: /" .. commandName.." [máx]         - Obtener un número aleatorio del 1 al [máx]", thePlayer, 255, 194, 14)
	end
end
addCommandHandler("luck", tryLuck)
addCommandHandler("suerte", tryLuck)

--[[function tryChance(thePlayer, commandName, pa1, pa2)
	local p1, p2, p3 = nil
	p1 = tonumber(pa1)
	p2 = tonumber(pa2)
	if pa1 ~= nil then 
		if pa2 == nil and p1 ~= nil then
			if p1 <= 100 and p1 >= 0 then
				if math.random(100) >= p1 then
					exports.global:sendLocalText(thePlayer, "((OOC Chance al "..p1.."%)) El intento de "..getPlayerName(thePlayer):gsub("_", " ").." ha fallado.", 255, 51, 102, 30, {}, true)
				else
					exports.global:sendLocalText(thePlayer, "((OOC Chance al "..p1.."%)) El intento de "..getPlayerName(thePlayer):gsub("_", " ").." ha tenido éxito.", 255, 51, 102, 30, {}, true)
				end
			else
				outputChatBox("La probabilidad debe estar entre 0 y 100%.", thePlayer, 255, 0, 0, true)
			end
		else
			outputChatBox("SINTAXIS: /" .. commandName.." [0-100%]                 - Probabilidad de tener éxito con una probabilidad de [0-100%]", thePlayer, 255, 194, 14)
		end
	else
		outputChatBox("SINTAXIS: /" .. commandName.." [0-100%]                 - Probabilidad de tener éxito con una probabilidad de [0-100%]", thePlayer, 255, 194, 14)
	end
end
addCommandHandler("chance", tryChance)
addCommandHandler("chance", tryChance)--]]

function oocCoin(thePlayer)
	if math.random(1, 2) == 2 then
		exports.global:sendLocalText(thePlayer, " ((Moneda OOC)) " .. getPlayerName(thePlayer):gsub("_", " ") .. " lanza una moneda, cayendo en cruz.", 255, 51, 102)
	else
		exports.global:sendLocalText(thePlayer, " ((Moneda OOC)) " .. getPlayerName(thePlayer):gsub("_", " ") .. " lanza una moneda, cayendo en cara.", 255, 51, 102)
	end
end
addCommandHandler("flipcoin", oocCoin)
addCommandHandler("moneda", oocCoin)
addCommandHandler("tirarmoneda", oocCoin)
