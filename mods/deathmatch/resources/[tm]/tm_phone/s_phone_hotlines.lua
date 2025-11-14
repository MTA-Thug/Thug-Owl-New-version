hotlineAnswers = {}

function routeHotlineCall(callingElement, callingPhoneNumber, outboundPhoneNumber, startingCall, message)
	if outboundPhoneNumber then
		local callprogress = getElementData(callingElement, "callprogress")
		if hotlineNumbers[tonumber(callingPhoneNumber)] then
			local callprogress = tonumber(callprogress)
			local hotlineData = hotlineNumbers[tonumber(callingPhoneNumber)]
			
			if not hotlineData.hotlineEnabled then
				endPhoneCall(callingElement, outboundPhoneNumber, callingPhoneNumber)
				return
			end
			
			----------------------------------------------------------------------
								-- NEW CALL --
			----------------------------------------------------------------------
			if startingCall then -- is it a new call?
				outputPhoneCallText(callingElement, callingElement, hotlineData.operatorName, hotlineData.questions[1].msg)
				exports[""..anticheatRes..""]:changeProtectedElementDataEx(callingElement, "callprogress", 1, false)
			else -- no				
				----------------------------------------------------------------------
								-- NOT LAST QUESTION --
				----------------------------------------------------------------------
				if callingPhoneNumber == 911 then -- is it emergency hotline?
					if callprogress == 1 then -- call is started, requesting which service
						if checkService(message) == 4 then -- not good
							outputPhoneCallText(callingElement, callingElement, hotlineData.operatorName, hotlineData.didNotUnderstand) -- didn't get it
							return 
						end
					end
				end
			
				-- found it's an answer we need, so set it as a element data
				if hotlineData.questions[callprogress].ans then
					exports[""..anticheatRes..""]:changeProtectedElementDataEx(callingElement, "call."..hotlineData.questions[callprogress].ans.."", message, false)
					
					if not hotlineAnswers[callingElement] then
						hotlineAnswers[callingElement] = {}
					end
					
					--outputDebugString(hotlineData.questions[callprogress].ans)
					hotlineAnswers[callingElement][hotlineData.questions[callprogress].ans] = message
				end
		
				-- send next message
				outputPhoneCallText(callingElement, callingElement, hotlineData.operatorName, hotlineData.questions[callprogress+1].msg)
				
				-- go up a progress
				exports[""..anticheatRes..""]:changeProtectedElementDataEx(callingElement, "callprogress", callprogress+1, false)
				
				----------------------------------------------------------------------
								-- LAST QUESTION --
				----------------------------------------------------------------------
				if callprogress == #hotlineData.questions - 1 then -- last question?
					if callingPhoneNumber == 911 then -- special hotline stuff
						local location = checkService(hotlineAnswers[callingElement]["location"])
						local service = checkService(hotlineAnswers[callingElement]["service"])
						local name = hotlineAnswers[callingElement]["name"]
						local emergency = hotlineAnswers[callingElement]["emergency"]
						
						local query = exports.mysql:query_insert_free("INSERT INTO `mdc_calls` (`caller`,`number`,`description`) VALUES ('"..getElementData(callingElement, "dbid").."','"..outboundPhoneNumber.."','"..exports.mysql:escape_string(location .. " - " .. emergency ).."')")
						if query then
							log911("[Emergencias 911] Nombre: "..getPlayerName(callingElement):gsub("_", " ").." || Situación: "..emergency.." || Ubicación: "..location..".")
							
							exports["pd-system"]:createEmergencyBlip(callingElement, callingPhoneNumber, name, service, emergency)
						else
							endPhoneCall(callingElement, outboundPhoneNumber, callingPhoneNumber)
							return -- failed to submit the mdc call
						end
					end
					
					----------------------------------------------------------------------
								-- FIND PLAYERS --
					----------------------------------------------------------------------
					local outputHotlineGroup = {}
					
					if hotlineData.factions then -- is it going to factions?
						if hotlineData.requiresDuty then
							for _, v in pairs(hotlineData.factions) do
								local players = exports.factions:getPlayersInFactionOnDuty(v)
								for _, player in pairs(players) do
									--outputDebugString("On duty: "..getPlayerName(player))
									if requiresRadio then
										if hasTurnedOnRadio(player) then
											outputHotlineGroup[player] = player
										end
									else
										outputHotlineGroup[player] = player
									end
								end
							end
						else
							for _, v in pairs(hotlineData.factions) do
								local players = exports.factions:getPlayersInFaction(v)
								for _, player in pairs(players) do
									--outputDebugString("Off duty: "..getPlayerName(player))
									if requiresRadio then
										if hasTurnedOnRadio(player) then
											outputHotlineGroup[player] = player
										end
									else
										outputHotlineGroup[player] = player
									end
								end
							end
						end
					end
					
					if hotlineData.jobID then -- is it going to a job?
						for _, player in ipairs(exports.pool:getPoolElementsByType("player")) do
							if getElementData(player, "job") == hotlineData.jobID then
								--outputDebugString("Job: "..getPlayerName(player))
								if requiresRadio then
									if hasTurnedOnRadio(player) then
										outputHotlineGroup[player] = player
									end
								else
									outputHotlineGroup[player] = player
								end
							end
						end
					end
				
					-- send the output to all players found
					local hotlineString = ""
					for k, v in pairs(hotlineAnswers[callingElement]) do
						hotlineString = hotlineString.." "..(k):gsub("^%l", string.upper)..": "..v
					end
					
					-- double space this because I can.
					outputChatBox(hotlineData.hotlineTag.."  "..hotlineData.outputGreeting.." "..hotlineData.callReceived.." "..outboundPhoneNumber..".", outputHotlineGroup, unpack(hotlineData.hotlineColor))
					outputChatBox(hotlineData.hotlineTag.." "..hotlineString, outputHotlineGroup, unpack(hotlineData.hotlineColor))
					
					-- have we got a dispatch sound?
					if hotlineData.playDispatchSound then -- yes
						triggerClientEvent(outputHotlineGroup, "phone:radioDispatchBeep", root, hotlineData.playDispatchSound)
					end
					
					-- end the call
					endPhoneCall(callingElement, outboundPhoneNumber, callingPhoneNumber)
					return
				end
			end
		end
	end
end

function log911( message )
	local logMeBuffer = getElementData(root, "911log") or { }
	local r = getRealTime()
	table.insert(logMeBuffer,"["..("%02d:%02d"):format(r.hour,r.minute).. "] " ..  message)
	
	if #logMeBuffer > 30 then
		table.remove(logMeBuffer, 1)
	end
	setElementData(root, "911log", logMeBuffer)
end

function read911Log(thePlayer)
	local theTeam = getPlayerTeam(thePlayer)
	local factiontype = getElementData(theTeam, "type")
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local logMeBuffer = getElementData(root, "911log") or { }
		outputChatBox("Recent 911 Calls:", thePlayer)
		for a, b in ipairs(logMeBuffer) do
			outputChatBox("- "..b, thePlayer)
		end
		outputChatBox("  END", thePlayer)
	end
end
addCommandHandler("show911", read911Log)
	
function checkService(service)
	t = { "both",
		  "pd",
		  "police",
		  "lspd",
		  "policía",
		  "policia",
		  "policias",
		  "medico",
		  "medicos",
		  "bombero",
		  "bomberos",
		  "paramedico",
		  "lses",
		  "lsmd",
		  "lsfd",
	}
	
	local found = false
	local serviceStr = tostring(string.lower(service)):gsub("%.", "")
	
	for row, names in ipairs(t) do
		if names == serviceStr then
			if row == 1 then
				local found = true
				return 3 -- Both!
			elseif row >= 1 and row <= 7 then
				local found = true
				return 1 -- Just the PD please
			elseif row >= 8 and row <= 15 then
				local found = true
				return 2 -- ES
			end
		end
	end
	if not found then
		return 4 -- Not found!
	end
end

function hasTurnedOnRadio(player)
	for _, item in ipairs(exports['item-system']:getItems(player)) do
		if item[1] == 6 and type(item[2]) == 'number' and item[2] > 0 then
			return true
		end
	end
	return false
end