local createdGates = {}

function createGatesOnStart()
	local raceTrackElement = createElement("racetrack")
	local trackData = {
		main = true,
		drag = true,
		drift = true,
	}
	setElementData(raceTrackElement, "open", trackData, true)

	for k, v in pairs(raceTrackGates) do
		createdGates[k] = {}
		createdGates[k].obj = createObject(v.model, v.posX, v.posY, v.posZ, v.rotX, v.rotY, v.rotZ)
		createdGates[k].state = false
		setElementFrozen(createdGates[k].obj, true)
		setObjectBreakable(createdGates[k].obj, false)
		
		local x, y, z = getPositionFromElementOffset(createdGates[k].obj, 3, 0, 4)
		createdGates[k].col1 = createColSphere(x, y, z, 3)
		setElementData(createdGates[k].col1, "raceGateID", k)
		setElementData(createdGates[k].col1, "raceGateType", v.gateType)
		
		local x, y, z = getPositionFromElementOffset(createdGates[k].obj, -3, 0, 4)
		createdGates[k].col2 = createColSphere(x, y, z, 3)
		setElementData(createdGates[k].col2, "raceGateID", k)
		setElementData(createdGates[k].col2, "raceGateType", v.gateType)
	end
end
addEventHandler("onResourceStart", resourceRoot, createGatesOnStart)

function triggerRaceTrackGate(gateID, gateType)
	if not createdGates[gateID].state and not createdGates[gateID].timer then	
		local racetrack = getElementsByType("racetrack")[1]
		local racetrackGateStates = getElementData(racetrack, "open")
		
		if racetrackGateStates and racetrackGateStates[gateType] then
			local x, y, z = getElementPosition(createdGates[gateID].obj)
			local rx, ry, rz = getElementRotation(createdGates[gateID].obj)
			
			moveObject(createdGates[gateID].obj, raceTrackGates[gateID].openTime, x, y, z, raceTrackGates[gateID].openRotX, 0, 0)
			createdGates[gateID].state = true
			
			createdGates[gateID].timer = setTimer(function(gateID)
				moveObject(createdGates[gateID].obj, raceTrackGates[gateID].openTime, x, y, z, -raceTrackGates[gateID].openRotX, 0, 0)
				
				createdGates[gateID].timer = false
				
				setTimer(function(gateID)
					createdGates[gateID].state = false
				end, raceTrackGates[gateID].openTime, 1, gateID)
			end, raceTrackGates[gateID].openTime+3000, 1, gateID)
		end
	end
end

function checkRaceGate(theElement, matchingDimension)
	if getElementType(theElement) == "vehicle" and matchingDimension then --if the element that entered was player
		local gateID = getElementData(source, "raceGateID")
		local gateType = getElementData(source, "raceGateType")
		
		if gateID and gateType then
			local theDate = printTodaysDate()
			local driver = getVehicleOccupant(theElement, 0)
			
			if (exports["item-system"]:hasItem(theElement, raceTrackGates[gateID].itemID, theDate) or (driver and exports["item-system"]:hasItem(driver, raceTrackGates[gateID].itemID, theDate))) or (exports["item-system"]:hasItem(theElement, raceFactionBadgeItemID) or (driver and exports["item-system"]:hasItem(driver, raceFactionBadgeItemID))) then
				triggerRaceTrackGate(gateID, gateType)
			end
		end
	end
end
addEventHandler("onColShapeHit", resourceRoot, checkRaceGate)

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

function printTodaysDate()
    -- Get the current date and time
    local currentDate = os.date("*t")

    -- Define suffix for the day
    local daySuffix = "th"
    if currentDate.day == 1 or currentDate.day == 21 or currentDate.day == 31 then
        daySuffix = "st"
    elseif currentDate.day == 2 or currentDate.day == 22 then
        daySuffix = "nd"
    elseif currentDate.day == 3 or currentDate.day == 23 then
        daySuffix = "rd"
    end

    -- Format and print the date
    local formattedDate = string.format("%s %d%s %s %d",
        os.date("%A", os.time(currentDate)),
        currentDate.day, daySuffix,
        os.date("%B", os.time(currentDate)),
        currentDate.year
    )

    return formattedDate
end

function buyAMainTicket(thePlayer, thePed)
	if thePlayer then
		if exports["global"]:takeMoney(thePlayer, entranceTicketPrice) then
			exports["item-system"]:giveItem(thePlayer, raceTrackGates[4].itemID, printTodaysDate())
			
			triggerEvent('sendAme', thePlayer, "buys a Hill Top Raceway ticket.")
			outputChatBox(getElementData(thePed, "name").." says: Here's your ticket!", thePlayer, 255, 255, 255)
			
			if getPedOccupiedVehicle(thePlayer) then
				local theVehicle = getPedOccupiedVehicle(thePlayer)
				local occupants = getVehicleOccupants(theVehicle)
				if occupants then
					for k, v in pairs(occupants) do
						if v and isElement(v) then
							if not exports["item-system"]:hasItem(v, raceTrackGates[4].itemID, printTodaysDate()) then
								return
							end
						end
					end
					
					triggerRaceTrackGate(4, "main")
				end
			end
			
			exports.bank:giveBankMoney(exports.factions:getFactionFromID(raceFactionID), entranceTicketPrice)
			exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -raceFactionID, entranceTicketPrice, 2, "Entrance Ticket")
		else
			outputChatBox("You don't have enough money for a ticket!", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("buyAMainTicketEvent", true)
addEventHandler("buyAMainTicketEvent", root, buyAMainTicket)

function buyADragTicket(thePlayer, thePed)
	if thePlayer then
		if exports["global"]:takeMoney(thePlayer, dragTicketPrice) then
			exports["item-system"]:giveItem(thePlayer, raceTrackGates[1].itemID, printTodaysDate())
			
			triggerEvent('sendAme', thePlayer, "buys a HSRW Drag Racing ticket.")
			outputChatBox(getElementData(thePed, "name").." says: Here's your ticket!", thePlayer, 255, 255, 255)
			
			if getPedOccupiedVehicle(thePlayer) then
				triggerRaceTrackGate(1, "drag")
			end
			
			exports.bank:giveBankMoney(exports.factions:getFactionFromID(raceFactionID), dragTicketPrice)
			exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -raceFactionID, dragTicketPrice, 2, "Drag Ticket")
		else
			outputChatBox("You don't have enough money for a ticket!", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("buyADragTicketEvent", true)
addEventHandler("buyADragTicketEvent", root, buyADragTicket)

function buyADriftTicket(thePlayer, thePed)
	if thePlayer then
		if exports["global"]:takeMoney(thePlayer, driftTicketPrice) then
			exports["item-system"]:giveItem(thePlayer, raceTrackGates[3].itemID, printTodaysDate())
			
			triggerEvent('sendAme', thePlayer, "buys a HSRW Drift Racing ticket.")
			outputChatBox(getElementData(thePed, "name").." says: Here's your ticket!", thePlayer, 255, 255, 255)
			
			if getPedOccupiedVehicle(thePlayer) then
				triggerRaceTrackGate(3, "drift")
			end
			
			exports.bank:giveBankMoney(exports.factions:getFactionFromID(raceFactionID), driftTicketPrice)
			exports.bank:addBankTransactionLog(getElementData(thePlayer, "dbid"), -raceFactionID, driftTicketPrice, 2, "Drift Ticket")
		else
			outputChatBox("You don't have enough money for a ticket!", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("buyADriftTicketEvent", true)
addEventHandler("buyADriftTicketEvent", root, buyADriftTicket)

function setRacetrackGateState(thePlayer, gateType, state)
	local racetrack = getElementsByType("racetrack")[1]
	local racetrackGateStates = getElementData(racetrack, "open")
	
	local facMembers = exports["factions"]:getPlayersInFaction(raceFactionID)
	
	if facMembers then
		outputChatBox("[HILL TOP RACEWAY] "..exports["global"]:getPlayerName(thePlayer).." changed the "..gateType.." state to '"..(state and "open" or "closed").."'.", facMembers, 255, 0, 0)
	end
	
	racetrackGateStates[""..gateType..""] = state
	
	setElementData(racetrack, "open", racetrackGateStates, true)
end
addEvent("setRacetrackGateStateEvent", true)
addEventHandler("setRacetrackGateStateEvent", root, setRacetrackGateState)