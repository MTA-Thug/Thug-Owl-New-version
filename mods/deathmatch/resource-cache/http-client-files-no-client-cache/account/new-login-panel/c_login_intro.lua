local defaultFarClip = 800

loginMusic = false

local defaultIntro = "venicemarina"

local cameraTimer = false
local introLoaded = false
local currentCameraPos = false
blur = false

local cameraPositions = {
	["venicemarina"] = {
		[1] = {
			725.5, -1773, 250,
			725.5, -1773, 100,
			725.5, -1740, 15,
			725.5, -1735, 10,
			10
		},
		
		[2] = {
			725.5, -1740, 15,
			725.5, -1735, 10,
			725.5, -1680, 5,
			725.5, -1675, 5,
			8,
			"OutQuad"
		},
		
		[3] = {
			725.5, -1680, 5,
			725.5, -1675, 5,
			725.5, -1605, 5,
			725.5, -1565, 5,
			25,
			"InQuad"
		},
	}
}

local introPeds = {
	["venicemarina"] = {
		-- mech walking
		{50, 717.49713, -1595.88171, 14.38620, 0, 0, 90, 
			anim={
				animblock="ped",
				animname="WALK_gang1",
			}
		},
		
		-- woman walking
		{12, 742.77899, -1636.78577, 6.93711, 0, 0, 180, 
			anim={
				animblock="ped",
				animname="woman_walkshop",
			}
		},
		
		-- woman walking
		{40, 744.22644, -1637.09644, 6.87384, 0, 0, 180, 
			anim={
				animblock="ped",
				animname="woman_walksexy",
			}
		},
		
		-- man walking
		{188, 743.39453, -1627.36963, 9.14831, 0, 0, 180, 
			anim={
				animblock="ped",
				animname="walk_civi",
			}
		},
		
		-- man walking 2
		{217, 746.33667, -1675.51184, 4.13509, 0, 0, 0, 
			anim={
				animblock="ped",
				animname="walk_civi",
			}
		},
		
		-- man walking marina step
		{227, 710.2431640625, -1483.9345703125, 4.1640625, 0, 0, 270, 
			anim={
				animblock="ped",
				animname="walk_civi",
			}
		},
		
		-- man walking marina dock
		{228, 696.0263671875, -1510.3212890625, 1.9609375, 0, 0, 0, 
			anim={
				animblock="ped",
				animname="walk_civi",
			}
		},
		
		-- pd running marina dock
		{280, 741.1689453125, -1503.6484375, 1.9609375, 0, 0, 180, 
			anim={
				animblock="ped",
				animname="sprint_civi",
			}
		},
		
		-- wanker
		{154, 709.08923, -1608.09619, 9.12500, 0, 0, -90, 
			anim={
				animblock="cop_ambient",
				animname="coplook_loop",
			}
		},
		
		-- wanker 2
		{192, 743.23590, -1666.62000, 4.17984, 0, 0, 90, 
			anim={
				animblock="cop_ambient",
				animname="coplook_loop",
			}
		},
		
		-- stairs 1
		{21, 707.94946, -1600.02148, 12.81745, 0, 0, 180, 
			anim={
				animblock="ped",
				animname="WALK_gang1",
			}
		},
		
		-- stairs 2
		{22, 706.81836, -1600.41296, 12.53666, 0, 0, 180, 
			anim={
				animblock="ped",
				animname="WALK_gang2",
			}
		},
		
		-- tropic 1
		{223, 718.7119140625, -1647.4267578125, 3.9293904304504, 0, 0, 0, 
			anim={
				animblock="Attractors",
				animname="Stepsit_loop",
			}
		},
		
		-- tropic 2
		{215, 719.2, -1647.4267578125, 3.9293904304504, 0, 0, 0, 
			anim={
				animblock="Attractors",
				animname="Stepsit_loop",
			}
		},
		
		-- robber 1
		{297, 714.7744140625, -1756.080078125, 14.471286773682, 0, 0, 250, 
			anim={
				animblock="SHOP",
				animname="ROB_Loop_Threat",
			},
			
			weapon=37,
		},
		-- robber 2
		{299, 716.8232421875, -1752.7802734375, 14.464336395264, 0, 0, 250, 
			anim={
				animblock="rifle",
				animname="rifle_crouchload",
			},
			
			weapon=40,
		},
		
		-- pd 1
		{280, 732.447265625, -1763.83203125, 14.15812587738, 0, 0, 60, 
			anim={
				animblock="rifle",
				animname="rifle_crouchload",
			},
			
			weapon=32,
		},
		
		-- pd 2
		{266, 735.654296875, -1761.595703125, 13.963361740112, 0, 0, 0, 
			anim={
				animblock="rifle",
				animname="rifle_fire",
			},
			
			weapon=32,
		},
		
		-- pd 3
		{267, 735.4609375, -1753.9140625, 14.28821182251, 0, 0, 30, 
			anim={
				animblock="rifle",
				animname="rifle_fire",
			},
			
			weapon=32,
		},
		
		-- swat 1
		{285, 749.0615234375, -1766.0556640625, 12.839089393616, 0, 0, 62, 
			anim={
				animblock="ped",
				animname="run_armed",
			},
			
			weapon=32,
		},
		
		-- swat 2
		{285, 756.779296875, -1761.5234375, 12.837827682495, 0, 0, 70, 
			anim={
				animblock="ped",
				animname="run_armed",
			},
			
			weapon=32,
		},
	},
}

local introVehicles = {
	["venicemarina"] = {
		-- marina tropic 1
		{454, 704.099609375, -1541.900390625, 0, 0, 0, 270, colour={255, 255, 255}},
		
		-- marina tropic 2
		{454, 704.099609375, -1498.2001953125, 0, 0, 0, 270, colour={255, 255, 255}},
		
		-- marina speeder
		{452, 704.099609375, -1531.099609375, 0, 0, 0, 270, colour={255, 255, 255}},
		
		-- marina predator
		{430, 733.7998046875, -1509.5, 0, 0, 0, 90, colour={0, 0, 0, 255, 255, 255}},
		
		-- marina tropic
		{454, 733.7998046875, -1498.2001953125, -0, 0, 0, 90, colour={255, 255, 255}},
		
		-- canal tropic
		{454, 719.7001953125, -1645.7998046875, -0, 0, 0, 0, driver=61, colour={255, 255, 255}},
		
		-- canal squallo
		{446, 729.599609375, -1615.2998046875, -0, 0, 0, 180, driver=45, colour={0, 0, 0}},
		
		-- turismo east road
		{451, 749, -1611.7998046875, 12.1, 349.99694824219, 0, 180, driver=120, colour={200, 0, 0}},
		
		-- cheetah east road
		{415, 749, -1632.7998046875, 7.59, 345, 0, 180, driver=120, colour={0, 0, 0}},
		
		-- bus bridge
		{431, 713.20001220703, -1589.0999755859, 14.4, 0, 0, 270, driver=120, colour={255, 255, 255}},
		
		-- pd main road 1
		{596, 731.6748046875, -1761.767578125, 14.270040512085, 0, 0, 130, colour={0, 0, 0, 255, 255, 255}, sirens=true},
		
		-- pd main road 2
		{596, 733.255859375, -1756, 14.214353561401, 0, 0, 15, colour={0, 0, 0, 255, 255, 255}, sirens=true},
		
		-- pd van
		{427, 752.29296875, -1764.927734375, 12.842758178711, 0, 0, 48, colour={0, 0, 0, 255, 255, 255}, sirens=true},
		
		-- robber van
		{413, 718.1318359375, -1755.4462890625, 14.448239326477, 0, 0, 85, colour={0, 0, 0}},
		
		-- canal speeder
		{452, 724.7578125, -1743.3251953125, -0, 0, 0, 0, driver=120, colour={0, 0, 150}},
	},
}

local spawnedPeds = {}
local spawnedVehicles = {}
local spawnedObjects = {}

function drawIntro()
	for k, v in pairs(spawnedPeds) do
		if v.data.animblock then
			local block, anim = getPedAnimation(v.ped)
			
			if (not block) then
				setPedAnimation(v.ped, v.data.animblock, v.data.animname, -1, false)
				
				setPedAnimationProgress(v.ped, v.data.animname, v.data.animtime)
			end
		end
	end
end

function spawnIntro(runCamera)
	--triggerEvent( 'hud:blur', resourceRoot, 6, false, 0.5, nil )
	setElementInterior(localPlayer, 0)
	setElementDimension(localPlayer, 0)
	setCameraInterior(0)
	
	setFarClipDistance(3000)
	showChat(false)
	
	fadeCamera(true)
	if introLoaded then return end
	introLoaded = true
	
	triggerEvent("switchBloom", root, true)
	
	local sx, sy = guiGetScreenSize()
	--[[blur = exports.blur_box:createBlurBox(0, 0, sx, sy, 255, 255, 255, 255, false)
	exports.blur_box:setBlurIntensity(0.3)]]
	
	if not loginMusic or loginMusic and not isElement(loginMusic) then
		loginMusic = playSound("new-login-panel/loginsong.mp3", false)
		setSoundVolume(loginMusic, 0.4)
	end
	
	for k, v in pairs(introPeds[defaultIntro]) do
		local ped = createPed(v[1], v[2], v[3], v[4])
		setPedRotation(ped, v[7])
		
		local newID = #spawnedPeds+1
		spawnedPeds[newID] = {}
		spawnedPeds[newID].ped = ped
		spawnedPeds[newID].data = {}
		
		if v.anim then
			spawnedPeds[newID].data.animblock = v.anim.animblock
			spawnedPeds[newID].data.animname = v.anim.animname
			
			math.randomseed(math.random(1, 1000000))
			local animAmount = math.random(30, 70)/100
			
			spawnedPeds[newID].data.animtime = animAmount
		end
		
		--[[if v.weapon then
			local wepDetails = exports["lcr_weapons"]:getWeaponDetailsFromCache(v.weapon)
			local modelID = wepDetails.model
			
			local wepObj = createObject(1337, 0, 0, 0)
			spawnedObjects[#spawnedObjects+1] = wepObj
			exports.pAttach:attach(wepObj, ped, "weapon", 0, 0, 0, 0, 0, 0)
			setElementData(wepObj, "objectID", modelID)
		end]]
	end
	
	for k, v in pairs(introVehicles[defaultIntro]) do
		local vehicle = createVehicle(v[1], v[2], v[3], v[4])
		setElementRotation(vehicle, v[5], v[6], v[7])
		
		local newID = #spawnedVehicles+1
		spawnedVehicles[newID] = {}
		spawnedVehicles[newID].vehicle = vehicle
		
		local driver
		if v.driver then
			spawnedVehicles[newID].driver = createPed(v.driver, v[2], v[3], v[4])
			warpPedIntoVehicle(spawnedVehicles[newID].driver, vehicle)
			
			driver = spawnedVehicles[newID].driver
		end
		
		if v.colour then
			setVehicleColor(vehicle, v.colour[1], v.colour[2], v.colour[3])
		end
		
		if v.sirens then
			setVehicleSirensOn(vehicle, true)
		end
		
		setTimer(function(vehicle, driver)
			setElementFrozen(vehicle, true)
		end, 250, 1, vehicle, driver)
	end
	
	hidePlayerElements()
	
	addEventHandler("onClientRender", root, drawIntro)
	
	if runCamera then
		if not currentCameraPos then
			currentCameraPos = 1
			
			cycleCameras()
		end
	end
end
addEvent("startLoginIntro", true)
addEventHandler("startLoginIntro", root, spawnIntro)

function cycleCameras()
	if currentCameraPos and currentCameraPos == #cameraPositions[defaultIntro] then 
		openLoginPanel()
	end
	
	if currentCameraPos and currentCameraPos > #cameraPositions[defaultIntro] then 
		-- all done
		return 
	end
	
	local camera = cameraPositions[defaultIntro][currentCameraPos]
	smoothMoveCamera(camera[1], camera[2], camera[3], camera[4], camera[5], camera[6], camera[7], camera[8], camera[9], camera[10], camera[11], camera[12], camera[13]*1000, camera[14] or "Linear")
	
	cameraTimer = setTimer(function()
		if currentCameraPos then
			currentCameraPos = currentCameraPos + 1
			
			cycleCameras()
		end
	end, (currentCameraPos > #cameraPositions[defaultIntro] and 100) or (camera[13]*1000)+25, 1)
end

addEventHandler("onClientWorldSound", root, function()
    if getElementType(source) == "vehicle" and getElementParent(getElementParent(source)) == getResourceRootElement(getResourceFromName("account")) then
        cancelEvent()
    end
end)

----------------------------------

local sm = {moov = 0}

local function removeCamHandler()
    if (sm.moov == 1) then
        sm.moov = 0
    end
end

local start, animTime
local easeType
local tempPos, tempPos2 = {{},{}}, {{},{}}

local function camRender()
    local now = getTickCount()
    if (sm.moov == 1) then
        local x1, y1, z1 = interpolateBetween(tempPos[1][1], tempPos[1][2], tempPos[1][3], tempPos2[1][1], tempPos2[1][2], tempPos2[1][3], (now-start) / animTime, easeType)
        local x2, y2, z2 = interpolateBetween(tempPos[2][1], tempPos[2][2], tempPos[2][3], tempPos2[2][1], tempPos2[2][2], tempPos2[2][3], (now-start) / animTime, easeType)
		
        setCameraMatrix(x1, y1, z1, x2, y2, z2, 0, 55)
    else
        removeEventHandler("onClientRender", root, camRender)
    end
end

function smoothMoveCamera(x1, y1, z1, x1t, y1t, z1t, x2, y2, z2, x2t, y2t, z2t, time, easingType)
    if(sm.moov == 1) then
        killTimer(timer1)

        removeEventHandler("onClientRender", root, camRender)
    end
	
    sm.moov = 1
    timer1 = setTimer(removeCamHandler, time, 1)
    start = getTickCount()
    animTime = time
	
    easeType = easingType
	
    tempPos[1], tempPos[2] = {x1, y1, z1}, {x1t, y1t, z1t}
    tempPos2[1], tempPos2[2] = {x2, y2, z2}, {x2t, y2t, z2t}
	
    addEventHandler("onClientRender", root, camRender)
	
    return true
end

function getPointInFrontOfPoint(x, y, z, rZ, dist)
	local offsetRot = math.rad(rZ)
	local vx = x + dist * math.cos(offsetRot)
	local vy = y + dist * math.sin(offsetRot)  
	return vx, vy, z
end

function GetMarrot(angle, rz)
	local marrot = 0
	if(angle > rz) then
		marrot = -(angle-rz)
	else
		marrot = rz-angle
	end
	
	if(marrot > 180) then
		marrot = marrot-360
	elseif(marrot < -180) then
		marrot = marrot+360
	end
	return marrot
end

----------------------------------------------------------------

local hiddenElements = false

function killLoginIntro()
	if introLoaded then
		setFarClipDistance(defaultFarClip)
		
		if(sm.moov == 1) then
			if timer1 and isTimer(timer1) then
				killTimer(timer1)
				removeEventHandler("onClientRender", root, camRender)
			end
		end
		
		if cameraTimer and isTimer(cameraTimer) then
			killTimer(cameraTimer)
		end
		
		removeEventHandler("onClientRender", root, drawIntro)
		
		introLoaded = false
		
		-- end the music
		if loginMusic and isElement(loginMusic) then
			destroyElement(loginMusic)
			loginMusic = false
		end
		
		--triggerEvent( 'hud:blur', resourceRoot, 'off' )
		
		-- timed a lil cus otherwise they reappear early
		setTimer(function()
			if hiddenElements then
				for k, v in pairs(hiddenElements) do
					if v and isElement(v) then
						setElementAlpha(v, 255)
					end
				end
				
				hiddenElements = false
			end
		end, 100, 1)
		
		for k, v in pairs(spawnedPeds) do
			if v.ped and isElement(v.ped) then
				destroyElement(v.ped)
			end
		end
		spawnedPeds = {}
		
		for k, v in pairs(spawnedVehicles) do
			if v.vehicle and isElement(v.vehicle) then
				destroyElement(v.vehicle)
			end
			
			if v and isElement(v.driver) then
				destroyElement(v.driver)
			end
		end
		spawnedVehicles = {}
		
		for k, v in pairs(spawnedObjects) do
			if v and isElement(v) then
				destroyElement(v)
			end
		end
		spawnedObjects = {}
		
		currentCameraPos = false
	end
end
addEvent("killLoginIntroEvent", true)
addEventHandler("killLoginIntroEvent", root, killLoginIntro)

function hidePlayerElements()
	hiddenElements = {}
	
	for k, v in pairs(getElementsByType("vehicle")) do
		if v and isElement(v) then
			if getElementData(v, "dbid") then
				hiddenElements[v] = v
				
				setElementAlpha(v, 0)
			end
		end
	end
	
	for k, v in pairs(getElementsByType("player")) do
		if v and isElement(v) then
			if getElementData(v, "dbid") then
				hiddenElements[v] = v
				
				setElementAlpha(v, 0)
			end
		end
	end
end

function openIntroPanelEndFrame()	
	local camera = cameraPositions[defaultIntro][#cameraPositions[defaultIntro]]
	setCameraMatrix(camera[7], camera[8], camera[9], camera[10], camera[11], camera[12], 0, 55)
	
	hidePlayerElements()
	
	spawnIntro()
end
addEvent("openIntroPanelEndFrameEvent", true)
addEventHandler("openIntroPanelEndFrameEvent", root, openIntroPanelEndFrame)