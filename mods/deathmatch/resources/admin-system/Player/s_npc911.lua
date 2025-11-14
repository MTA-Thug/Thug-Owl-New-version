local outboundPhoneNumber = "Número Oculto"

function promptGUI(thePlayer)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		triggerClientEvent(thePlayer, "buildGUI_npc911", getResourceRootElement())
	end
end
addCommandHandler("911", promptGUI)

function doTheCall(thePlayer, location, message)
	local playerStack = { }

	for key, value in pairs( exports.factions:getPlayersInFaction(1) ) do -- LSPD
		table.insert(playerStack, value)
	end

	for key, value in pairs( exports.factions:getPlayersInFaction(5)) do -- LSES
		table.insert(playerStack, value)
	end
	
	local affectedElements = { }

	for key, value in pairs( playerStack ) do
		for _, itemRow in pairs(exports['item-system']:getItems(value)) do
			local setIn = false
			if (not setIn) and (itemRow[1] == 6 and itemRow[2] > 0) then
				table.insert(affectedElements, value)
				setIn = true
				break
			end
		end
	end
	
	local query = exports.mysql:query_insert_free("INSERT INTO `mdc_calls` (`caller`,`number`,`description`) VALUES ('Persona Desconocida','"..outboundPhoneNumber.."','"..exports.mysql:escape_string(tostring(location) .. " - " .. message ).."')")
	local debug = exports.logs:dbLog(thePlayer, 4, affectedElements, "LLAMADA NPC 911 - SIT: "..message.." -- LOC: "..tostring(location))
	
	triggerClientEvent(affectedElements, "phone:radioDispatchBeep", root, 1)
	
	for key, value in pairs( affectedElements ) do
		outputChatBox("[911] Esta es la central, hemos recibido una llamada de incidente del #" .. outboundPhoneNumber .. ", cambio.", value, 0, 183, 239)
		outputChatBox("[911] Situación: '" .. message .. "', cambio.", value, 0, 183, 239)
		outputChatBox("[911] Ubicación: '" .. tostring(location) .. "', fuera.", value, 0, 183, 239)
	end
end
addEvent("npc911", true)
addEventHandler("npc911", root, doTheCall)
