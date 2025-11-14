setDevelopmentMode(true)

local editingFurniture = false
currentEditingObject = false

-- state variables
local speed = 0
local strafespeed = 0
local rotX, rotY = 0,0
local velocityX, velocityY, velocityZ
local mouseFrameDelay = 0
local cameraStartOffsetZ = 0

local rotateState = false

--cancel on restart
addEventHandler("onClientResourceStart", resourceRoot, function()
	if getElementData(localPlayer, "interior:furniture:editing") then
		setElementData(localPlayer, "interior:furniture:editing", false, true)
		setElementData(localPlayer, "interior:furniture:editing:id", false, true)
		
		setCameraTarget(localPlayer)
		
		editingFurniture = false
		
		showChat(true)
		
		if getElementAlpha(localPlayer) ~= 255 then
			setElementAlpha(localPlayer, 255)
		end
	end	
end)

addEventHandler("account:changingchar", root, function()
	setElementData(localPlayer, "interior:furniture:editing", false, true)
	setElementData(localPlayer, "interior:furniture:editing:id", false, true)
	
	if editingFurniture then
		removeEventHandler("onClientRender", root, furnitureEditorCamMovement)
		removeEventHandler("onClientCursorMove", root, furnitureEditorCamMouse)
		
		editingFurniture = false
	end
	
	if furnitureListShow then
		if furnitureUI.window["main"] and isElement(furnitureUI.window["main"]) then
			dgsCloseWindow(furnitureUI.window["main"])
		end
	end
	
	if currentEditingObject then
		setObjectEditing(currentEditingObject)
	end
	
	toggleControl("next_weapon", true)
	toggleControl("previous_weapon", true)
	
	exports["tm_controls"]:removeControlPack("furniture-editor")
end)

function editFurnitureTrigger(theKey, oldValue, newValue)
    if source == localPlayer and theKey == "interior:furniture:editing" then
		if newValue then
			-- it's true, or now it's an interior Element
			
			editingFurniture = true
			
			if isCursorShowing() then
				triggerEvent("cursorHide", localPlayer)
			end
			
			cameraStartOffsetZ = 0.3
			
			addEventHandler("onClientRender", root, furnitureEditorCamMovement)
			addEventHandler("onClientCursorMove", root, furnitureEditorCamMouse)
			
			setElementAlpha(localPlayer, 0)
			
			showChat(false)
			
			--print("Start editing")
			
			if not exports["tm_controls"]:areControlsImported("furniture-editor") then
				exports["tm_controls"]:importControlPack("furniture-editor", controlsTable, "tm_furniture")
			end
			
			exports["global"]:hideAttached(localPlayer)
			
			exports["tm_controls"]:showControlPack("furniture-editor")
		else
			-- it's "false", so it's been ended.
			
			exports["global"]:showAttached(localPlayer)
			
			if editingFurniture then
				removeEventHandler("onClientRender", root, furnitureEditorCamMovement)
				removeEventHandler("onClientCursorMove", root, furnitureEditorCamMouse)
				
				editingFurniture = false
			end
			
			if furnitureListShow then
				if furnitureUI.window["main"] and isElement(furnitureUI.window["main"]) then
					dgsCloseWindow(furnitureUI.window["main"])
				end
			end
			
			if currentEditingObject then
				setObjectEditing(currentEditingObject)
			end
			
			showChat(true)
			
			setElementAlpha(localPlayer, 255)
			
			setCameraTarget(localPlayer)
			
			--print("Stopped editing")
			
			toggleControl("next_weapon", true)
			toggleControl("previous_weapon", true)
			
			exports["tm_controls"]:removeControlPack("furniture-editor")
		end
    end
end
addEventHandler("onClientElementDataChange", root, editFurnitureTrigger)

function furnitureEditorCamMovement()
	if furnitureListShow then return end
	
	-- sneak this in here to save adding another event for it
	if currentEditingObject then
		drawObjectAxis(currentEditingObject)
	end
	
	if isCursorShowing() or isMTAWindowActive() then
		return
	end
	
	local cameraAngleX = rotX
    local cameraAngleY = rotY

    local freeModeAngleZ = math.sin(cameraAngleY)
    local freeModeAngleY = math.cos(cameraAngleY) * math.cos(cameraAngleX)
    local freeModeAngleX = math.cos(cameraAngleY) * math.sin(cameraAngleX)
    local camPosX, camPosY, camPosZ = getCameraMatrix()
	local camPosZ = camPosZ - cameraStartOffsetZ
	if cameraStartOffsetZ > 0 then
		cameraStartOffsetZ = 0
	end

    -- calculate a target based on the current position and an offset based on the angle
    local camTargetX = camPosX + freeModeAngleX * 100
    local camTargetY = camPosY + freeModeAngleY * 100
    local camTargetZ = camPosZ + freeModeAngleZ * 100

	-- Calculate what the maximum speed that the camera should be able to move at.
    local mspeed = cameraOptions.normalMaxSpeed
    if getKeyState(cameraOptions.key_fastMove) then
        mspeed = cameraOptions.fastMaxSpeed
	elseif getKeyState(cameraOptions.key_slowMove) then
		mspeed = cameraOptions.slowMaxSpeed
    end

	if cameraOptions.smoothMovement then
		local acceleration = cameraOptions.acceleration
		local decceleration = cameraOptions.decceleration

	    -- Check to see if the forwards/backwards keys are pressed
	    local speedKeyPressed = false
	    if getKeyState(cameraOptions.key_forward) then
			speed = speed + acceleration
	        speedKeyPressed = true
	    end
		if getKeyState(cameraOptions.key_backward) then
			speed = speed - acceleration
	        speedKeyPressed = true
	    end

	    -- Check to see if the strafe keys are pressed
	    local strafeSpeedKeyPressed = false
		if getKeyState(cameraOptions.key_right) then
	        if strafespeed > 0 then -- for instance response
	            strafespeed = 0
	        end
	        strafespeed = strafespeed - acceleration / 2
	        strafeSpeedKeyPressed = true
	    end
		if getKeyState(cameraOptions.key_left) then
	        if strafespeed < 0 then -- for instance response
	            strafespeed = 0
	        end
	        strafespeed = strafespeed + acceleration / 2
	        strafeSpeedKeyPressed = true
	    end

	    -- If no forwards/backwards keys were pressed, then gradually slow down the movement towards 0
	    if speedKeyPressed ~= true then
			if speed > 0 then
				speed = speed - decceleration
			elseif speed < 0 then
				speed = speed + decceleration
			end
	    end

	    -- If no strafe keys were pressed, then gradually slow down the movement towards 0
	    if strafeSpeedKeyPressed ~= true then
			if strafespeed > 0 then
				strafespeed = strafespeed - decceleration
			elseif strafespeed < 0 then
				strafespeed = strafespeed + decceleration
			end
	    end

	    -- Check the ranges of values - set the speed to 0 if its very close to 0 (stops jittering), and limit to the maximum speed
	    if speed > -decceleration and speed < decceleration then
	        speed = 0
	    elseif speed > mspeed then
	        speed = mspeed
	    elseif speed < -mspeed then
	        speed = -mspeed
	    end

	    if strafespeed > -(acceleration / 2) and strafespeed < (acceleration / 2) then
	        strafespeed = 0
	    elseif strafespeed > mspeed then
	        strafespeed = mspeed
	    elseif strafespeed < -mspeed then
	        strafespeed = -mspeed
	    end
	else
		speed = 0
		strafespeed = 0
		if getKeyState(cameraOptions.key_forward) then speed = mspeed end
		if getKeyState(cameraOptions.key_backward) then speed = -mspeed end
		if getKeyState(cameraOptions.key_left) then strafespeed = mspeed end
		if getKeyState(cameraOptions.key_right) then strafespeed = -mspeed end
	end

    -- Work out the distance between the target and the camera (should be 100 units)
    local camAngleX = camPosX - camTargetX
    local camAngleY = camPosY - camTargetY
    local camAngleZ = 0 -- we ignore this otherwise our vertical angle affects how fast you can strafe

    -- Calulcate the length of the vector
    local angleLength = math.sqrt(camAngleX*camAngleX+camAngleY*camAngleY+camAngleZ*camAngleZ)

    -- Normalize the vector, ignoring the Z axis, as the camera is stuck to the XY plane (it can't roll)
    local camNormalizedAngleX = camAngleX / angleLength
    local camNormalizedAngleY = camAngleY / angleLength
    local camNormalizedAngleZ = 0

    -- We use this as our rotation vector
    local normalAngleX = 0
    local normalAngleY = 0
    local normalAngleZ = 1

    -- Perform a cross product with the rotation vector and the normalzied angle
    local normalX = (camNormalizedAngleY * normalAngleZ - camNormalizedAngleZ * normalAngleY)
    local normalY = (camNormalizedAngleZ * normalAngleX - camNormalizedAngleX * normalAngleZ)
    local normalZ = (camNormalizedAngleX * normalAngleY - camNormalizedAngleY * normalAngleX)

    -- Update the camera position based on the forwards/backwards speed
	if getKeyState(cameraOptions.key_up) then
		camPosZ = camPosZ + 0.05
	elseif getKeyState(cameraOptions.key_down) then
		camPosZ = camPosZ - 0.05
	end
	
    camPosX = camPosX + freeModeAngleX * speed
    camPosY = camPosY + freeModeAngleY * speed
    camPosZ = camPosZ + freeModeAngleZ * speed

    -- Update the camera position based on the strafe speed
    local newCamPosX = camPosX + normalX * strafespeed
    local newCamPosY = camPosY + normalY * strafespeed
    local newCamPosZ = camPosZ + normalZ * strafespeed
	
	-- Update the target based on the new camera position (again, otherwise the camera kind of sways as the target is out by a frame)
    local newCamTargetX = newCamPosX + freeModeAngleX * 0.8
    local newCamTargetY = newCamPosY + freeModeAngleY * 0.8
    local newCamTargetZ = newCamPosZ + freeModeAngleZ * 0.8
	
	-- use the above ones as local variables and abreviate them with new, so we can compare them to make sure no hit etc.
	--[[local hit, hitX, hitY, hitZ = processLineOfSight(newCamPosX, newCamPosY, newCamPosZ, newCamTargetX, newCamTargetY, newCamTargetZ, true, false, false, true, false, true, false, false)
	if hit then
		print("BANG")
		return
	end]]
	-- maybe we shouldn't do it like this?
	
	camPosX, camPosY, camPosZ = newCamPosX, newCamPosY, newCamPosZ
	camTargetX, camTargetY, camTargetZ = newCamTargetX, newCamTargetY, newCamTargetZ

    -- Set the new camera position and target
    setCameraMatrix(camPosX, camPosY, camPosZ, camTargetX, camTargetY, camTargetZ)
    setElementPosition(localPlayer, camPosX, camPosY, camPosZ)
	
	-- move this down here as it's irrelevant
	--Store the velocity
	velocityX = (freeModeAngleX * speed) + (normalX * strafespeed)
	velocityY = (freeModeAngleY * speed) + (normalY * strafespeed)
	velocityZ = (freeModeAngleZ * speed) + (normalZ * strafespeed)
end

function furnitureEditorCamMouse(cX,cY,aX,aY)
	if furnitureListShow then return end
	
	--ignore mouse movement if the cursor or MTA window is on
	--and do not resume it until at least 5 frames after it is toggled off
	--(prevents cursor mousemove data from reaching this handler)
	if isCursorShowing() or isMTAWindowActive() then
		mouseFrameDelay = 5
		return
	elseif mouseFrameDelay > 0 then
		mouseFrameDelay = mouseFrameDelay - 1
		return
	end

	-- how far have we moved the mouse from the screen center?
    local width, height = guiGetScreenSize()
    aX = aX - width / 2
    aY = aY - height / 2

    rotX = rotX + aX * cameraOptions.mouseSensitivity * 0.01745
    rotY = rotY - aY * cameraOptions.mouseSensitivity * 0.01745

	local PI = math.pi
	if rotX > PI then
		rotX = rotX - 2 * PI
	elseif rotX < -PI then
		rotX = rotX + 2 * PI
	end

	if rotY > PI then
		rotY = rotY - 2 * PI
	elseif rotY < -PI then
		rotY = rotY + 2 * PI
	end
    -- limit the camera to stop it going too far up or down - PI/2 is the limit, but we can't let it quite reach that or it will lock up
	-- and strafeing will break entirely as the camera loses any concept of what is 'up'
    if rotY < -PI / 2.05 then
       rotY = -PI / 2.05
    elseif rotY > PI / 2.05 then
        rotY = PI / 2.05
    end
	
	if isControlEnabled("next_weapon") or isControlEnabled("previous_weapon") then
		toggleControl("next_weapon", false)
		toggleControl("previous_weapon", false)
	end
end

function convertCurrentObjectsToTable()
	local readableTable = {}
	
	for k, v in pairs(currentFurniture) do
		if v and isElement(v) then
			local x, y, z = getElementPosition(v)
			local rx, ry, rz = getElementRotation(v)
			local objectID = getElementData(v, "interior:furniture:id")
			
			readableTable[k] = {
				x=x,
				y=y,
				z=z,
				rotx=rx,
				roty=ry,
				rotz=rz,
				objectID=objectID,
				slot = k
			}
		end
	end
	
	return readableTable
end

function pressFurnitureEditorKey(key, press)
	if not editingFurniture then return end
	
	if key == "f" and press and not isMTAWindowActive() then
		openFurnitureList()
	end
	
	if furnitureListShow then return end
	
	if currentEditingObject and key == "r" and press and not isMTAWindowActive() then
		rotateState = not rotateState
		return
	end
	
	--if isCursorShowing() or isMTAWindowActive() then
	if isMTAWindowActive() then
		return
	end
	
	--[[if key == "enter" and press then
		local convertFurniture = convertCurrentObjectsToTable()
		
		triggerServerEvent("saveCurrentFurniture", localPlayer, localPlayer, convertCurrentObjectsToTable())
	else]]
	
	if key == "enter" and press then
		if currentEditingObject then
			triggerServerEvent("saveCurrentFurniture", localPlayer, localPlayer, convertCurrentObjectsToTable())
			
			currentEditingObject = false
			return
		end
		
		triggerServerEvent("toggleFurnitureEditor", localPlayer, localPlayer)
	end
end
addEventHandler("onClientKey", root, pressFurnitureEditorKey)

function rightClickFurniture(button, state, absX, absY, wx, wy, wz, element)
	if not editingFurniture then return end
	
	if getElementData(localPlayer, "exclusiveGUI") then
		return
	end
	
	if furnitureListShow then return end
	
	if (element) and (getElementType(element)=="object") and (button=="right") and (state=="down") then
		local x, y, z = getElementPosition(localPlayer)
		local eX, eY, eZ = getElementPosition(element)
		local minX, minY, minZ, maxX, maxY, maxZ = getElementBoundingBox(element)
		local addDistance = 0 --compensate for object size
		
		if minX then
			local boundingBoxBiggestDist = 0
			if minX > boundingBoxBiggestDist then
				boundingBoxBiggestDist = minX
			end
			if minY > boundingBoxBiggestDist then
				boundingBoxBiggestDist = minY
			end
			if maxX > boundingBoxBiggestDist then
				boundingBoxBiggestDist = maxX
			end
			if maxY > boundingBoxBiggestDist then
				boundingBoxBiggestDist = maxY
			end
			addDistance = boundingBoxBiggestDist
		end
		
		local maxDistance = 10 + addDistance
		
		if (getDistanceBetweenPoints3D(x, y, z, wx, wy, wz)<=maxDistance) then
			local rcMenu
			local row = {}

			if getElementParent(getElementParent(element)) == getResourceRootElement(getResourceFromName("tm_furniture")) then
				local furnitureName = getElementData(element, "interior:furniture:name")
				
				if currentEditingObject then
					if currentEditingObject == element then
						if not rcMenu then rcMenu = exports.rightclick:create(furnitureName) end
						row.stopedit = exports.rightclick:addrow("Stop Editing")
						addEventHandler("onClientGUIClick", row.stopedit,  function (button, state)
							setObjectEditing(element)
						end, false)
					end
					
					return
				end
				
				if not rcMenu then rcMenu = exports.rightclick:create(furnitureName) end
				
				row.edit = exports.rightclick:addrow("Edit Object")
				addEventHandler("onClientGUIClick", row.edit,  function (button, state)
					setObjectEditing(element)
				end, false)
				
				--[[row.remove = exports.rightclick:addrow("Remove Object")
				addEventHandler("onClientGUIClick", row.remove,  function (button, state)
					local furnitureSlot = getElementData(element, "interior:furniture:slot")
					if furnitureSlot then
						-- server event
					end
				end, false)]]
			end
		end
	end
end
addEventHandler("onClientClick", root, rightClickFurniture, true)

function setObjectEditing(theObject)
	if currentEditingObject then
		if theObject == currentEditingObject then
			triggerServerEvent("saveCurrentFurniture", localPlayer, localPlayer, convertCurrentObjectsToTable())
			
			currentEditingObject = false
			return
		end
		
		--return
	end
	
	currentEditingObject = theObject
end

function findMaxValue(...)
    local values = {...}
    local maxValue = values[1]

    for i = 2, #values do
        if values[i] > maxValue then
            maxValue = values[i]
        end
    end

    return maxValue
end

function drawObjectAxis(theObject)
	if not isCursorShowing() then return end
	if not isElement(theObject) then theObject = false end
	
	local x, y, z = getElementPosition(theObject)
	local cx, cy, cz = getElementPosition(getCamera())
	
	local minX, minY, minZ, maxX, maxY, maxZ = getElementBoundingBox(theObject)
	local axisLength = findMaxValue(minX, minY, minZ, maxX, maxY, maxZ) + 0.1
	
	local colours = {
		["normal"] = {
			red = tocolor(255, 0, 0, 255),
			green = tocolor(0, 255, 0, 255),
			blue = tocolor(0, 0, 255, 255),
		},
		["clicked"] = {
			red = tocolor(255, 0, 0, 100),
			green = tocolor(0, 255, 0, 100),
			blue = tocolor(0, 0, 255, 100),
		},
		["hover"] = {
			red = tocolor(255, 0, 0, 100),
			green = tocolor(0, 255, 0, 100),
			blue = tocolor(0, 0, 255, 100),
		}
	}
	
	if rotateState then
		local rx, ry, rz = getElementRotation(theObject)
		
		local xColor = "normal"
		local yColor = "normal"
		local zColor = "normal"
		local rotateIncrement = 0.5
		
		if getKeyState(cameraOptions.key_fastMove) then
			rotateIncrement = rotateIncrement*2
		elseif getKeyState(cameraOptions.key_slowMove) then
			rotateIncrement = rotateIncrement/2
		end
		
		if getKeyState("a") then
			setElementRotation(theObject, rx, ry, rz+rotateIncrement)
			xColor = "hover"
		elseif getKeyState("d") then
			setElementRotation(theObject, rx, ry, rz-rotateIncrement)
			
			xColor = "hover"
		end
		dxDrawCircle3D(x, y, z, axisLength, 1, colours[xColor].red)
		
		if getKeyState("w") then
			setElementRotation(theObject, rx+rotateIncrement, ry, rz)
			yColor = "hover"
		elseif getKeyState("s") then
			setElementRotation(theObject, rx-rotateIncrement, ry, rz)
			yColor = "hover"
		end
		draw3DCircleVerticalX(x, y, z, axisLength, 1, 18, colours[yColor].green, 0)
		
		if getKeyState("q") then
			setElementRotation(theObject, rx, ry+rotateIncrement, rz)
			zColor = "hover"
		elseif getKeyState("e") then
			setElementRotation(theObject, rx, ry-rotateIncrement, rz)
			zColor = "hover"
		end
		draw3DCircleVerticalY(x, y, z, axisLength, 1, 18, colours[zColor].blue, 90)
	else
		-- left right
		local xx, xy, xz = getPositionFromElementOffset(theObject, -axisLength, 0, 0)
		local xx2, xy2, xz2 = getPositionFromElementOffset(theObject, axisLength, 0, 0)
		local squareX, squareY, squareZ = getPositionFromElementOffset(theObject, -axisLength-0.1, 0, 0)
		local squareX2, squareY2, squareZ2 = getPositionFromElementOffset(theObject, axisLength-0.1, 0, 0)
		
		local leftColourType = "normal"
		local rightColourType = "normal"
		if getKeyState("a") then
			leftColourType = "hover"
			
			local moveIncrement = 0.005
			if getKeyState(cameraOptions.key_fastMove) then
				moveIncrement = 0.005*2
			elseif getKeyState(cameraOptions.key_slowMove) then
				moveIncrement = 0.005/2
			end
			
			local x, y, z = getPositionFromElementOffset(theObject, moveIncrement, 0, 0)
			setElementPosition(theObject, x, y, z)
		elseif getKeyState("d") then
			rightColourType = "hover"
			
			local moveIncrement = 0.005
			if getKeyState(cameraOptions.key_fastMove) then
				moveIncrement = 0.005*2
			elseif getKeyState(cameraOptions.key_slowMove) then
				moveIncrement = 0.005/2
			end
			
			local x, y, z = getPositionFromElementOffset(theObject, -moveIncrement, 0, 0)
			setElementPosition(theObject, x, y, z)
		end
		
		dxDrawLine3D(xx, xy, xz, x, y, z, colours[rightColourType].red, 1, false)
		dxDrawLine3D(xx, xy, xz, squareX, squareY, squareZ, colours[rightColourType].red, 8, false)
		dxDrawLine3D(xx2, xy2, xz2, x, y, z, colours[leftColourType].red, 1, false)
		dxDrawLine3D(xx2, xy2, xz2, squareX2, squareY2, squareZ2, colours[leftColourType].red, 8, false)
		
		-- forward back
		local xx, xy, xz = getPositionFromElementOffset(theObject, 0, -axisLength, 0)
		local xx2, xy2, xz2 = getPositionFromElementOffset(theObject, 0, axisLength, 0)
		local squareX, squareY, squareZ = getPositionFromElementOffset(theObject, 0, -axisLength-0.1, 0)
		local squareX2, squareY2, squareZ2 = getPositionFromElementOffset(theObject, 0, axisLength-0.1, 0)
		
		local forwardColourType = "normal"
		local backwardColourType = "normal"
		if getKeyState("w") then
			forwardColourType = "hover"
			
			local moveIncrement = 0.005
			if getKeyState(cameraOptions.key_fastMove) then
				moveIncrement = 0.005*2
			elseif getKeyState(cameraOptions.key_slowMove) then
				moveIncrement = 0.005/2
			end
			
			local x, y, z = getPositionFromElementOffset(theObject, 0, -moveIncrement, 0)
			setElementPosition(theObject, x, y, z)
		elseif getKeyState("s") then
			backwardColourType = "hover"
			
			local moveIncrement = 0.005
			if getKeyState(cameraOptions.key_fastMove) then
				moveIncrement = 0.005*2
			elseif getKeyState(cameraOptions.key_slowMove) then
				moveIncrement = 0.005/2
			end
			
			local x, y, z = getPositionFromElementOffset(theObject, 0, moveIncrement, 0)
			setElementPosition(theObject, x, y, z)
		end
		
		dxDrawLine3D(xx, xy, xz, x, y, z, colours[forwardColourType].green, 1, false)
		dxDrawLine3D(xx, xy, xz, squareX, squareY, squareZ, colours[forwardColourType].green, 8, false)
		dxDrawLine3D(xx2, xy2, xz2, x, y, z, colours[backwardColourType].green, 1, false)
		dxDrawLine3D(xx2, xy2, xz2, squareX2, squareY2, squareZ2, colours[backwardColourType].green, 8, false)
		
		-- up down
		local xx, xy, xz = getPositionFromElementOffset(theObject, 0, 0, -axisLength)
		local xx2, xy2, xz2 = getPositionFromElementOffset(theObject, 0, 0, axisLength)
		local squareX, squareY, squareZ = getPositionFromElementOffset(theObject, 0, 0, -axisLength-0.1)
		local squareX2, squareY2, squareZ2 = getPositionFromElementOffset(theObject, 0, 0, axisLength-0.1)
		
		local upColourType = "normal"
		local downColourType = "normal"
		if getKeyState("e") then
			upColourType = "hover"
			
			local moveIncrement = 0.005
			if getKeyState(cameraOptions.key_fastMove) then
				moveIncrement = 0.005*2
			elseif getKeyState(cameraOptions.key_slowMove) then
				moveIncrement = 0.005/2
			end
			
			local x, y, z = getPositionFromElementOffset(theObject, 0, 0, moveIncrement)
			setElementPosition(theObject, x, y, z)
		elseif getKeyState("q") then
			downColourType = "hover"
			
			local moveIncrement = 0.005
			if getKeyState(cameraOptions.key_fastMove) then
				moveIncrement = 0.005*2
			elseif getKeyState(cameraOptions.key_slowMove) then
				moveIncrement = 0.005/2
			end
			
			local x, y, z = getPositionFromElementOffset(theObject, 0, 0, -moveIncrement)
			setElementPosition(theObject, x, y, z)
		end
		
		dxDrawLine3D(xx, xy, xz, x, y, z, colours[downColourType].blue, 1, false)
		dxDrawLine3D(xx, xy, xz, squareX, squareY, squareZ, colours[downColourType].blue, 8, false)
		dxDrawLine3D(xx2, xy2, xz2, x, y, z, colours[upColourType].blue, 1, false)
		dxDrawLine3D(xx2, xy2, xz2, squareX2, squareY2, squareZ2, colours[upColourType].blue, 8, false)
	end
end

function isMouseInPosition3D(x, y, z, size)
    if (not isCursorShowing()) then
        return false
    end

    local bx, by = getScreenFromWorldPosition(x, y, z)
    if not bx or not by then
        return false
    end

    local sx, sy = guiGetScreenSize()
    local mx, my = getCursorPosition()
    local mx, my = (mx * sx), (my * sy)

    local halfSize = size / 2
    return ((mx >= bx - halfSize and mx <= bx + halfSize) and (my >= by - halfSize and my <= by + halfSize))
end

function dxDrawCircle3D(x, y, z, radius, width, color)
	if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
		return false
	end

	local radius = radius or 1
	local width = width or 1
	local color = color or tocolor(255,255,255,150)
	
	for i=1, 18 do
		local pR1 =  (((i-1)*20) * 3.141592653 * 2)/360
		local pR2 =  ((i*20) * 3.141592653 * 2)/360
		local startX, startY = x + math.cos(pR1) * radius, y + math.sin(pR1) * radius
		local endX, endY = x + math.cos(pR2) * radius, y + math.sin(pR2) * radius
		dxDrawLine3D(startX, startY, z, endX, endY, z, color, width)
	end
	
	return true
end

function draw3DCircleVerticalY(x, y, z, radius, width, segments, color, rotationAngle)
    local angleIncrement = 2 * math.pi / segments
    local circlePoints = {}

    for i = 1, segments do
        local angle = angleIncrement * i + rotationAngle
        local cx = x + radius * math.cos(angle)
        local cy = y
        local cz = z + radius * math.sin(angle)
        table.insert(circlePoints, {cx, cy, cz})
    end

    -- Connect the points to form the circle
    for i = 1, segments do
        local nextIndex = i % segments + 1
        local currentPoint = circlePoints[i]
        local nextPoint = circlePoints[nextIndex]

        -- Draw line segment between current and next point
        dxDrawLine3D(currentPoint[1], currentPoint[2], currentPoint[3], nextPoint[1], nextPoint[2], nextPoint[3], color, width)
    end
end

function draw3DCircleVerticalX(x, y, z, radius, width, segments, color, rotationAngle)
    local angleIncrement = 2 * math.pi / segments
    local circlePoints = {}

    for i = 1, segments do
        local angle = angleIncrement * i + rotationAngle
        local cx = x
        local cy = y + radius * math.sin(angle)
        local cz = z + radius * math.cos(angle)
        table.insert(circlePoints, {cx, cy, cz})
    end

    -- Connect the points to form the circle
    for i = 1, segments do
        local nextIndex = i % segments + 1
        local currentPoint = circlePoints[i]
        local nextPoint = circlePoints[nextIndex]

        -- Draw line segment between current and next point
        dxDrawLine3D(currentPoint[1], currentPoint[2], currentPoint[3], nextPoint[1], nextPoint[2], nextPoint[3], color, width)
    end
end

function onHurt()
	if source == localPlayer and editingFurniture then
		cancelEvent()
	end
end
addEventHandler("onClientPlayerDamage", root, onHurt)