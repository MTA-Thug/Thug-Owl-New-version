local timer = {}
local moved = {}

function math.round(num, decimals)
    decimals = math.pow(10, decimals or 0)
    num = num * decimals
    if num >= 0 then num = math.floor(num + 0.5) else num = math.ceil(num - 0.5) end
    return num / decimals
end

function rampControlMove(ramp, newHeight)
	if ramp then
		local lx, ly, lz = getElementPosition (ramp)
		local lowHeight = getElementData(ramp, "lowHeight")
		local maxHeight = getElementData(ramp, "maxHeight")
		
		local heightDifference = (maxHeight-lowHeight) / 100
		local heightMove = heightDifference * newHeight
		
		local currentHeight = lz - lowHeight
		
		if math.round(heightMove, 3) == math.round(currentHeight, 3) then return end
		
		local moveRamp = moveObject(ramp, 4000, lx, ly, lowHeight + heightMove)
		
		for k, v in pairs(getElementsWithinRange(lx, ly, lz, 15, "player", getElementInterior(ramp), getElementDimension(ramp))) do
			triggerClientEvent(v, "playRampSoundEvent", ramp, ramp)
		end
		
		if not moved[ramp] then
			triggerEvent('sendAme', source, rampUseAmeText)
				
			moved[ramp] = true
		else
			if timer[ramp] and isTimer(timer[ramp]) then
				killTimer(timer[ramp])
			end
			timer[ramp] = setTimer(function()
				moved[ramp] = false
			end, 10*1000, 1)
		end
	end
end
addEvent("rampControlS", true)
addEventHandler("rampControlS", root, rampControlMove)

function saveRamp(rampID, newHeight)
	if rampID and newHeight and tonumber(rampID) then
		local maxHeight = getElementData(rampObjects[tonumber(rampID)]["ramp"], "maxHeight")
		local lowHeight = getElementData(rampObjects[tonumber(rampID)]["ramp"], "lowHeight")
		local heightDifference = (maxHeight-lowHeight) / 100
		
		local update = mysql:query_free("UPDATE ramps SET state='"..newHeight.."' WHERE id = ".. tonumber(rampID))
	end
end
addEvent("saveRamp", true)
addEventHandler("saveRamp", root, saveRamp)