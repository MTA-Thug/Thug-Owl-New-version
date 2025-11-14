function givedonPoint(thePlayer, commandName, targetPlayer, donPoints, ...)
	if exports.integration:isPlayerLeadAdmin(thePlayer, true) then
		if (not targetPlayer or not donPoints or not (...)) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Jugador] [GCs] [Razón]", thePlayer, 255, 194, 14)
		else
			local tplayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if (tplayer) then
				local loggedIn = getElementData(tplayer, "loggedin")
				if loggedIn == 1 then
					donPoints = tonumber(donPoints)
					if not donPoints or donPoints <= 0 then
						outputChatBox("No puedes dar una cantidad negativa de GCs.", thePlayer, 255, 0, 0)
						return false
					end
					donPoints = math.floor(donPoints)
					local reasonStr = table.concat({...}, " ")
					local accountID = getElementData(tplayer, "account:id")

					local playerName = exports.global:getPlayerFullIdentity(thePlayer, 1)
					local targetName = exports.global:getPlayerFullIdentity(tplayer, 1)
					local targetNameFull = exports.global:getPlayerFullIdentity(tplayer)

					exports.achievement:awardPlayer(tplayer, "¡PREMIO DE GAMECOINS GRATIS! ("..string.upper(playerName)..")", reasonStr, donPoints)

					outputChatBox("Le diste a "..targetName.." "..donPoints.." GameCoins por: ".. reasonStr, thePlayer)

					local targetUsername = string.gsub(getElementData(tplayer, "account:username"), "_", " ")
					local username = string.gsub(getElementData(thePlayer, "account:username"), "_", " ")
					targetUsername = mysql:escape_string(targetUsername)
					local targetCharacterName = mysql:escape_string(targetPlayerName)

					exports.logs:dbLog(thePlayer, 4, tplayer, commandName .. " GCs: " .. donPoints .. " Razón: " .. reasonStr)
					exports.global:sendMessageToAdmins("[GAMECOINS] " .. playerName .. " le ha dado "..donPoints.." GC a "..targetNameFull..".")
					exports.global:sendMessageToAdmins("[GAMECOINS] Razón: "..reasonStr..".")
				else
					outputChatBox("Este jugador no está conectado.", thePlayer)
				end
			else
				outputChatBox("Algo salió mal al seleccionar al jugador.", thePlayer)
			end
		end
	end
end
addCommandHandler("givegc", givedonPoint, false, false)
addCommandHandler("givegamecoins", givedonPoint, false, false)
addCommandHandler("givegamecoin", givedonPoint, false, false)
