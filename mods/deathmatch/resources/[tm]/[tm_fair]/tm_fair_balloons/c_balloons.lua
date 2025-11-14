loadstring(exports.dgs:dgsImportFunction())() --Import functions before

local balloonPed = createPed(264, 374.6884765625, -2048.275390625, 7.8300905227661, 257)
--setPedAnimation(balloonPed, "dealer", "dealer_idle_03", -1, true, false)
setElementFrozen(balloonPed, true)
setElementData(balloonPed, "fair:balloons", {[1] = "Blanco", [2] = "Rojo", [3] = "Negro"})

local balloonsRendering = false
local balloonsRendeRojo = 0

local colourShaders = {}

-- Set these variables according to your object's ID and starting position
local startX, startY, startZ = getElementPosition(localPlayer)

-- Set the floating parameters
local baseAmplitudeZ = 0.12  -- the base height of the Z floating effect
local baseAmplitudeXY = 0.1  -- the base amplitude for X and Y floating effects
local baseAmplitudeRotationXY = 10  -- the base rotation amplitude in degrees for X and Y axes
local frequency = 0.5  -- how fast the object will float
local frequencyRotation = 0.5  -- how fast the object will rotate

-- Spacing between balloons
local balloonSpacing = 0.16  -- Adjust this value as needed

-- Smoothing factor for gradual transitions
local smoothingFactor = 0.02
local smoothingFactorRotationXY = 0.02

-- Initialize the previous amplitudes
local prevAmplitudeZ = baseAmplitudeZ
local prevAmplitudeXY = baseAmplitudeXY
local prevAmplitudeRotationX = baseAmplitudeRotationXY
local prevAmplitudeRotationY = baseAmplitudeRotationXY

local balloonsCreated = {}

-- functions
function createBalloonObject(player, slot, colour)
	if not balloonsCreated[player] then
		balloonsCreated[player] = {}
	end
	
	local px, py, pz = getElementPosition(player)
	local balloon = createObject(1337, px, py, pz)
	setElementData(balloon, "objectID", 50029)
	setElementDimension(balloon, getElementDimension(player))
	setElementInterior(balloon, getElementInterior(player))
	
	balloonsCreated[player][slot] = {}
	
	balloonsCreated[player][slot].object = balloon
	balloonsCreated[player][slot].lastUpdateTime = 0
	balloonsCreated[player][slot].startTimeOffset = math.random(0, 1000)
	balloonsCreated[player][slot].player = player
	balloonsCreated[player][slot].colour = colour or "Blanco"
	
	balloonsRendeRojo = balloonsRendeRojo + 1
	if balloonsRendeRojo > 0 then
		if not balloonsRendering then
			addEventHandler("onClientPreRender", root, moveBalloons)
			balloonsRendering = true
		end
	end
	
	if colour then -- if no colour specified it'll remain Blanco
		if not colourShaders[colour] then
			local theColour = balloonColours[colour]
			
			colourShaders[colour] = {}
			local tex = dxCreateTexture("files/"..colour..".png", "dxt1", false, "wrap")
			local shader = dxCreateShader("files/shader.fx", 0, 0, false, "object")
			
			dxSetShaderValue(shader, "gTexture", tex)
			
			colourShaders[colour].tex = tex
			colourShaders[colour].shader = shader
			
			--print("Created colour")
		end
		
		-- apply shader here
		engineApplyShaderToWorldTexture(colourShaders[colour].shader, "*", balloon)
		
		-- need function to count how many balloons of a colour is created, if 0 delete the shader
		-- need function to count how many balloons
		
		-- need to add event for on disconnect and when change character
	end
end

function removeBalloonObject(player, balloonID)
	if balloonsCreated[player] and balloonsCreated[player][balloonID] then
		if balloonsCreated[player][balloonID].letGo then return end
		
		balloonsCreated[player][balloonID].letGo = getTickCount()
		
		setTimer(function(player, balloonID)
			if balloonsCreated[player] and balloonsCreated[player][balloonID] and balloonsCreated[player][balloonID].object and isElement(balloonsCreated[player][balloonID].object) then
				destroyElement(balloonsCreated[player][balloonID].object)
			end
			
			local colour = balloonsCreated[player][balloonID].colour
			balloonsRendeRojo = balloonsRendeRojo - 1
			
			balloonsCreated[player][balloonID] = nil
			
			if countBalloons(player) == 0 then
				balloonsCreated[player] = nil
			end
			
			if countBalloonsOfColour(colour) == 0 then
				if colourShaders[colour] then
					if colourShaders[colour].shader and isElement(colourShaders[colour].shader) then
						destroyElement(colourShaders[colour].shader)
					end
					
					if colourShaders[colour].tex and isElement(colourShaders[colour].tex) then
						destroyElement(colourShaders[colour].tex)
					end
					
					colourShaders[colour] = nil
					
					--print("Destroyed colour")
				end
			end
		
			if balloonsRendeRojo == 0 then
				if balloonsRendering then
					removeEventHandler("onClientPreRender", root, moveBalloons)
					balloonsRendering = false
				end
			end
		end, 2000, 1, player, balloonID)
	end
end

function countBalloons(player)
	local playerBalloonsCount = 0
	
	if balloonsCreated[localPlayer] then
		for k, v in pairs(balloonsCreated[player]) do
			playerBalloonsCount = playerBalloonsCount + 1
		end
	end
	
	return playerBalloonsCount
end

function countBalloonsOfColour(colour)
	local balloonsOfColour = 0
	
	for player, playerBalloons in pairs(balloonsCreated) do 
		for i, balloonData in pairs(playerBalloons) do
			if not balloonData.colour and colour == "Blanco" then
				balloonsOfColour = balloonsOfColour + 1
			elseif balloonData.colour and balloonData.colour == colour then
				balloonsOfColour = balloonsOfColour + 1
			end
		end
	end
	
	return balloonsOfColour
end

function getFreeBalloonSlot(player)
	if not balloonsCreated[localPlayer] then
		return 1
	else
		for i=1, 3 do
			if not balloonsCreated[localPlayer][i] then
				return i 
			end
		end
	end
	
	return false
end

-- movement
function moveBalloons()
    for player, playerBalloons in pairs(balloonsCreated) do
		if isElementStreamedIn(player) then
			for i, balloonData in pairs(playerBalloons) do
				setBalloonHoldAnim(player)
				updateElementRpHAnim(player)
				
				floatObject(player, balloonData, i)
			end
		end
    end
end

function calculateTrianglePosition(index, spacing)
    local angle = (index - 1) * (2 * math.pi / 3)
    local x = spacing * math.cos(angle)
    local y = spacing * math.sin(angle)
    return x, y
end

function floatObject(player, balloonData, index)
    -- Remove collisions for it
    local object = balloonData.object
    if getElementCollisionsEnabled(object) then
        setElementCollisionsEnabled(object, false)
    end
	
	-- Make sure it's in the right world
	if getElementDimension(object) ~= getElementDimension(player) then
		setElementDimension(object, getElementDimension(player))
	end
	if getElementInterior(object) ~= getElementInterior(player) then
		setElementInterior(object, getElementInterior(player))
	end
    
    local startX, startY, startZ = getElementBonePosition(player, 35)
    --local _, _, startZ = getElementPosition(player)
    local startZ = startZ + 1
	
	if balloonData.letGo then
		local currentTick = getTickCount()
		
		startZ = startZ + (currentTick-balloonData.letGo)/1000
	end

    -- Get the current time separately for each balloon
    local currentTime = getTickCount() + balloonData.startTimeOffset

    -- Calculate the vertical offset using sine function for Z floating effect
    local targetAmplitudeZ = baseAmplitudeZ * (math.random() * 0.5 + 0.5)
    local amplitudeZ = prevAmplitudeZ + (targetAmplitudeZ - prevAmplitudeZ) * smoothingFactor
    prevAmplitudeZ = amplitudeZ

    -- Calculate the horizontal offset using sine function for X and Y floating effects
    local targetAmplitudeXY = baseAmplitudeXY * (math.random() * 0.5 + 0.5)
    local amplitudeXY = prevAmplitudeXY + (targetAmplitudeXY - prevAmplitudeXY) * smoothingFactor
    prevAmplitudeXY = amplitudeXY

    local offsetX = amplitudeXY * math.sin(currentTime * 0.001 * frequency)
    local offsetY = amplitudeXY * math.cos(currentTime * 0.001 * frequency)

    -- Calculate the new position based on the index
    local triangleX, triangleY = calculateTrianglePosition(index, balloonSpacing)
    local newX = startX + offsetX + triangleX
    local newY = startY + offsetY + triangleY
    local newZ = startZ + amplitudeZ * math.sin(currentTime * 0.001 * frequency)

    -- Calculate collective rotation for the entire group based on player's rotation
    local playerRotation = getPedRotation(player)-180
    local collectiveRotation = math.rad(playerRotation)

    -- Apply the collective rotation to each balloon in the group
    local rotatedOffsetX, rotatedOffsetY = rotatePoint(newX - startX, newY - startY, collectiveRotation)

    -- Update the object's position and rotation
    setElementPosition(object, startX + rotatedOffsetX, startY + rotatedOffsetY, newZ)
    setElementRotation(object, 0, 0, playerRotation)
	
	if balloonData.letGo then
		drawBalloonStringFloatAway(balloonData.object, player)
	else
		drawBalloonString(balloonData.object, player, index==1)
	end

    -- Update the last update time for the balloon
    balloonData.lastUpdateTime = currentTime
end

-- Function to rotate a point around an origin
function rotatePoint(x, y, angle)
    local newX = x * math.cos(angle) - y * math.sin(angle)
    local newY = x * math.sin(angle) + y * math.cos(angle)
    return newX, newY
end

function drawBalloonStringFloatAway(balloon, player)
	local bx, by, bz = getElementPosition(balloon)
	dxDrawLine3D(bx, by, bz, bx, by, bz-1, tocolor(0, 0, 0, 255), 0.3)
end

function drawBalloonString(balloon, player, drawSlack)
	local bx, by, bz = getElementPosition(balloon)
	local hx, hy, hz = getElementBonePosition(player, 35)
	dxDrawLine3D(bx, by, bz, hx, hy, hz, tocolor(0, 0, 0, 255), 0.3)
	
	-- Do we need to draw the end tag of the string?
	if drawSlack then
		dxDrawLine3D(hx, hy, hz, hx, hy, hz-0.2, tocolor(0, 0, 0, 255), 0.3)
	end
end

function setBalloonHoldAnim(player)
	setElementBoneRotation(player, 33, -20, -77, -30)
	setElementBoneRotation(player, 35, 0.42805817723274, 69.017860412598, -2.0940234661102)
	setElementBoneRotation(player, 36, -45, 46.970355987549, -0)
	
	return true
end

-- loading etc

function processPlayerBalloons(player)
	local playerBalloons = getElementData(player, "fair:balloons")
	if not isElementStreamedIn(player) then return end
	if not playerBalloons then
		for i=1, 3 do
			if (balloonsCreated[player] and balloonsCreated[player][i] and not balloonsCreated[player][i].letGo) then
				removeBalloonObject(player, i)
			end
		end
		return 
	end
	
	for i=1, 3 do
		if playerBalloons[i] and not (balloonsCreated[player] and balloonsCreated[player][i]) then
			createBalloonObject(player, i, playerBalloons[i])
		elseif not playerBalloons[i] and (balloonsCreated[player] and balloonsCreated[player][i] and not balloonsCreated[player][i].letGo) then
			removeBalloonObject(player, i)
		end
	end
end

addEventHandler("onClientElementDataChange", root, function(theKey, oldValue, newValue)
	if getElementType(source) == "player" or getElementType(source) == "ped" then
		if theKey == "fair:balloons" then
			processPlayerBalloons(source)
		end
	end
end)

addEventHandler("onClientElementStreamIn", root, function()
	if getElementType(source) == "player" or getElementType(source) == "ped" then
		processPlayerBalloons(source)
	end
end)

addEventHandler("onClientElementStreamOut", root, function()
	if getElementType(source) == "player"or getElementType(source) == "ped" then
		processPlayerBalloons(source)
	end
end)

--setElementData(localPlayer, "fair:balloons", false, true)

function clickBalloonPed(button, state, absX, absY, wx, wy, wz, element)
	if button == "right" and state == "down" then
		if element and element == balloonPed then
			local px, py, pz = getElementPosition(localPlayer)
			local ax, ay, az = getElementPosition(balloonPed)
			if getDistanceBetweenPoints3D(px, py, pz, ax, ay, az) < 3 then
				if getElementData(localPlayer, "exclusiveGUI") then
					return false
				end
				
				openBalloonWindow()
			end
		end
	end
end
addEventHandler("onClientClick", root, clickBalloonPed)

balloonWindow = {
	window = {},
	label = {},
	combobox = {},
	button = {},
}

function openBalloonWindow()
	if not balloonWindow.window["main"] then
		balloonWindow.window["main"] = dgsCreateWindow(0, 0, 300, 150, buyABalloonTitle, false)
		dgsCenterElement(balloonWindow.window["main"], false)
		
		addEventHandler("onDgsWindowClose", balloonWindow.window["main"], function()
			showCursor(false)
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
			balloonWindow.window["main"] = nil
		end, false)

		balloonWindow.label["info"] = dgsCreateLabel(0, 5, 300, 15, string.format(buyABalloonInfo, balloonSingleCost), false, balloonWindow.window["main"])
		dgsLabelSetHorizontalAlign(balloonWindow.label["info"], "center", true)
		
		balloonWindow.label["ballooncolour"] = dgsCreateLabel(15, 40, 150, 15, balloonColourText, false, balloonWindow.window["main"])
		
		balloonWindow.combobox["ballooncolour"] = dgsCreateComboBox(300/2-175/2, 50, 175, 25, selectColourText, false, balloonWindow.window["main"])
		for k, v in pairs(balloonColours) do 
			local item = dgsComboBoxAddItem(balloonWindow.combobox["ballooncolour"], k)
		end
		
		balloonWindow.button["buyaballoon"] = dgsCreateButton(300/2-150/2, 90, 150, 35, "Comprar globo", false, balloonWindow.window["main"])
		addEventHandler("onDgsMouseClickDown", balloonWindow.button["buyaballoon"], function()
			local selected = dgsComboBoxGetSelectedItem(balloonWindow.combobox["ballooncolour"])
			
			if selected then
				local selectedText = dgsComboBoxGetItemText(balloonWindow.combobox["ballooncolour"], selected)
				
				if selectedText then
					triggerServerEvent("givePlayerBalloonServer", localPlayer, localPlayer, selectedText)
					
					dgsCloseWindow(balloonWindow.window["main"])
				end
			end
		end, false)
		
		showCursor(true)
	end
end