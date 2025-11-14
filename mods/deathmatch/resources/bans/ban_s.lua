--MAXIME / 2014.12.29
-- BAN
local mysql = exports.mysql
local GeoIP = "http://www.freegeoip.net/json/" -- Una API de GeoIP
local lastBan = nil
local lastBanTimer = nil

function banAPlayer(thePlayer, commandName, targetPlayer, hours, ...)
	if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
		if not (targetPlayer) or not (hours) or not tonumber(hours) or tonumber(hours) < 0 or not (...) then
			outputChatBox("USO: /" .. commandName .. " [Jugador Nick Parcial / ID] [Tiempo en Horas, 0 = Infinito] [Razón]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			local targetPlayerSerial = getPlayerSerial(targetPlayer)
			local targetPlayerIP = getPlayerIP(targetPlayer)
			hours = tonumber(hours)

			if not isElement(targetPlayer) then
				outputChatBox("Jugador no encontrado.", thePlayer, 255, 0, 0)
			elseif (hours > 168) then
				outputChatBox("No puedes banear por más de 7 días (168 Horas).", thePlayer, 255, 194, 14)
			else
				local thePlayerPower = exports.global:getPlayerAdminLevel(thePlayer)
				local targetPlayerPower = exports.global:getPlayerAdminLevel(targetPlayer)
				reason = table.concat({...}, " ")

				if (targetPlayerPower <= thePlayerPower) then -- Verificar que el admin no baneé a alguien de mayor rango
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					local playerName = getPlayerName(thePlayer)
					local accountID = getElementData(targetPlayer, "account:id")
					local username = getElementData(targetPlayer, "account:username") or "N/A"

					local seconds = ((hours * 60) * 60)
					local rhours = hours
					-- Valor de texto
					if (hours == 0) then
						hours = "Permanente"
					elseif (hours == 1) then
						hours = "1 Hora"
					else
						hours = hours .. " Horas"
					end

					if hours == "Permanente" then
						reason = reason .. " (" .. hours .. ")"
					else
						reason = reason .. " (" .. hours .. ")"
					end

					exports['admin-system']:addAdminHistory(targetPlayer, thePlayer, reason, 2, rhours)
					local banId = nil
					banId = addToBan(accountID, targetPlayerSerial, targetPlayerIP, getElementData(thePlayer, "account:id"), reason, rhours)
					if banId and tonumber(banId) then
						banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE id=? LIMIT 1", banId)
						ban = dbPoll(banQ, 10000)
						if ban and #ban == 1 then
							lastBan = ban[1]
						else
							dbFree(banQ)
						end
						if lastBanTimer and isTimer(lastBanTimer) then
							killTimer(lastBanTimer)
							lastBanTimer = nil
						end
						lastBanTimer = setTimer(function()
							lastBan = nil
						end, 1000 * 60 * 5, 1) --5 minutos
					end

					local adminUsername = getElementData(thePlayer, "account:username")
					local adminUserID = getElementData(thePlayer, "account:id")
					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

					for key, value in ipairs(getElementsByType("player")) do
						if getPlayerSerial(value) == targetPlayerSerial then
							kickPlayer(value, thePlayer, reason)
						end
					end

					adminTitle = exports.global:getAdminTitle1(thePlayer)
					if (hiddenAdmin == 1) then
						adminTitle = "Un admin oculto"
					end

					if string.lower(commandName) == "sban" then
						exports.global:sendMessageToAdmins("[BAN-SILENCIOSO] " .. adminTitle .. " ha baneado silenciosamente a " .. targetPlayerName .. ". (" .. hours .. ")")
						exports.global:sendMessageToAdmins("[BAN-SILENCIOSO] Razón: " .. reason .. ".")
					elseif string.lower(commandName) == "forceapp" then
						for index, player in pairs(getElementsByType("player")) do
							if tonumber(getElementData(player, "punishment_notification_selector")) ~= 1 or player == thePlayer or player == targetPlayer then
								outputChatBox("[FA] " .. adminTitle .. " " .. playerName .. " forzó la aplicación de " .. targetPlayerName .. ".", player, 255, 0, 0)
								hours = "Permanente"
								reason = "No cumplir con el estándar del servidor. Por favor, mejora y luego apela en Discord @ " .. exports["global"]:getServerDiscordLink() .. ""
								outputChatBox("[FA]: Razón: " .. reason .. ".", player, 255, 0, 0)
							end
						end
					else
						for index, player in pairs(getElementsByType("player")) do
							if tonumber(getElementData(player, "punishment_notification_selector")) ~= 1 or player == thePlayer or player == targetPlayer then
								outputChatBox("[BAN] " .. adminTitle .. " ha baneado a " .. targetPlayerName .. ". (" .. hours .. ")", player, 255, 0, 0)
								outputChatBox("[BAN] Razón: " .. reason .. ".", player, 255, 0, 0)
							end
						end
					end
					exports.global:sendMessageToAdmins("/showban para detalles.")
				else
					outputChatBox("Este jugador es un admin de nivel superior a ti.", thePlayer, 255, 0, 0)
					outputChatBox(playerName .. " intentó ejecutar el comando de ban a ti.", targetPlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("pban", banAPlayer, false, false)
addCommandHandler("sban", banAPlayer, false, false)

-- BAN OFFLINE POR MAXIME
function offlineBanAPlayer(thePlayer, commandName, targetUsername, hours, ...)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if not (targetUsername) or not (hours) or not tonumber(hours) or (tonumber(hours) < 0) or not (...) then
			outputChatBox("USO: /" .. commandName .. " [Nombre de Usuario del Jugador] [Tiempo en Horas, 0 = Infinito] [Razón]", thePlayer, 255, 194, 14)
		else
			hours = tonumber(hours) or 0
			if (hours > 168) then
				outputChatBox("No puedes banear por más de 7 días (168 Horas).", thePlayer, 255, 194, 14)
				return false
			end
			local qh = dbQuery(mysql:getConn(), "SELECT * FROM `accounts` WHERE `username`=? LIMIT 1", targetUsername)
			local result = dbPoll(qh, 10000)
			if result and #result > 0 then
				local user = mysql:query_fetch_assoc("SELECT account_id as id, mtaserial FROM `account_details` WHERE `account_id`='" .. mysql:escape_string(result[1].id) .. "' LIMIT 1")
				if user and user['id'] and tonumber(user['id']) then
					local banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE account=? AND (until IS NULL OR until > NOW()) LIMIT 1", result[1].id)
					local ban = dbPoll(banQ, 10000)
					if ban and #ban == 1 and ban[1]['id'] and tonumber(ban[1]['id']) then
						printBanInfo(thePlayer, ban[1])
						return false
					else
						dbFree(banQ)
					end

					local thePlayerPower = exports.global:getPlayerAdminLevel(thePlayer)
					local adminTitle = exports.global:getAdminTitle1(thePlayer)
					local adminUsername = getElementData(thePlayer, "account:username")
					if (tonumber(result[1].admin) > thePlayerPower) then
						outputChatBox(" '" .. targetUsername .. "' es un admin de nivel superior a ti.", thePlayer, 255, 0, 0)
						exports.global:sendMessageToAdmins("" .. adminTitle .. " intentó ejecutar el comando de ban a un admin superior '" .. targetUsername .. "'.")
						return false
					end

					local reason = table.concat({...}, " ")

					-- Verificar jugadores en línea
					for i, player in pairs(getElementsByType("player")) do
						if getElementData(player, "account:id") == tonumber(result[1].id) then
							local cmd = "pban"
							if string.lower(commandName) == "soban" then
								cmd = "sban"
							end
							banAPlayer(thePlayer, cmd, getElementData(player, "playerid"), hours, reason)
							return true
						end
					end

					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					local playerName = getPlayerName(thePlayer)

					local seconds = ((hours * 60) * 60)
					local rhours = hours
					-- Valor de texto
					if (hours == 0) then
						hours = "Permanente"
					elseif (hours == 1) then
						hours = "1 Hora"
					else
						hours = hours .. " Horas"
					end
					reason = reason .. " (" .. hours .. ")"
					exports['admin-system']:addAdminHistory(user['id'], thePlayer, reason, 2, rhours)

					local targetSerial = nil
					if user['mtaserial'] ~= mysql_null() then
						targetSerial = user['mtaserial']
					end
					local banId = nil

					banId = addToBan(result[1].id, user['mtaserial'], result[1].ip, getElementData(thePlayer, "account:id"), reason, rhours)
					if banId and tonumber(banId) then
						banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE id=? LIMIT 1", banId)
						ban = dbPoll(banQ, 10000)
						if ban and #ban == 1 then
							lastBan = ban[1]
						else
							dbFree(banQ)
						end
						if lastBanTimer and isTimer(lastBanTimer) then
							killTimer(lastBanTimer)
							lastBanTimer = nil
						end
						lastBanTimer = setTimer(function()
							lastBan = nil
						end, 1000 * 60 * 5, 1) --5 minutos
					end

					local adminUsername = getElementData(thePlayer, "account:username")
					local adminUserID = getElementData(thePlayer, "account:id")
					adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

					if targetSerial then
						for key, value in ipairs(getElementsByType("player")) do
							if getPlayerSerial(value) == targetSerial then
								kickPlayer(value, thePlayer, reason)
							end
						end
					end

					if (hiddenAdmin == 1) then
						adminTitle = "Un admin oculto"
					end
					if string.lower(commandName) == "soban" then
						exports.global:sendMessageToAdmins("[BAN-OFFLINE]: " .. adminTitle .. " " .. adminUsername .. " ha baneado silenciosamente a " .. targetUsername .. ". (" .. hours .. ")")
						exports.global:sendMessageToAdmins("[BAN-OFFLINE]: Razón: " .. reason .. ".")
					else
						for index, player in pairs(getElementsByType("player")) do
							if tonumber(getElementData(player, "punishment_notification_selector")) ~= 1 or player == thePlayer then
								outputChatBox("[BAN-OFFLINE]: " .. adminTitle .. " " .. adminUsername .. " ha baneado a " .. targetUsername .. ". (" .. hours .. ")", player, 255, 0, 51)
								outputChatBox("[BAN-OFFLINE]: Razón: " .. reason .. ".", player, 255, 0, 51)
							end
						end
					end

					exports.global:sendMessageToAdmins("/showban para detalles.")
				end
			else
				outputChatBox("¡Nombre de usuario del jugador no encontrado!", thePlayer, 255, 194, 14)
				return false
			end
		end
	end
end
addCommandHandler("oban", offlineBanAPlayer, false, false)
addCommandHandler("soban", offlineBanAPlayer, false, false)

function banPlayerSerial(thePlayer, commandName, serial, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not serial or not string.len(serial) or not string.len(serial) == 32 or not (...) then
			outputChatBox("USO: /" .. commandName .. " [Número de Serial] [Razón]", thePlayer, 255, 194, 14)
		else

			local reason = table.concat({...}, " ")
			serial = string.upper(serial)
			local id = addToBan(nil, serial, nil, getElementData(thePlayer, "account:id"), reason)
			if id and tonumber(id) then
				banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE id=? LIMIT 1", id)
				ban = dbPoll(banQ, 10000)
				if ban and #ban > 0 and tonumber(ban[1]['id']) then
					lastBan = ban[1]
					if lastBanTimer and isTimer(lastBanTimer) then
						killTimer(lastBanTimer)
						lastBanTimer = nil
					end
					lastBanTimer = setTimer(function()
						lastBan = nil
					end, 1000 * 60 * 5, 1) --5 minutos
					for key, value in ipairs(getElementsByType("player")) do
						if getPlayerSerial(value) == serial then
							kickPlayer(value, thePlayer, reason)
						end
					end
					exports.global:sendMessageToAdmins("[BAN] " .. exports.global:getPlayerFullIdentity(thePlayer) .. " ha baneado el número de serial '" .. serial .. "' permanentemente por '" .. reason .. "'. /showban para detalles.")
				else
					dbFree(banQ)
				end
			else

			end
		end
	end
end
addCommandHandler("banserial", banPlayerSerial, false, false)
addCommandHandler("serialban", banPlayerSerial, false, false)


function banPlayerIP(thePlayer, commandName, ip, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not ip or not string.len(ip) or string.len(ip) > 15 or not (...) then
			outputChatBox("USO: /" .. commandName .. " [Dirección IP] [Razón]", thePlayer, 255, 194, 14)
			outputChatBox("Puedes usar * para rango de IP. Por ejemplo: 192.168.*.*", thePlayer, 255, 194, 14)
		else
			local reason = table.concat({...}, " ")
			local id = addToBan(nil, nil, ip, getElementData(thePlayer, "account:id"), reason)
			if id and tonumber(id) then
				banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE id=? LIMIT 1", id)
				ban = dbPoll(banQ, 10000)
				if ban and #ban == 1 and tonumber(ban[1]['id']) then
					lastBan = ban[1]
					if lastBanTimer and isTimer(lastBanTimer) then
						killTimer(lastBanTimer)
						lastBanTimer = nil
					end
					lastBanTimer = setTimer(function()
						lastBan = nil
					end, 1000 * 60 * 5, 1) -- 5 minutos
					for key, value in ipairs(getElementsByType("player")) do
						if getPlayerIP(value) == ip then
							kickPlayer(value, thePlayer, reason)
						end
					end
					exports.global:sendMessageToAdmins("[BAN] " .. exports.global:getPlayerFullIdentity(thePlayer) .. " ha baneado la dirección IP '" .. ip .. "' permanentemente por '" .. reason .. "'. Usa /showban para detalles.")
				else
					dbFree(banQ)
				end
			end
		end
	end
end
addCommandHandler("ipban", banPlayerIP, false, false)
addCommandHandler("banip", banPlayerIP, false, false)

function banPlayerAccount(thePlayer, commandName, account, ...)
	if not exports.integration:isPlayerTrialAdmin(thePlayer) then
		return
	end

	if not account or not (...) then
		return outputChatBox("USO: /" .. commandName .. " [Nombre de Usuario] [Razón]", thePlayer, 255, 194, 14)
	end

	local accountid = exports.cache:getIdFromUsername(account)
	if not accountid then
		outputChatBox("La cuenta '" .. account .. "' no existe.", thePlayer, 255, 0, 0)
		return false
	end

	local reason = table.concat({...}, " ")
	addToBan(accountid, nil, nil, getElementData(thePlayer, "account:id"), reason)

	local banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE account=? ORDER BY id DESC LIMIT 1", accountid)
	local ban = dbPoll(banQ, 10000)
	if ban and #ban == 1 and tonumber(ban[1]['id']) then
		lastBan = ban[1]
		if lastBanTimer and isTimer(lastBanTimer) then
			killTimer(lastBanTimer)
			lastBanTimer = nil
		end
		lastBanTimer = setTimer(function() lastBan = nil end, 1000 * 60 * 5, 1) -- 5 minutos

		for _, value in ipairs(getElementsByType("player")) do
			if getElementData(value, "account:id") == tonumber(accountid) then
				kickPlayer(value, thePlayer, reason)
			end
		end

		exports.global:sendMessageToAdmins("[BAN] " .. exports.global:getPlayerFullIdentity(thePlayer) .. " ha baneado la cuenta '" .. (account) .. "' permanentemente por '" .. reason .. "'. Usa /showban para detalles.")
	else
		dbFree(banQ)
	end
end
addCommandHandler("banaccount", banPlayerAccount, false, false)
addCommandHandler("accountban", banPlayerAccount, false, false)

-- /UNBAN
function unbanPlayer(thePlayer, commandName, id)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not id or not tonumber(id) then
			outputChatBox("USO: /" .. commandName .. " [ID de Ban]", thePlayer, 255, 194, 14)
			outputChatBox("/showban [Nombre de Usuario o serial o IP] para obtener el ID de ban.", thePlayer, 255, 194, 14)
		else
			if tonumber(getElementData(thePlayer, "cmd:unban")) ~= tonumber(id) then
				banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE id=? LIMIT 1", id)
				ban = dbPoll(banQ, 10000)
				if ban and #ban == 1 and ban[1]['id'] and tonumber(ban[1]['id']) then
					printBanInfo(thePlayer, ban[1])
					outputChatBox("Estás a punto de eliminar este registro de ban. Por favor, escribe /unban " .. ban[1]['id'] .. " nuevamente para proceder.", thePlayer, 255, 194, 14)
					setElementData(thePlayer, "cmd:unban", ban[1]['id'])
				else
					dbFree(banQ)
				end
			else
				banQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE id=? LIMIT 1", id)
				ban = dbPoll(banQ, 10000)
				if ban and #ban == 1 and ban[1]['id'] and tonumber(ban[1]['id']) then
					lastBan = ban[1]
					if lastBanTimer and isTimer(lastBanTimer) then
						killTimer(lastBanTimer)
						lastBanTimer = nil
					end
					lastBanTimer = setTimer(function()
						lastBan = nil
					end, 1000 * 60 * 5, 1) -- 5 minutos
					if dbExec(mysql:getConn(), "DELETE FROM bans WHERE id=?", id) then
						for _, banElement in ipairs(getBans()) do
							if getBanSerial(banElement) == ban[1]['mta_serial'] or getBanIP(banElement) == ban[1]['ip'] then
								removeBan(banElement)
								break
							end
						end
						if ban[1]['account'] ~= mysql_null() then
							exports['admin-system']:addAdminHistory(ban[1]['account'], thePlayer, "UNBAN", 2, 0)
						end
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						exports.global:sendMessageToAdmins("[UNBAN] " .. exports.global:getPlayerFullIdentity(thePlayer) .. " ha eliminado el registro de ban #" .. ban[1]['id'] .. ". Usa /showban para detalles.")
					end
				else
					dbFree(banQ)
					outputChatBox("Oops, parece que ese ban ya debe haber sido levantado.", thePlayer, 255, 194, 14)
				end
			end
		end
	end
end
addCommandHandler("unban", unbanPlayer, false, false)


function checkForSerialOrIpBan(playerNick, playerIP, playerUsername, playerSerial, playerVersionNumber, playerVersionString)
	-- Baneo por serial + IP.
	local resultQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE (mta_serial=? OR ip=?) AND (until IS NULL OR until > NOW() ) LIMIT 1", playerSerial, playerIP)
	local result = dbPoll(resultQ, 10000)
	if result and #result > 0 then
		lastBan = result[1]
		if lastBanTimer and isTimer(lastBanTimer) then
			killTimer(lastBanTimer)
			lastBanTimer = nil
		end
		lastBanTimer = setTimer(function()
			lastBan = nil
		end, 1000 * 60 * 5, 1) -- 5 minutos
		local banText = "Estás baneado. Por favor, apela en www." .. exports["global"]:getServerWebLink() .. ""
		local bannedSerial = false
		local bannedIp = false
		if result[1]['mta_serial'] == playerSerial then
			banText = "Tu serial está baneado. Por favor, apela en www." .. exports["global"]:getServerWebLink() .. ""
			bannedSerial = playerSerial
		end
		if result[1]['ip'] == playerIP then
			bannedIp = playerIP
			banText = "Tu dirección IP está baneada. Por favor, apela en www." .. exports["global"]:getServerWebLink() .. ""
		end
		cancelEvent(true, banText)
		exports.global:sendMessageToAdmins("[BAN] Conexión rechazada desde" .. (bannedSerial and (" serial: '" .. tostring(bannedSerial) .. "'") or "") .. " " .. (bannedIp and (" IP: '" .. tostring(bannedIp) .. "'") or "") .. ". Usa /showban para detalles.")
		return true
	else
		dbFree(resultQ)
	end

	-- Baneo por rango de IP
	resultQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE ip LIKE '%*%' ")
	local result = dbPoll(resultQ, 10000)
	if result and #result > 0 then
		for _, ban in pairs(result) do
			if string.find(playerIP, "^" .. ban.ip .. "$") then
				lastBan = ban
				if lastBanTimer and isTimer(lastBanTimer) then
					killTimer(lastBanTimer)
					lastBanTimer = nil
				end
				lastBanTimer = setTimer(function()
					lastBan = nil
				end, 1000 * 60 * 5, 1) -- 5 minutos
				cancelEvent(true, "Tu dirección IP está en un rango baneado. Por favor, apela en www." .. exports["global"]:getServerWebLink() .. "")
				exports.global:sendMessageToAdmins("[RANGE-BAN] Conexión rechazada desde IP: '" .. playerIP .. "' ya que el rango IP '" .. ban.ip .. "' está baneado. Usa /showban para detalles.")
				return true
			end
		end
	else
		dbFree(resultQ)
	end
	return false
end
addEventHandler("onPlayerConnect", root, checkForSerialOrIpBan)

local function isLocalIP(ip)
	return ip == '127.0.0.1' or string.sub(ip, 1, 8) == '192.168.'
end

function proxyCheck()
	-- Verificación de Proxy IP
	local thePlayer = source
	local ip = getPlayerIP(thePlayer)

	if not ip then
		outputDebugString("[BANS] No se pudo obtener la IP del jugador, permitiendo acceso..")
		return false
	end

	callRemote(GeoIP .. ip, function(data)
		if type(data) ~= "table" then -- Error
			return false
		end

		local country_code = data.country_code
		local longitude = data.longitude
		local latitude = data.latitude
		local count = 0
		for _ in pairs(data) do count = count + 1 end

		-- Condiciones

		if (count == 0) then -- No se pudo obtener información. Permitir acceso.
			outputDebugString("[BANS] No se pudo obtener ninguna información..")
			return false
		elseif isLocalIP(ip) then
			outputDebugString("[BANS] IP local detectada: " .. ip)
			return false
		elseif count == 1 then -- Solo se devolvió la dirección IP, lo que significa que la IP podría estar falsificada o ser interna.
			outputDebugString("[BANS] IP falsificada: " .. ip)
			outputChatBox("Hay un problema con tu dirección IP. Por favor, contáctanos en www.olwgaming.net", thePlayer, 255, 0, 0)
			kickPlayer(thePlayer, "Hay un problema con tu dirección IP.")
			return true
		elseif (not country_code) or (country_code == "A1") or (not longitude) or (not latitude) or (longitude == 0 and latitude == 0) then
			outputChatBox("Tu dirección IP no es genuina. Por favor, conéctate sin usar un servicio de proxy.", thePlayer, 255, 0, 0)
			exports.global:sendMessageToAdmins("[BANS] Conexión rechazada desde IP: '" .. ip .. "' ya que ha sido detectada automáticamente como no genuina.")
			kickPlayer(thePlayer, "Tu dirección IP no es genuina.")
			return true
		end
	end)
	return false
end
addEventHandler("onPlayerJoin", root, proxyCheck)

function checkAccountBan(userid)
	local resultQ = dbQuery(mysql:getConn(), "SELECT * FROM bans WHERE account=? AND (until IS NULL OR until > NOW() ) LIMIT 1", userid)
	local result = dbPoll(resultQ, 10000)
	if result and #result > 0 then
		lastBan = result
		if lastBanTimer and isTimer(lastBanTimer) then
			killTimer(lastBanTimer)
			lastBanTimer = nil
		end
		lastBanTimer = setTimer(function()
			lastBan = nil
		end, 1000 * 60 * 5, 1) -- 5 minutos
		exports.global:sendMessageToAdmins("[BAN] Conexión rechazada desde la cuenta " .. exports.cache:getUsernameFromId(userid) .. " ya que la cuenta está baneada. Usa /showban para detalles.")
		return true
	else
		dbFree(resultQ)
	end
	return false
end

function showBanDetails(thePlayer, commandName, clue)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if clue then
			clue = exports.global:toSQL(clue)
			local username = exports.cache:getIdFromUsername(clue) or "0"

			dbQuery(function(qh, thePlayer, clue, username)
				local result = dbPoll(qh, 0)
				if result and #result > 0 then
					for _, ban in pairs(result) do
						if ban and ban.id then
							printBanInfo(thePlayer, ban)
						else
							outputChatBox("Lo siento, el ban que estás buscando debe haber sido levantado.", thePlayer, 255, 194, 14)
						end
					end
				elseif #result == 0 then
					outputChatBox("No hay registros de ban con serial, IP o nombre de cuenta que coincidan con la palabra clave '" .. clue .. "'.", thePlayer, 255, 194, 14)
				end
			end, {thePlayer, clue, username}, mysql:getConn(), "SELECT * FROM bans WHERE id=? OR mta_serial=? OR ip=? OR account=? ORDER BY date DESC", clue, clue, clue, username)
		elseif lastBan then
			printBanInfo(thePlayer, lastBan)
		else
			outputChatBox("USO: /" .. commandName .. " [Serial o IP o Nombre de Usuario]", thePlayer, 255, 194, 14)
		end
	end
end
addCommandHandler("showban", showBanDetails, false, false)
addCommandHandler("findban", showBanDetails, false, false)

function printBanInfo(thePlayer, result)
	outputChatBox("===========REGISTRO DE BAN #"..result['id'].."============", thePlayer, 255, 194, 14)

	local bannedAccount = exports.cache:getUsernameFromId(result['account'])
	outputChatBox("Cuenta: "..(bannedAccount and bannedAccount or "N/A"), thePlayer, 255, 194, 14)

	local bannedSerial = nil
	if result['mta_serial'] then
		bannedSerial = result['mta_serial']
	end
	outputChatBox("Serial: "..(bannedSerial and bannedSerial or "N/A"), thePlayer, 255, 194, 14)

	local bannedIp = nil
	if result['ip'] then
		bannedIp = result['ip']
	end
	outputChatBox("IP: "..(bannedIp and bannedIp or "N/A"), thePlayer, 255, 194, 14)

	local banningAdmin = exports.cache:getUsernameFromId(result['admin'])
	outputChatBox("Baneado por admin: "..(banningAdmin and banningAdmin or "N/A"), thePlayer, 255, 194, 14)

	local bannedDate = nil
	if result['date'] then
		bannedDate = result['date']
	end
	outputChatBox("Fecha de Ban: "..(bannedDate and bannedDate or "N/A"), thePlayer, 255, 194, 14)
	local bannedUntil = 'Permanente'
	if result['until'] then
		bannedUntil = result['until']
	end
	outputChatBox("Ban Hasta: "..bannedUntil, thePlayer, 255, 194, 14)
	local bannedReason = nil
	if result['reason'] then
		bannedReason = result['reason']
	end
	outputChatBox("Razón: "..(bannedReason and bannedReason or "N/A"), thePlayer, 255, 194, 14)
end

function addToBan(account, serial, ip, admin, reason, hours)
	local tail = ''
	if serial then
		tail = tail .. ", mta_serial='" .. serial .. "'"
	end
	if ip then
		tail = tail .. ", ip='" .. ip .. "'"
	end
	if admin and tonumber(admin) then
		tail = tail .. ", admin='" .. admin .. "'"
	end
	if reason then
		tail = tail .. ", reason='" .. exports.global:toSQL(reason) .. "'"
	else
		tail = tail .. ", reason='" .. exports.global:toSQL("N/A") .. "'"
	end
	if account and tonumber(account) then
		tail = tail .. ", account='" .. account .. "'"
	end
	if hours and tonumber(hours) and tonumber(hours) > 0 then
		tail = tail .. ", until=NOW() + INTERVAL " .. hours .. " HOUR "
	end
	return dbExec(mysql:getConn(), "INSERT INTO bans SET date=NOW() " .. tail)
end

function cleanUp()
	dbExec(mysql:getConn(), "DELETE FROM bans WHERE until IS NOT NULL AND until < NOW() ")
end
addEventHandler("onResourceStart", resourceRoot, cleanUp)
