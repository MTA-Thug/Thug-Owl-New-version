mysql = exports.mysql

function playerDeath(totalAmmo, killer, killerWeapon)
	if getElementData(source, "dbid") then
		if getElementData(source, "adminjailed") then
			--local team = getPlayerTeam(source)
			spawnPlayer(source, 263.821807, 77.848365, 1001.0390625, 270) --, team)

			setElementModel(source,getElementModel(source))
			--setPlayerTeam(source, team)
			setElementInterior(source, 6)
			setElementDimension(source, getElementData(source, "playerid")+65400)

			setCameraInterior(source, 6)
			setCameraTarget(source)
			fadeCamera(source, true)

			exports.logs:dbLog(source, 34, source, "murió en la cárcel de administradores")
		elseif getElementData(source, "jailed") then
			exports["prison-system"]:checkForRelease(source)
			--[[ local x, y, z = getElementPosition(source)
			local int = getElementInterior(source)
			local dim = getElementDimension(source)
			spawnPlayer(source, x, y, z, 270, getElementModel(source), int, dim, getPlayerTeam(source))
			setCameraInterior(source, int)
			setCameraTarget(source)--]]

			exports.logs:dbLog(source, 34, source, "murió en la cárcel de policía")
		else
			local affected = { }
			table.insert(affected, source)
			local killstr = ' murió'
			if (killer) then
				if getElementType(killer) == "player" then
					if (killerWeapon) then
						killstr = ' fue asesinado por '..getPlayerName(killer):gsub("_", " ").. ' ('..getWeaponNameFromID ( killerWeapon )..')'
					else
						killstr = ' murió'
					end
					table.insert(affected, killer)
				else
					killstr = ' fue asesinado por una fuente desconocida'
					table.insert(affected, "Desconocido")
				end
			end
			-- Quitar cinturón de seguridad si está puesto
			if (getElementData(source, "seatbelt") == true) then
				exports.anticheat:changeProtectedElementDataEx(source, "seatbelt", false, true)
			end

			local victimDropItem = false

			-- if killer and (getElementData(killer, "hoursplayed" ) >= 20) then
				-- victimDropItem = true
			-- end
			changeDeathViewTimer = setTimer(changeDeathView, 3000, 1, source, victimDropItem)

			outputChatBox("Si fuiste asesinado debido a DM o algo similar, /report para que un administrador te reviva.", source)
			outputChatBox("Si aceptas tu muerte, podrías perder algunos de tus objetos - a menos que seas revivido.", source)

			--outputChatBox("Respawn en 10 segundos.", source)
			--setTimer(respawnPlayer, 10000, 1, source)

			exports.logs:dbLog(source, 34, affected, killstr)
			exports.anticheat:changeProtectedElementDataEx(source, "lastdeath", " [KILL] "..getPlayerName(source):gsub("_", " ") .. killstr, true)
		end
	end
end
addEventHandler("onPlayerWasted", root, playerDeath)

function changeDeathView(source, victimDropItem)
	if isElement(source) and isPedDead(source) then
		local x, y, z = getElementPosition(source)
		local rx, ry, rz = getElementRotation(source)
		setCameraMatrix(source, x+6, y+6, z+3, x, y, z)
		triggerClientEvent(source, "es-system:showRespawnButton", source, victimDropItem)
	end
end

function acceptDeath(victimDropItem)
	if isPedDead(client) then
		if victimDropItem then
			local x, y, z = getElementPosition(client)
			for key, item in pairs(exports["item-system"]:getItems(client)) do
				itemID = tonumber(item[1])
				local ammo = false
				if itemID == 116 then
					ammo = exports.global:explode(":", item[2])[2]
				end
				local keepammo = false
				if itemID == 116 or itemID == 115 or itemID == 134 then
					triggerEvent("dropItemOnDead", client, itemID, item[2], x, y, z, ammo, false)
				end
			end
		end

		fadeCamera(client, true)
		outputChatBox("Respawneando...", client)
		if isTimer(changeDeathViewTimer) == true then
			killTimer(changeDeathViewTimer)
		end
		respawnPlayer(client, victimDropItem)
		setElementData(client, "canFly", false)
	else
		outputChatBox("¡No estás muerto!", client, 255, 0, 0)
	end
end
addEvent("es-system:acceptDeath", true)
addEventHandler("es-system:acceptDeath", root, acceptDeath)

function logMe(message)
	local logMeBuffer = getElementData(root, "killog") or { }
	local r = getRealTime()
	exports.global:sendMessageToAdmins(message)
	table.insert(logMeBuffer, "["..("%02d:%02d"):format(r.hour, r.minute).. "] " .. message)

	if #logMeBuffer > 30 then
		table.remove(logMeBuffer, 1)
	end
	setElementData(root, "killog", logMeBuffer)
end

function logMeNoWrn(message)
	local logMeBuffer = getElementData(root, "killog") or { }
	local r = getRealTime()
	table.insert(logMeBuffer, "["..("%02d:%02d"):format(r.hour, r.minute).. "] " .. message)

	if #logMeBuffer > 30 then
		table.remove(logMeBuffer, 1)
	end
	setElementData(root, "killog", logMeBuffer)
end

function readLog(thePlayer)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local logMeBuffer = getElementData(root, "killog") or { }
		outputChatBox("Lista de asesinatos recientes:", thePlayer, 205, 201, 165)
		for a, b in ipairs(logMeBuffer) do
			outputChatBox("- "..b, thePlayer, 205, 201, 165, true)
		end
		outputChatBox("  FIN", thePlayer, 205, 201, 165)
	end
end
addCommandHandler("vermuertes", readLog)
addCommandHandler("showkills", readLog)

function fallProtection(intx, inty, intz)
	local int = getElementInterior(client)
	local dim = getElementDimension(client)
	if isPedDead(client) then
		triggerClientEvent(targetPlayer, "es-system:closeRespawnButton", client)
		if isTimer(changeDeathViewTimer) == true then
			killTimer(changeDeathViewTimer)
		end

		setPedHeadless(client, false)
		setCameraInterior(client, int)
		setCameraTarget(client, client)
		spawnPlayer(client, intx, inty, intz, 0)

		local skin = getElementModel(client)
		setElementModel(client, skin)
		triggerEvent("updateLocalGuns", client)
		exports.global:sendMessageToAdmins("AdmCmd: Protección contra caídas revivió "..tostring(getPlayerName(client))..".")
		exports.logs:dbLog(client, 4, client, "REVIVIDO de PK (Protección contra caídas)")
	else
		setElementPosition(client, intx, inty, intz)
	end
	setElementInterior(client, int)
	setElementDimension(client, dim)
end
addEvent("fallProtectionRespawn", true)
addEventHandler("fallProtectionRespawn", root, fallProtection)

function respawnPlayer(thePlayer, victimDropItem)
	if (isElement(thePlayer)) then

		if (getElementData(thePlayer, "loggedin") == 0) then
			exports.global:sendMessageToAdmins("AC0x0000004: "..getPlayerName(thePlayer):gsub("_", " ").." murió mientras no estaba en personaje, activando blackfade.")
			return
		end
		setPedHeadless(thePlayer, false)

		local cost = math.random(175, 500)
		local tax = exports.global:getTaxAmount()

		exports.global:giveMoney(exports.factions:getFactionFromID(2), math.ceil((1-tax)*cost))
		exports.global:takeMoney(getTeamFromName("Gobierno de Los Santos"), math.ceil((1-tax)*cost))

		mysql:query_free("UPDATE characters SET deaths = deaths + 1, health=50 WHERE charactername='" .. mysql:escape_string(getPlayerName(thePlayer)) .. "'")

		setCameraInterior(thePlayer, 0)

		setCameraTarget(thePlayer, thePlayer)

		outputChatBox("Has recibido tratamiento del Departamento de Bomberos de Los Santos.", thePlayer, 255, 255, 0)

		-- quitar todas las drogas
		local count = 0
		for i = 30, 43 do
			while exports.global:hasItem(thePlayer, i) do
				local number = exports['item-system']:countItems(thePlayer, i)
				exports.global:takeItem(thePlayer, i)
				exports.logs:dbLog(thePlayer, 34, thePlayer, "perdió "..number.."x item "..tostring(i))
				count = count + 1
			end
		end
		if count > 0 then
			outputChatBox("Empleado del LSFD: Entregamos tus drogas al SFPD.", thePlayer, 255, 194, 14)
		end

		-- quitar armas
		local removedWeapons = nil
		if not victimDropItem then
			local gunlicense = tonumber(getElementData(thePlayer, "license.gun"))
			local gunlicense2 = tonumber(getElementData(thePlayer, "license.gun2"))
			local items = exports['item-system']:getItems(thePlayer) -- [] [1] = itemID [2] = itemValue

			local formatedWeapons
			local cor = 0
			for itemSlot, itemCheck in ipairs(items) do
				if itemCheck[1] == 115 then -- Arma
					-- itemCheck[2]: [1] = id de arma de gta, [2] = número de serie / Cantidad de balas, [3] = nombre del arma / munición
					local itemCheckExplode = exports.global:explode(":", itemCheck[2])
					local weapon = tonumber(itemCheckExplode[1])
					if (((weapon >= 16 and weapon <= 40 and (gunlicense == 0 and gunlicense2 == 0) or not exports.weapon:isWeaponCCWP(thePlayer, itemCheck[1], itemCheck[2])) or (weapon == 29 or weapon == 30 or weapon == 32 or weapon ==31 or weapon == 34) and (gunlicense2 == 0)) and (not exports.factions:isInFactionType(thePlayer, 2))) or (weapon >= 35 and weapon <= 38) then
						if exports['item-system']:takeItemFromSlot(thePlayer, itemSlot-cor) then
							cor = cor + 1
							exports.logs:dbLog(thePlayer, 34, thePlayer, "perdió un arma (" ..  itemCheck[2] .. ")")
							for k = 1, 12 do
								triggerEvent("createWepObject", thePlayer, thePlayer, k, 0, getSlotFromWeapon(k))
							end

							if (removedWeapons == nil) then
								removedWeapons = itemCheckExplode[3]
								formatedWeapons = itemCheckExplode[3]
							else
								removedWeapons = removedWeapons .. ", " .. itemCheckExplode[3]
								formatedWeapons = formatedWeapons .. "\n" .. itemCheckExplode[3]
							end
						end
					end
				elseif itemCheck[1] == 116 then
					-- itemCheck[2]: [1] = id de cartucho [2] = munición
					local itemCheckExplode = exports.global:explode(":", itemCheck[2])
					local cart_id = tonumber(itemCheckExplode[1])
					local ammountOfAmmo = tonumber(itemCheckExplode[2])
					if cart_id and gunlicense == 0 and gunlicense2 == 0 then
						if exports['item-system']:takeItemFromSlot(thePlayer, itemSlot-cor) then
							cor = cor + 1
							local pack = exports.weapon:getAmmo(cart_id)
							exports.logs:dbLog(thePlayer, 34, thePlayer, "perdió un paquete de "..pack.cartridge.." munición. ("..ammountOfAmmo.." rondas)")

							if (removedWeapons == nil) then
								removedWeapons = ammountOfAmmo .. " " .. pack.cartridge
								formatedWeapons = ammountOfAmmo .. " " .. pack.cartridge
							else
								removedWeapons = removedWeapons .. ", " .. ammountOfAmmo .. " rondas de " .. pack.cartridge
								formatedWeapons = formatedWeapons .. "\n" .. ammountOfAmmo .. " rondas de " .. pack.cartridge
							end
						end
					end
				end
			end
		end

		if (removedWeapons ~= nil) then
			if gunlicense == 0 and factiontype ~= 2 then
				outputChatBox("Empleado del LSFD: Hemos quitado armas para las que no tenías licencia. (" .. removedWeapons .. ").", thePlayer, 255, 194, 14)
			else
				outputChatBox("Empleado del LSFD: Hemos quitado armas que no tienes permitido llevar. (" .. removedWeapons .. ").", thePlayer, 255, 194, 14)
			end
		end

		local death = getElementData(thePlayer, "lastdeath")
		if removedWeapons ~= nil then
			logMe(death)
			exports.global:sendMessageToAdmins("/showkills para ver armas perdidas.")
			logMeNoWrn("#FF0033 Armas Perdidas: " .. removedWeapons)
		else
			logMe(death)
		end

		local theSkin = getPedSkin(thePlayer)
		--local theTeam = getPlayerTeam(thePlayer)

		local fat = getPedStat(thePlayer, 21)
		local muscle = getPedStat(thePlayer, 23)

		spawnPlayer(thePlayer, 1176.892578125, -1323.828125, 14.04377746582, 275)--, theTeam)
		setElementModel(thePlayer, theSkin)
		--setPlayerTeam(thePlayer, theTeam)
		setElementInterior(thePlayer, 0)
		setElementDimension(thePlayer, 0)

		setPedStat(thePlayer, 21, fat)
		setPedStat(thePlayer, 23, muscle)

		fadeCamera(thePlayer, true, 6)
		triggerClientEvent(thePlayer, "fadeCameraOnSpawn", thePlayer)
		triggerEvent("updateLocalGuns", thePlayer)
		setElementHealth(thePlayer, 50)
	end
end


local currencyCharacter = exports["global"]:getCurrencyCharacter()
function recoveryPlayer(thePlayer, commandName, targetPlayer, duration)
	if not (targetPlayer) or not tonumber(duration) or (tonumber(duration) or 0) <= 0 then
		outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Parcial / ID del Jugador] [Horas]", thePlayer, 255, 194, 14)
	else
		local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
		if targetPlayer then
			local logged = getElementData(thePlayer, "loggedin")

			if (logged==1) then
				if exports.factions:isInFactionType(thePlayer, 4) or (exports.integration:isPlayerTrialAdmin(thePlayer) == true) then
					local dimension = getElementDimension(thePlayer)
						local totaltime = tonumber(duration)
						if totaltime < 12 then
							exports.bank:takeBankMoney(targetPlayer, 100*totaltime, true)
							exports.global:giveMoney( exports.factions:getFactionFromID(2), 100*totaltime )

							local dbid = getElementData(targetPlayer, "dbid")
							local timeLeft = getRealTime().timestamp + totaltime * 3600
							mysql:query_free("UPDATE characters SET recovery='1', recoverytime='" .. timeLeft .. "' WHERE id = " .. dbid)

							setElementFrozen(targetPlayer, true)
							setElementData(targetPlayer, "recovery", true)
							outputChatBox("Has puesto a " .. targetPlayerName .. " en recuperación durante " .. duration .. " hora(s) y se le ha cobrado "..currencyCharacter.."".. 100*totaltime ..".", thePlayer, 255, 0, 0)
							exports.global:sendMessageToAdmins("" .. targetPlayerName .. " fue puesto en recuperación durante " .. duration .. " hora(s) por " .. getPlayerName(thePlayer):gsub("_"," ") .. ".")
							outputChatBox("Has sido puesto en recuperación por " .. getPlayerName(thePlayer) .. " durante " .. duration .. " hora(s) y se te ha cobrado "..currencyCharacter.."".. 100*totaltime ..".", targetPlayer, 255, 0, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "RECUPERACIÓN " .. duration)
						else
							outputChatBox("No puedes poner a alguien en recuperación durante tanto tiempo.", thePlayer, 255, 0, 0)
						end
				else
					outputChatBox("No tienes habilidades médicas básicas, contacta al ES.", thePlayer, 255, 0, 0)
				end
			else
				outputChatBox("El jugador no está conectado.", thePlayer, 255,0,0)
			end
		end
	end
end
addCommandHandler("recovery", recoveryPlayer)
addCommandHandler("ingresar", recoveryPlayer)

function scanForRecoveryRelease(player, eventname)
	local tick = getTickCount()
	local counter = 0
	local players = exports.pool:getPoolElementsByType("player")
	for key, value in ipairs(players) do
		local logged = getElementData(value, "loggedin")
		if (logged==1) then
			local dbid = getElementData(value, "dbid")
			local result = mysql:query_fetch_assoc( "SELECT `recovery`, `recoverytime` FROM `characters` WHERE `id`=" .. mysql:escape_string(dbid) )
			local inRecovery = tonumber(result["recovery"])
			if (inRecovery == 1) then
				local recoveryEndsAt = tonumber(result["recoverytime"])
				local currentTime = getRealTime().timestamp
				if (recoveryEndsAt <= currentTime) then
					setElementFrozen(value, false)
					setElementData(value, "recovery", false)
					mysql:query_free("UPDATE characters SET recovery='0', recoverytime=NULL WHERE id = " .. dbid)
					outputChatBox("¡Ya no estás en recuperación!", value, 0, 255, 0)
				else
					setElementFrozen(value, true)
					setElementData(value, "recovery", true)
					if (player==value) and (eventname=="accounts:characters:spawn") then
						outputChatBox("Aún estás en recuperación.", value, 255,0,0)
					end
				end
			end
		end
	end
	local tickend = getTickCount()
end
setTimer(scanForRecoveryRelease, 500000, 0)

function checktime(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	if (logged==1) then
        local dbid = getElementData(thePlayer, "dbid")
		local result = mysql:query_fetch_assoc( "SELECT `recovery`, `recoverytime` FROM `characters` WHERE `id`=" .. mysql:escape_string(dbid) )
		local inRecovery = tonumber(result["recovery"])
        if (inRecovery == 1) then
            local recoveryEndsAt = tonumber(result["recoverytime"])
			local currentTime = getRealTime().timestamp
			if (recoveryEndsAt <= currentTime) then
				setElementFrozen(thePlayer, false)
				setElementData(thePlayer, "recovery", false)
				mysql:query_free("UPDATE characters SET recovery='0', recoverytime=NULL WHERE id = " .. dbid)
				outputChatBox("¡Ya no estás en recuperación!", thePlayer, 0, 255, 0)
			else
				recoveryEndsAt = recoveryEndsAt - currentTime
				local hoursLeft = math.floor(recoveryEndsAt / 3600)
				recoveryEndsAt = recoveryEndsAt - 3600 * hoursLeft
				local minutesLeft = math.floor(recoveryEndsAt / 60)
           		outputChatBox("Te quedan " .. hoursLeft .. " hora(s) y " .. minutesLeft .. " minuto(s) de recuperación.", thePlayer)
           	end
        end
    end
end
addCommandHandler("recoverytime", checktime)
addCommandHandler("tiempo", checktime)

function scanForRecoveryReleaseF10(player, eventname)
	if source and (not player or not isElement(player) or getElementType(player) ~= 'player') then
		player = source
	end

	local logged = getElementData(player, "loggedin")
	if (logged==1) then
		local dbid = getElementData(player, "dbid")
		local result = mysql:query_fetch_assoc( "SELECT `recovery`, `recoverytime` FROM `characters` WHERE `id`=" .. mysql:escape_string(dbid) )
		local inRecovery = tonumber(result["recovery"])
		if (inRecovery == 1) then
			local recoveryEndsAt = tonumber(result["recoverytime"])
			local currentTime = getRealTime().timestamp
			if (recoveryEndsAt <= currentTime) then
				setElementFrozen(player, false)
				setElementData(player, "recovery", false)
				mysql:query_free("UPDATE characters SET recovery='0', recoverytime=NULL WHERE id = " .. dbid)
				outputChatBox("¡Ya no estás en recuperación!", player, 0, 255, 0)
			else
				setElementFrozen(player, true)
				setElementData(player, "recovery", true)
				outputChatBox("Aún estás en recuperación.", player, 255,0,0)
			end
		end
	end
end
addEventHandler("accounts:characters:spawn", root, scanForRecoveryReleaseF10)

function prescribe(thePlayer, commandName, ...)
	if exports.factions:isInFactionType(thePlayer, 4) then
		if not (...) then
			outputChatBox("SINTAXIS /" .. commandName .. " [valor de la receta]", thePlayer, 255, 184, 22)
		else
			local itemValue = table.concat({...}, " ")
			itemValue = tonumber(itemValue) or itemValue
			if not(itemValue=="") then
				exports.global:giveItem(thePlayer, 132, itemValue)
				outputChatBox("La receta '" .. itemValue .. "' ha sido procesada.", thePlayer, 0, 255, 0)
				exports.logs:dbLog(thePlayer, 4, thePlayer, "RECETA " .. itemValue)
			end
		end
	end
end
addCommandHandler("prescribe", prescribe)
addCommandHandler("receta", prescribe)

function revivePlayerFromPK(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Player Partial Name / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if isPedDead  ( targetPlayer ) then
					triggerClientEvent(targetPlayer,"es-system:closeRespawnButton",targetPlayer)
					if isTimer(changeDeathViewTimer) == true then
						killTimer(changeDeathViewTimer)
					end

					local x,y,z = getElementPosition(targetPlayer)
					local int = getElementInterior(targetPlayer)
					local dim = getElementDimension(targetPlayer)
					local skin = getElementModel(targetPlayer)
					--local team = getPlayerTeam(targetPlayer)

					setPedHeadless(targetPlayer, false)
					setCameraInterior(targetPlayer, int)
					setCameraTarget(targetPlayer, targetPlayer)
					spawnPlayer(targetPlayer, x, y, z, 0)--, team)

					setElementModel(targetPlayer,skin)
					--setPlayerTeam(targetPlayer, team)
					setElementInterior(targetPlayer, int)
					setElementDimension(targetPlayer, dim)
					triggerEvent("updateLocalGuns", targetPlayer)
					local adminTitle = tostring(exports.global:getPlayerAdminTitle(thePlayer))
					local dbid = getElementData(targetPlayer, "dbid")
					mysql:query_free("UPDATE characters SET `state`='0' WHERE id=" .. mysql:escape_string(dbid))
					outputChatBox("Has sido revivido por "..tostring(exports.global:getPlayerAdminTitle(thePlayer)).." "..tostring(getPlayerName(thePlayer):gsub("_"," "))..".", targetPlayer, 0, 255, 0)
					outputChatBox("Has revivido a "..tostring(getPlayerName(targetPlayer):gsub("_"," "))..".", thePlayer, 0, 255, 0)
					exports.global:sendMessageToAdmins("AdmCmd: "..tostring(exports.global:getPlayerAdminTitle(thePlayer)).." "..getPlayerName(thePlayer).." revived "..tostring(getPlayerName(targetPlayer))..".")
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "REVIVED from PK")
				else
					outputChatBox(tostring(getPlayerName(targetPlayer):gsub("_"," ")).." no está muerto.", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("revivir", revivePlayerFromPK, false, false)

--[[function revivePlayerFromPK(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Parcial del Jugador / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if isPedDead(targetPlayer) then
					triggerClientEvent(targetPlayer,"es-system:closeRespawnButton",targetPlayer)
					if isTimer(changeDeathViewTimer) == true then
						killTimer(changeDeathViewTimer)
					end

					local x,y,z = getElementPosition(targetPlayer)
					local int = getElementInterior(targetPlayer)
					local dim = getElementDimension(targetPlayer)
					local skin = getElementModel(targetPlayer)

					setPedHeadless(targetPlayer, false)
					setCameraInterior(targetPlayer, int)
					setElementPosition(targetPlayer, x, y, z)
					setElementInterior(targetPlayer, int)
					setElementDimension(targetPlayer, dim)
					setElementHealth(targetPlayer, 100)
					setPedArmor(targetPlayer, 0)
					setElementData(targetPlayer, "state", 0)
					setElementData(targetPlayer, "isDead", 0)
					setPedGravity(targetPlayer, 0.008)
					setElementData(targetPlayer, "isPlayerDead", false)
					setElementData(targetPlayer, "realinvisible", 0)
					setElementData(targetPlayer, "deathscreen", 0)
					setPedWalkingStyle(targetPlayer, 0)

					local dbid = getElementData(targetPlayer, "dbid")
					mysql:query_free("UPDATE characters SET `state`='0' WHERE id=" .. mysql:escape_string(dbid))
					outputChatBox("Has revivido a " .. targetPlayerName .. ".", thePlayer, 0, 255, 0)
					outputChatBox("¡Has sido revivido por un administrador!", targetPlayer, 0, 255, 0)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "REVIVIR")
				else
					outputChatBox("El jugador no está muerto.", thePlayer, 255, 0, 0)
				end
			else
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			end
		end
	else
		outputChatBox("No tienes permiso para usar este comando.", thePlayer, 255, 0, 0)
	end
end
addCommandHandler("revive", revivePlayerFromPK)
addCommandHandler("revivir", revivePlayerFromPK)--]]

function restorePlayerFromPK(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre Parcial del Jugador / ID]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if not isPedDead(targetPlayer) then
					outputChatBox("El jugador no está muerto.", thePlayer, 255, 0, 0)
				else
					local x,y,z = getElementPosition(targetPlayer)
					local int = getElementInterior(targetPlayer)
					local dim = getElementDimension(targetPlayer)
					local skin = getElementModel(targetPlayer)

					setPedHeadless(targetPlayer, false)
					setCameraInterior(targetPlayer, int)
					setElementPosition(targetPlayer, x, y, z)
					setElementInterior(targetPlayer, int)
					setElementDimension(targetPlayer, dim)
					setElementHealth(targetPlayer, 100)
					setPedArmor(targetPlayer, 0)
					setElementData(targetPlayer, "state", 0)
					setElementData(targetPlayer, "isDead", 0)
					setPedGravity(targetPlayer, 0.008)
					setElementData(targetPlayer, "isPlayerDead", false)
					setElementData(targetPlayer, "realinvisible", 0)
					setElementData(targetPlayer, "deathscreen", 0)
					setPedWalkingStyle(targetPlayer, 0)

					local dbid = getElementData(targetPlayer, "dbid")
					mysql:query_free("UPDATE characters SET `state`='0' WHERE id=" .. mysql:escape_string(dbid))
					outputChatBox("Has restaurado a " .. targetPlayerName .. ".", thePlayer, 0, 255, 0)
					outputChatBox("¡Has sido restaurado por un administrador!", targetPlayer, 0, 255, 0)
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "RESTAURAR")
				end
			else
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			end
		end
	else
		outputChatBox("No tienes permiso para usar este comando.", thePlayer, 255, 0, 0)
	end
end
addCommandHandler("restaurar", restorePlayerFromPK)
addCommandHandler("restore", restorePlayerFromPK)