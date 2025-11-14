----------------------[JAIL]--------------------
function jailPlayer(thePlayer, commandName, who, minutes, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		local minutes = tonumber(minutes) and math.ceil(tonumber(minutes))
		if not (who) or not (minutes) or not (...) or (minutes < 1) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Parcial/ID del Jugador] [Minutos(>=1) 999=Perma] [Razón]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, who)
			local reason = table.concat({...}, " ")

			if (targetPlayer) then
				local playerName = getPlayerName(thePlayer)
				local jailTimer = getElementData(targetPlayer, "jailtimer")
				local accountID = getElementData(targetPlayer, "account:id")

				if isTimer(jailTimer) then
					killTimer(jailTimer)
				end

				if (isPedInVehicle(targetPlayer)) then
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "realinvehicle", 0, false)
					removePedFromVehicle(targetPlayer)
				end
				detachElements(targetPlayer)

				if (minutes >= 999) then
					mysql:query_free("UPDATE account_details SET adminjail='1', adminjail_time='" .. mysql:escape_string(minutes) .. "', adminjail_permanent='1', adminjail_by='" .. mysql:escape_string(playerName) .. "', adminjail_reason='" .. mysql:escape_string(reason) .. "' WHERE account_id='" .. mysql:escape_string(accountID) .. "'")
					minutes = "indefinidamente."
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailtimer", true, false)
				else
					mysql:query_free("UPDATE account_details SET adminjail='1', adminjail_time='" .. mysql:escape_string(minutes) .. "', adminjail_permanent='0', adminjail_by='" .. mysql:escape_string(playerName) .. "', adminjail_reason='" .. mysql:escape_string(reason) .. "' WHERE account_id='" .. mysql:escape_string(tonumber(accountID)) .. "'")
					local theTimer = setTimer(timerUnjailPlayer, 60000, 1, targetPlayer)
					setElementData(targetPlayer, "jailtimer", theTimer, false)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailserved", 0, false)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailtimer", theTimer, false)
				end
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "adminjailed", true, false)
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailreason", reason, false)
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailtime", minutes, false)
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailadmin", getPlayerName(thePlayer), false)

				local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

				addAdminHistory(targetPlayer, thePlayer, reason, 0 , (tonumber(minutes) and (minutes == 999 and 0 or minutes) or 0))

				local adminTitle = exports.global:getAdminTitle1(thePlayer)
				if (hiddenAdmin == 1) then
					adminTitle = "Admin Oculto"
				end

				if commandName == "sjail" then
					if tonumber(minutes) then
						exports.global:sendMessageToAdmins("[ADMIN-JAIL-SILENCED]: " .. adminTitle .. " ha encarcelado a " .. targetPlayerName .. " por " .. minutes .. " minuto(s).")
						exports.global:sendMessageToAdmins("[ADMIN-JAIL-SILENCED]: Razón: " .. reason)
						exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName .. " por " .. minutes .. " mins, razón: " .. reason)
					else
						exports.global:sendMessageToAdmins("[ADMIN-JAIL-SILENCED]: " .. adminTitle .. " ha encarcelado a " .. targetPlayerName .. " " .. minutes .. ".")
						exports.global:sendMessageToAdmins("[ADMIN-JAIL-SILENCED]: Razón: " .. reason)
						exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName .. " " .. minutes .. ", razón: " .. reason)
					end
				else
					for index, player in pairs(getElementsByType("player")) do
						if tonumber(getElementData(player, "punishment_notification_selector")) ~= 1 or player == thePlayer or player == targetPlayer then
							if tonumber(minutes) then
								outputChatBox("[ADMIN-JAIL]: " .. adminTitle .. " ha encarcelado a " .. targetPlayerName .. " por " .. minutes .. " minuto(s).", player, 255, 0, 0)
								outputChatBox("[ADMIN-JAIL]: Razón: " .. reason, player, 255, 0, 0)
							else
								outputChatBox("[ADMIN-JAIL]: " .. adminTitle .. " ha encarcelado a " .. targetPlayerName .. " " .. minutes .. ".", player, 255, 0, 0)
								outputChatBox("[ADMIN-JAIL]: Razón: " .. reason, player, 255, 0, 0)
							end
						end
					end
					exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName .. " por " .. minutes .. " mins, razón: " .. reason)
				end

				setElementDimension(targetPlayer, 65400 + getElementData(targetPlayer, "playerid"))
				setElementInterior(targetPlayer, 6)
				setCameraInterior(targetPlayer, 6)
				setElementPosition(targetPlayer, 263.821807, 77.848365, 1001.0390625)
				setPedRotation(targetPlayer, 267.438446)

				toggleControl(targetPlayer, 'next_weapon', false)
				toggleControl(targetPlayer, 'previous_weapon', false)
				toggleControl(targetPlayer, 'fire', false)
				toggleControl(targetPlayer, 'aim_weapon', false)
				setPedWeaponSlot(targetPlayer, 0)

			end
		end
	end
end

addCommandHandler("jail", jailPlayer, false, false)
--addCommandHandler("sjail", jailPlayer, false, false)

--ENCARCELAMIENTO OFFLINE POR MAXIME--------------------
function offlineJailPlayer(thePlayer, commandName, who, minutes, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		local minutes = tonumber(minutes) and math.ceil(tonumber(minutes))
		if not (who) or not (minutes) or not (...) or (minutes < 1) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Exacto] [Minutos(>=1) 999=Perma] [Razón]", thePlayer, 255, 194, 14)
		else
			-- Si el jugador está en línea
			local reason = table.concat({...}, " ")
			local onlinePlayers = getElementsByType("player")
			for _, player in ipairs(onlinePlayers) do
				if who:lower() == getElementData(player, "account:username"):lower() then
					local commandNameTemp = "jail"
					if commandName:lower() == "sojail" then
						commandNameTemp = "sjail"
					end
					jailPlayer(thePlayer, commandNameTemp, getPlayerName(player):gsub(" ", "_"), minutes, reason)
					return true
				end
			end
			-- si el jugador está realmente fuera de línea.
			local row = mysql:query_fetch_assoc("SELECT `id`, `username`, `mtaserial`, `admin` FROM `accounts` WHERE `username`='" .. mysql:escape_string(who) .. "' LIMIT 1")
			local accountID = false
			local accountUsername = false
			if row and row.id ~= mysql_null() then
				accountID = row["id"]
				accountUsername = row["username"]
			else
				outputChatBox("¡Nombre de usuario no encontrado!", thePlayer, 255, 0, 0)
				return false
			end

			local playerName = getPlayerName(thePlayer)

			if (minutes >= 999) then
				mysql:query_free("UPDATE account_details SET adminjail='1', adminjail_time='" .. mysql:escape_string(minutes) .. "', adminjail_permanent='1', adminjail_by='" .. mysql:escape_string(playerName) .. "', adminjail_reason='" .. mysql:escape_string(reason) .. "' WHERE account_id='" .. mysql:escape_string(accountID) .. "'")
				minutes = 9999999
				minutesString = "indefinidamente."
			else
				mysql:query_free("UPDATE account_details SET adminjail='1', adminjail_time='" .. mysql:escape_string(minutes) .. "', adminjail_permanent='0', adminjail_by='" .. mysql:escape_string(playerName) .. "', adminjail_reason='" .. mysql:escape_string(reason) .. "' WHERE account_id='" .. mysql:escape_string(tonumber(accountID)) .. "'")
				minutesString = minutes .. " minuto(s)."
			end

			local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
			addAdminHistory(accountID, thePlayer, reason, 0, (tonumber(minutes) and (minutes == 999 and 0 or minutes) or 0))

			local adminTitle = exports.global:getAdminTitle1(thePlayer)
			if (hiddenAdmin == 1) then
				adminTitle = "Admin Oculto"
			end

			if commandName == "sojail" then
				exports.global:sendMessageToAdmins("[ADMIN-JAIL-SILENCED]: " .. adminTitle .. " ha encarcelado a " .. accountUsername .. " por " .. minutesString)
				exports.global:sendMessageToAdmins("[ADMIN-JAIL-SILENCED]: Razón: " .. reason)
			else
				outputChatBox("[ADMIN-JAIL]: " .. adminTitle .. " ha encarcelado a " .. accountUsername .. " por " .. minutesString, root, 255, 0, 0)
				outputChatBox("[ADMIN-JAIL]: Razón: " .. reason, root, 255, 0, 0)
			end
			exports.logs:dbLog(thePlayer, 4, thePlayer, commandName .. " " .. accountUsername .. " por " .. minutes .. " mins, razón: " .. reason)
			exports.announcement:makePlayerNotification(accountID, "Has recibido una sentencia de cárcel de " .. exports.global:getPlayerFullIdentity(thePlayer, 1, true) .. ".", "Razón: " .. reason)
		end
	end
end

addCommandHandler("ojail", offlineJailPlayer, false, false)
--addCommandHandler("sojail", offlineJailPlayer, false, false)

function timerUnjailPlayer(jailedPlayer)
	if (isElement(jailedPlayer)) then
		local timeServed = getElementData(jailedPlayer, "jailserved")
		local timeLeft = getElementData(jailedPlayer, "jailtime")
		local accountID = getElementData(jailedPlayer, "account:id")
		if (timeServed) then
			exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "jailserved", timeServed + 1, false)
			local timeLeft = timeLeft - 1
			exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "jailtime", timeLeft, false)

			if (timeLeft <= 0) and not (getElementData(jailedPlayer, "pd.jailtime")) then
				local query = mysql:query_free("UPDATE account_details SET adminjail_time='0', adminjail='0' WHERE account_id='" .. mysql:escape_string(accountID) .. "'")
				exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "jailtimer", false, false)
				exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "adminjailed", false, false)
				exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "jailreason", false, false)
				exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "jailtime", false, false)
				exports.anticheat:changeProtectedElementDataEx(jailedPlayer, "jailadmin", false, false)
				if not getElementData(jailedPlayer, "jailed") then
					setElementPosition(jailedPlayer, 1520.2783203125, -1700.9189453125, 13.546875)
					setPedRotation(jailedPlayer, 303)
					setElementDimension(jailedPlayer, 0)
					setElementInterior(jailedPlayer, 0)
					setCameraInterior(jailedPlayer, 0)
				else
					exports["prison-system"]:checkForRelease(jailedPlayer)
				end
				toggleControl(jailedPlayer, 'next_weapon', true)
				toggleControl(jailedPlayer, 'previous_weapon', true)
				toggleControl(jailedPlayer, 'fire', true)
				toggleControl(jailedPlayer, 'aim_weapon', true)
				outputChatBox("¡Tu tiempo ha terminado, compórtate mejor la próxima vez!", jailedPlayer, 0, 255, 0)

				local gender = getElementData(jailedPlayer, "gender")
				local genderm = "su"
				if (gender == 1) then
					genderm = "su"
				end
				exports.global:sendMessageToAdmins("[JAIL]: " .. getPlayerName(jailedPlayer):gsub("_", " ") .. " ha cumplido " .. genderm .. " tiempo de cárcel.")
				--triggerClientEvent(jailedPlayer, "updateAdminJailCounter", jailedPlayer, nil)
			else
				local query = mysql:query_free("UPDATE account_details SET adminjail_time='" .. mysql:escape_string(timeLeft) .. "' WHERE account_id='" .. mysql:escape_string(accountID) .. "'")
				local theTimer = setTimer(timerUnjailPlayer, 60000, 1, jailedPlayer)
				setElementData(jailedPlayer, "jailtimer", theTimer, false)
				local jailCounter = {}
				jailCounter.minutesleft = timeLeft
				jailCounter.reason = getElementData(jailedPlayer, "jailreason")
				jailCounter.admin = getElementData(jailedPlayer, "jailadmin")
				--triggerClientEvent(jailedPlayer, "updateAdminJailCounter", jailedPlayer, jailCounter)
			end
		end
	end
end

addEvent("admin:timerUnjailPlayer", false)
addEventHandler("admin:timerUnjailPlayer", root, timerUnjailPlayer)


function unjailPlayer(thePlayer, commandName, who)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (who) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Parcial/ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, who)

			if (targetPlayer) then
				local jailed = getElementData(targetPlayer, "jailtimer", nil)
				local username = getPlayerName(thePlayer)
				local accountID = getElementData(targetPlayer, "account:id")

				if not (jailed) then
					outputChatBox(targetPlayerName .. " no está en la cárcel.", thePlayer, 255, 0, 0)
				else
					local query = mysql:query_free("UPDATE account_details SET adminjail_time='0', adminjail='0' WHERE account_id='" .. mysql:escape_string(accountID) .. "'")

					if isTimer(jailed) then
						killTimer(jailed)
					end
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailtimer", false, false)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "adminjailed", false, false)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailreason", false, false)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailtime", false, false)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "jailadmin", false, false)
					setElementPosition(targetPlayer, 1520.2783203125, -1700.9189453125, 13.546875)
					setPedRotation(targetPlayer, 303)
					setElementDimension(targetPlayer, 0)
					setCameraInterior(targetPlayer, 0)
					setElementInterior(targetPlayer, 0)
					toggleControl(targetPlayer, 'next_weapon', true)
					toggleControl(targetPlayer, 'previous_weapon', true)
					toggleControl(targetPlayer, 'fire', true)
					toggleControl(targetPlayer, 'aim_weapon', true)
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

					local adminTitle = exports.global:getAdminTitle1(thePlayer)
					if (hiddenAdmin == 1) then
						adminTitle = "Admin Oculto"
					end

					outputChatBox("¡Fuiste liberado por " .. adminTitle .. ", compórtate mejor la próxima vez!", targetPlayer, 0, 255, 0)
					exports.global:sendMessageToAdmins("[ADMIN-JAIL]: " .. targetPlayerName .. " fue liberado de la cárcel por " .. adminTitle .. ".")
					exports.logs:dbLog(thePlayer, 4, targetPlayerName, commandName)
				end
			end
		end
	end
end
addCommandHandler("unjail", unjailPlayer, false, false)

function jailedPlayers(thePlayer, commandName)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		outputChatBox("----- Encarcelados -----", thePlayer, 255, 194, 15)
		local players = exports.pool:getPoolElementsByType("player")
		local count = 0
		for key, value in ipairs(players) do
			if getElementData(value, "adminjailed") then
				if tonumber(getElementData(value, "jailtime")) then
					outputChatBox("[CARCEL] " .. getPlayerName(value) .. ", encarcelado por " .. tostring(getElementData(value, "jailadmin")) .. ", ha cumplido " .. tostring(getElementData(value, "jailserved")) .. " minutos, " .. tostring(getElementData(value,"jailtime")) .. " minutos restantes", thePlayer, 255, 194, 15)
					outputChatBox("[CARCEL] Razón: " .. tostring(getElementData(value, "jailreason")), thePlayer, 255, 194, 15)
				else
					outputChatBox("[CARCEL] " .. getPlayerName(value) .. ", encarcelado por " .. tostring(getElementData(value, "jailadmin")) .. ", permanentemente.", thePlayer, 255, 194, 15)
					outputChatBox("[CARCEL] Razón: " .. tostring(getElementData(value, "jailreason")), thePlayer, 255, 194, 15)
				end
				count = count + 1
			elseif getElementData(value, "jailed") then
				outputChatBox("[ARRESTO] " .. getPlayerName(value) .. " || Celda: " .. getElementData(value, "jail:cell") .. " || ID del Prisionero: " .. tostring(getElementData(value, "jail:id")) .. " || Usa /arresto para más información.", thePlayer, 0, 102, 255)
				count = count + 1
			end
		end

		if count == 0 then
			outputChatBox("No hay nadie encarcelado.", thePlayer, 255, 194, 15)
		end
	end
end
addCommandHandler("jailed", jailedPlayers, false, false)
addCommandHandler("arrestado", jailedPlayers, false, false)