local emergencyBlips = {}

local blipTime = 5 -- Minutes

function createEmergencyBlip(blipSource, number, caller, service, message)
	local x, y, z = getElementPosition(blipSource)
	
	local blipID = #emergencyBlips+1
	emergencyBlips[blipID] = {}
	
	emergencyBlips[blipID].blip = createBlip(x, y, z, 62, 2, 255, 255, 255, 0, 16383)
	local players = {}
	for k, v in pairs(getElementsByType("player")) do
		if exports.factions:isInFactionType(v, 2) or exports.factions:isInFactionType(v, 4) then
			players[v] = v
		else
			setElementVisibleTo(emergencyBlips[blipID].blip, v, false)
		end
	end
	
	setElementData(emergencyBlips[blipID].blip, "eBlipID", blipID, true)
	
	local data = {
		message = message,
		caller = caller,
		number = number,
		service = service,
	}
	
	setElementData(emergencyBlips[blipID].blip, "eBlipData", data, true)
	
	emergencyBlips[blipID].timer = setTimer(function()
		if emergencyBlips[blipID].timer and isTimer(emergencyBlips[blipID].timer) then
			killTimer(emergencyBlips[blipID].timer)
		end
		
		if emergencyBlips[blipID].blip and isElement(emergencyBlips[blipID].blip) then
			destroyElement(emergencyBlips[blipID].blip)
		end
	end, (1000 * 60) * blipTime, 1)
end