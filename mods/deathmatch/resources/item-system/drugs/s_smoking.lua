spawnedCigs = {}
spawnedCigTimers = {}

ciggyTypes = {
	[1] = {model=19625, name="cigarette", timer=5, offsets={0, 0, 0.1, 45, 0, 0}},
	[2] = {model=1485, name="cigar", timer=30, offsets={0, 0, 0, 0, 0, 0}},
	[3] = {model=1485, name="blunt", timer=45, offsets={0, 0, 0, 0, 0, 0}},
	[4] = {model=3027, name="joint", timer=5, offsets={0.08, 0.05, 0.03, 60, 0, 0}},
}

function resetSmokingStates()
	local players = getElementsByType("player")
	if players then
		for k, v in pairs(players) do
			removeElementData(v, "smoking")
			removeElementData(v, "cig:hand")
			removeElementData(v, "smoking:type")
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, resetSmokingStates)

function startSmokingCigarette(thePlayer, cigType)
	if thePlayer and tonumber(cigType) then
		local cigType = tonumber(cigType)
		if spawnedCigs[thePlayer] then
			exports.notifications:addNotification(thePlayer, "Ya estás fumando.", "error")
			return
		end
		
		if ciggyTypes[cigType] then
			local theCigType = ciggyTypes[cigType]
			local cigModel = theCigType.model
				
			local result, mod, modType = exports["newmodels"]:isCustomModID(cigModel)
			
			spawnedCigs[thePlayer] = createObject(mod and mod.base_id or cigModel, 0, 0, 0)
			if mod then
				setElementData(spawnedCigs[thePlayer], "objectID", cigModel, true)
			end
			
			setElementData(spawnedCigs[thePlayer], "cig:type", cigType)
			setElementData(thePlayer, "cig:hand", "right")
			setElementData(thePlayer, "smoking", true)
			setElementData(thePlayer, "smoking:type", cigType, true)
			
			exports.pAttach:attach(spawnedCigs[thePlayer], thePlayer, "right-wrist", theCigType.offsets[1], theCigType.offsets[2], theCigType.offsets[3], theCigType.offsets[4], theCigType.offsets[5], theCigType.offsets[6])
			
			triggerEvent('sendAme', thePlayer, "enciende un ".. ciggyTypes[cigType].name ..".")
			
			spawnedCigTimers[spawnedCigs[thePlayer]] = setTimer(function()
				if isElement(thePlayer) then
					throwAwayCigarette(thePlayer, "throwcig", true, true)
				end
			end, ciggyTypes[cigType].timer * 1000 * 60, 1)
		end
	end
end

function throwAwayCigarette(thePlayer, cmd, burnout)
	if thePlayer then
		if spawnedCigs[thePlayer] then
			local cigType = tonumber(getElementData(spawnedCigs[thePlayer], "cig:type"))
			
			if burnout and burnout == true then
				triggerEvent('sendAme', thePlayer, " se quema con su ".. ciggyTypes[cigType].name .." y lo tira.")
			else
				triggerEvent('sendAme', thePlayer, "tira al suelo sus ".. ciggyTypes[cigType].name ..".")
			end
			
			destroyElement(spawnedCigs[thePlayer])
			spawnedCigTimers[spawnedCigs[thePlayer]] = nil
			spawnedCigs[thePlayer] = nil
			
			removeElementData(thePlayer, "smoking")
			removeElementData(thePlayer, "cig:hand")
			removeElementData(thePlayer, "smoking:type", true)
		end
	end
end
addCommandHandler("tirarcigarro", throwAwayCigarette)

function passPlayerCigarette(thePlayer, cmd, target)
	if thePlayer and spawnedCigs[thePlayer] then
		if not target then
			outputChatBox("SYNTAX: /"..cmd.." [Name/ID]", thePlayer, 255, 0, 0)
			return
		end
		
		local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, target)
		
		if targetPlayer then
			local x, y, z = getElementPosition(thePlayer)
			local tx, ty, tz = getElementPosition(targetPlayer)
			if getDistanceBetweenPoints3D(x, y, z, tx, ty, z) < 3 then
				if getElementData(targetPlayer, "smoking") == true then
					exports.notifications:addNotification(thePlayer, targetPlayerName.." ya está fumando.", "error")
					return
				end
				
				removeElementData(thePlayer, "smoking")
				setElementData(targetPlayer, "smoking", true)
				
				removeElementData(thePlayer, "cig:hand")
				setElementData(targetPlayer, "cig:hand", "right")
				
				local cigType = tonumber(getElementData(spawnedCigs[thePlayer], "cig:type"))
				local theCigType = ciggyTypes[cigType]
				
				spawnedCigs[targetPlayer] = spawnedCigs[thePlayer]
				exports.pAttach:detach(spawnedCigs[targetPlayer])
				exports.pAttach:attach(spawnedCigs[targetPlayer], targetPlayer, "right-wrist", theCigType.offsets[1], theCigType.offsets[2], theCigType.offsets[3], theCigType.offsets[4], theCigType.offsets[5], theCigType.offsets[6])
				
				if isTimer(spawnedCigTimers[spawnedCigs[thePlayer]]) then
					timeLeft = getTimerDetails(spawnedCigTimers[spawnedCigs[thePlayer]])
					
					killTimer(spawnedCigTimers[spawnedCigs[thePlayer]])
					
					spawnedCigTimers[spawnedCigs[targetPlayer]] = setTimer(function()
						if isElement(targetPlayer) then
							throwAwayCigarette(targetPlayer, "throwcig", true, true)
						end
					end, timeLeft, 1)

					triggerEvent('sendAme', thePlayer, "le pasa a "..targetPlayerName.." su ".. theCigType.name ..".")
					
					exports.notifications:addNotification(targetPlayer, getPlayerName(thePlayer):gsub("_", " ").." te ha pasado su "..theCigType.name..".", "info")
				else
					return
				end
				
				spawnedCigs[thePlayer] = nil
			end
		else
			outputChatBox("Imposible encontrar a ese jugador.", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("pasarcigarro", passPlayerCigarette)

function switchHandCigarette(thePlayer)
	if thePlayer and spawnedCigs[thePlayer] then
		local cigType = tonumber(getElementData(spawnedCigs[thePlayer], "cig:type"))
		local theCigType = ciggyTypes[cigType]
				
		local currentHand = getElementData(thePlayer, "cig:hand")
		if currentHand == "left" then
			setElementData(thePlayer, "cig:hand", "right")
			exports.pAttach:detach(spawnedCigs[thePlayer])
			exports.pAttach:attach(spawnedCigs[thePlayer], thePlayer, "right-wrist", theCigType.offsets[1], theCigType.offsets[2], theCigType.offsets[3], theCigType.offsets[4], theCigType.offsets[5], theCigType.offsets[6])
		else
			setElementData(thePlayer, "cig:hand", "left")
			exports.pAttach:detach(spawnedCigs[thePlayer])
			exports.pAttach:attach(spawnedCigs[thePlayer], thePlayer, "left-wrist", theCigType.offsets[1], theCigType.offsets[2], theCigType.offsets[3], theCigType.offsets[4], theCigType.offsets[5], theCigType.offsets[6])
		end
	end
end
addCommandHandler("cambiarmano", switchHandCigarette)

function destroyCigOnQuitOrSwitch()
	if spawnedCigs[source] then
		if spawnedCigTimers[spawnedCigs[source]] and isTimer(spawnedCigTimers[spawnedCigs[source]]) then killTimer(spawnedCigTimers[spawnedCigs[source]]) end
		if spawnedCigs[source] and isElement(spawnedCigs[source]) then destroyElement(spawnedCigs[source]) end
		spawnedCigs[source] = nil
		
		removeElementData(source, "smoking")
		removeElementData(source, "cig:hand")
		removeElementData(source, "smoking:type", true)
	end
end
addEventHandler("accounts:characters:change", root, destroyCigOnQuitOrSwitch)
addEventHandler("onPlayerQuit", root, destroyCigOnQuitOrSwitch)