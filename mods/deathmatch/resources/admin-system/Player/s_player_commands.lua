--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * ***********************************************************************************************************************
 ]]

local ACL_DETAILS = { username = "Scripter", password = false }

mysql = exports.mysql
local getPlayerName_ = getPlayerName
getPlayerName = function( ... )
	s = getPlayerName_( ... )
	return s and s:gsub( "_", " " ) or s
end

MTAoutputChatBox = outputChatBox
function outputChatBox( text, visibleTo, r, g, b, colorCoded )
	if string.len(text) > 128 then -- MTA Chatbox size limit
		MTAoutputChatBox( string.sub(text, 1, 127), visibleTo, r, g, b, colorCoded  )
		outputChatBox( string.sub(text, 128), visibleTo, r, g, b, colorCoded  )
	else
		MTAoutputChatBox( text, visibleTo, r, g, b, colorCoded  )
	end
end

--ban banPlayerSerial ( player bannedPlayer,  player responsiblePlayer = nil, string reason = nil, bool hide = false )
function banPlayerSerial(thePlayer, theAdmin, reason, hide)
	local serial = getPlayerSerial(thePlayer)
	local result = mysql:query("SELECT * FROM bannedSerials")
	if result then
		while true do
			local row = mysql:fetch_assoc(result)
			if not row then break end
			if row["serial"] == serial then
				exports.global:sendMessageToAdmins("SISTEMA DE BANEOS: El jugador " .. getPlayerName(thePlayer):gsub("_", " ") .. " ya está baneado. Expulsando al jugador")
				exports.global:sendMessageToAdmins("            Serial: " .. serial)
				kickPlayer(thePlayer, reason)
				return
			end
		end
	end
	local entry = mysql:query_free('INSERT INTO bannedSerials (serial) VALUES ("' .. mysql:escape_string(serial) .. '")' )
	if entry then
		if not hide then
			for key, value in ipairs(getElementsByType("player")) do
				if tonumber( getElementData( value, "punishment_notification_selector") ) ~= 1 or value == thePlayer or value == theAdmin then
					outputChatBox(exports.global:getPlayerAdminTitle(theAdmin) .. " " .. getPlayerName(theAdmin):gsub("_"," ") .. " ha baneado al jugador " .. getPlayerName(thePlayer):gsub("_"," "), value, 255, 0, 0)
					outputChatBox("Razón: " .. reason, value, 255, 0, 0)
				end
			end
		else
			outputChatBox("Has baneado a " .. getPlayerName(thePlayer):gsub("_"," ") .. " en silencio.", theAdmin, 0, 255, 0)
			exports.global:sendMessageToAdmins("ADM-ALERTA: " .. getPlayerName(theAdmin):gsub("_"," ") .. " ha baneado al jugador " .. getPlayerName(thePlayer):gsub("_"," ") .. " en silencio.")
			exports.global:sendMessageToAdmins("          Razón: " .. reason)
		end
		kickPlayer(thePlayer, theAdmin, reason)
		exports.global:updateBans()
		for key, value in ipairs(getElementsByType("player")) do
			if getPlayerSerial(value) == serial then
				kickPlayer(value, showingPlayer, reason)
			end
		end
	end
end

--/AUNCUFF
function adminUncuff(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial / ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				local username = getPlayerName(thePlayer)

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				else
					local restrain = getElementData(targetPlayer, "restrain")

					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					if hiddenAdmin == 0 then
						outputChatBox("Has liberado las esposas de " .. targetPlayerName .. ".", thePlayer)
					else
						outputChatBox("Has liberado las esposas de " .. targetPlayerName .. " por un Administrador Oculto.", thePlayer)
					end
					outputChatBox("Has sido liberado de las esposas por " .. username .. ".", targetPlayer)
					toggleControl(targetPlayer, "sprint", true)
					toggleControl(targetPlayer, "fire", true)
					toggleControl(targetPlayer, "jump", true)
					toggleControl(targetPlayer, "next_weapon", true)
					toggleControl(targetPlayer, "previous_weapon", true)
					toggleControl(targetPlayer, "accelerate", true)
					toggleControl(targetPlayer, "brake_reverse", true)
					toggleControl(targetPlayer, "aim_weapon", true)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "restrainedBy", false, true)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "restrainedObj", false, true)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "restrain", 0, true)
					exports.global:removeAnimation(targetPlayer)
					mysql:query_free("UPDATE characters SET cuffed = 0, restrainedby = 0, restrainedobj = 0 WHERE id = " .. mysql:escape_string(getElementData( targetPlayer, "dbid" )) )
					exports['item-system']:deleteAll(47, getElementData( targetPlayer, "dbid" ))
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "DESPOSADO")
				end
			end
		end
	end
end
addCommandHandler("auncuff", adminUncuff, false, false)

--/AUNMASK
function adminUnmask(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial / ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				local username = getPlayerName(thePlayer)

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				else
					local any = false
					local masks = exports['item-system']:getMasks()
					for key, value in pairs(masks) do
						if getElementData(targetPlayer, value[1]) then
							any = true
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, value[1], false, true)
						end
					end

					if any then
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						if hiddenAdmin == 0 then
							outputChatBox("Tu máscara ha sido retirada por el administrador " .. username, targetPlayer, 255, 0, 0)
						else
							outputChatBox("Tu máscara ha sido retirada por un Administrador Oculto.", targetPlayer, 255, 0, 0)
						end
						outputChatBox("Has retirado la máscara de " .. targetPlayerName .. ".", thePlayer, 255, 0, 0)
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "DESENMASCAR")
					else
						outputChatBox("El jugador no está enmascarado.", thePlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("aunmask", adminUnmask, false, false)

function infoDisplay(thePlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		outputChatBox("---[        Información Útil        ]---", root, 255, 194, 15)
		outputChatBox("---[ Servidor: "..exports["global"]:getServerWebLink().." Puerto: 22003", root, 255, 194, 15)
		outputChatBox("---[ Foros: www.forums."..exports["global"]:getServerWebLink().."", root, 255, 194, 15)
		outputChatBox("---[ Discord: "..exports["global"]:getServerDiscordLink().."", root, 255, 194, 15)
	end
end
addCommandHandler("info", infoDisplay)

function adminUnblindfold(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial / ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				local username = getPlayerName(thePlayer)

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				else
					local blindfolded = getElementData(targetPlayer, "rblindfold")

					if (blindfolded==0) then
						outputChatBox("El jugador no está con los ojos vendados", thePlayer, 255, 0, 0)
					else
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "blindfold", false, false)
						fadeCamera(targetPlayer, true)
						outputChatBox("Has quitado la venda de " .. targetPlayerName .. ".", thePlayer)
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						if hiddenAdmin == 0 then
							outputChatBox("Has sido desvendado por el administrador " .. username .. ".", targetPlayer)
						else
							outputChatBox("Has sido desvendado por un Administrador Oculto.", targetPlayer)
						end
						mysql:query_free("UPDATE characters SET blindfold = 0 WHERE id = " .. mysql:escape_string(getElementData( targetPlayer, "dbid" )) )
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "DESBLOQUEAR")
					end
				end
			end
		end
	end
end
addCommandHandler("aunblindfold", adminUnblindfold, false, false)

-- /MUTE
function mutePlayer(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial / ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				else
					local muted = getElementData(targetPlayer, "muted") or 0
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					if muted == 0 then
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "muted", 1, false)
						outputChatBox(targetPlayerName .. " ahora está silenciado en OOC.", thePlayer, 255, 0, 0)
						if hiddenAdmin == 0 then
							outputChatBox("Has sido silenciado por '" .. getPlayerName(thePlayer) .. "'.", targetPlayer, 255, 0, 0)
						else
							outputChatBox("Has sido silenciado por un Administrador Oculto.", targetPlayer, 255, 0, 0)
						end
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "SILENCIAR")
					else
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "muted", 0, false)
						outputChatBox(targetPlayerName .. " ahora está des-silenciado en OOC.", thePlayer, 0, 255, 0)

						if hiddenAdmin == 0 then
							outputChatBox("Has sido des-silenciado por '" .. getPlayerName(thePlayer) .. "'.", targetPlayer, 0, 255, 0)
						else
							outputChatBox("Has sido des-silenciado por un Administrador Oculto.", targetPlayer, 0, 255, 0)
						end
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "DESILENCIAR")
					end
					mysql:query_free("UPDATE account_details SET muted=" .. mysql:escape_string(getElementData(targetPlayer, "muted")) .. " WHERE account_id = " .. mysql:escape_string(getElementData(targetPlayer, "account:id")) )
				end
			end
		end
	end
end
addCommandHandler("pmute", mutePlayer, false, false)


-- /DISARM
function disarmPlayer(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial / ID del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				elseif (logged==1) then
					for i = 115, 116 do
						while exports['item-system']:takeItem(targetPlayer, i) do
						end
					end
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
					if (hiddenAdmin==0) then
						exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " ha desarmado a " .. targetPlayerName .. ".")
						outputChatBox("Has sido desarmado por " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. ".", targetPlayer, 255, 0, 0)
					else
						exports.global:sendMessageToAdmins("AdmCmd: Un Administrador Oculto ha desarmado a " .. targetPlayerName .. ".")
						outputChatBox("Has sido desarmado por un Administrador Oculto.", targetPlayer, 255, 0, 0)
					end
					outputChatBox(targetPlayerName .. " ahora está desarmado.", thePlayer, 255, 0, 0)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "DESARMAR")
				end
			end
		end
	end
end
addCommandHandler("disarm", disarmPlayer, false, false)

function forceApplication(thePlayer, commandName, targetPlayer, ...) -- Maxime
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial/ID del Jugador] [Razón]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				elseif (logged==1) then
					local reason = table.concat({...}, " ")
					local id = getElementData(targetPlayer, "account:id")
					local username = getElementData(thePlayer, "account:username")
					mysql:query_free("UPDATE `account_details` SET `appstate`='0', `appreason`='" .. mysql:escape_string(reason) .. "', appdatetime = NOW() + INTERVAL 1 DAY, `monitored` = 'Forzado a aplicar por " .. mysql:escape_string(reason) .. "' WHERE `account_id`='" .. mysql:escape_string(id) .. "'")

					mysql:query_free("DELETE FROM `applications` WHERE `applicant`='" .. mysql:escape_string(id) .. "' AND `state`='0' ")
					mysql:query_free("DELETE FROM `force_apps` WHERE `forceapp_date` < NOW() - interval 30 day ")
					mysql:query_free("DELETE FROM `force_apps` WHERE `account`='" .. mysql:escape_string(id) .. "' ")
					mysql:query_free("INSERT INTO `force_apps` SET `account`='" .. mysql:escape_string(id) .. "' ")
					mysql:query_free("UPDATE `account_details` SET `appstate`='0' WHERE `account_id`='" .. id .. "' ")

					local adminTitle = exports.global:getAdminTitle1(thePlayer)

					for index, player in pairs(getElementsByType("player")) do
						if tonumber(getElementData(player, "punishment_notification_selector")) ~= 1 or player == thePlayer or player == targetPlayer then
							outputChatBox("[FORZAR APLICACIÓN] " .. tostring(adminTitle) .. " ha enviado a " .. targetPlayerName .. " de vuelta a la etapa de aplicación.", player, 255,0,0)
							outputChatBox("[FORZAR APLICACIÓN] Razón: " .. reason, player, 255,0,0)
						end
					end
					outputChatBox("[APLICACIÓN] " .. targetPlayerName .. " ha sido forzado a reescribir su aplicación.", thePlayer, 255, 194, 14)
					addAdminHistory(targetPlayer, thePlayer, reason, 7, 0)
					redirectPlayer(targetPlayer, "", 0)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "FORZAR APLICACIÓN " .. reason)
				end
			end
		end
	end
end
addCommandHandler("forceapp", forceApplication, false, false)
addCommandHandler("fa", forceApplication, false, false)

function oforceApplication(thePlayer, commandName, username, ...) -- Chaos
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (username) or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Exacto] [Razón]", thePlayer, 255, 194, 14)
		else
			local reason = table.concat({...}, " ")
			local id = tonumber(exports.cache:getIdFromUsername(username))
			if id then
				mysql:query_free("UPDATE `account_details` SET `appstate`='0', `appreason`='" .. mysql:escape_string(reason) .. "', appdatetime = NOW() + INTERVAL 1 DAY, `monitored` = 'Forzado a aplicar por " .. mysql:escape_string(reason) .. "' WHERE `account_id`='" .. mysql:escape_string(id) .. "'")

				mysql:query_free("DELETE FROM `applications` WHERE `applicant`='" .. mysql:escape_string(id) .. "' AND `state`='0' ")
				mysql:query_free("DELETE FROM `force_apps` WHERE `forceapp_date` < NOW() - interval 30 day ")
				mysql:query_free("DELETE FROM `force_apps` WHERE `account`='" .. mysql:escape_string(id) .. "' ")
				mysql:query_free("INSERT INTO `force_apps` SET `account`='" .. mysql:escape_string(id) .. "' ")
				mysql:query_free("UPDATE `account_details` SET `appstate`='0' WHERE `account_id`='" .. id .. "' ")

				local adminTitle = exports.global:getAdminTitle1(thePlayer)

				for index, player in pairs(getElementsByType("player")) do
					if tonumber(getElementData(player, "punishment_notification_selector")) ~= 1 or player == thePlayer then
						outputChatBox("[FORZAR APLICACIÓN] " .. tostring(adminTitle) .. " (offline) ha enviado a " .. username .. " de vuelta a la etapa de aplicación.", player, 255,0,0)
						outputChatBox("[FORZAR APLICACIÓN] Razón: " .. reason, player, 255,0,0)
					end
				end

				outputChatBox("[APLICACIÓN] " .. username .. " ha sido forzado a reescribir su aplicación.", thePlayer, 255, 194, 14)
				addAdminHistory(id, thePlayer, reason, 7, 0)
				exports.logs:dbLog(thePlayer, 4, thePlayer, "FORZAR APLICACIÓN OFFLINE " .. username .. " - " .. reason)
			else
				outputChatBox("No se encontró ningún usuario con ese nombre.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("oforceapp", oforceApplication, false, false)
addCommandHandler("ofa", oforceApplication, false, false)

function unforceApplication(thePlayer, commandName, targetPlayer) -- Maxime
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre de Usuario]", thePlayer, 255, 194, 14)
		else
			local userid = exports.cache:getIdFromUsername(targetPlayer)
			if userid then
				local username = targetPlayer

				local staffName = exports.global:getPlayerFullIdentity(thePlayer, 1)
				mysql:query_free("UPDATE `account_details` SET `appstate`='3', `appreason`=NULL, appdatetime = NULL, `monitored` = 'Ha sido desforzado por " .. mysql:escape_string(staffName) .. "' WHERE `account_id`='" .. mysql:escape_string(userid) .. "'")

				mysql:query_free("DELETE FROM `applications` WHERE `applicant`='" .. mysql:escape_string(userid) .. "' AND `state`='0' ")
				mysql:query_free("DELETE FROM `force_apps` WHERE `forceapp_date` < NOW() - interval 30 day ")
				mysql:query_free("DELETE FROM `force_apps` WHERE `account`='" .. mysql:escape_string(userid) .. "' ")

				exports.global:sendMessageToAdmins("[APLICACIÓN] El jugador '" .. username .. "' ha sido desforzado por " .. tostring(staffName) .. ".")
				exports.logs:dbLog(thePlayer, 4, targetPlayer, "DESFORZAR APLICACIÓN ")
			end
		end
	end
end
addCommandHandler("unforceapp", unforceApplication, false, false)
addCommandHandler("unfa", unforceApplication, false, false)


-- /FRECONNECT
function forceReconnect(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
				local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
				local adminName = getPlayerName(thePlayer)
				if (hiddenAdmin==0) then
					exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. adminName .. " reconectó a " .. targetPlayerName )
				else
					adminTitle = ""
					adminName = "un admin oculto"
					exports.global:sendMessageToAdmins("AdmCmd: Un admin oculto reconectó a " .. targetPlayerName )
				end
				outputChatBox("El jugador '" .. targetPlayerName .. "' fue forzado a reconectar.", thePlayer, 255, 0, 0)

				local timer = setTimer(kickPlayer, 1000, 1, targetPlayer, root, "Fuiste forzado a reconectar por "..tostring(adminTitle) .. " " .. adminName ..".")
				addEventHandler("onPlayerQuit", targetPlayer, function() killTimer(timer) end)

				redirectPlayer(targetPlayer, "", 0)

				exports.logs:dbLog(thePlayer, 4, targetPlayer, "FRECONNECT")
			end
		end
	end
end
addCommandHandler("freconnect", forceReconnect, false, false)
addCommandHandler("frec", forceReconnect, false, false)


function givePlayerGunIlegal(thePlayer, commandName, targetPlayer, ...)
    if exports["integration"]:isPlayerAdmin(thePlayer) then
        local args = {...}
        if not (targetPlayer) or (#args < 1) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador/ID] [Nombre/ID del Arma]", thePlayer, 255, 194, 14)
            outputChatBox("     Dale un arma al jugador.", thePlayer, 150, 150, 150)
            outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador/ID] [Nombre/ID del Arma] [Cantidad]", thePlayer, 255, 194, 14)
            outputChatBox("     Dale una cantidad de armas al jugador.", thePlayer, 150, 150, 150)
            outputChatBox("(Escribe /gunlist o presiona F4 para abrir el Creador de Armas)", thePlayer, 0, 255, 0)
        else
            local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

            if targetPlayer then
                local weaponID = tonumber(args[1])
                local weaponName = args[1]
                local quantity = tonumber(args[2]) or 1
                
                if weaponID == nil then
                    local cWeaponName = weaponName:lower()
                    if cWeaponName == "colt45" then
                        weaponID = 22
                    elseif cWeaponName == "rocketlauncher" then
                        weaponID = 35
                    elseif cWeaponName == "combatshotgun" then
                        weaponID = 27
                    elseif cWeaponName == "fireextinguisher" then
                        weaponID = 42
                    else
                        weaponID = getWeaponIDFromName(cWeaponName)
                        if weaponID == false then
                            outputChatBox("[MAKEGUN] Nombre/ID del arma inválido. Escribe /gunlist para ver todas las armas disponibles.", thePlayer, 255, 0, 0)
                            return
                        end
                    end
                end

                if weaponID == 40 or weaponID == 45 or weaponID == 44 or weaponID == 37 or weaponID == 35 or weaponID == 38 or weaponID == 39 then
                    outputChatBox("[MAKEGUN] El nombre/ID del arma dado no está permitido para ser generado.", thePlayer, 255, 0, 0)
                    return
                end

                if not exports.weapon:getAmmoPerClip(weaponID) then
                    outputChatBox("[MAKEGUN] Nombre/ID del arma inválido. Escribe /gunlist para ver todas las armas disponibles.", thePlayer, 255, 0, 0)
                    return
                end

                local logged = getElementData(targetPlayer, "loggedin")
                local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

                if logged == 0 then
                    outputChatBox("[MAKEGUN] El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
                elseif logged == 1 then
                    local adminDBID = tonumber(getElementData(thePlayer, "account:character:id"))
                    local playerDBID = tonumber(getElementData(targetPlayer, "account:character:id"))

                    local maxAmountOfWeapons = tonumber(get(getResourceName(getThisResource()) .. '.maxAmountOfWeapons'))
                    if quantity > maxAmountOfWeapons then
                        quantity = maxAmountOfWeapons
                        outputChatBox("[MAKEGUN] No puedes dar más de " .. maxAmountOfWeapons .. " armas a la vez. Intentando generar " .. maxAmountOfWeapons .. "...", thePlayer, 150, 150, 150)
                    end

                    local count = 0
                    local fails = 0
                    local give, error = ""
                    
                    for i = 1, quantity do
                        give, error = exports.global:giveItem(targetPlayer, 115, weaponID .. ":XXXX:" .. getWeaponNameFromID(weaponID) .. ":0")
                        if give then
                            count = count + 1
                        else
                            fails = fails + 1
                        end
                    end

                    if fails > 0 then
                        outputChatBox("[MAKEGUN] " .. fails .. " armas no pudieron ser creadas. Fallo del jugador " .. error .. ".", thePlayer, 255, 0, 0)
                        outputChatBox("[ERROR] " .. fails .. " armas no pudieron ser recibidas del Admin. Tu " .. error .. ".", targetPlayer, 255, 0, 0)
                    end

                    local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
                    if hiddenAdmin == 0 then
                        outputChatBox("[MAKEGUN] Has dado (x" .. count .. ") " .. getWeaponNameFromID(weaponID) .. " a " .. targetPlayerName .. ".", thePlayer, 0, 255, 0)
                        outputChatBox("Has recibido (x" .. count .. ") " .. getWeaponNameFromID(weaponID) .. " de " .. adminTitle .. " " .. getPlayerName(thePlayer) .. ".", targetPlayer, 0, 255, 0)
                        exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " le dio a " .. targetPlayerName .. " (x" .. count .. ") " .. getWeaponNameFromID(weaponID) .. " sin serial.")
                    else
                        outputChatBox("[MAKEGUN] Has dado (x" .. count .. ") " .. getWeaponNameFromID(weaponID) .. " a " .. targetPlayerName .. " sin seriales.", thePlayer, 0, 255, 0)
                        outputChatBox("Has recibido (x" .. count .. ") " .. getWeaponNameFromID(weaponID) .. " de un Admin Oculto.", targetPlayer, 0, 255, 0)
                    end
                end
            end
        end
    end
end
addCommandHandler("makegunilegal", givePlayerGunIlegal, false, false)
addEvent("onMakeGunIlegal", true)
addEventHandler("onMakeGunIlegal", root, givePlayerGunIlegal)


function givePlayerGun(thePlayer, commandName, targetPlayer, ...)
	if exports["integration"]:isPlayerAdmin(thePlayer) then
		local args = {...}
		if not (targetPlayer) or (#args < 1) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador/ID] [Nombre/ID del Arma]", thePlayer, 255, 194, 14)
			outputChatBox("     Dale un arma al jugador.", thePlayer, 150, 150, 150)
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador/ID] [Nombre/ID del Arma] [Cantidad]", thePlayer, 255, 194, 14)
			outputChatBox("     Dale una cantidad de armas al jugador.", thePlayer, 150, 150, 150)
			outputChatBox("(Escribe /gunlist o presiona F4 para abrir el Creador de Armas)", thePlayer, 0, 255, 0)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local weaponID = tonumber(args[1])
				local weaponName = args[1]
				local quantity = tonumber(args[2])
				if weaponID == nil then
					local cWeaponName = weaponName:lower()
					if cWeaponName == "colt45" then
						weaponID = 22
					elseif cWeaponName == "rocketlauncher" then
						weaponID = 35
					elseif cWeaponName == "combatshotgun" then
						weaponID = 27
					elseif cWeaponName == "fireextinguisher" then
						weaponID = 42
					else
						if getWeaponIDFromName(cWeaponName) == false then
							outputChatBox("[MAKEGUN] Nombre/ID del arma inválido. Escribe /gunlist para ver todas las armas disponibles.", thePlayer, 255, 0, 0)
							return
						else
							weaponID = getWeaponIDFromName(cWeaponName)
						end
					end
				end

				if weaponID == 40 or weaponID == 45 or weaponID == 44 or weaponID == 37 or weaponID == 35 or weaponID == 37 or weaponID == 38 or weaponID == 39 then
					outputChatBox("[MAKEGUN] El nombre/ID del arma dado no está permitido para ser generado.", thePlayer, 255, 0, 0)
					return
				end

				if not exports.weapon:getAmmoPerClip(weaponID) then
					outputChatBox("[MAKEGUN] Nombre/ID del arma inválido. Escribe /gunlist para ver todas las armas disponibles.", thePlayer, 255, 0, 0)
					return
				end

				local logged = getElementData(targetPlayer, "loggedin")
				local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

				if (logged==0) then
					outputChatBox("[MAKEGUN] El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
				elseif (logged==1) then

					local adminDBID = tonumber(getElementData(thePlayer, "account:character:id"))
					local playerDBID = tonumber(getElementData(targetPlayer, "account:character:id"))

					if quantity == nil then
						quantity = 1
					end

					local maxAmountOfWeapons = tonumber(get(getResourceName(getThisResource()).. '.maxAmountOfWeapons'))
					if quantity > maxAmountOfWeapons then
						quantity = maxAmountOfWeapons
						outputChatBox("[MAKEGUN] No puedes dar más de "..maxAmountOfWeapons.." armas a la vez. Intentando generar "..maxAmountOfWeapons.."...", thePlayer, 150, 150, 150)
					end

					local count = 0
					local fails = 0
					local allSerials = ""
					local give, error = ""
					for variable = 1, quantity, 1 do
						local mySerial = exports.global:createWeaponSerial(1, adminDBID, playerDBID)
						give, error = exports.global:giveItem(targetPlayer, 115, weaponID..":"..mySerial..":"..getWeaponNameFromID(weaponID)..":0")
						if give then
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVEWEAPON "..getWeaponNameFromID(weaponID).." "..tostring(mySerial))
							if count == 0 then
								allSerials = mySerial
							else
								allSerials = allSerials.."', '"..mySerial
							end
							count = count + 1
						else
							fails = fails + 1
						end
					end
					if count > 0 then
						local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
						if (hiddenAdmin==0) then
							outputChatBox("[MAKEGUN] Has dado (x"..count..") ".. getWeaponNameFromID(weaponID).." a "..targetPlayerName..".", thePlayer, 0, 255, 0)
							outputChatBox("Has recibido (x"..count..") ".. getWeaponNameFromID(weaponID).." de "..adminTitle.." "..getPlayerName(thePlayer)..".", targetPlayer, 0, 255, 0)
							exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " le dio a " .. targetPlayerName .. " (x"..count..") " .. getWeaponNameFromID(weaponID) .. " con seriales '"..allSerials.."'")
						else
							outputChatBox("[MAKEGUN] Has dado (x"..count..") ".. getWeaponNameFromID(weaponID).." a "..targetPlayerName.." con seriales '"..allSerials, thePlayer, 0, 255, 0)
							outputChatBox("Has recibido (x"..count..") ".. getWeaponNameFromID(weaponID).." de un Admin Oculto.", targetPlayer, 0, 255, 0)
						end
					end
					if fails > 0 then
						outputChatBox("[MAKEGUN] "..fails.." armas no pudieron ser creadas. Fallo del jugador ".. error ..".", thePlayer, 255, 0, 0)
						outputChatBox("[ERROR] "..fails.." armas no pudieron ser recibidas del Admin. Tu ".. error ..".", targetPlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("makegun", givePlayerGun, false, false)
addEvent("onMakeGun", true)
addEventHandler("onMakeGun", root, givePlayerGun)


function givePlayerAmmoIlegal(thePlayer, commandName, targetPlayer, weap_id, rounds)
    if exports["integration"]:isPlayerAdmin(thePlayer) then
        if not targetPlayer or not weap_id or not tonumber(weap_id) or not getWeaponNameFromID(tonumber(weap_id)) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [nick parcial del jugador/id] [id del arma] [rounds - opcional]", thePlayer, 255, 194, 14)
            outputChatBox("Info: https://wiki.multitheftauto.com/wiki/Weapons", thePlayer, 255, 194, 14)
        else
            local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
            if targetPlayer then
                if getElementData(targetPlayer, 'loggedin') ~= 1 then
                    outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
                    return
                end

                weap_id = tonumber(weap_id)
                rounds = tonumber(rounds) or nil
                if exports.weapon:isWeapAmmoless(weap_id) then
                    outputChatBox(getWeaponNameFromID(weap_id) .. " no necesita munición.", thePlayer, 255, 0, 0)
                    return
                end

                -- Nota: Cambiar la función `givePlayerAmmo` para no incluir el serial
                local given, ammo, why = exports.weapon:givePlayerAmmo(thePlayer, targetPlayer, weap_id, nil, rounds)
                if given then
                    outputChatBox("Le diste a " .. targetPlayerName .. " un paquete de " .. ammo.cartridge .. " (" .. ammo.rounds .. " rondas).", thePlayer, 0, 255, 0)
                    outputChatBox(exports.global:getPlayerFullIdentity(thePlayer) .. " te dio un paquete de " .. ammo.cartridge .. " (" .. ammo.rounds .. " rondas).", targetPlayer, 0, 255, 0)
                    if getElementData(thePlayer, 'hiddenadmin') ~= 1 then
                        exports.global:sendMessageToAdmins(exports.global:getPlayerFullIdentity(thePlayer) .. " le dio a " .. targetPlayerName .. " un paquete de " .. ammo.cartridge .. " (" .. ammo.rounds .. " rondas).")
                    end
                    exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVEITEM " .. ammo.cartridge .. " (" .. ammo.rounds .. " rondas).")
                else
                    outputChatBox(why .. " (" .. getWeaponNameFromID(weap_id) .. ")", thePlayer, 255, 0, 0)
                end
            end
        end
    end
end
addCommandHandler("makeammoilegal", givePlayerAmmoIlegal, false, false)


function givePlayerGunAmmo(thePlayer, commandName, targetPlayer, weap_id, rounds)
	if exports["integration"]:isPlayerAdmin(thePlayer) then
		if not targetPlayer or not weap_id or not tonumber(weap_id) or not getWeaponNameFromID(tonumber(weap_id)) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [nick parcial del jugador/id] [id del arma] [rounds -opcional]", thePlayer, 255, 194, 14)
			outputChatBox("Info: https://wiki.multitheftauto.com/wiki/Weapons", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				if getElementData(targetPlayer, 'loggedin') ~= 1 then
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
					return
				end

				weap_id = tonumber(weap_id)
				rounds = tonumber(rounds) or nil
				if exports.weapon:isWeapAmmoless(weap_id) then
					outputChatBox(getWeaponNameFromID(weap_id).." no necesita munición.", thePlayer, 255, 0, 0)
					return
				end

				local given, ammo, why = exports.weapon:givePlayerAmmo(thePlayer, targetPlayer, weap_id, nil, rounds)
				if given then
					outputChatBox("Le diste a "..targetPlayerName.." un paquete de "..ammo.cartridge.." ("..ammo.rounds.." rondas, serial: '"..why.."').", thePlayer, 0, 255, 0)
					outputChatBox(exports.global:getPlayerFullIdentity(thePlayer).." te dio un paquete de "..ammo.cartridge.." ("..ammo.rounds.." rondas, serial: '"..why.."').", targetPlayer, 0, 255, 0)
					if getElementData(thePlayer, 'hiddenadmin') ~= 1 then
						exports.global:sendMessageToAdmins(exports.global:getPlayerFullIdentity(thePlayer).." le dio a "..targetPlayerName.." un paquete de "..ammo.cartridge.." ("..ammo.rounds.." rondas, serial: '"..why.."').")
					end
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVEITEM "..ammo.cartridge.." ("..ammo.rounds.." rondas, serial: '"..why.."').")
				else
					outputChatBox(why.." ("..getWeaponNameFromID(weap_id)..")", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("makeammo", givePlayerGunAmmo, false, false)

function givePlayerItem(thePlayer, commandName, targetPlayer, itemID, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not (itemID) or not (...) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID] [ID del Item] [Valor del Item]", thePlayer, 255, 194, 14)
		else
			local itemValue = table.concat({...}, " ")
			itemValue = tonumber(itemValue) or itemValue

			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			local preventSpawn = exports["item-system"]:getItemPreventSpawn(itemID, itemValue)
			if preventSpawn then
				exports.hud:sendBottomNotification(thePlayer, "Item No Spawnable", "Este ítem no puede ser generado. Puede estar temporalmente restringido o solo obtenible IC.")
				return false
			end

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if not tonumber(itemID) then
					_itemID, err = exports["item-system"]:getItemIDByName(itemID)
					if not _itemID then
						outputChatBox(("Se encontraron %s ítems con el nombre '%s'."):format(#err, itemID), thePlayer, 255, 0, 0)
						for i, v in pairs(err) do
							outputChatBox(("    ↪ (#%s) %s"):format(v.id, v.name), thePlayer, 255, 194, 14)
						end
						return false
					else
						itemID = _itemID
					end
				else
					itemID = tonumber(itemID)
				end

				if itemID == 16 then
					if not tonumber(itemValue) then
						outputChatBox("El ID de la skin debe ser un número entero. Para ropa personalizada, usa el NPC Dupont.", thePlayer, 255, 0, 0)
						return false
					elseif itemValue == 300 and not exports.integration:isPlayerLeadAdmin(thePlayer) then
						outputChatBox("No tienes permisos suficientes para generar la skin de perro.", thePlayer, 255, 0, 0)
						return false
					end
				elseif itemID == 114 and exports.npc:getDisabledUpgrades()[tonumber(itemValue)] then
					outputChatBox("Este ítem está temporalmente deshabilitado.", thePlayer, 255, 0, 0)
					return false
				elseif (itemID == 169 or itemID == 150) then
					outputChatBox("ID del Ítem inválido.", thePlayer, 255, 0, 0)
					return false
				elseif (itemID == 74 or itemID == 150 or itemID == 75 or itemID == 78 or itemID == 2 or itemID == 216) and not exports.integration:isPlayerLeadAdmin(thePlayer) then
					exports.hud:sendBottomNotification(thePlayer, "Ítems Prohibidos", "Solo los Administradores Senior+ pueden generar este tipo de ítem.")
					return false
				elseif (itemID == 84) and not exports.integration:isPlayerAdmin(thePlayer) then
				elseif itemID == 114 and not exports.integration:isPlayerTrialAdmin(thePlayer) then
				elseif (itemID == 262 or itemID == 263) and not exports.integration:isPlayerLeadAdmin(thePlayer) then
				elseif (itemID == 115 or itemID == 116 or itemID == 68 or itemID == 134) then
					outputChatBox("Lo siento, no puedes usar esto con /giveitem.", thePlayer, 255, 0, 0)
					return
				elseif (logged==0) then
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
					return
				end

				local name = call(getResourceFromName("item-system"), "getItemName", itemID, itemValue)

				if itemID > 0 and name and name ~= "?" then
					local success, reason = exports.global:giveItem(targetPlayer, itemID, itemValue)
					if success then
						outputChatBox("El jugador " .. targetPlayerName .. " ha recibido un " .. name .. " con valor " .. itemValue .. ".", thePlayer, 0, 255, 0)
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVEITEM "..name.." "..tostring(itemValue))
						triggerClientEvent(targetPlayer, "item:updateclient", targetPlayer)
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
						if (hiddenAdmin==0) then
							outputChatBox(tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " te ha dado un " .. name .. " con valor " .. itemValue .. ".", targetPlayer, 0, 255, 0)
						else
							outputChatBox("Un Admin Oculto te ha dado un " .. name .. " con valor " .. itemValue .. ".", targetPlayer, 0, 255, 0)
						end
					else
						outputChatBox("No se pudo dar a " .. targetPlayerName .. " un " .. name .. ": " .. tostring(reason), thePlayer, 255, 0, 0)
					end
				else
					outputChatBox("ID del Ítem inválido.", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("giveitem", givePlayerItem, false, false)



-- /GIVEPEDITEM
function givePedItem(thePlayer, commandName, ped, itemID, ...)
	if (exports.integration:isPlayerHeadAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not (itemID) or not (...) or not (ped) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [ID del Ped] [ID del Ítem] [Valor del Ítem]", thePlayer, 255, 194, 14)
		else
			if ped then
				--local logged = getElementData(targetPlayer, "loggedin")
				local element = exports.pool:getElement("ped", tonumber(ped))
				local pedname = getElementData(element, "rpp.npc.name")
				itemID = tonumber(itemID)
				local itemValue = table.concat({...}, " ")
				itemValue = tonumber(itemValue) or itemValue

				if ( itemID == 74 or itemID == 150 or itemID == 75 or itemID == 78 or itemID == 2 or itemID == 216) and not exports.integration:isPlayerLeadAdmin(thePlayer) then -- Ítems Prohibidos
					exports.hud:sendBottomNotification(thePlayer, "Ítems Prohibidos", "Solo los Administradores Senior+ pueden generar este tipo de ítem.")
					return false
				elseif ( itemID == 84 ) and not exports.global:isPlayerAdmin(thePlayer) then
				elseif itemID == 114 and not exports.global:isPlayerTrialAdmin(thePlayer) then
				--elseif (itemID == 115 or itemID == 116) then
				--	outputChatBox("No es posible usar este ítem con /giveitem, lo siento.", thePlayer, 255, 0, 0)
				else
					local name = call(getResourceFromName("item-system"), "getItemName", itemID, itemValue)

					if itemID > 0 and name and name ~= "?" then
						local success, reason = exports.global:giveItem(element, itemID, itemValue)
						if success then
							outputChatBox("El Ped "..tostring(pedname) or "".." (".. tostring(ped) ..") ahora tiene un " .. name .. " con valor " .. itemValue .. ".", thePlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, ped, "GIVEITEM "..name.." "..tostring(itemValue))
							if element then
								exports['item-system']:npcUseItem(element, itemID)
							else
								outputChatBox("No se pudo obtener el elemento del ped con ID.", thePlayer, 255, 255, 255)
							end
						else
							outputChatBox("No se pudo dar al ped " .. tostring(ped) .. " un " .. name .. ": " .. tostring(reason), thePlayer, 255, 0, 0)
						end
					else
						outputChatBox("ID del Ítem inválido.", thePlayer, 255, 0, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("givepeditem", givePedItem, false, false)

local allowedFactions = {
	[147] = { ['80'] = true, ['89'] = true, ['95'] = true }, -- Dinoco
	[212] = { ['89'] = true, ['95'] = true }, -- Sparta Inc.
	[159] = { ['80'] = true, ['89'] = true, ['95'] = true }, -- Western Solutions LLC
}
	
function makeGenericItemCargo(thePlayer, admin, genericType, price, quantity, name, model, scale, texURL, texName)
	local currencyCharacter = exports["global"]:getCurrencyCharacter()
	local itemID = (tonumber(genericType) == 1 and 80) or (tonumber(genericType) == 2 and 89) or (tonumber(genericType) == 3 and 95) or false
	
	-- comprobaciones de facción
	local factionID, isLeader = false, false
	if not admin then
		factionID = exports.factions:getCurrentFactionDuty(thePlayer) or 0
		if (not allowedFactions[factionID]) or (not allowedFactions[factionID][tostring(itemID)]) then
			outputChatBox("Necesitas estar en servicio de una facción con el beneficio de generación genérica.", thePlayer, 255, 0, 0)
			return false
		end
		isLeader = exports.factions:hasMemberPermissionTo(thePlayer, factionID, "add_member")
		if (not isLeader) then
			outputChatBox("Solo los líderes de facción pueden generar ítems genéricos.", thePlayer, 255, 0, 0)
			return false
		end
	end
	-- fin de las comprobaciones
	
	if getElementData(thePlayer, "loggedin") == 1 then
		local fPrice = exports.global:formatMoney(price)
		if not exports.global:takeMoney((factionID and exports.factions:getFactionFromID(factionID)) or thePlayer, price) then
			outputChatBox("No pudiste pagar "..currencyCharacter.."" .. fPrice .. " para un '" .. name .. "'.", thePlayer, 255, 0, 0)
			return false
		end

		local playerName = exports.global:getPlayerName(thePlayer)
		
		if not admin then
			exports.bank:addBankTransactionLog((factionID and -factionID) or getElementData(thePlayer, "account:character:id"), 0, price, 15, "Orden de Chuckup (" .. playerName .. ")")
		end
		
		local metadata = { ['item_name'] = name, ['model'] = model, ['scale'] = scale or 1 }

		if texURL and texName then
			metadata['url'] = texURL
			metadata['texture'] = texName
		end

		for k, v in pairs(metadata) do -- corrección para saltos de línea no deseados
			if type(v) == "string" then
				metadata[k] = v:gsub("\n", "")
			end
		end

		for i = 1, tonumber(quantity) do
			local success, reason = (genericType == 1 and exports.global:giveItem(thePlayer, itemID, "1", metadata)) or exports.global:giveItem(thePlayer, itemID, name .. ":" .. model)
			if not success then
				outputChatBox("No se pudo crear algunos ítems genéricos. El proceso se detuvo en el ítem ".. tostring(i) .. "/" .. quantity .. ".", thePlayer, 255, 0, 0)
				outputChatBox("Razón: " .. reason, thePlayer, 255, 0, 0)
				break
			end
		end

		outputChatBox("[MAKEGENERIC] Has creado " .. quantity .. "x " .. name .. " por "..currencyCharacter.."" .. exports.global:formatMoney(price) .. ".", thePlayer, 100, 255, 100)
		exports.global:sendWrnToStaffOnDuty(playerName.." ha creado (".. quantity ..") '"..name.."' para sí mismo por "..currencyCharacter..""..fPrice..".", (admin and "ADMIN" or exports.factions:getFactionName(factionID)))
		exports.logs:dbLog(thePlayer, 4, thePlayer, (admin and "ADMIN" or exports.factions:getFactionName(factionID)) .. " makegeneric " .. name .. " (x" .. quantity .. ") por " .. fPrice)
		triggerClientEvent(thePlayer, "item:updateclient", thePlayer)

		return true
	end
end
addEvent("createCargoGeneric", true)
addEventHandler("createCargoGeneric", getResourceRootElement(), makeGenericItemCargo)

-- /TAKEITEM
function takePlayerItem(thePlayer, commandName, targetPlayer, itemID, ...)
    if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
        if not (itemID) or not (...) or not (targetPlayer) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID] [ID del Ítem] [Valor del Ítem]", thePlayer, 255, 194, 14)
        else
            local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
            if targetPlayer then
                local logged = getElementData(targetPlayer, "loggedin")
                local itemValue = table.concat({...}, " ")
                itemID = tonumber(itemID)
                itemValue = tonumber(itemValue) or itemValue
                local displayItemName = exports['item-system']:getItemName(itemID)

                if (logged==0) then
                    outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
                elseif (logged==1) then
                    if exports.global:hasItem(targetPlayer, itemID, itemValue) then
                        if (commandName == "delplayeritem") then
                            outputChatBox("Has eliminado el ítem " .. displayItemName .. " con el valor de (" .. itemValue .. ") del inventario de " .. targetPlayerName .. ".", thePlayer, 0, 255, 0)
                            exports.global:takeItem(targetPlayer, itemID, itemValue)
                            exports.logs:dbLog(thePlayer, 4, targetPlayer, "DELPLAYERITEM "..tostring(itemID).." "..tostring(itemValue))
                            triggerClientEvent(targetPlayer, "item:updateclient", targetPlayer)
                        elseif (commandName == "takeitem") then
                            outputChatBox("Has tomado el ítem " .. displayItemName .. " con el valor de (" .. itemValue .. ") de " .. targetPlayerName .. " y lo has transferido a tu inventario.", thePlayer, 0, 255, 0)
                            exports.global:takeItem(targetPlayer, itemID, itemValue)
                            exports.global:giveItem(thePlayer, itemID, itemValue)
                            exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKEITEM "..tostring(itemID).." "..tostring(itemValue))
                            triggerClientEvent(targetPlayer, "item:updateclient", targetPlayer)
                        end
                    else
                        outputChatBox("El jugador no tiene ese ítem", thePlayer, 255, 0, 0)
                    end
                end
            end
        end
    end
end
addEvent("admin-system:takeItem", true)
addEventHandler("admin-system:takeItem", root, takePlayerItem)
addCommandHandler("takeitem", takePlayerItem, false, false)
addCommandHandler("delplayeritem", takePlayerItem, false, false)



-- /SETHP
function setPlayerHealth(thePlayer, commandName, targetPlayer, health)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not tonumber(health) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID] [Salud]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if tonumber(health) < getElementHealth(targetPlayer) and exports["integration"]:getAdminLevel(thePlayer) < exports["integration"]:getAdminLevel(targetPlayer) then
					outputChatBox("No permitido.", thePlayer, 255, 0, 0)
				elseif not setElementHealth(targetPlayer, tonumber(health)) then
					outputChatBox("Valor de salud inválido.", thePlayer, 255, 0, 0)
				else
					--mysql:query_free("UPDATE characters SET health=0 WHERE id="..getElementData(targetPlayer, 'dbid'))
					outputChatBox("El jugador " .. targetPlayerName .. " ha recibido " .. health .. " de Salud.", thePlayer, 0, 255, 0)
					triggerEvent("onPlayerHeal", targetPlayer, true)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETHP "..health)
				end
			end
		end
	end
end
addCommandHandler("sethp", setPlayerHealth, false, false)

function adminHeal(thePlayer, commandName, targetPlayer)
	if (exports.global:isStaffOnDuty(thePlayer)) then
		local health = 100
		local targetPlayerName = getPlayerName(thePlayer):gsub("_", " ")
		if not (targetPlayer) then
			targetPlayer = thePlayer
		else
			targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
		end

		if targetPlayer then
			setElementHealth(targetPlayer, tonumber(health))
			outputChatBox("El jugador " .. targetPlayerName .. " ha recibido " .. health .. " de Salud.", thePlayer, 0, 255, 0)
			triggerEvent("onPlayerHeal", targetPlayer, true)
			exports.logs:dbLog(thePlayer, 4, targetPlayer, "AHEAL "..health)
		end
	end
end
addCommandHandler("aheal", adminHeal, false, false)

--[[ /SETARMOR
function setPlayerArmour(thePlayer, commandName, targetPlayer, armor)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (armor) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID] [Armadura]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged==0) then
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
				elseif (tostring(type(tonumber(armor))) == "number") then
					local setArmor = setPedArmor(targetPlayer, tonumber(armor))
					outputChatBox("El jugador " .. targetPlayerName .. " ha recibido " .. armor .. " de Armadura.", thePlayer, 0, 255, 0)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETARMOR "..tostring(armor))
				else
					outputChatBox("Valor de armadura inválido.", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("setarmor", setPlayerArmour, false, false)
]]--

-- /SETARMOR
-- Armadura solo para miembros de las fuerzas del orden, a menos que el admin sea lead+. - Chuevo, 19/05/13
function setPlayerArmour(thePlayer, theCommand, targetPlayer, armor)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) or not (armor) then
			outputChatBox("SINTAXIS: /" .. theCommand .. " [Nick Parcial del Jugador / ID] [Tipo]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged==1) then
					local currentArmor = tonumber(getPedArmor(thePlayer))
					if (tostring(type(tonumber(armor))) == "number") and tonumber(armor) < currentArmor then
						local targetPlayerFaction = getElementData(targetPlayer, "faction")
						if (targetPlayerFaction[1]) or (targetPlayerFaction[15]) or (targetPlayerFaction[59]) then
							local setArmor = setPedArmor(targetPlayer, tonumber(armor))
							outputChatBox("El jugador " .. targetPlayerName .. " ha recibido " .. armor .. " de Armadura.", thePlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETARMOR " ..tostring(armor))
						elseif (not targetPlayerFaction[1]) or (not targetPlayerFaction[15]) or (not targetPlayerFaction[59]) then
							if (exports.integration:isPlayerAdmin(thePlayer)) then
								local setArmor = setPedArmor(targetPlayer, tonumber(armor))
								outputChatBox("El jugador " .. targetPlayerName .. " ha recibido " .. armor .. " de Armadura.", thePlayer, 0, 255, 0)
								exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETARMOR " ..tostring(armor))
							else
								outputChatBox("Este jugador no está en una facción de fuerzas del orden. Contacta a un administrador lead+ para establecer armadura.", thePlayer, 255, 0, 0)
							end
						end
					else
						outputChatBox("Este comando ya no se usa. Por favor, usa /items con los IDs 162, 219, 220 o 221.", thePlayer)
					end
				else
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("setarmor", setPlayerArmour, false, false)

-- /SETSKIN
function setPlayerSkinCmd(thePlayer, commandName, targetPlayer, skinID, clothingID)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (skinID) or not (targetPlayer) then -- El ID de ropa es un argumento opcional
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID] [ID del Skin] (ID de Ropa)", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged==0) then
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
				elseif tostring(type(tonumber(skinID))) == "number" and tonumber(skinID) ~= 0 then
					if tonumber(skinID) == 300 and not exports.integration:isPlayerLeadAdmin(thePlayer) then return false end -- solo senior+ puede establecer skins de perros

					local fat = getPedStat(targetPlayer, 21)
					local muscle = getPedStat(targetPlayer, 23)

					setPedStat(targetPlayer, 21, 0)
					setPedStat(targetPlayer, 23, 0)
					local oldSkin = getElementModel(targetPlayer)
					local skin = setElementModel(targetPlayer, tonumber(skinID))

					setPedStat(targetPlayer, 21, fat)
					setPedStat(targetPlayer, 23, muscle)
					if not (skin) and tonumber(oldSkin) ~= tonumber(skin) then
						outputChatBox("ID de skin inválido.", thePlayer, 255, 0, 0)
					else
						if not tonumber(clothingID) then
							outputChatBox("El jugador " .. targetPlayerName .. " ha recibido el skin " .. skinID .. ".", thePlayer, 0, 255, 0)
							setElementData(targetPlayer, 'clothing:id', nil, true)
							mysql:query_free("UPDATE characters SET skin = " .. mysql:escape_string(skinID) .. ", clothingid = NULL WHERE id=" .. mysql:escape_string(getElementData(targetPlayer, "dbid") .. "") )
							clothingID = ""
						else
							outputChatBox("El jugador " .. targetPlayerName .. " ha recibido el skin " .. skinID .. " y la ropa " .. clothingID  .. ".", thePlayer, 0, 255, 0)
							setElementData(targetPlayer, 'clothing:id', tonumber(clothingID), true)
							mysql:query_free("UPDATE characters SET skin = " .. mysql:escape_string(skinID) .. ", clothingid = " .. mysql:escape_string(clothingID) .. " WHERE id=" .. mysql:escape_string(getElementData(targetPlayer, "dbid") .. "") )
						end

						exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETSKIN "..tostring(skinID).." ROPA "..tostring(clothingID))
					end
				else
					outputChatBox("ID de skin inválido.", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("setskin", setPlayerSkinCmd, false, false)

-- /CHANGENAME
function asetPlayerName(thePlayer, commandName, targetPlayer, ...)
	if (exports.global:isStaffOnDuty(thePlayer)) then
		if not (...) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID] [Nuevo Nick del Jugador]", thePlayer, 255, 194, 14)
		else
			local newName = table.concat({...}, "_")
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local hoursPlayed = getElementData(targetPlayer, "hoursplayed")
				if hoursPlayed > 5 and not exports.integration:isPlayerAdmin(thePlayer) then
					outputChatBox("Solo los Administradores Regulares o superiores pueden cambiar el nombre de un personaje que tenga más de 5 horas de juego.", thePlayer, 255, 0, 0)
					return false
				end
				if newName == targetPlayerName then
					outputChatBox("El nombre del jugador ya es ese.", thePlayer, 255, 0, 0)
				else
					local dbid = getElementData(targetPlayer, "dbid")
					local result = mysql:query("SELECT charactername FROM characters WHERE charactername='" .. mysql:escape_string(newName) .. "' AND id != " .. mysql:escape_string(dbid))

					if (mysql:num_rows(result)>0) then
						outputChatBox("Este nombre ya está en uso.", thePlayer, 255, 0, 0)
					else
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "legitnamechange", 1, false)
						local name = setPlayerName(targetPlayer, tostring(newName))

						if (name) then
							exports['cache']:clearCharacterName(dbid)
							mysql:query_free("UPDATE characters SET charactername='" .. mysql:escape_string(newName) .. "' WHERE id = " .. mysql:escape_string(dbid))
							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

							local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
							local processedNewName = string.gsub(tostring(newName), "_", " ")
							if (hiddenAdmin==0) then
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " cambió el nombre de " .. targetPlayerName .. " a " .. newName .. ".")
								outputChatBox("El nombre de tu personaje ha sido cambiado de '"..targetPlayerName .. "' a '" .. tostring(newName) .. "' por "..adminTitle.." "..getPlayerName(thePlayer)..".", targetPlayer, 0, 255, 0)
							else
								outputChatBox("El nombre de tu personaje ha sido cambiado de '"..targetPlayerName .. "' a " .. processedNewName .. "' por un Administrador Oculto.", targetPlayer, 0, 255, 0)
							end
							outputChatBox("Cambiaste el nombre de " .. targetPlayerName .. " a '" .. processedNewName .. "'.", thePlayer, 0, 255, 0)

							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "legitnamechange", 0, false)

							exports.logs:dbLog(thePlayer, 4, targetPlayer, "CHANGENAME "..targetPlayerName.." -> "..tostring(newName))
							--triggerClientEvent(targetPlayer, "updateName", targetPlayer, getElementData(targetPlayer, "dbid"))

							exports.global:updateNametagColor(targetPlayer)
						else
							outputChatBox("Fallo al cambiar el nombre.", thePlayer, 255, 0, 0)
						end
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "legitnamechange", 0, false)
					end
					mysql:free_result(result)
				end
			end
		end
	end
end
addCommandHandler("changename", asetPlayerName, false, false)


-- /HIDEADMIN
function hideAdmin(thePlayer, commandName)
	if exports.integration:isPlayerLeadAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
		local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

		if (hiddenAdmin == 0) then
			exports.anticheat:changeProtectedElementDataEx(thePlayer, "hiddenadmin", 1, true)
			outputChatBox("Administrador Oculto - ACTIVADO", thePlayer, 255, 194, 14)
		elseif (hiddenAdmin == 1) then
			exports.anticheat:changeProtectedElementDataEx(thePlayer, "hiddenadmin", 0, true)
			outputChatBox("Administrador Oculto - DESACTIVADO", thePlayer, 255, 194, 14)
		end
		exports.global:updateNametagColor(thePlayer)
		mysql:query_free("UPDATE account_details SET hiddenadmin=" .. mysql:escape_string(getElementData(thePlayer, "hiddenadmin")) .. " WHERE account_id = " .. mysql:escape_string(getElementData(thePlayer, "account:id")) )
	end
end
addCommandHandler("hideadmin", hideAdmin, false, false)

-- /SLAP
function slapPlayer(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local thePlayerPower = exports.global:getPlayerAdminLevel(thePlayer)
				local targetPlayerPower = exports.global:getPlayerAdminLevel(targetPlayer)
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged == 0) then
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
				elseif (targetPlayerPower > thePlayerPower) then -- Verifica que el administrador no intente golpear a alguien de rango superior
					outputChatBox("No puedes golpear a este jugador ya que tiene un rango de administrador más alto que el tuyo.", thePlayer, 255, 0, 0)
				else
					local x, y, z = getElementPosition(targetPlayer)

					if (isPedInVehicle(targetPlayer)) then
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "realinvehicle", 0, false)
						removePedFromVehicle(targetPlayer)
					end
					detachElements(targetPlayer)

					setElementPosition(targetPlayer, x, y, z + 15)
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

					if (hiddenAdmin == 0) then
						local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
						exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " golpeó a " .. targetPlayerName .. ".")
					end
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SLAP")
				end
			end
		end
	end
end
addCommandHandler("slap", slapPlayer, false, false)

-- HEADS Hidden OOC
function hiddenOOC(thePlayer, commandName, ...)
	local logged = getElementData(thePlayer, "loggedin")

	if (exports.integration:isPlayerLeadAdmin(thePlayer)) then
		if not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Mensaje]", thePlayer, 255, 194, 14)
		else
			local players = exports.pool:getPoolElementsByType("player")
			local message = table.concat({...}, " ")

			for index, arrayPlayer in ipairs(players) do
				local logged = getElementData(arrayPlayer, "loggedin")

				if (logged == 1) and getElementData(arrayPlayer, "globalooc") == 1 then
					outputChatBox("(( Administrador Oculto: " .. message .. " ))", arrayPlayer, 255, 255, 255)
				end
			end
		end
	end
end
addCommandHandler("ho", hiddenOOC, false, false)

-- HEADS Hidden Whisper
function hiddenWhisper(thePlayer, command, who, ...)
	if (exports.integration:isPlayerLeadAdmin(thePlayer)) then
		if not (who) or not (...) then
			outputChatBox("SINTAXIS: /" .. command .. " [Nick Parcial del Jugador / ID] [Mensaje]", thePlayer, 255, 194, 14)
		else
			message = table.concat({...}, " ")
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, who)

			if (targetPlayer) then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged == 1) then
					local playerName = getPlayerName(thePlayer)
					outputChatBox("MP de Administrador Oculto: " .. message, targetPlayer, 255, 194, 14)
					outputChatBox("MP Oculto Enviado a " .. targetPlayerName .. ": " .. message, thePlayer, 255, 194, 14)
				elseif (logged == 0) then
					outputChatBox("El jugador no ha iniciado sesión aún.", thePlayer, 255, 194, 14)
				end
			end
		end
	end
end
addCommandHandler("hw", hiddenWhisper, false, false)

-- Kick
function kickAPlayer(thePlayer, commandName, targetPlayer, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Razón]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				local thePlayerPower = exports.global:getPlayerAdminLevel(thePlayer)
				local targetPlayerPower = exports.global:getPlayerAdminLevel(targetPlayer)
				reason = table.concat({...}, " ")

				if (targetPlayerPower <= thePlayerPower) then
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
					local playerName = getPlayerName(thePlayer)

					addAdminHistory(targetPlayer, thePlayer, reason, 1, 0)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "PKICK "..reason)
					if (hiddenAdmin == 0) then
						if commandName ~= "skick" then
							local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
							exports.global:sendMessageToAdmins("[PKICK]: " .. adminTitle .. " " .. playerName .. " expulsó a " .. targetPlayerName .. " del juego.")
							exports.global:sendMessageToAdmins("[PKICK]: Razón: " .. reason .. ".")
						end
						kickPlayer(targetPlayer, thePlayer, reason)
					else
						if commandName ~= "skick" then
							exports.global:sendMessageToAdmins("[PKICK]: "..targetPlayerName.." ha sido expulsado del juego.")
							exports.global:sendMessageToAdmins("[PKICK]: Razón: " .. reason .. ".")
						end
						kickPlayer(targetPlayer, root, reason)
					end

				else
					outputChatBox("Este jugador es un administrador de nivel superior al tuyo.", thePlayer, 255, 0, 0)
					outputChatBox(playerName .. " intentó ejecutar el comando de expulsión en ti.", targetPlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("pkick", kickAPlayer, false, false)
addCommandHandler("skick", kickAPlayer, false, false)


--MAXIME
function setMoney(thePlayer, commandName, target, money, ...)
	if exports["integration"]:isPlayerAdmin(thePlayer) then
		if not (target) or not money or not tonumber(money) or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Dinero] [Razón]", thePlayer, 255, 194, 14)
		else
			local username = getPlayerName(thePlayer)
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

			if targetPlayer then
				local currencyCharacter = exports["global"]:getCurrencyCharacter()
				money = tonumber(money) or 0
				if money and money > 500000 then
					outputChatBox("Por razones de seguridad, no se permite asignar más de "..currencyCharacter.."500,000 a un jugador de una sola vez.", thePlayer, 255, 0, 0)
					return false
				end

				if not exports.global:setMoney(targetPlayer, money) then
					outputChatBox("No se pudo asignar esa cantidad.", thePlayer, 255, 0, 0)
					return false
				end

				exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETMONEY "..money)

				local amount = exports.global:formatMoney(money)
				reason = table.concat({...}, " ")
				outputChatBox(targetPlayerName .. " ha recibido "..currencyCharacter.."" .. amount .. ".", thePlayer)
				outputChatBox("El administrador " .. username .. " ha establecido tu dinero en "..currencyCharacter.."" .. amount .. ".", targetPlayer)
				outputChatBox("Razón: " .. reason .. ".", targetPlayer)
				local targetUsername = string.gsub(getElementData(targetPlayer, "account:username"), "_", " ")
				targetUsername = mysql:escape_string(targetUsername)
				local targetCharacterName = mysql:escape_string(targetPlayerName)

				if tonumber(money) >= 5000 then
					local content = {
						{"Administrador:", username},
						{"Dinero establecido a username:", targetUsername},
						{"Nombre del personaje:", targetCharacterName},
						{"Cantidad:", ""..currencyCharacter..""..amount},
						{"Razón:", reason}
					}
				end
				exports.global:sendMessageToAdmins("[SETMONEY] El administrador " .. username .. " ha establecido el dinero de ("..targetUsername..") "..targetCharacterName.." en "..currencyCharacter.."" .. amount.." ("..reason..")." )
			end
		end
	end
end
addCommandHandler("setmoney", setMoney, false, false)

--MAXIME
function giveMoney(thePlayer, commandName, target, money, ...)
	if exports["integration"]:isPlayerAdmin(thePlayer) then
		if not (target) or not money or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Dinero] [Razón]", thePlayer, 255, 194, 14)
		else
			local username = getPlayerName(thePlayer)
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

			if targetPlayer then
				local currencyCharacter = exports["global"]:getCurrencyCharacter()
				money = tonumber(money) or 0
				if money and money > 500000 then
					outputChatBox("Por razones de seguridad, solo se permite dar a un jugador menos de "..currencyCharacter.."500,000 de una sola vez.", thePlayer, 255, 0, 0)
					return false
				end

				if not exports.global:giveMoney(targetPlayer, money) then
					outputChatBox("No se pudo dar esa cantidad al jugador.", thePlayer, 255, 0, 0)
					return false
				end

				exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVEMONEY " ..money)

				local amount = exports.global:formatMoney(money)
				reason = table.concat({...}, " ")
				outputChatBox("Has dado " .. targetPlayerName .. " "..currencyCharacter.."" .. amount .. ".", thePlayer)
				outputChatBox("El administrador " .. username .. " te ha dado: "..currencyCharacter.."" .. amount .. ".", targetPlayer)
				outputChatBox("Razón: " .. reason .. ".", targetPlayer)

				local targetUsername = string.gsub(getElementData(targetPlayer, "account:username"), "_", " ")
				targetUsername = mysql:escape_string(targetUsername)
				local targetCharacterName = mysql:escape_string(targetPlayerName)

				if tonumber(money) >= 1 then
					local content = {
						{"Administrador:", username},
						{"Dado a username:", targetUsername},
						{"Nombre del personaje:", targetCharacterName},
						{"Cantidad:", ""..currencyCharacter..""..amount},
						{"Razón:", reason}
					}
				end
				exports.global:sendMessageToAdmins("[GIVEMONEY] El administrador " .. username .. " ha dado a ("..targetUsername..") "..targetCharacterName.." "..currencyCharacter.."" .. amount .. " ("..reason..").")
			end
		end
	end
end
addCommandHandler("givemoney", giveMoney, false, false)

--MAXIME
function takeMoney(thePlayer, commandName, target, money, ...)
	if exports["integration"]:isPlayerAdmin(thePlayer) then
		if not (target) or not money or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Dinero] [Razón]", thePlayer, 255, 194, 14)
		else
			local username = getPlayerName(thePlayer)
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

			if targetPlayer then
				local currencyCharacter = exports["global"]:getCurrencyCharacter()
				money = tonumber(money) or 0
				local amount = exports.global:formatMoney(money)
				if not exports.global:takeMoney(targetPlayer, money) then
					outputChatBox("No se pudo quitar "..currencyCharacter..""..amount.." al jugador.", thePlayer, 255, 0, 0)
					return false
				end

				exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKEMONEY " ..money)

				outputChatBox("Has quitado a " .. targetPlayerName .. " "..currencyCharacter.."" .. amount .. ".", thePlayer)
				outputChatBox("El administrador " .. username .. " te ha quitado: "..currencyCharacter.."" .. amount .. ".", targetPlayer)

				local targetUsername = string.gsub(getElementData(targetPlayer, "account:username"), "_", " ")
				targetUsername = mysql:escape_string(targetUsername)
				local targetCharacterName = mysql:escape_string(targetPlayerName)
				reason = table.concat({...}, " ")
				if tonumber(money) >= 5000 then
					local content = {
						{"Administrador:", username},
						{"Quitado a username:", targetUsername},
						{"Nombre del personaje:", targetCharacterName},
						{"Cantidad:", ""..currencyCharacter..""..amount},
						{"Razón:", reason}
					}
				end
				exports.global:sendMessageToAdmins("[TAKEMONEY] El administrador " .. username .. " ha quitado a ("..targetUsername..") "..targetCharacterName.." "..currencyCharacter.."" .. amount .. ". ("..reason..")")
			end
		end
	end
end
addCommandHandler("takemoney", takeMoney, false, false)


-----------------------------------[FREEZE]----------------------------------
function freezePlayer(thePlayer, commandName, target)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (target) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			if targetPlayer then
				local textStr = "administrador"
				local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
				local veh = getPedOccupiedVehicle(targetPlayer)
				if (veh) then
					setElementFrozen(veh, true)
					toggleAllControls(targetPlayer, false, true, false)
					outputChatBox("Has sido congelado por un ".. textStr ..". Ten cuidado al seguir las instrucciones.", targetPlayer)
					outputChatBox("Has congelado a " ..targetPlayerName.. ".", thePlayer)
				else
					detachElements(targetPlayer)
					toggleAllControls(targetPlayer, false, true, false)
					setElementFrozen(targetPlayer, true)
					setPedWeaponSlot(targetPlayer, 0)
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "freeze", 1, false)
					outputChatBox("Has sido congelado por un ".. textStr ..". Ten cuidado al seguir las instrucciones.", targetPlayer)
					outputChatBox("Has congelado a " ..targetPlayerName.. ".", thePlayer)
				end

				local username = getPlayerName(thePlayer)
				exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. username .. " congeló a " .. targetPlayerName .. ".")
				exports.logs:dbLog(thePlayer, 4, targetPlayer, "FREEZE")
			end
		end
	end
end
addCommandHandler("freeze", freezePlayer, false, false)
addEvent("remoteFreezePlayer", true)
addEventHandler("remoteFreezePlayer", root, freezePlayer)

-----------------------------------[UNFREEZE]----------------------------------
function unfreezePlayer(thePlayer, commandName, target)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (target) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			if targetPlayer then
				local textStr = "administrador"
				local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

				local veh = getPedOccupiedVehicle(targetPlayer)
				if (veh) then
					setElementFrozen(veh, false)
					toggleAllControls(targetPlayer, true, true, true)
					if (isElement(targetPlayer)) then
						outputChatBox("Has sido descongelado por un ".. textStr ..". Gracias por tu cooperación.", targetPlayer)
					end

					if (isElement(thePlayer)) then
						outputChatBox("Has descongelado a " ..targetPlayerName.. ".", thePlayer)
					end
				else
					toggleAllControls(targetPlayer, true, true, true)
					setElementFrozen(targetPlayer, false)
					-- Desactivar el cambio de armas si está restringido
					if getElementData(targetPlayer, "restrain") == 1 then
						setPedWeaponSlot(targetPlayer, 0)
						toggleControl(targetPlayer, "next_weapon", false)
						toggleControl(targetPlayer, "previous_weapon", false)
					end
					exports.anticheat:changeProtectedElementDataEx(targetPlayer, "freeze", false, false)
					outputChatBox("Has sido descongelado por un ".. textStr ..". Gracias por tu cooperación.", targetPlayer)
					outputChatBox("Has descongelado a " ..targetPlayerName.. ".", thePlayer)
				end

				local username = getPlayerName(thePlayer)
				exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. username .. " descongeló a " .. targetPlayerName .. ".")
				exports.logs:dbLog(thePlayer, 4, targetPlayer, "UNFREEZE")
			end
		end
	end
end
addCommandHandler("unfreeze", unfreezePlayer, false, false)

function adminDuty(thePlayer, commandName)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local adminduty = getElementData(thePlayer, "duty_admin")
		local username = getPlayerName(thePlayer)

		if adminduty == 0 then
			exports.anticheat:changeProtectedElementDataEx(thePlayer, "duty_admin", 1, true)
			
			exports.global:sendMessageToAdmins("AdmDuty: " .. username .. " está de servicio.")
		else
			exports.global:sendMessageToAdmins("AdmDuty: " .. username .. " salió del servicio.")
			
			exports.anticheat:changeProtectedElementDataEx(thePlayer, "duty_admin", 0, true)
			
			if getElementData(thePlayer, "supervising") == true then
				setElementData(thePlayer, "supervising", false)
				setElementData(thePlayer, "supervisorBchat", false)
				setElementAlpha(thePlayer, 255)
			end
		end
		
		mysql:query_free("UPDATE account_details SET duty_admin=" .. mysql:escape_string(getElementData(thePlayer, "duty_admin")) .. " WHERE account_id = '" .. mysql:escape_string(getElementData(thePlayer, "account:id")).."'" )
		exports.global:updateNametagColor(thePlayer)
	end
end
addCommandHandler("adminduty", adminDuty, false, false)
addCommandHandler("aduty", adminDuty, false, false)
addEvent("admin-system:adminduty", true)
addEventHandler("admin-system:adminduty", root, adminDuty)

-- OBTENER ID DEL JUGADOR
function getPlayerID(thePlayer, commandName, target)
	if not (target) then
		outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador]", thePlayer, 255, 194, 14)
	else
		local username = getPlayerName(thePlayer)
		local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

		if targetPlayer then
			local logged = getElementData(targetPlayer, "loggedin")
			if (logged==1) then
				local id = getElementData(targetPlayer, "playerid")
				outputChatBox("** El ID de " .. targetPlayerName .. " es " .. id .. ".", thePlayer, 255, 194, 14)
			else
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("getid", getPlayerID, false, false)
addCommandHandler("id", getPlayerID, false, false)

--[[ EXPULSAR
function ejectPlayer(thePlayer, commandName, target)
	if not target then
		if isPedInVehicle(thePlayer) then
			outputChatBox("Te has expulsado de tu vehículo.", thePlayer, 0, 255, 0)
			removePedFromVehicle(thePlayer)
			exports.anticheat:changeProtectedElementDataEx(targetPlayer, "realinvehicle", 0, false)
			local x, y, z = getElementPosition(thePlayer)
			setElementPosition(thePlayer, x, y, z+3)
		else
			outputChatBox("No estás en un vehículo.", thePlayer, 255, 0, 0)
		end
	else
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		if theVehicle or exports.integration:isPlayerTrialAdmin(thePlayer) then
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
			local targetVehicle = getPedOccupiedVehicle(targetPlayer)
			if targetVehicle and (targetVehicle == theVehicle or exports.integration:isPlayerTrialAdmin(thePlayer)) then
				outputChatBox("Este jugador no está en tu vehículo.", thePlayer, 255, 0, 0)
			else
				outputChatBox("Has expulsado a " .. targetPlayerName .. " de tu vehículo.", thePlayer, 0, 255, 0)
				removePedFromVehicle(targetPlayer)
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "realinvehicle", 0, false)
				local x, y, z = getElementPosition(targetPlayer)
				setElementPosition(targetPlayer, x, y, z+2)
			end
		else
			outputChatBox("No estás en un vehículo", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("eject", ejectPlayer, false, false) ]]--

-- Expulsar temporalmente (Chuevo, 09/04/13)
function ejectPlayer(thePlayer, commandName, target)
	if not (target) then
		outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador]", thePlayer, 255, 194, 14)
	else
		if not (isPedInVehicle(thePlayer)) then
			outputChatBox("No estás en un vehículo.", thePlayer, 255, 0, 0)
		else
			local vehicle = getPedOccupiedVehicle(thePlayer)
			local seat = getPedOccupiedVehicleSeat(thePlayer)

			if (seat~=0) then
				outputChatBox("Debes ser el conductor para expulsar.", thePlayer, 255, 0, 0)
			else
				local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)

				if not (targetPlayer) then
				elseif (targetPlayer==thePlayer) then
					outputChatBox("No puedes expulsarte a ti mismo.", thePlayer, 255, 0, 0)
				else
					local targetvehicle = getPedOccupiedVehicle(targetPlayer)

					if targetvehicle~=vehicle and not exports.integration:isPlayerTrialAdmin(thePlayer) then
						outputChatBox("Este jugador no está en tu vehículo.", thePlayer, 255, 0, 0)
					else
						outputChatBox("Has expulsado a " .. targetPlayerName .. " de tu vehículo.", thePlayer, 0, 255, 0)
						removePedFromVehicle(targetPlayer)
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "realinvehicle", 0, false)
						triggerEvent("removeTintName", targetPlayer)
					end
				end
			end
		end
	end
end
addCommandHandler("eject", ejectPlayer, false, false)


-- WARNINGS
function warnPlayer(thePlayer, commandName, targetPlayer, ...)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) or not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Razón]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				local thePlayerPower = exports.global:getPlayerAdminLevel(thePlayer)
				local targetPlayerPower = exports.global:getPlayerAdminLevel(targetPlayer)
				local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
				local targetPlayerAdminTitle = exports.global:getPlayerAdminTitle(targetPlayer)
				local thePlayerUsername = getElementData(thePlayer, "account:username")
				local targetPlayerUsername = getElementData(targetPlayer, "account:username")
				if (targetPlayerPower > thePlayerPower) then
					exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " ("..thePlayerUsername..") intentó usar el comando /warn en un rango superior "..targetPlayerAdminTitle.." "..targetPlayerName.." ("..targetPlayerUsername..").")
					return false
				end

				local accountID = getElementData(targetPlayer, "account:id")
				if not accountID then
					return
				end

				local fetchData = mysql:query_fetch_assoc("SELECT `warns` FROM `account_details` WHERE `account_id`='"..mysql:escape_string(accountID).."'")

				local adminUsername = getElementData(thePlayer, "account:username")
				local playerName = getPlayerName(thePlayer)

				local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
				if hiddenAdmin == 1 then
					adminTitle = "Un Admin Oculto"
					adminUsername = "Admin"
				end

				local warns = fetchData["warns"] or 0
				reason = table.concat({...}, " ")
				warns = warns + 1

				mysql:query_free("UPDATE account_details SET warns=" .. mysql:escape_string(warns) .. ", monitored = 'Fue advertido por " .. tostring(reason):gsub("'","''").."' WHERE account_id = " .. mysql:escape_string(accountID) )
				outputChatBox("Has dado una advertencia a " .. targetPlayerName .. ". (" .. warns .. "/3).", thePlayer, 255, 0, 0)
				outputChatBox("Has recibido una advertencia de " .. adminTitle.." "..adminUsername .. ".", targetPlayer, 255, 0, 0)
				outputChatBox("Razón: " .. reason, targetPlayer, 255, 0, 0)

				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "warns", warns, false)
				exports.logs:dbLog(thePlayer, 4, targetPlayer, "ADVERTENCIA "..warns .. ": " .. reason)

				addAdminHistory(targetPlayer, thePlayer, reason, 4 , 0)

				exports.global:sendMessageToAdmins("[ADVERTENCIA]: " .. adminTitle .. " " .. adminUsername .. " advirtió a " .. targetPlayerName .. ". (" .. warns .. "/3)")
				exports.global:sendMessageToAdmins("[ADVERTENCIA]: Razón: " .. reason)

				if (warns>=3) then
					addAdminHistory(targetPlayer, thePlayer, warns .. ' Advertencias Administrativas', 5 , 0)
					exports.bans:addToBan(accountID, getPlayerSerial(targetPlayer), getPlayerIP(targetPlayer), 0, "3 Advertencias Administrativas")
					kickPlayer(targetPlayer, root, "Auto-baneado debido a la regla de 3/3 advertencias.")
					for index, player in pairs(getElementsByType("player")) do
						if tonumber( getElementData( player, "punishment_notification_selector") ) ~= 1 or player == thePlayer or player == targetPlayer then
							outputChatBox("[BAN]: " .. targetPlayerName .. " ha sido auto-baneado debido a la regla de 3/3 advertencias.", player, 255, 0, 0)
						end
					end
				else
					local countedWarns = 0
					local result = mysql:query_fetch_assoc("SELECT SUM(`warns`) AS warns FROM `account_details` WHERE `ip`='" .. mysql:escape_string( getPlayerIP(targetPlayer) ) .. "' OR mtaserial='" .. mysql:escape_string( getPlayerSerial(targetPlayer) ) .."'")
					if result then
						countedWarns = tonumber( result.warns )
						if (countedWarns >= 3) then
							addAdminHistory(targetPlayer, thePlayer, warns .. ' Advertencias Administrativas en múltiples cuentas.', 5 , 0)
							--banPlayerSerial(targetPlayer, thePlayer, "Recibió " .. warns .. " advertencias administrativas en múltiples cuentas.", false)
							--banPlayer(targetPlayer, false, false, true, thePlayer, "Recibió " .. warns .. " advertencias administrativas en múltiples cuentas.")
							--mysql:query_free("UPDATE accounts SET banned='1', banned_reason='3 Advertencias Administrativas', banned_by='Sistema de Advertencias' WHERE id='" .. mysql:escape_string(accountID) .. "'")
							exports.bans:addToBan(accountID, getPlayerSerial(targetPlayer), getPlayerIP(targetPlayer), 0, "3 Advertencias Administrativas")
						end
					end
				end
			end
		end
	end
end
--addCommandHandler("warn", warnPlayer, false, false)

-- RESTABLECER PERSONAJE
function resetCharacter(thePlayer, commandName, ...)
    if exports.integration:isPlayerAdmin(thePlayer) then
        if not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre exacto del personaje]", thePlayer, 255, 0, 0)
        else
            local character = table.concat({...}, "_")
            if getPlayerFromName(character) then
				kickPlayer(getPlayerFromName(character), "Restablecimiento de Personaje")
            end
            local result = mysql:query_fetch_assoc("SELECT id, account FROM characters WHERE charactername='" .. mysql:escape_string(character) .. "'")
            local charid = tonumber(result["id"])
            local account = tonumber(result["account"])
            if charid then
                -- eliminar todos los vehículos en el juego
                for key, value in pairs( getElementsByType( "vehicle" ) ) do
                    if isElement( value ) then
                        if getElementData( value, "owner" ) == charid then
                            call( getResourceFromName( "item-system" ), "deleteAll", 3, getElementData( value, "dbid" ) )
                            destroyElement( value )
                        end
                    end
                end

				local admAccID = getElementData( thePlayer, "account:id" )

                mysql:query_free("UPDATE `vehicles` SET `deleted`='"..mysql:escape_string(admAccID).."' WHERE owner = " .. mysql:escape_string(charid) )

                -- liberar todos los interiores
                local old = getElementData( thePlayer, "dbid" )
                exports.anticheat:changeProtectedElementDataEx( thePlayer, "dbid", charid, false )
                local result = mysql:query("SELECT id FROM interiors WHERE owner = " .. mysql:escape_string(charid) .. " AND type != 2" )
                if result then
                    local continue = true
                    while continue do
                        local row = mysql:fetch_assoc(result)
                        if not row then break end
                        local id = tonumber(row["id"])
                        call( getResourceFromName( "interior_system" ), "publicSellProperty", thePlayer, id, false, false )
                    end
                end

                exports.anticheat:changeProtectedElementDataEx( thePlayer, "dbid", old, false )
                -- eliminar todos los ítems, dar ítems predeterminados de vuelta
                mysql:query_free("DELETE FROM items WHERE type = 1 AND owner = " .. mysql:escape_string(charid) )
                -- obtener la skin
                local skin = 264
                local skinr = mysql:query_fetch_assoc("SELECT skin FROM characters WHERE id = " .. mysql:escape_string(charid) )
                if skinr then
                    skin = tonumber(skinr["skin"]) or 264
                end
                mysql:query_free("INSERT INTO items (type, owner, itemID, itemValue) VALUES (1, " .. mysql:escape_string(charid) .. ", 16, " .. mysql:escape_string(skin) .. ")" )
                mysql:query_free("INSERT INTO items (type, owner, itemID, itemValue) VALUES (1, " .. mysql:escape_string(charid) .. ", 17, 1)" )
                mysql:query_free("INSERT INTO items (type, owner, itemID, itemValue) VALUES (1, " .. mysql:escape_string(charid) .. ", 18, 1)" )
                -- eliminar transferencias de dinero
                mysql:query_free("DELETE FROM wiretransfers WHERE `from` = " .. mysql:escape_string(charid) .. " OR `to` = " .. mysql:escape_string(charid) )
                -- establecer spawn en unidad, eliminar dinero, etc.
                if mysql:query_free("UPDATE characters SET `money`='500', `bankmoney`='1000' WHERE id = " .. mysql:escape_string(charid) ) then
					local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

					local adminTitle = exports.global:getAdminTitle1(thePlayer)
					if (hiddenAdmin==1) then
						adminTitle = "Un admin oculto"
					end

					exports.global:sendMessageToAdmins("[RESETEAR-PERSONAJE]: " .. tostring(adminTitle) .. " ha restablecido " .. character .. ".")
					exports.logs:dbLog(thePlayer, 4, "ch"..tostring(charid), "RESETCHARACTER")
				else
					outputChatBox("Falló al eliminar las posesiones de " .. character .. ".", thePlayer)
				end

            else
                outputChatBox("No se pudo encontrar " .. character, thePlayer, 255, 0, 0)
            end
        end
	end
end
addCommandHandler("resetcharacter", resetCharacter)


-- MAXIME
local characters = {}

function resetAccount(thePlayer, commandName, accountName)
	if not exports.integration:isPlayerAdmin(thePlayer) then
		return false
	end
	if not accountName then
		outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre de usuario exacto] - Restablecer un personaje o todos los personajes dentro de una cuenta.", thePlayer, 255, 194, 14)
		return false
	end
	characters[thePlayer] = {}

	local cmSQL = mysql:query("SELECT `charactername`, `money`, `bankmoney`, `hoursplayed` FROM `characters` WHERE `account`='"..mysql:escape_string(exports.cache:getIdFromUsername(accountName)).."' ORDER BY `lastlogin` DESC ")

	local count = 0
	while true do
		local row = mysql:fetch_assoc(cmSQL) or false
		if not row then
			break
		end
		table.insert(characters[thePlayer], { (row["charactername"]), tonumber(row["money"]), tonumber(row["bankmoney"]), tonumber(row["hoursplayed"]) })
		count = count + 1
	end
	mysql:free_result(cmSQL)

	if count > 0 then
		local currencyCharacter = exports["global"]:getCurrencyCharacter()
		outputChatBox("Restableciendo "..count.." personajes dentro de la cuenta '" .. accountName .. "':", thePlayer, 255, 194, 14)
		outputChatBox("   0. Todos", thePlayer, 255, 194, 14)
		for i = 1, #characters[thePlayer] do
			outputChatBox("   "..i..". "..tostring(characters[thePlayer][i][1]):gsub("_", " ").." - Dinero en mano: "..currencyCharacter..""..exports.global:formatMoney(characters[thePlayer][i][2]).." - Dinero en el banco: "..currencyCharacter..""..exports.global:formatMoney(characters[thePlayer][i][3]), thePlayer, 255, 194, 14)
		end
		setElementData(thePlayer, "admin-system:canAccessRS", true)
		outputChatBox("/rs [Número] para restablecer.", thePlayer, 255, 194, 14)
	end
end
addCommandHandler("resetaccount", resetAccount)

function resetAccountCmd(thePlayer, command, index)
	if getElementData(thePlayer, "admin-system:canAccessRS") and tonumber(index) and (tonumber(index) >= 0) then
		--setElementData(thePlayer, "admin-system:canAccessRS", false)
		index = math.floor(tonumber(index))

		if index > 0 then
			if not characters[thePlayer][index] then
				outputChatBox("Índice inválido.", thePlayer, 255, 0, 0)
				return false
			end
			resetCharacter(thePlayer, "resetcharacter", characters[thePlayer][index][1])
		elseif index == 0 then
			local timerDelay = 0
			for i = 1, #characters[thePlayer] do
				timerDelay = timerDelay + 1000
				setTimer(function()
					resetCharacter(thePlayer, "resetcharacter", characters[thePlayer][i][1])
				end, timerDelay, 1)
			end
		end
	end
end
addCommandHandler("rs", resetAccountCmd)

function resetCharacterPosition(thePlayer, commandName, ...)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local spawnPoints = {
			igs = {1949.7724609375, -1793.298828125, 13.546875},
			unity = {1792.423828125, -1861.041015625, 13.578001022339},
			cityhall = {1481.7568359375, -1739.0322265625, 13.546875},
			bank = {594.1728515625, -1239.8916015625, 17.976270675659},
		}
		if not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre exacto del personaje]", thePlayer, 255, 0, 0)
		else
			local character = table.concat({...}, "_")
			if getPlayerFromName(character) then
				kickPlayer(getPlayerFromName(character), "Restablecimiento de Posición del Personaje")
			end

			local result = mysql:query_fetch_assoc("SELECT id, account FROM characters WHERE charactername='" .. mysql:escape_string(character) .. "'")
			local charid = false
			local account = false
			if result then
				charid = tonumber(result["id"])
				account = tonumber(result["account"])
			end
			if charid then
				mysql:query_free("UPDATE characters SET x = 1949.7724609375, y = -1793.298828125, z = 13.546875 WHERE id = " .. mysql:escape_string(charid))
				outputChatBox("Has restablecido la posición de " .. character .. ".", thePlayer, 0, 255, 0)
				local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
				if hiddenAdmin == 0 then
					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
					exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " ha restablecido la posición de aparición de " .. character .. ".")
				else
					exports.global:sendMessageToAdmins("AdmCmd: Un admin oculto ha restablecido la posición de aparición de " .. character .. ".")
				end
				exports.logs:dbLog(thePlayer, 4, "ch"..tostring(charid), "RESETPOS")
			else
				outputChatBox("No se pudo encontrar " .. character, thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("resetpos", resetCharacterPosition)

function vehicleLimit(admin, command, player, limit)
	if exports.integration:isPlayerLeadAdmin(admin) then
		if (not player and not limit) then
			outputChatBox("SINTAXIS: /" .. command .. " [Jugador] [Límite]", admin, 255, 194, 14)
		else
			local tplayer, targetPlayerName = exports.global:findPlayerByPartialNick(admin, player)
			if (tplayer) then
				local query = mysql:query_fetch_assoc("SELECT maxvehicles FROM characters WHERE id = " .. mysql:escape_string(getElementData(tplayer, "dbid")))
				if (query) then
					local oldvl = query["maxvehicles"]
					local newl = tonumber(limit)
					if (newl) then
						if (newl > 0) then
							mysql:query_free("UPDATE characters SET maxvehicles = " .. mysql:escape_string(newl) .. " WHERE id = " .. mysql:escape_string(getElementData(tplayer, "dbid")))

							exports.anticheat:changeProtectedElementDataEx(tplayer, "maxvehicles", newl, false)

							outputChatBox("Has establecido el límite de vehículos de " .. targetPlayerName:gsub("_", " ") .. " a " .. newl .. ".", admin, 255, 194, 14)
							outputChatBox("El admin " .. getPlayerName(admin):gsub("_", " ") .. " ha establecido tu límite de vehículos a " .. newl .. ".", tplayer, 255, 194, 14)

							exports.logs:dbLog(thePlayer, 4, tplayer, "SETVEHLIMIT "..oldvl.." "..newl)
						else
							outputChatBox("No puedes establecer un límite inferior a 0", admin, 255, 194, 14)
						end
					end
				end
			else
				outputChatBox("Algo salió mal al seleccionar al jugador.", admin)
			end
		end
	end
end
addCommandHandler("setvehlimit", vehicleLimit)

function intLimit(admin, command, player, limit)
	if exports.integration:isPlayerLeadAdmin(admin) then
		if (not player and not limit) then
			outputChatBox("SINTAXIS: /" .. command .. " [Jugador] [Límite]", admin, 255, 194, 14)
		else
			local tplayer, targetPlayerName = exports.global:findPlayerByPartialNick(admin, player)
			if (tplayer) then
				local query = mysql:query_fetch_assoc("SELECT `maxinteriors` FROM `characters` WHERE `id` = " .. mysql:escape_string(getElementData(tplayer, "dbid")))
				if (query) then
					local oldvl = query["maxinteriors"]
					local newl = tonumber(limit)
					if (newl) then
						if (newl > 0) then
							mysql:query_free("UPDATE `characters` SET `maxinteriors` = " .. mysql:escape_string(newl) .. " WHERE `id` = " .. mysql:escape_string(getElementData(tplayer, "dbid")))

							exports.anticheat:changeProtectedElementDataEx(tplayer, "maxinteriors", newl, false)

							outputChatBox("Has establecido el límite de interiores de " .. targetPlayerName:gsub("_", " ") .. " a " .. newl .. ".", admin, 255, 194, 14)
							outputChatBox("El admin " .. getPlayerName(admin):gsub("_", " ") .. " ha establecido tu límite de interiores a " .. newl .. ".", tplayer, 255, 194, 14)

							exports.logs:dbLog(thePlayer, 4, tplayer, "SETINTLIMIT "..oldvl.." "..newl)
						else
							outputChatBox("No puedes establecer un límite inferior a 0", admin, 255, 194, 14)
						end
					end
				end
			else
				outputChatBox("Algo salió mal al seleccionar al jugador.", admin)
			end
		end
	end
end
addCommandHandler("setintlimit", intLimit)


-- /NUDGE by Bean
function nudgePlayer(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) ) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if not targetPlayer then
				return false
			end
			local logged = getElementData(targetPlayer, "loggedin")
			if (logged==0) then
			   outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			else
				triggerClientEvent("playNudgeSound", targetPlayer)
				outputChatBox("Has empujado a " .. targetPlayerName .. ".", thePlayer)
				outputChatBox("Has sido empujado por " .. getPlayerName(thePlayer) .. ".", targetPlayer)
			end
		end
	end
end
addCommandHandler("nudge", nudgePlayer, false, false)

-- /TERREMOTO POR ANTHONY
function earthquake(thePlayer, commandName, shakeIntensity)
	if exports.integration:isPlayerLeadAdmin(thePlayer) then
		if not tonumber(shakeIntensity) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Intensidad del temblor]", thePlayer, 255, 194, 14)
			return
		end
		local players = exports.pool:getPoolElementsByType("player")
		for index, arrayPlayer in ipairs(players) do
			triggerClientEvent("doEarthquake", arrayPlayer, shakeIntensity)
		end
	end
end
addCommandHandler("earthquake", earthquake, false, false)

-- /SETAGE
function asetPlayerAge(thePlayer, commandName)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		outputChatBox("Por favor, usa /setdob.", thePlayer, 255, 194, 14)
	end
end
addCommandHandler("setage", asetPlayerAge)

-- /SETHEIGHT
function asetPlayerHeight(thePlayer, commandName, targetPlayer, height)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (height) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] [Altura (150 - 200)]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			local dbid = getElementData(targetPlayer, "dbid")
			local heightint = tonumber(height)
			if (heightint>200) or (heightint<150) then
				outputChatBox("No puedes establecer la altura a eso.", thePlayer, 255, 0, 0)
			else
				mysql:query_free("UPDATE characters SET height='" .. mysql:escape_string(height) .. "' WHERE id = " .. mysql:escape_string(dbid))
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "height", height, true)
				outputChatBox("Has cambiado la altura de " .. targetPlayerName .. " a " .. height .. " cm.", thePlayer, 0, 255, 0)
				outputChatBox("Tu altura ha sido establecida a " .. height .. " cm.", targetPlayer, 0, 255, 0)
				exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName.." "..height)
			end
		end
	end
end
addCommandHandler("setheight", asetPlayerHeight)

-- /SETRACE
function asetPlayerRace(thePlayer, commandName, targetPlayer, race)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (race) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] [0= Negro, 1= Blanco, 2= Asiático]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			local dbid = getElementData(targetPlayer, "dbid")
			race = tonumber(race)
			if (race>2) or (race<0) then
				outputChatBox("Error: Por favor elige 0 para negro, 1 para blanco, o 2 para asiático.", thePlayer, 255, 0, 0)
			else
				dbExec(exports.mysql:getConn('mta_owl'), "UPDATE characters SET skincolor=? WHERE id=? ", race, dbid)
				if (race==0) then
					outputChatBox("Has cambiado la raza de " .. targetPlayerName .. " a negro.", thePlayer, 0, 255, 0)
					outputChatBox("Tu raza ha sido cambiada a negro.", targetPlayer, 0, 255, 0)
				elseif (race==1) then
					outputChatBox("Has cambiado la raza de " .. targetPlayerName .. " a blanco.", thePlayer, 0, 255, 0)
					outputChatBox("Tu raza ha sido cambiada a blanco.", targetPlayer, 0, 255, 0)
				elseif (race==2) then
					outputChatBox("Has cambiado la raza de " .. targetPlayerName .. " a asiático.", thePlayer, 0, 255, 0)
					outputChatBox("Tu raza ha sido cambiada a asiático.", targetPlayer, 0, 255, 0)
				end
				exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName.." "..race)
				exports.anticheat:setEld(targetPlayer, "race", race, 'all')
			end
		end
	end
end
addCommandHandler("setrace", asetPlayerRace)

-- /SETGENDER
function asetPlayerGender(thePlayer, commandName, targetPlayer, gender)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (gender) or not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] [0= Masculino, 1= Femenino]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			local dbid = getElementData(targetPlayer, "dbid")
			gender = tonumber(gender)
			if (gender>1) or (gender<0) then
				outputChatBox("Error: Por favor elige 0 para masculino, o 1 para femenino.", thePlayer, 255, 0, 0)
			else
				dbExec(exports.mysql:getConn('mta_owl'), "UPDATE characters SET gender=? WHERE id=? ", gender, dbid)
				exports.anticheat:setEld(targetPlayer, "gender", gender, 'all')
				if (gender==0) then
					outputChatBox("Has cambiado el género de " .. targetPlayerName .. " a Masculino.", thePlayer, 0, 255, 0)
					outputChatBox("Tu género ha sido establecido a Masculino.", targetPlayer, 0, 255, 0)
				elseif (gender==1) then
					outputChatBox("Has cambiado el género de " .. targetPlayerName .. " a Femenino.", thePlayer, 0, 255, 0)
					outputChatBox("Tu género ha sido establecido a Femenino.", targetPlayer, 0, 255, 0)
				end
				exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName.." "..gender)
			end
		end
	end
end
addCommandHandler("setgender", asetPlayerGender)


 --/SET DATE OF BITH
function aSetDateOfBirth(thePlayer, commandName, targetPlayer, dob, mob, year)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) or not dob or not mob or not year then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] [Día] [Mes] [Año]", thePlayer, 255, 194, 14)
		else
			local targetPlayerName
			targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if getElementData(targetPlayer, "loggedin") ~= 1 then
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				return false
			end

			if not tonumber(dob) or not tonumber(mob) or not tonumber(year) then
				outputChatBox("El día y el mes de nacimiento deben ser numéricos.", thePlayer, 255, 194, 14)
				return false
			else
				dob = tonumber(dob)
				mob = tonumber(mob)
				year = tonumber(year)
			end

			local dbid = getElementData(targetPlayer, "dbid")
			local date = string.format("%04d-%02d-%02d", year, mob, dob)
			if mysql:query_free("UPDATE `characters` SET `day`='" .. mysql:escape_string(dob) .. "', `month`='" .. mysql:escape_string(mob) .. "', date_of_birth = '" .. mysql:escape_string(date) .. "' WHERE id = '" .. mysql:escape_string(dbid).."' " ) then
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "day", dob, true)
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "month", mob, true)
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "year", year, true)

				-- recalcular edad
				local currentTime = getRealTime()
				local currentYear, currentMonth, currentDay = currentTime.year + 1900, currentTime.month + 1, currentTime.monthday
				local age = currentYear - year
				if currentMonth < mob or (currentMonth == mob and currentDay < dob) then
					age = age - 1
				end
				exports.anticheat:changeProtectedElementDataEx(targetPlayer, "age", age, true)

				outputChatBox("Has cambiado la fecha de nacimiento de " .. targetPlayerName .. " a " .. exports.global:getPlayerDoB(targetPlayer) .. " (" .. age .. " años).", thePlayer, 0, 255, 0)
				outputChatBox("Tu fecha de nacimiento ha sido establecida a " .. exports.global:getPlayerDoB(targetPlayer) .. ".", targetPlayer, 0, 255, 0)
				exports.logs:dbLog(thePlayer, 4, targetPlayer, commandName.." "..dob.."/"..mob)
			else
				outputChatBox("No se pudo establecer la fecha de nacimiento, error en la base de datos.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("setdob", aSetDateOfBirth)
addCommandHandler("setdateofbirth", aSetDateOfBirth)

function unRecovery(thePlayer, commandName, targetPlayer)
	local theTeam = getPlayerTeam(thePlayer)
	local factionType = getElementData(theTeam, "type")
	if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.factions:isInFactionType(thePlayer, 4) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				local dbid = getElementData(targetPlayer, "dbid")
				setElementFrozen(targetPlayer, false)
				mysql:query_free("UPDATE characters SET recovery='0' WHERE id = " .. dbid) -- Permitirles moverse y revertir el tipo de recuperación a 0.
				mysql:query_free("UPDATE characters SET recoverytime=NULL WHERE id = " .. dbid)
				setElementData(targetPlayer, "recovery", false)
				exports.global:sendMessageToAdmins("" .. getPlayerName(targetPlayer):gsub("_"," ") .. " ha sido sacado de recuperación por " .. getPlayerName(thePlayer):gsub("_"," ") .. ".")
				outputChatBox("¡Ya no estás en recuperación!", targetPlayer, 0, 255, 0) -- Informarles al respecto.
				outputChatBox("¡Has sacado a "..targetPlayerName.." de recuperación!", thePlayer, 0, 255, 0)
				exports.logs:dbLog(thePlayer, 4, targetPlayer, "UNRECOVERY")
			else
				outputChatBox("Jugador no encontrado.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("unrecovery", unRecovery)

function checkSkin(thePlayer, commandName)
	outputChatBox("Tu ID de piel es: " .. getPedSkin(thePlayer), thePlayer)
end
addCommandHandler("checkskin", checkSkin)

-- DAR AL JUGADOR LA HABILIDAD DE VOLAR TEMPORALMENTE POR MAXIME
function giveSuperman(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not targetPlayer then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] - Dar al jugador la habilidad temporal de volar + cámara libre.", thePlayer, 255, 194, 14)
			outputChatBox("Ejecuta el comando de nuevo para revocar las habilidades. Las habilidades se eliminarán automáticamente después de que el jugador vuelva a iniciar sesión.", thePlayer, 200, 150, 0)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if not targetPlayer then
				outputChatBox("Jugador no encontrado.", thePlayer, 255, 0, 0)
				return false
			end
			local logged = getElementData(targetPlayer, "loggedin")
            if (logged==0) then
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				return false
			end
			local dbid = getElementData(targetPlayer, "dbid")
			local canFly = getElementData(targetPlayer, "canFly")

			local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
			local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

			if not canFly then
				if setElementData(targetPlayer, "canFly", true) then
					outputChatBox("Has dado a "..targetPlayerName.." la habilidad temporal de volar.", thePlayer, 0, 255, 0)
					if (hiddenAdmin==0) then
						outputChatBox(adminTitle.." "..getPlayerName(thePlayer):gsub("_", " ").." te ha dado la habilidad temporal de volar.", targetPlayer, 0, 255, 0)
						outputChatBox("CONSEJO: /superman o salta dos veces para volar.", targetPlayer, 255, 255, 0)
						outputChatBox("CONSEJO: /freecam para habilitar la cámara libre, /dropme para deshabilitarla.", targetPlayer, 255, 255, 0)
						exports.global:sendMessageToAdmins("[ADMWARN] "..adminTitle.." "..getPlayerName(thePlayer):gsub("_", " ").." ha dado a " .. getPlayerName(targetPlayer):gsub("_"," ") .. " la habilidad temporal de volar.")
					else
						outputChatBox("Un administrador oculto te ha dado la habilidad temporal de volar.", targetPlayer, 0, 255, 0)
						outputChatBox("CONSEJO: /superman o salta dos veces para volar.", targetPlayer, 255, 255, 0)
						outputChatBox("CONSEJO: /freecam para habilitar la cámara libre, /dropme para deshabilitarla.", targetPlayer, 255, 255, 0)
						exports.global:sendMessageToAdmins("[ADMWARN] Un administrador oculto ha dado a " .. getPlayerName(targetPlayer):gsub("_"," ") .. " la habilidad temporal de volar.")
					end
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVESUPERMAN")
				end
			else
				if setElementData(targetPlayer, "canFly", false) then
					outputChatBox("Has revocado a "..targetPlayerName.." la habilidad temporal de volar.", thePlayer, 255, 0, 0)
					if (hiddenAdmin==0) then
						outputChatBox(adminTitle.." "..getPlayerName(thePlayer):gsub("_", " ").." te ha revocado la habilidad temporal de volar.", targetPlayer, 255, 0, 0)
						exports.global:sendMessageToAdmins(""..adminTitle.." "..getPlayerName(thePlayer):gsub("_", " ").." ha revocado a " .. getPlayerName(targetPlayer):gsub("_"," ") .. " la habilidad temporal de volar.")
					else
						outputChatBox("Un administrador oculto te ha revocado la habilidad temporal de volar.", targetPlayer, 255, 0, 0)
						exports.global:sendMessageToAdmins("Un administrador oculto ha revocado a " .. getPlayerName(targetPlayer):gsub("_"," ") .. " la habilidad temporal de volar.")
					end
				end
			end
		end
	end
end
addCommandHandler("givesuperman", giveSuperman)


-- TEMP GIVE A PLAYER THE ABILITY TO MOVE OBJECTS IN DIM 0
function giveTempMove(p, c, t)
	if exports.integration:isPlayerTrialAdmin(p, true) then
		if not t then
			outputChatBox("SINTAXIS: /" .. c .. " [Nombre parcial del jugador / ID] - Dar acceso para mover ítems en el mundo.", p, 255, 194, 14)
		else
			local targetPlayer = exports.global:findPlayerByPartialNick(p, t)
			if targetPlayer then
				local adminTitle = exports.global:getPlayerAdminTitle(p)

				if getElementData(targetPlayer, "admin:tempmove") then
					setElementData(targetPlayer, "admin:tempmove", false)
					outputChatBox(adminTitle.." "..getPlayerName(p):gsub("_", " ").." ha revocado la habilidad temporal de /moveitem en la dimensión 0.", targetPlayer, 0, 255, 0)

					exports.global:sendMessageToAdmins("[Mover Ítem] " .. exports.global:getPlayerFullIdentity(p) .. " ha revocado el movimiento temporal de ítems a " .. exports.global:getPlayerFullIdentity(targetPlayer) .. ".")
				else
					setElementData(targetPlayer, "admin:tempmove", true)
					outputChatBox(adminTitle.." "..getPlayerName(p):gsub("_", " ").." te ha dado la habilidad temporal de /moveitem en la dimensión 0.", targetPlayer, 0, 255, 0)

					exports.global:sendMessageToAdmins("[Mover Ítem] " .. exports.global:getPlayerFullIdentity(p) .. " ha otorgado el movimiento temporal de ítems a " .. exports.global:getPlayerFullIdentity(targetPlayer) .. ".")
					exports.logs:dbLog(p, 4, targetPlayer, "GIVEMOVEITEM")
				end
			else
				outputChatBox("El jugador con ese nombre no existe.", p, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("givemoveitem", giveTempMove)

--/SETINTERIOR, /SETINT
function setPlayerInterior(thePlayer, commandName, targetPlayer, interiorID)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		local interiorID = tonumber(interiorID)
		if (not targetPlayer) or (not interiorID) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] [ID de Interior]", thePlayer, 255, 194, 14, false)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged == 0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0, false)
				else
					if (interiorID >= 0 and interiorID <= 255) then
						local username = getPlayerName(thePlayer)
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
						setElementInterior(targetPlayer, interiorID)
						outputChatBox((hiddenAdmin == 0 and adminTitle .. " " .. username or "Administrador Oculto") .. " ha cambiado tu ID de interior a " .. tostring(interiorID) .. ".", targetPlayer)
						outputChatBox("Has cambiado el ID de interior de " .. targetPlayerName .. (string.find(targetPlayerName, "s", -1) and "'" or "'s") .. " a " .. tostring(interiorID) .. ".", thePlayer)
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "PLAYER-SETINTERIOR " .. tostring(interiorID))
						
						local theVehicle = getPedOccupiedVehicle(targetPlayer)
						if theVehicle then
							setElementInterior(theVehicle, interiorID)
							for seat, player in pairs(getVehicleOccupants(theVehicle)) do
								if player ~= targetPlayer then
									setElementInterior(player, interiorID)
								end
							end
						end
					else
						outputChatBox("ID de interior inválido (0-255).", thePlayer, 255, 0, 0, false)
					end
				end
			end
		end
	end
end
addCommandHandler("setint", setPlayerInterior, false, false)
addCommandHandler("setinterior", setPlayerInterior, false, false)

--/SETDIMENSION, /SETDIM
function setPlayerDimension(thePlayer, commandName, targetPlayer, dimensionID)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		local dimensionID = tonumber(dimensionID)
		if (not targetPlayer) or (not dimensionID) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre parcial del jugador / ID] [ID de Dimensión]", thePlayer, 255, 194, 14, false)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged == 0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0, false)
				else
					if (dimensionID >= 0 and dimensionID <= 65535) then
						local username = getPlayerName(thePlayer)
						local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
						local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
						setElementDimension(targetPlayer, dimensionID)
						outputChatBox((hiddenAdmin == 0 and adminTitle .. " " .. username or "Administrador Oculto") .. " ha cambiado tu ID de dimensión a " .. tostring(dimensionID) .. ".", targetPlayer)
						outputChatBox("Has cambiado el ID de dimensión de " .. targetPlayerName .. (string.find(targetPlayerName, "s", -1) and "'" or "'s") .. " a " .. tostring(dimensionID) .. ".", thePlayer)
						exports.logs:dbLog(thePlayer, 4, targetPlayer, "PLAYER-SETDIMENSION " .. tostring(dimensionID))
						
						local theVehicle = getPedOccupiedVehicle(targetPlayer)
						if theVehicle then
							setElementDimension(theVehicle, dimensionID)
							for seat, player in pairs(getVehicleOccupants(theVehicle)) do
								if player ~= targetPlayer then
									setElementDimension(player, dimensionID)
								end
							end
						end
					else
						outputChatBox("ID de dimensión inválido (0-65535).", thePlayer, 255, 0, 0, false)
					end
				end
			end
		end
	end
end
addCommandHandler("setdim", setPlayerDimension, false, false)
addCommandHandler("setdimension", setPlayerDimension, false, false)

addCommandHandler("charid",
	function (thePlayer, commandName, input)
		if exports.integration:isPlayerTrialAdmin(thePlayer) then
			if not input then
				outputChatBox("SINTAXIS: /"..commandName.." [input] - El input puede ser un nombre exacto de personaje (con guion bajo) o un ID de personaje.", thePlayer)
			else
				if tonumber(input) then
					local name = exports.mysql:query_fetch_assoc("SELECT `charactername` FROM characters WHERE `id`='"..exports.mysql:escape_string(tonumber(input)).."'")
					if name then
						for k, v in pairs(name) do outputChatBox("#"..input.." devuelve el nombre del personaje: "..v, thePlayer) end
					end
				else
					local id = exports.mysql:query_fetch_assoc("SELECT `id` FROM characters WHERE `charactername`='"..exports.mysql:escape_string(input).."'")
					if id then
						for k, v in pairs(id) do outputChatBox("El nombre del personaje "..input.." devuelve el ID: #"..v, thePlayer) end
					end
				end
			end
		end
	end
)

function charityGC(thePlayer, cmd, amount)
	if not amount or not tonumber(amount) or tonumber(amount) <= 0 then
		outputChatBox("SINTAXIS: /" .. cmd .. " [Cantidad a Caridad]", thePlayer, 255, 194, 14)
	else
		amount = tonumber(amount)
		id = getElementData(thePlayer,"account:id")

		local qh = dbQuery(function(qh, thePlayer, amount, id)
				result = dbPoll(qh, 0)
				if result and #result > 0 then
					currentGC = tonumber(result[1].credits)
					if currentGC < amount then
						outputChatBox("¡No tienes tantos GCs!", thePlayer, 255, 0, 0)
						return
					end
			
					if dbExec(exports.mysql:getConn("mta_owl"), "UPDATE `accounts` SET `credits`=`credits`-? WHERE `id`=? ", amount, id) then
						setElementData(thePlayer, "credits", currentGC-amount, true)
						exports.global:sendMessageToAdmins(""..getElementData(thePlayer, "account:username").." ha donado "..amount.." GCs.")
						outputChatBox("Has donado "..amount.." GCs.", thePlayer, 0, 255, 0)
						exports.donators:addPurchaseHistory(thePlayer, "Caridad GCs", -amount)
					else
						outputChatBox("ERROR: TAKEGC #001", thePlayer, 255, 0, 0)
					end
				end
			end, {thePlayer, amount, id}, exports.mysql:getConn("mta_owl"), "SELECT `credits` FROM `accounts` WHERE `id`=?  LIMIT 1", id)
	end
end
addCommandHandler("charitygc", charityGC)


function kickBugged(thePlayer, commandName)
	if exports.integration:isPlayerAdmin(thePlayer) then
		local players = exports.pool:getPoolElementsByType("player")
		kickcount = 0
		for k, arrayPlayer in ipairs(players) do
			local playerping = getPlayerPing(arrayPlayer)
			if (playerping == 0) or (playerping > 1000) then
				kickPlayer(arrayPlayer, root, "Problema detectado con tu ping. Por favor, reconéctate.")
				kickcount = kickcount + 1
			end
		end
		exports.global:sendMessageToAdmins("" .. getElementData(thePlayer, "account:username") .. " ha expulsado a "..kickcount.." jugadores por tener problemas con el ping.")
	end
end
addCommandHandler("pingcheck", kickBugged)
addCommandHandler("ping", kickBugged)

addCommandHandler('extendmaxchar', function(player, cmd, target)
	if exports.integration:isPlayerTrialAdmin(player, true) and getElementData(player, 'loggedin') == 1 then
		local limit = 200
		if not target then
			outputChatBox("SINTAXIS: /" .. cmd .. " [Nombre parcial del jugador o ID]", player, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(player, target)
			if targetPlayer then
				if getElementData(targetPlayer, 'loggedin') == 1 then
					local id = getElementData(targetPlayer, 'account:id')
					dbQuery(function(qh, player, cmd, targetPlayer, targetPlayerName, id)
						local res = dbPoll(qh, 0)
						if res and #res == 1 then
							local to = math.max(res[1].cur, res[1].cap) + 1
							if to <= limit then
								dbExec(exports.mysql:getConn('mta_owl'), "UPDATE account_details SET max_characters=? WHERE account_id=?", to, id)
								exports.logs:dbLog(player, 4, targetPlayer, cmd .. " a " .. to)
								outputChatBox("Has extendido con éxito el límite de personajes de " .. exports.global:getPlayerFullIdentity(targetPlayer) .. " a " .. res[1].cur .. "/" .. to .. ".", player, 0, 255, 0)
								outputChatBox(exports.global:getPlayerFullIdentity(player) .. " ha extendido tu límite de personajes a " .. res[1].cur .. "/" .. to .. ".", targetPlayer, 0, 255, 0)
							else
								outputChatBox(exports.global:getPlayerFullIdentity(targetPlayer) .. " ya ha alcanzado el límite de " .. limit .. " personajes y no se puede extender más.", player, 255, 0, 0)
							end
						else
							outputChatBox("Se han producido errores al verificar la cuota de personajes.", player, 255, 0, 0)
						end
					end, {player, cmd, targetPlayer, targetPlayerName, id}, exports.mysql:getConn('mta_owl'), "SELECT COUNT(id) AS cur, (SELECT max_characters FROM account_details WHERE account_details.account_id=?) AS cap FROM characters WHERE account=?", id, id)
				else
					outputChatBox("El jugador no está conectado.", player, 255, 0, 0)
				end
			end
		end
	end
end, false)

function clearWhois(thePlayer, command)
	if exports.integration:isPlayerHeadAdmin(thePlayer) or exports.integration:isPlayerLeadAdmin(thePlayer) then
		dbExec(exports.mysql:getConn("mta_owl"), "UPDATE account_details SET mtaserial=NULL WHERE mtaserial=?", getPlayerSerial(thePlayer))
		dbExec(exports.mysql:getConn("mta_owl"), "UPDATE accounts SET ip=NULL WHERE ip=?", getPlayerIP(thePlayer))

		exports.logs:dbLog(thePlayer, 4, thePlayer, command)

		outputChatBox("Tu IP y Serial han sido eliminados, chico sigiloso.", thePlayer, 0, 255, 0)
	end
end
addCommandHandler("clearwhois", clearWhois)

local charset = {} do -- [0-9a-zA-Z]
    for c = 48, 57 do table.insert(charset, string.char(c)) end
    for c = 65, 90 do table.insert(charset, string.char(c)) end
    for c = 97, 122 do table.insert(charset, string.char(c)) end
end

local function randomString(length)
    if not length or length <= 0 then return '' end
    math.randomseed(os.clock()^5)
    return randomString(length - 1) .. charset[math.random(1, #charset)]
end

function developMode(thePlayer, commandName)
	if exports.integration:isPlayerHeadScripter(thePlayer) or exports.integration:isPlayerHeadAdmin(thePlayer) then
		local isPlayerGuest = isGuestAccount(getPlayerAccount(thePlayer))
		if isPlayerGuest then
			local aclAccount = getAccount(ACL_DETAILS.username)
			if aclAccount then 
				local attempt = logIn(thePlayer, aclAccount, ACL_DETAILS.password)
				if not attempt then 
					outputChatBox("No se pudo iniciar sesión en ACL (Otro usuario también está en /devmode).", thePlayer, 255, 0, 0)
				end
			else 
				ACL_DETAILS.password = randomString(15)
				addAccount(ACL_DETAILS.username, ACL_DETAILS.password)
				aclAccount = getAccount(ACL_DETAILS.username)
				aclGroupAddObject(aclGetGroup("Scripter"), "user." .. ACL_DETAILS.username)
				logIn(thePlayer, aclAccount, ACL_DETAILS.password)
			end
			triggerClientEvent(thePlayer, "admin-system:devmode", thePlayer, true)
		else
			logOut(thePlayer)
			triggerClientEvent(thePlayer, "admin-system:devmode", thePlayer)
		end
	end
end
addCommandHandler("devmode", developMode)

function resetAlcoholLevel(thePlayer, theCommand, targetPlayerName)
	if (exports['global']:isPlayerAdmin(thePlayer)) then
		if not (targetPlayerName) then
			outputChatBox("SINTAXIS: /" .. theCommand .. " [Nombre parcial del objetivo / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayerName)
			local logged = getElementData(targetPlayer, "loggedin")
			if (logged == 1) then
				local charID = getElementData(targetPlayer, "dbid")
				exports['mysql']:query_free("UPDATE `characters` SET `alcohollevel`='0' WHERE `id`='" .. exports.mysql:escape_string(charID) .. "'")
				outputChatBox(getPlayerName(targetPlayer):gsub("_", " ") .. "'s nivel de alcohol ha sido restablecido.", thePlayer, 0, 255, 0)
				outputChatBox("Tu nivel de alcohol ha sido restablecido. Por favor, vuelve a ingresar (F10) para que se aplique.", targetPlayer, 0, 255, 0)
			else
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("resetdrunk", resetAlcoholLevel)

function setAlcoholLevel(thePlayer, theCommand, targetPlayerName, level)
	if (exports['global']:isPlayerAdmin(thePlayer)) then
		if not (targetPlayerName) or not (level) or not (tonumber(level)) then
			outputChatBox("SINTAXIS: /" .. theCommand .. " [Nombre parcial del objetivo / ID] [Nivel = 0 - 3]", thePlayer, 255, 194, 14)
		else
			local level1 = tonumber(level)
			if (level1 == 0) or (level1 == 3) or (level1 == 1) or (level1 == 2) then
				local targetPlayer, targetPlayerName = exports['global']:findPlayerByPartialNick(thePlayer, targetPlayerName)
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged == 1) then
					local charID = getElementData(targetPlayer, "dbid")
					exports['mysql']:query_free("UPDATE `characters` SET `alcohollevel`='" .. exports.mysql:escape_string(level) .. "' WHERE `id`='" .. exports.mysql:escape_string(charID) .. "'")
					outputChatBox(getPlayerName(targetPlayer):gsub("_", " ") .. "'s nivel de alcohol ha sido establecido en " .. level .. ".", thePlayer, 0, 255, 0)
					outputChatBox("Tu nivel de alcohol ha sido establecido en " .. level .. ".", targetPlayer, 0, 255, 0)
				end
			else
				outputChatBox("SINTAXIS: /" .. theCommand .. " [Nombre parcial del objetivo / ID] [Nivel = 0 - 3]", thePlayer, 255, 194, 14)
			end
		end
	end
end
addCommandHandler("setdrunklevel", setAlcoholLevel)
