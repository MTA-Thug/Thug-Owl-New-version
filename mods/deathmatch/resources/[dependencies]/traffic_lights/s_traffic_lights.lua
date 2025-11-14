setTrafficLightsLocked(true)

local currentState = 1 -- not the same as the gta state
local endOfSequence = 8
setTrafficLightState(currentState)

trafficLightSequence = {
	-- north/south
	[1] = {lightState = 1, timer=2500}, -- yellow
	[2] = {lightState = 0, timer=20000}, -- green
	[3] = {lightState = 1, timer=5000}, -- yellow
	[4] = {lightState = 2, timer=10000}, -- all red
	
	-- east/west
	[5] = {lightState = 4, timer=2500}, -- yellow
	[6] = {lightState = 3, timer=20000}, -- green
	[7] = {lightState = 4, timer=5000}, -- yellow
	[8] = {lightState = 2, timer=10000}, -- all red
}

function processTrafficLights()
	local currentSequence = trafficLightSequence[currentState]
	
	setTrafficLightState(currentSequence.lightState)
	
	setTimer(function()
		currentState = currentState + 1
		
		if currentState > endOfSequence then
			currentState = 1
		end
		
		processTrafficLights()
	end, currentSequence.timer, 1)
end

processTrafficLights()