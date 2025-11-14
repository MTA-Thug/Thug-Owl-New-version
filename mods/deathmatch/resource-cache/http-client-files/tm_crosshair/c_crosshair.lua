local sx, sy = guiGetScreenSize()
local scaleRatio = 1280/sx

function isPedAiming (thePedToCheck)
	if isElement(thePedToCheck) then
		if getElementType(thePedToCheck) == "player" or getElementType(thePedToCheck) == "ped" then
			if getPedTask(thePedToCheck, "secondary", 0) == "TASK_SIMPLE_USE_GUN" or isPedDoingGangDriveby(thePedToCheck) then
				return true
			end
		end
	end
	return false
end

local targetX, targetY, targetZ = 0, 0, 0
local screenX, screenY = 0, 0
--[[local smoothingFactorMove = 0.3
local smoothingFactorStrafe = 0.05
local smoothingFactorDuck = 0.2]]
local smoothingFactorAlpha = 0.1 -- Adjust this value for alpha fading speed
local currentRotation = 0
local currentCrosshairSize = defaultCrosshairSize
local currentAlpha = 0 -- Initial alpha value when deactivated

local lastShot = false
local lastShotElement = false

function drawCustomCrosshair()
	local currentWeapon = getPedWeapon(localPlayer)
	
	if isPlayerHudComponentVisible("crosshair") then --check if the component is visible
		setPlayerHudComponentVisible("crosshair", false)
	end
	
	if currentWeapon == 34 or currentWeapon == 43 or currentWeapon == 36 then -- we got a sniper, turn crosshair back on and call it a day...
		setPlayerHudComponentVisible("crosshair", true)
		return
	end
	
    local isAiming = isPedAiming(localPlayer)
	
	-- Determine if the player is ducking
    local isDucking = crouchingShrinksCrosshair and isPedDucked(localPlayer)

    -- Smoothly interpolate the alpha value
    currentAlpha = currentAlpha + ((isAiming and 255 or 0) - currentAlpha) * smoothingFactorAlpha

    if not isAiming and currentAlpha == 0 then
        -- If not aiming and alpha is already 0, no need to continue
        return
    end

    local newTargetX, newTargetY, newTargetZ = getPedTargetEnd(localPlayer)

    -- Smoothly interpolate the target position
    targetX = targetX + (newTargetX - targetX) * (isDucking and smoothingFactorMove*2 or smoothingFactorMove)
    targetY = targetY + (newTargetY - targetY) * (isDucking and smoothingFactorMove*2 or smoothingFactorMove)
    targetZ = targetZ + (newTargetZ - targetZ) * (isDucking and smoothingFactorMove*2 or smoothingFactorMove)

    -- Convert the smoothed 3D world position to 2D screen position
    screenX, screenY = getScreenFromWorldPosition(targetX, targetY, targetZ)

    -- Check if the target is on screen
    if screenX and screenY then
		if crosshairStrafeRotation then
			-- Calculate rotation based on movement keys
			local targetRotation = 0
			if getKeyState("a") then
				targetRotation = -15 -- Adjust the target rotation angle as needed
			elseif getKeyState("d") then
				targetRotation = 15 -- Adjust the target rotation angle as needed
			end

			-- Smoothly interpolate the rotation
			currentRotation = currentRotation + (targetRotation - currentRotation) * smoothingFactorStrafe
		end

        -- Calculate the target crosshair size based on ducking state
        local targetCrosshairSize = isDucking and (24) or (defaultCrosshairSize)
		
		if shotCrosshairSpread then
			if lastShot then
				local timeElapsed = getTickCount()-lastShot
				
				local amount = timeElapsed/1000
				
				local enlargenAmount = 1 - amount
				
				targetCrosshairSize = targetCrosshairSize + enlargenAmount*30
				
				if timeElapsed > 1000 then
					lastShot = false
				end
			end
		end
		
		if moveSpeedCrosshairSpread then
			local speed = getPlayerMetresPerSecond()
			if speed > 0 and isAiming then
				targetCrosshairSize = targetCrosshairSize + speed*15
				
				currentAlpha = 75
			end
		end

        -- Smoothly interpolate the crosshair size
        currentCrosshairSize = currentCrosshairSize + (targetCrosshairSize - currentCrosshairSize) * (isDucking and smoothingFactorDuck or smoothingFactorMove)

        -- Draw the custom crosshair at the smoothed screen position with rotation, size, and alpha
        dxDrawImage(screenX - currentCrosshairSize * scaleRatio / 2, screenY - currentCrosshairSize * scaleRatio / 2, currentCrosshairSize * scaleRatio, currentCrosshairSize * scaleRatio, "images/crosshair.png", currentRotation, 0, 0, tocolor(crosshairColour[1], crosshairColour[2], crosshairColour[3], currentAlpha))
		
		if enableHitMarkers then
			if lastShotElement then
				local timeElapsed = getTickCount()-lastShotElement[1]
				
				local amount = timeElapsed/500
				
				local enlargenAmount = 1 - amount
				
				if enlargenAmount < 0 then enlargenAmount = 0 end
				
				dxDrawImage(screenX - currentCrosshairSize * scaleRatio / 2, screenY - currentCrosshairSize * scaleRatio / 2, currentCrosshairSize * scaleRatio, currentCrosshairSize * scaleRatio, "images/hitmarker.png", currentRotation+45, 0, 0, tocolor(hitMarkerColour[1], hitMarkerColour[2], hitMarkerColour[3], currentAlpha*enlargenAmount))
				
				if timeElapsed > 500 then
					lastShotElement = false
				end
			end
		end
    end
end
addEventHandler("onClientRender", root, drawCustomCrosshair)

function getPlayerMetresPerSecond()
	local speedx, speedy, speedz = getElementVelocity(localPlayer)
	local actualspeed = (speedx^2 + speedy^2 + speedz^2)^(0.5)
	local mps = actualspeed * 50
	
	if mps > 5 then
        mps = 5
    end
	
	return mps
end

function checkPlayerShot(weapon, ammo, ammoClip, hitX, hitY, hitZ, hitElement)
	if source == localPlayer then
		if shotCrosshairSpread then
			lastShot = getTickCount()
		end
		
		if shotCrosshairFade then
			currentAlpha = currentAlpha - 125
		end
		
		if enableHitMarkers then
			if hitElement and isElement(hitElement) then
				if getElementType(hitElement) == "vehicle" or getElementType(hitElement) == "ped" or getElementType(hitElement) == "player" then
					lastShotElement = {getTickCount(), hitElement}
				end
			end
		end
	end
end
addEventHandler("onClientPlayerWeaponFire", root, checkPlayerShot)

if enableRecoil then
	recoilWeapons = {
		[22] = 15,
		[23] = 5,
		[24] = 25,
		[25] = 40,
		[26] = 50,
		[27] = 30,
		[28] = 25,
		[29] = 15,
		[32] = 25,
		[30] = 35,
		[31] = 25,
	}

	function weaponRecoilFunction(weapon, ammo, clipammo, x, y, z)
		if source == localPlayer then
			local weaponID = weapon
			
			if recoilWeapons[weaponID] then
				local recoilFactor = recoilWeapons[weaponID]*recoilRatio
							
				if recoilFactor then
					local screenX, screenY = guiGetScreenSize()
					local midX, midY = screenX/2, screenY/2
					
					local moveState = getPedMoveState(localPlayer)
					if isPedDucked(localPlayer) and moveState and moveState == "crouch" then -- if crouched
						recoilFactor = recoilFactor / 2
					elseif moveState and moveState ~= "stand" then -- if moving
						recoilFactor = recoilFactor * 1.3
					elseif isPedDoingGangDriveby(localPlayer) then -- if driveby
						recoilFactor = recoilFactor * 1.6
					end
					
					local whichDirection = math.random(1, 2)
					if whichDirection == 1 then
						midX = midX + math.random(1, recoilFactor)
					else
						midX = midX - math.random(1, recoilFactor)
					end
					
					local x, y, z = getWorldFromScreenPosition(midX-3.5, midY-recoilFactor, 100)
					
					setCameraTarget(x, y, z)
				end
			end
		end
	end
	addEventHandler("onClientPlayerWeaponFire", root, weaponRecoilFunction)
end