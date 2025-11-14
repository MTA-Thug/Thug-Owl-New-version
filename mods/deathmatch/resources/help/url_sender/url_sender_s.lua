--MAXIME
local coolDownTime = 3 --seconds
local coolDown = {}
function startUrlSender(theSender, cmd, reciever, url)
	
	local printError = function(code)
		if code == 1 then
			outputChatBox("El jugador no está conectado.", theSender, 255, 0, 0)
		else
			outputChatBox("SINTAXIS: /" .. cmd .. " [Nick Parcial del Jugador] [URL]", theSender, 255, 194, 14)
		end
	end

	if not reciever or not url then
		printError()
		return false
	end

	local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(theSender, reciever)
	if not targetPlayer then
		return false
	end

	if getElementData(targetPlayer, "loggedin") ~= 1 then
		printError(1)
		return false
	end

	if not coolDown[theSender] then 
		coolDown[theSender] = {}
	end

	if coolDown[theSender][targetPlayer] then
		if getTickCount() - coolDown[theSender][targetPlayer] < coolDownTime*1000 then
			outputChatBox("Solo puedes enviar una URL a un jugador cada "..coolDownTime.." segundo(s).", theSender, 255, 0, 0)
			return false
		end
	end

	coolDown[theSender][targetPlayer] = getTickCount()

	triggerClientEvent(targetPlayer, "showUrlSender", theSender, url)
end

--Temporarity disabled because it bypass pm blocker.
--addCommandHandler("link", startUrlSender)
--addCommandHandler("url", startUrlSender)