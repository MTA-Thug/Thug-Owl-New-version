defaultCrosshairSize = 32 -- in pixels scaled to 1280x720, so 1280x720 res will show it at 32px.

crosshairColour = {255, 255, 255} -- the colour of the crosshair, by default this is white{255, 255, 255}

enableHitMarkers = true -- show a hitmarker effect when shooting an element(player, vehicle or ped)
hitMarkerColour = {255, 0, 0} -- the colour of the hitmarker effect, by default this is red{255, 0, 0}

shotCrosshairSpread = true -- spread the crosshair upon firing?
shotCrosshairFade = true -- fade the crosshair upon firing?

moveSpeedCrosshairSpread = true -- spread the crosshair if the player is moving?

crosshairStrafeRotation = true -- rotate the crosshair left/right if the player is strafing?

crouchingShrinksCrosshair = true -- going to crouch will shrink the crosshair to be more precise

-- don't touch these if you don't know what you're doing.
smoothingFactorMove = 0.3 -- the smoothing factor when moving, 1 = precise, 0 = very smooth - default is 0.3
smoothingFactorStrafe = 0.05 -- the smoothing factor when moving, 1 = precise, 0 = very smooth - default is 0.05
smoothingFactorDuck = 0.2 -- the smoothing factor when moving, 1 = precise, 0 = very smooth - default is 0.2

enableRecoil = true -- enable using recoil for firearms, set to false if otherwise
recoilRatio = 0.5 -- 1 = 100%, 0.5 = 50%, 0.25 = 25%