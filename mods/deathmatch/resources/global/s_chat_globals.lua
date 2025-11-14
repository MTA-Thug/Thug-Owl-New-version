MTAoutputChatBox = outputChatBox
function outputChatBox( text, visibleTo, r, g, b, colorCoded )
	if string.len(text) > 128 then -- MTA Chatbox size limit
		MTAoutputChatBox( string.sub(text, 1, 127), visibleTo, r, g, b, colorCoded  )
		outputChatBox( string.sub(text, 128), visibleTo, r, g, b, colorCoded  )
	else
		MTAoutputChatBox( text, visibleTo, r, g, b, colorCoded  )
	end
end

oocState = getElementData(root,"globalooc:state") or 0

function getOOCState()
	return oocState
end

function setOOCState(state)
	oocState = state
	setElementData(root,"globalooc:state", state, false)
end

function changeWarnStyle(thePlayer, commandName)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local warnStyle = getElementData(thePlayer, "wrn:style")
		local wrnStyleString
		if warnStyle == 1 then
			warnStyle = 0
			wrnStyleString = "Se ha cambiado el estilo a cuadro de chat"
		else
			warnStyle = 1
			wrnStyleString = "Se ha cambiado el estilo a la barra lateral"
		end
		local dbid = getElementData(thePlayer, "account:id")
		local query = exports.mysql:query_free("UPDATE account_details SET warn_style='".. warnStyle .."' WHERE account_id = '" .. dbid .. "'")
		if query then
			exports.anticheat:changeProtectedElementDataEx(thePlayer, "wrn:style", warnStyle)
			outputChatBox(wrnStyleString, thePlayer, 0, 255, 0)
		else
			outputChatBox("MYSQL-ERROR-0069, Por favor reporta en foro o discord.", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("changewarnstyle", changeWarnStyle, false, false)

--MAXIME
function sendMessageToAdmins(message,showToOffDutyAdmins)
	local players = exports.pool:getPoolElementsByType("player")
	for k, thePlayer in pairs(players) do
		if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
			if showToOffDutyAdmins or (getElementData(thePlayer, "duty_admin") == 1) then
				if getElementData(thePlayer, "report_panel_mod") == "2" then
					exports['report']:showToAdminPanel(message, thePlayer, 255,0,0)
				else
					outputChatBox(message, thePlayer, 255, 0, 0)
				end
			end
		end
	end
end

--CHAOS
function sendMessageToSeniorAdmins(message,showToOffDutyAdmins)
	local players = exports.pool:getPoolElementsByType("player")
	for k, thePlayer in ipairs(players) do
		if (exports.integration:isPlayerSeniorAdmin(thePlayer)) then
			if showToOffDutyAdmins or (getElementData(thePlayer, "duty_admin") == 1) then
				if getElementData(thePlayer, "report_panel_mod") == "2" or getElementData(thePlayer, "report_panel_mod") == "3" then
					exports['report']:showToAdminPanel(message, thePlayer, 255, 194, 14)
				else
					outputChatBox(message, thePlayer, 255, 194, 14)
				end
			end
		end
	end
end
function findPlayerByPartialNick(thePlayer, partialNick, hideNotFound)
	if not partialNick and not isElement(thePlayer) and type(thePlayer) == "string" then
		outputDebugString("Parámetros incorrectos en findPlayerByPartialNick")
		partialNick = thePlayer
		thePlayer = nil
	end
	local candidates = {}
	local matchPlayer = nil
	local matchNick = nil
	local matchNickAccuracy = -1
	
	if type(partialNick) == "string" then
		partialNick = string.lower(partialNick)
	elseif isElement(partialNick) and getElementType(partialNick) == "player" then
		return partialNick, getPlayerName(partialNick):gsub("_", " ")
	end

	if thePlayer and partialNick == "*" then
		return thePlayer, getPlayerName(thePlayer):gsub("_", " ")
	elseif type(partialNick) == "string" and getPlayerFromName(partialNick) then
		return getPlayerFromName(partialNick), getPlayerName(getPlayerFromName(partialNick)):gsub("_", " ")
	elseif tonumber(partialNick) then
		matchPlayer = exports.pool:getElement("player", tonumber(partialNick))
		candidates = { matchPlayer }
	else -- Buscar apodos de jugadores
		local players = exports.pool:getPoolElementsByType("player")
		for playerKey, arrayPlayer in ipairs(players) do
			if isElement(arrayPlayer) then
				local found = false
				local playerName = string.lower(getPlayerName(arrayPlayer))
				local posStart, posEnd = string.find(playerName, tostring(partialNick), 1, true)
				if not posStart and not posEnd then
					posStart, posEnd = string.find(playerName:gsub(" ", "_"), tostring(partialNick), 1, true)
				end

				if posStart and posEnd then
					if posEnd - posStart > matchNickAccuracy then
						-- mejor coincidencia
						matchNickAccuracy = posEnd - posStart
						matchNick = playerName
						matchPlayer = arrayPlayer
						candidates = { arrayPlayer }
					elseif posEnd - posStart == matchNickAccuracy then
						-- encontramos a alguien con la misma coincidencia, así que pretendemos que no encontramos ninguno
						matchNick = nil
						matchPlayer = nil
						table.insert(candidates, arrayPlayer)
					end
				end
			end
		end
	end
	
	if not matchPlayer or not isElement(matchPlayer) then
		if isElement(thePlayer) then
			if not hideNotFound then
				if #candidates == 0 then
					outputChatBox("No se encontró tal jugador.", thePlayer, 255, 0, 0)
				else
					outputChatBox(#candidates .. " coincidencias de jugadores:", thePlayer, 255, 194, 14)
					for _, arrayPlayer in ipairs(candidates) do
						outputChatBox("  (" .. tostring(getElementData(arrayPlayer, "playerid")) .. ") " .. getPlayerName(arrayPlayer), thePlayer, 255, 255, 0)
					end
				end
			end
		end
		return false
	else
		return matchPlayer, getPlayerName(matchPlayer):gsub("_", " ")
	end
end
function sendLocalText(root, message, r, g, b, distance, exclude, useFocusColors, ignoreDeaths)
    exclude = exclude or {}
    local affectedPlayers = {}
    local x, y, z = getElementPosition(root)
    
    if getElementType(root) == "player" and exports['freecam-tv']:isPlayerFreecamEnabled(root) then return end
    
    -- Obtener interior y dimensión del root
    local rootInterior = getElementInterior(root)
    local rootDimension = getElementDimension(root)
    
    for index, nearbyPlayer in ipairs(getElementsByType("player")) do
        if isElement(nearbyPlayer) then
            local px, py, pz = getElementPosition(nearbyPlayer)
            local distanceToPlayer = getDistanceBetweenPoints3D(x, y, z, px, py, pz)
            
            -- Obtener interior y dimensión del jugador cercano
            local playerInterior = getElementInterior(nearbyPlayer)
            local playerDimension = getElementDimension(nearbyPlayer)
            
            if distanceToPlayer < (distance or 5) and
               playerInterior == rootInterior and
               playerDimension == rootDimension then
                
                local logged = getElementData(nearbyPlayer, "loggedin")
                if not exclude[nearbyPlayer] and (ignoreDeaths or not isPedDead(nearbyPlayer)) and logged == 1 then
                    local r2, g2, b2 = r, g, b
                    if useFocusColors then
                        local focus = getElementData(nearbyPlayer, "focus")
                        if type(focus) == "table" then
                            for player, color in pairs(focus) do
                                if player == root then
                                    r2, g2, b2 = unpack(color)
                                end
                            end
                        end
                    end
                    
                    outputChatBox(message, nearbyPlayer, r2, g2, b2)
                    table.insert(affectedPlayers, nearbyPlayer)
                end
            end
        end
    end
    
    if getElementType(root) == "player" and #affectedPlayers > 0 then -- ¡SHOW DE TV!
        exports['freecam-tv']:add(affectedPlayers)
    end
    return true, affectedPlayers
end

addEvent("sendLocalText", true)
addEventHandler("sendLocalText", root, sendLocalText)


function sendLocalMeAction(thePlayer, message, fromPlayer, ignoreDeaths)
	local name = getPlayerName(thePlayer) or getElementData(thePlayer, "rpp.npc.name") or getElementData(thePlayer, "name")
	local state, affectedPlayers = sendLocalText(thePlayer, (fromPlayer and "★" or "✪").." " ..  string.gsub(name, "_", " ").. (message:sub(1, 1) == "'" and "" or " ") .. message, 194, 162, 218, 255, {}, true, ignoreDeaths)
	return state, affectedPlayers
end
addEvent("sendLocalMeAction", true)
addEventHandler("sendLocalMeAction", root, sendLocalMeAction)

function sendLocalDoAction(thePlayer, message, ignoreDeaths)
	local name = ""
	if getElementType(thePlayer) == "player" then
		name = getPlayerName(thePlayer)
	else
		name = getVehicleName(thePlayer)
	end
	
	local state, affectedPlayers = sendLocalText(thePlayer, "★ " .. message .. "      ((" .. tostring(name):gsub("_", " ") .. "))", 154, 205, 50, 255, {}, true, ignoreDeaths)
	return state, affectedPlayers
end
