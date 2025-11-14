loadstring(exports.dgs:dgsImportFunction())()

local scrWidth, scrHeight = dgsGetScreenSize()
local currentMachine = false
local startTick

function clickPunchMachine(button, state, absX, absY, wx, wy, wz, element)
	if button == "right" then
		if element and getElementType(element) =="object" and state=="up" and getElementParent(getElementParent(element)) == getResourceRootElement() and getElementData(element, "punchmachine") then
			local px, py, pz = getElementPosition( localPlayer )
			local ax, ay, az = getElementPosition( element )
			if getDistanceBetweenPoints3D( px, py, pz, ax, ay, az ) < 2 then
				if getElementData(localPlayer, "exclusiveGUI") then
					return false
				end
				
				currentMachine = element
				
				enterPunchMachineWindow()
			end
		end
	end
end
addEventHandler("onClientClick", root, clickPunchMachine)

local secondsToPunch = 10

--POWER BAR
local powering = false
power = 0
local powerAlpha = 200
local powerBarRGB = tocolor(0, 255, 0, powerAlpha)

local timerIsRunning = false
local punchTimer = nil

local sx, sy = dgsGetScreenSize()
local powerRatio = 6
function drawShotPowerBar()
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
	
	if getTickCount()-startTick > 100 and getKeyState("mouse1") and not getPedOccupiedVehicle(localPlayer) and not isPedDead(localPlayer) and not isCursorShowing() then
		local power = math.floor(power * 3)
		if power == 990 then
			power = power + math.random(0, 9)
		end
		
		triggerServerEvent("outputPunchMachine", localPlayer, localPlayer, power, currentMachine)
		
		togglePunchMachineHUD()
				
		power = 0
		poweringState = "down"
	elseif getPedOccupiedVehicle(localPlayer) or isPedDead(localPlayer) then
		-- end it here or something
	end
end
--POWER BAR

dgsTimer = nil
dgsSeconds = 10

punchMachineWindow = nil
function enterPunchMachineWindow()
	if ( punchMachineWindow == nil ) then		
		local width, height = 300, 120
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		punchMachineWindow = dgsCreateWindow(x, y, width, height, machineNameText, false)
		dgsWindowSetCloseButtonEnabled(punchMachineWindow, false)

		ticketLabel = dgsCreateLabel(10, 10, 280, 50, insertMoney, false, punchMachineWindow)
		dgsLabelSetHorizontalAlign (ticketLabel, "center", true)
		
		dgsTimer = setTimer(function()
			closePunchMachineWindow()
				
			currentMachine = false
			
			--triggerServerEvent("forceLeavePunchMachine", localPlayer, localPlayer)
		end, 1000 * dgsSeconds, 1)
		
		closeB = dgsCreateButton(10, 55, 100, 30, noText, false, punchMachineWindow)
		addEventHandler("onDgsMouseClickDown", closeB, function()
			closePunchMachineWindow()
			
				
			currentMachine = false
		end)
		
		yesB = dgsCreateButton(190, 55, 100, 30, yesText, false, punchMachineWindow)
		addEventHandler("onDgsMouseClickDown", yesB, function()
			triggerServerEvent("setMachineInUse", localPlayer, localPlayer, currentMachine)
			
			closePunchMachineWindow()
		end)
		
		showCursor(true)
	end
end

function closePunchMachineWindow()
	if isTimer(dgsTimer) then
		killTimer(dgsTimer)
		dgsTimer = nil
	end
	
	destroyElement(punchMachineWindow)
	showCursor(false)
	punchMachineWindow = nil
end

function playerHasPaid()
	toggleAllControls(false)
	toggleControl("fire", true)
	togglePunchMachineHUD()
end
addEvent("playerHasPaid", true)
addEventHandler("playerHasPaid", root, playerHasPaid)

punchMachineHUD = false
function togglePunchMachineHUD()
	if punchMachineHUD == false then
		punchMachineHUD = true
		addEventHandler("onClientRender", root, drawShotPowerBar)
		
		startTick = getTickCount()
		
		timerIsRunning = true
		punchTimer = setTimer(function()
			triggerServerEvent("playerLeavePunchMachine", localPlayer, localPlayer, currentMachine)
			
			outputChatBox(attemptExpiry, 255, 0, 0)
			
			timerIsRunning = false
			
			currentMachine = false
		end, 1000 * secondsToPunch, 1)
	else
		punchMachineHUD = false
		poweringState = "up"
		power = 0
		removeEventHandler("onClientRender", root, drawShotPowerBar)
		currentMachine = false
		
		startTick = false
		
		if isTimer(punchTimer) then
			killTimer(punchTimer)
		end
	end
end
addEvent("togglePunchMachineHUD", true)
addEventHandler("togglePunchMachineHUD", root, togglePunchMachineHUD)

function playPunchMachineSFXClient(machine, power)
	local x, y, z = getElementPosition(machine)
	local punch = playSound3D("files/punchmachine.mp3", x, y, z, false)
	setSoundVolume(punch, tonumber("0."..power..""))
	setElementInterior(punch, getElementInterior(machine))
	setElementDimension(punch, getElementDimension(machine))
end
addEvent("playPunchMachineSFXClientE", true)
addEventHandler("playPunchMachineSFXClientE", root, playPunchMachineSFXClient)

-- lcd screen down ere

local font = dxCreateFont("files/font.ttf", 50, false, "cleartype") or "default"
local currentText = {}
local shaders = {}
local renderTargets = {}
local loadingScoreTick = {}

function drawSignInfo()
	local x, y, z = getElementPosition(localPlayer)
    local dim = getElementDimension(localPlayer)
    local int = getElementInterior(localPlayer)
	local machines = getElementsWithinRange(x, y, z, 10, "object", int, dim)
	
    for _, obj in pairs(machines) do
		if isElementOnScreen(obj) and (getElementData(obj, "objectID") and getElementData(obj, "objectID") == punchmachineIDNewModels) then			
			if not renderTargets[obj] then
				renderTargets[obj] = dxCreateRenderTarget(512, 256, true)
				shaders[obj] = dxCreateShader("files/shader.fx", 0, 0, true, "object")
				dxSetShaderValue(shaders[obj], "alpha", 255)
			end
			
			local punchMachine = getElementData(obj, "punchmachine")
			local punchMachineResetting = getElementData(obj, "punchmachine:resetting")
			local punchMachineScore = getElementData(obj, "punchmachine:score")
			local punchMachineHighScore = getElementData(obj, "punchmachine:highscore")
			
			if punchMachineScore == 0 then
				text = 0
			elseif punchMachineScore == -1 then
				local realPunchMachineScore = getElementData(obj, "real:punchmachine:score")
				if not loadingScoreTick[obj] then
					loadingScoreTick[obj] = getTickCount()
				end
				
				local now = getTickCount()
				local endTime = loadingScoreTick[obj] + 2000
				local elapsedTime = now - loadingScoreTick[obj]
				local duration = endTime - loadingScoreTick[obj]
				local progress = elapsedTime / duration
				
				text, _, _ = interpolateBetween (0, 0, 0, realPunchMachineScore, realPunchMachineScore, realPunchMachineScore, progress, "Linear")
			else
				text = getElementData(obj, "punchmachine:score") or 0
			end
			
			if currentText[obj] == punchMachineScore then
				loadingScoreTick[obj] = nil
			end
			
			if currentText[obj] ~= text or text == 0 then
				if punchMachine then				
					dxSetBlendMode("modulate_add")

					dxSetRenderTarget(renderTargets[obj], true)
					
					dxDrawText(todayHighScoreText, 375, 0, 512, 256, tocolor(252, 186, 3, 255), 0.3, 0.8, font, "center", "center", false, true, false, false, false, 90)
					
					if punchMachineHighScore and punchMachineHighScore.initials and punchMachineHighScore.score then
						dxDrawText(""..punchMachineHighScore.initials.." - "..string.format("%03d", math.floor(punchMachineHighScore.score)).."", 125, 0, 512, 256, tocolor(255, 0, 0, 255), 0.5, 1, font, "center", "center", false, true, false, false, false, 90)
					else
						dxDrawText(noneText, 125, 0, 512, 256, tocolor(255, 0, 0, 255), 0.5, 1, font, "center", "center", false, true, false, false, false, 90)
					end
					
					dxDrawText(scoreText, -100, 0, 512, 256, tocolor(252, 186, 3, 255), 0.5, 1, font, "center", "center", false, true, false, false, false, 90)
					dxDrawText(string.format("%03d", math.floor(text)), -300, 0, 512, 256, tocolor(255, 0, 0, 255), 1, 2.5, font, "center", "center", false, true, false, false, false, 90)
					currentText[obj] = text
					
					dxSetBlendMode("blend")  -- Restore default blending
					dxSetRenderTarget()
					
					engineApplyShaderToWorldTexture(shaders[obj], "machinelcd", obj)
					dxSetShaderValue(shaders[obj], "gTexture", renderTargets[obj])
				end
			end
		end
	end
	
	for machine, _ in pairs(renderTargets) do
		if machine and isElement(machine) then
			local found = false
			
			for k, v in pairs(machines) do
				if v == machine then
					found = true
				end
			end
			
			if not found then
				if renderTargets[machine] then 
					destroyElement(renderTargets[machine])
					renderTargets[machine] = nil
				end
				
				if shaders[machine] then
					destroyElement(shaders[machine])
					shaders[machine] = nil
				end
			end
		end
	end
end
addEventHandler("onClientRender", root, drawSignInfo)