--POWER BAR
local powering = false
local power = 0
local powerAlpha = 200
local powerBarRGB = tocolor(0, 255, 0, powerAlpha)
local sx, sy = dgsGetScreenSize()
local powerRatio = 8
local basketBallGameHUD = false

function toggleBasketBallGameHUDData(theKey, oldValue, newValue)
    if source == localPlayer and theKey == "bball:holding" then
        if newValue == true then
			if not basketBallGameHUD then
				basketBallGameHUD = true
				shotBall = false
				setTimer(function()
					addEventHandler("onClientRender", root, drawShotPowerBarBBall)
				end, 100, 1)
			end
		else
			poweringState = "up"
			power = 0
			if basketBallGameHUD then
				basketBallGameHUD = false
				removeEventHandler("onClientRender", root, drawShotPowerBarBBall)
				
				toggleAllControls(true)
			end
		end
    end
end
addEventHandler("onClientElementDataChange", root, toggleBasketBallGameHUDData)

function drawShotPowerBarBBall()
	toggleAllControls(false)
	
	local increment = 1 * powerRatio
	if poweringState == "up" then
		if power + increment > 332 then
			poweringState = "down"
		else
			power = power + increment
		end
	else
		if power - increment < 0 then
			poweringState = "up"
		else
			power = power - increment
		end
	end
	
	if power > 310 then
		powerBarRGB = tocolor(255, 0, 0, powerAlpha)
	elseif power > 270 then
		powerBarRGB = tocolor(255, 111, 33, powerAlpha)
	elseif power > 230 then
		powerBarRGB = tocolor(255, 161, 66, powerAlpha)
	elseif power > 190 then
		powerBarRGB = tocolor(255, 222, 122, powerAlpha)
	elseif power > 150 then
		powerBarRGB = tocolor(242, 255, 122, powerAlpha)
	else
		powerBarRGB = tocolor(0, 255, 0, powerAlpha	)
	end
	
	-- power bg
	dxDrawRectangle(20, 300, 30, 333, tocolor(40, 40, 40, 100), false)
	--power bar
	dxDrawRectangle(22, 633, 26, -power, powerBarRGB, false)
	-- white line
	dxDrawRectangle(20, 300, 30, 5, tocolor(255, 255, 255, 255), false)
	
	if getKeyState("mouse1") and not getPedOccupiedVehicle(localPlayer) and not isPedDead(localPlayer) then
		local power = math.floor(power * 3)
		if power == 990 then
			power = power + math.random(0, 9)
		end
		
		if not shotBall then
			shotBall = true
			triggerServerEvent("shootBasketBallServer", localPlayer, localPlayer, power/10)
		end
		
		power = 0
		poweringState = "down"
	elseif getPedOccupiedVehicle(localPlayer) or isPedDead(localPlayer) then
		-- end it here or something
	end
end
--POWER BAR