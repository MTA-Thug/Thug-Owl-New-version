-- main function that will trigger
function checkOurBodilyStats()
	if not getElementData(localPlayer, "loggedin") == 1 then return end -- not logged into character so don't worry
	local healthStats = getElementData(localPlayer, "character:health")
	if not healthStats then return end
	
	local stamina = processStamina(healthStats.stamina or 0)
	healthStats.stamina = stamina
	
	local hunger, thirst = processHungerThirst(healthStats.hunger or 100, healthStats.thirst or 100)
	healthStats.hunger = hunger
	healthStats.thirst = thirst
	
	setElementData(localPlayer, "character:health", healthStats, true)
	
	if stamina == 0 then -- got no stamina at all
		toggleControl("sprint", false)
		toggleControl("jump", false)
	else
		toggleControl("sprint", true)
		toggleControl("jump", true)
	end
	
	if hunger == 0 or thirst == 0 then
		local damagePlayer = math.random(1, 10)
		if damagePlayer <= 5 then
			local health = getElementHealth(localPlayer)
			setElementHealth(localPlayer, health-(math.random(1, 10)/20))
			
			damagePlayerEffect()
		end
	end
end
setTimer(checkOurBodilyStats, 2000, 0)

-- all the functions to do the health stuff
local moveStates = {
	["walk"] = {maxIncrement= -2.5, hungerThirstMin = 1, hungerThirstMax = 2},
	["powerwalk"] = {maxIncrement=0.3, hungerThirstMin = 2, hungerThirstMax = 4},
	["jog"] = {maxIncrement=0.3, hungerThirstMin = 4, hungerThirstMax = 6},
	["sprint"] = {maxIncrement=0.6, stamina = 2, hungerThirstMin = 7, hungerThirstMax = 9},
	["jump"] = {maxIncrement=1, stamina = 5, hungerThirstMin = 6, hungerThirstMax = 8},
	["stand"] = {maxIncrement= -5, hungerThirstMin = 1, hungerThirstMax = 2},
	["crouch"] = {maxIncrement= -2.5, hungerThirstMin = 1, hungerThirstMax = 2},
}

function processStamina(currentStamina)
	local currentStamina = currentStamina
	
	local currentMoveState = getPedMoveState(localPlayer)
	if moveStates[currentMoveState] then
		local moveState = moveStates[currentMoveState]
		local moveIncrement = moveState.maxIncrement
		if moveIncrement > 0 then -- we are decreasing, not adding
			local currentWeight = exports["item-system"]:getCarriedWeight(localPlayer)
			moveIncrement = moveIncrement + (limitNumber(currentWeight/10)) -- make sure it doesn't go over 0, or over 100 for whatever reason(it shouldnt)
		end
		
		currentStamina = currentStamina - moveIncrement
	end
	
	local finalStamina = limitNumber(currentStamina)
	
	return finalStamina
end

function processHungerThirst(hunger, thirst)
	--print("Do hunger thirst")
	
	local currentMoveState = getPedMoveState(localPlayer)
	if moveStates[currentMoveState] and moveStates[currentMoveState].hungerThirstMin then	
		hunger = hunger - tonumber("0.00"..math.random(moveStates[currentMoveState].hungerThirstMin, moveStates[currentMoveState].hungerThirstMax))
		
		thirst = thirst - tonumber("0.00"..math.random(moveStates[currentMoveState].hungerThirstMin, moveStates[currentMoveState].hungerThirstMax))
	end
	
	return limitNumber(hunger), limitNumber(thirst)
end

-- random functions
function limitNumber(number)
    if number > 100 then
        return 100
	elseif number < 0 then
		return 0
    else
        return number
    end
end

function fadeCameraDelayed()
	fadeCamera(true, 0.5)
end

function damagePlayerEffect()
	fadeCamera(false, 1.0, 255, 0, 0)
    setTimer(fadeCameraDelayed, 500, 1)
end