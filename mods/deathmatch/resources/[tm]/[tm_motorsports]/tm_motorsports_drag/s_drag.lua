local raceStartSeconds = 5
local resetRaceTime = 30
local dragRaceDistance = 200 -- 200 is 1/8th mile, 400 is 1/4th mile

local commentatorLocation = {-1041.1999511719, -927.40002441406, 133.80000305176}
local chatOutputPrefix = "[PA] Commentator"

dragLightsElement = createElement("draglights")

dragLight = {
	objects = {},
	left = {},
	right = {},
	cols = {},
	
	racestate = 0,
	-- 0 nothing
	-- 1 starting
	-- 2 racing
	startTimer = false,
	resetTimer = false,
	lightTimer = false,
	
	finishCol = false,
	sixtyFootCol = false,
}

dragTickets = {}

--[[
	drag light "state"
	
	0 - no lights
	1 - pre stage
	2 - stage
	3 - start 1
	4 - start 2
	5 - start 3
	6 - go 
	7 - red
]]

function outputCommentator(message)
	local players = getElementsWithinRange(commentatorLocation[1], commentatorLocation[2], commentatorLocation[3], 300, "player")
	if players then
		--for k, v in pairs(players) do
			outputChatBox(chatOutputPrefix..": "..message.."!", players, 255, 255, 255)
		--end
	end
end

function createDragLight()
	local x, y, z = -1053.5999755859, -943.09997558594, 128.24
	local rotation = 180
	
	dragLight.objects.tree = createObject(1337, x, y, z, 0, 0, rotation)
	setElementData(dragLight.objects.tree, "objectID", 50038, true)
	local cx, cy, cz = getPositionFromElementOffset(dragLight.objects.tree, 0, dragRaceDistance, 0)
	dragLight.finishCol = createColSphere(cx, cy, cz, 7.5)
	addEventHandler("onColShapeHit", dragLight.finishCol, function(hitElement)
		if dragLight.racestate ~= 2 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			--[[if dragLight.left.vehicle and dragLight.right.vehicle then -- 2 vehicles racing, need to figure out winner
			
			else]]
				if (dragLight.left.vehicle and dragLight.left.vehicle == hitElement) or (dragLight.right.vehicle and dragLight.right.vehicle == hitElement) then
					local leftVehicle = dragLight.left.vehicle and dragLight.left.vehicle == hitElement
					
					if leftVehicle then
						local startTime = dragLight.left.startTime
						local currentTick = getTickCount()
						local timeOutput = millisecondsToSecondsString(currentTick-startTime)
						local speedString = speedToMphString(getElementSpeed(dragLight.left.vehicle, "mph"))
						
						outputRaceTicket(dragLight.left.vehicle, "Left", timeOutput, dragLight.left.reactionTime, dragLight.left.sixtyFootTime, speedString)
						
						outputCommentator("Left lane passes at "..speedString..", with an elapsed time of "..timeOutput.."")
					else
						local startTime = dragLight.right.startTime
						local currentTick = getTickCount()
						local timeOutput = millisecondsToSecondsString(currentTick-startTime)
						local speedString = speedToMphString(getElementSpeed(dragLight.right.vehicle, "mph"))
						
						outputRaceTicket(dragLight.right.vehicle, "Right", timeOutput, dragLight.right.reactionTime, dragLight.right.sixtyFootTime, speedString)
						
						outputCommentator("Right lane passes at "..speedString..", with an elapsed time of "..timeOutput.."")
					end
					
					resetDragRace()
				end
			--end
		end
	end, false)
	
	local cx, cy, cz = getPositionFromElementOffset(dragLight.objects.tree, 0, 18, 0)
	dragLight.sixtyFootCol = createColSphere(cx, cy, cz, 7.5)
	addEventHandler("onColShapeHit", dragLight.sixtyFootCol, function(hitElement)
		if (dragLight.left.vehicle and dragLight.left.vehicle == hitElement) or (dragLight.right.vehicle and dragLight.right.vehicle == hitElement) then
			local leftVehicle = dragLight.left.vehicle and dragLight.left.vehicle == hitElement
			
			if leftVehicle then
				local startTime = dragLight.left.startTime
				local currentTick = getTickCount()
				local timeOutput = millisecondsToSecondsString(currentTick-startTime)
				
				dragLight.left.sixtyFootTime = timeOutput
			else
				local startTime = dragLight.right.startTime
				local currentTick = getTickCount()
				local timeOutput = millisecondsToSecondsString(currentTick-startTime)
				
				dragLight.right.sixtyFootTime = timeOutput
			end
		end
	end, false)
	
	dragLight.objects.left = createObject(1338, x, y, z, 0, 0, rotation)
	setElementData(dragLight.objects.left, "objectID", 50036, true)
	local cx, cy, cz = getPositionFromElementOffset(dragLight.objects.left, -3.65, -3, 0)
	dragLight.cols.leftstage = createColSphere(cx, cy, cz, 2.5)
	addEventHandler("onColShapeHit", dragLight.cols.leftstage, function(hitElement)
		if dragLight.racestate ~= 0 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			if dragLight.left.state == 1 then
				updateDragLight(2, false)
			end
		end
	end, false)
	addEventHandler("onColShapeLeave", dragLight.cols.leftstage, function(hitElement)
		if hitElement and getElementType(hitElement) == "vehicle" then
			if dragLight.racestate == 0 then
				if dragLight.left.state == 2 then
					updateDragLight(1, false)
				end
			elseif dragLight.racestate == 2 then
				-- reaction time
				if dragLight.left.startTime then
					local currentTick = getTickCount()
					local timeOutput = millisecondsToSecondsString(currentTick - dragLight.left.startTime)
					
					dragLight.left.reactionTime = timeOutput
				else
					outputCommentator("Left vehicle jumped the line")
					
					updateDragLight(7, false)
				end
			end
		end
	end, false)
	
	local cx, cy, cz = getPositionFromElementOffset(dragLight.objects.left, -3.65, -7, 0)
	dragLight.cols.leftprestage = createColSphere(cx, cy, cz, 2.5)
	addEventHandler("onColShapeHit", dragLight.cols.leftprestage, function(hitElement)
		if dragLight.racestate ~= 0 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			updateDragLight(1, false)
			
			dragLight.left.vehicle = hitElement
		end
	end, false)
	addEventHandler("onColShapeLeave", dragLight.cols.leftprestage, function(hitElement)
		if dragLight.racestate ~= 0 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			updateDragLight(0, false)
			
			dragLight.left.vehicle = false
		end
	end, false)
	
	dragLight.objects.right = createObject(1339, x, y, z, 0, 0, rotation)
	setElementData(dragLight.objects.right, "objectID", 50037, true)
	local cx, cy, cz = getPositionFromElementOffset(dragLight.objects.left, 3.65, -3, 0)
	dragLight.cols.rightstage = createColSphere(cx, cy, cz, 2.5)
	addEventHandler("onColShapeHit", dragLight.cols.rightstage, function(hitElement)
		if dragLight.racestate ~= 0 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			if dragLight.right.state == 1 then
				updateDragLight(false, 2)
			end
		end
	end, false)
	addEventHandler("onColShapeLeave", dragLight.cols.rightstage, function(hitElement)
		if hitElement and getElementType(hitElement) == "vehicle" then
			if dragLight.racestate == 0 then
				if dragLight.right.state == 2 then
					updateDragLight(false, 1)
				end
			elseif dragLight.racestate == 2 then
				-- reaction time
				if dragLight.right.startTime then
					local currentTick = getTickCount()
					local timeOutput = millisecondsToSecondsString(currentTick - dragLight.right.startTime)
					
					dragLight.right.reactionTime = timeOutput
				else
					outputCommentator("Right vehicle jumped the line")
					updateDragLight(false, 7)
				end
			end
		end
	end, false)
	
	local cx, cy, cz = getPositionFromElementOffset(dragLight.objects.left, 3.65, -7, 0)
	dragLight.cols.rightprestage = createColSphere(cx, cy, cz, 2.5)
	addEventHandler("onColShapeHit", dragLight.cols.rightprestage, function(hitElement)
		if dragLight.racestate ~= 0 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			updateDragLight(false, 1)
			
			dragLight.right.vehicle = hitElement
		end
	end, false)
	addEventHandler("onColShapeLeave", dragLight.cols.rightprestage, function(hitElement)
		if dragLight.racestate ~= 0 then return end
		
		if hitElement and getElementType(hitElement) == "vehicle" then
			updateDragLight(false, 0)
			
			dragLight.right.vehicle = false
		end
	end, false)
	
	-- state is 0, this is no lights
	dragLight.left.state = 0
	dragLight.right.state = 0
	
	updateDragLight()
end
setTimer(createDragLight, 1000, 1) -- instead of onresourcestart, need to delay so we get the client event

function updateDragLight(left, right)
	if left then dragLight.left.state = left end
	if right then dragLight.right.state = right end
	
	local raceState = dragLight.racestate
	local leftState = dragLight.left.state
	local rightState = dragLight.right.state
	
	if raceState == 0 then -- no race atm
		if rightState == 2 or leftState == 2 then
			outputCommentator("Race starting in "..raceStartSeconds.." seconds")
			
			dragLight.startTimer = setTimer(function()
				--outputCommentator("GET SET M8")
				
				dragLight.racestate = 1
				
				updateDragLight()
			end, 1000 * raceStartSeconds, 1)
		elseif rightState == 1 or leftState == 1 or (leftState == 0 and rightState == 0) then
			if dragLight.startTimer and isTimer(dragLight.startTimer) then 
				outputCommentator("Current race cancelled")
				
				resetDragRace()
			end
		end
	elseif raceState == 1 then -- race is starting		
		if not dragLight.lightTimer then
			dragLight.lightTimer = setTimer(function()
				if dragLight.left.state > 0 and dragLight.left.state ~= 7 then
					dragLight.left.state = dragLight.left.state + 1
				end
				if dragLight.right.state > 0 and dragLight.right.state ~= 7 then
					dragLight.right.state = dragLight.right.state + 1
				end
				
				if dragLight.left.vehicle and (not isElementWithinColShape(dragLight.left.vehicle, dragLight.cols.leftstage) or not isElementWithinColShape(dragLight.left.vehicle, dragLight.cols.leftprestage)) then
					outputCommentator("Left vehicle jumped the line")
					
					if not dragLight.right.vehicle then
						resetDragRace()
					end
					
					dragLight.left.state = 7
				end
				
				if dragLight.right.vehicle and (not isElementWithinColShape(dragLight.right.vehicle, dragLight.cols.rightstage) or not isElementWithinColShape(dragLight.right.vehicle, dragLight.cols.rightprestage)) then
					outputCommentator("Right vehicle jumped the line")
					
					if not dragLight.left.vehicle then
						resetDragRace()
					end
					
					dragLight.right.state = 7
				end
				
				if dragLight.right.state == 6 or dragLight.left.state == 6 then
					--outputCommentator("Go Go Go")
					
					dragLight.racestate = 2
					
					dragLight.left.startTime = getTickCount()
					dragLight.right.startTime = getTickCount()
					
					dragLight.resetTimer = setTimer(function()
						outputCommentator(string.format("Resetting race state due to%s DNF", dragLight.left.vehicle and dragLight.right.vehicle and " double" or ""))
						
						resetDragRace()
					end, 1000 * resetRaceTime, 1)
				end
				
				updateDragLight()
			end, 1000 * 1, 4)
		end

		-- make jump detection man
	end
	
	triggerClientEvent("sendPlayersDragLights", dragLightsElement, dragLight)
end

function resetDragRace()
	if dragLight.startTimer and isTimer(dragLight.startTimer) then killTimer(dragLight.startTimer) end
	if dragLight.resetTimer and isTimer(dragLight.resetTimer) then killTimer(dragLight.resetTimer) end
	if dragLight.lightTimer and isTimer(dragLight.lightTimer) then killTimer(dragLight.lightTimer) end
	dragLight.startTimer = false
	dragLight.resetTimer = false
	dragLight.lightTimer = false
	dragLight.racestate = 0
	dragLight.left.state = 0
	dragLight.left.startTime = false
	dragLight.left.vehicle = false
	dragLight.right.state = 0
	dragLight.right.startTime = false
	dragLight.right.vehicle = false
	
	updateDragLight()
end

function outputRaceTicket(theVehicle, side, theTime, reactionTime, sixtyFootTime, lineSpeed)
	dragTickets[theVehicle] = {}
	dragTickets[theVehicle].lane = side
	dragTickets[theVehicle].raceTime = theTime
	dragTickets[theVehicle].reactionTime = reactionTime
	dragTickets[theVehicle].sixtyFootTime = sixtyFootTime
	dragTickets[theVehicle].lineSpeed = lineSpeed
	dragTickets[theVehicle].vehicleName = exports["global"]:getVehicleName(theVehicle)
	dragTickets[theVehicle].theDate = os.date("%d/%m/%Y")
	dragTickets[theVehicle].theTime = os.date("%H:%M")
	
	--iprint(dragTickets[theVehicle])
	
	triggerClientEvent("sendDragTimesData", dragLightsElement, dragTickets[theVehicle], side)
end