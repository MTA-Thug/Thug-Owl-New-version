function replaceModels()
	grapplinghookTXD = engineLoadTXD("files/grapplinghook.txd")
	engineImportTXD(grapplinghookTXD, grapplinghookModelID)

	grapplinghookDFF = engineLoadDFF("files/grapplinghook.dff", grapplinghookModelID)
	engineReplaceModel(grapplinghookDFF, grapplinghookModelID)
	
	grapplinghookCOL = engineLoadCOL("files/grapplinghook.col", grapplinghookModelID)
	engineReplaceCOL(grapplinghookCOL, grapplinghookModelID)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceModels)

local grapplingGUIShow = false
local currentTick = nil
local dummyGrapple = nil
local grappling = false
local grappleDistance = 1

function triggerGrapplingHookGUI(theKey, oldValue, newValue)
	if getElementType(source) == "player" and source == localPlayer then
		if theKey == "equipped" and newValue == "grapplinghook" then
			if not grapplingGUIShow then
				currentTick = getTickCount()
				grapplingGUIShow = true
				addEventHandler("onClientRender", root, drawGrapplingLocation)
			end
		elseif theKey == "equipped" and newValue ~= "grapplinghook" then
			if grapplingGUIShow then
				stopGrappleGUI(true)
				setElementData(localPlayer, "grappling", false, true)
			end
		end
	end
end
addEventHandler("onClientElementDataChange", root, triggerGrapplingHookGUI)

local aimActive = false
function stopGrappleGUI(finished)
	--[[if aimActive then
		aimActive = false]]
		if finished then
			grapplingGUIShow = false
			removeEventHandler("onClientRender", root, drawGrapplingLocation)
		end
		
		if isElement(dummyGrapple) then
			destroyElement(dummyGrapple)
		end
		
		local target = getCameraTarget()
		if target ~= localPlayer then
			setCameraTarget(localPlayer)
		end
		grappleDistance = 1
		
		if not finished then
			if not grappling then
				--triggerServerEvent("startGrapplingHookAimAnimation", localPlayer, localPlayer, false)
			end
		end
		
		grappling = false
		
		aimActive = false
		if getElementData(localPlayer, "controls:toggled") == false then
			toggleControl("fire", true)
		end
	--end
end

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

local function isPlayerBusy()
	if getElementData(localPlayer, "showinv") == 1 then
		return true
	end
	if getElementData(localPlayer, "grappling") == true then
		return true
	end
end

function drawGrapplingLocation()
	local x, y, z = getElementPosition(localPlayer)
	local roofCheck = getRoofPosition(x, y, z)
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	if theVehicle then
		stopGrappleGUI(true)
	end
	
	if roofCheck then
		return
	end
	
	toggleControl("fire", false)
	
	if getKeyState("mouse2") then
		if isPlayerBusy() then
			stopGrappleGUI()
		else			
			toggleAllControls(false)
			
			aimActive = true
			
			if not isElement(dummyGrapple) then
				dummyGrapple = createObject(grapplinghookModelID, 0, 0, 0)
			end
			
			local z = z + 0.5
			local ox, oy, oz = getPositionFromElementOffset(localPlayer, 0, grappleDistance, 1000)
			local gz = getGroundPosition(ox, oy, oz)
			
			local currentColor = {255, 0, 0}
			
			if gz - z > 4 and gz - z < grapplingMaxHeight then
				currentColor = {0, 255, 0}
			else
				currentColor = {255, 0, 0}
			end
			
			dxDrawLine3D(x, y, z, ox, oy, gz+0.2, tocolor(currentColor[1], currentColor[2], currentColor[3]), 1)
			setElementPosition(dummyGrapple, ox, oy, gz+0.2)
			setElementRotation(dummyGrapple, 0, 0, getPedRotation(localPlayer)-90)
			setCameraMatrix(ox, oy, gz+10, ox, oy, gz)
			
			if getTickCount() - currentTick > 200 then
				if gz - z > 3.5 and gz - z < grapplingMaxHeight then
					if getKeyState("mouse1") then
						grappling = true
						local grx, gry, grz = getElementPosition(dummyGrapple)
						local grrx, grry, grrz = getElementRotation(dummyGrapple)
						local grPos = {grx, gry, grz, grrx, grry, grrz}
						setElementData(localPlayer, "grappling:gz", {x, y, getGroundPosition(getElementPosition(localPlayer))}, true)
						stopGrappleGUI()
						triggerServerEvent("startGrapplingHook", localPlayer, localPlayer, grPos)
					end
				end
			end
		end
	else
		toggleAllControls(true)
		
		if aimActive then
			stopGrappleGUI()
		end
	end
end

function playerPressedKey(button, press)
	if grapplingGUIShow then
		if (press) and button == "mouse_wheel_up" then
			if grappleDistance < 1.5 then
				grappleDistance = grappleDistance + 0.1
			end
		elseif (press) and button == "mouse_wheel_down" then
			if grappleDistance > 0.5 then
				grappleDistance = grappleDistance - 0.1
			end
		end
	end
end
addEventHandler("onClientKey", root, playerPressedKey)

function drawGrapplingLines()
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "grappling") then
			local x, y, z = getElementPosition(v)
			local hook = getElementData(v, "grappling:hook")
			if hook and isElement(hook) then
				local gz = getElementData(v, "grappling:gz")
				local hx, hy, hz = getElementPosition(hook)

				local rhx, rhy, rhz = getPedBonePosition(v, 25)
				local lhx, lhy, lhz = getPedBonePosition(v, 35)

				dxDrawLine3D(lhx, lhy, lhz, hx, hy, hz, tocolor ( 0, 0, 0, 255 ), 2)
				dxDrawLine3D(rhx, rhy, rhz, lhx, lhy, lhz, tocolor ( 0, 0, 0, 255 ), 2)
				dxDrawLine3D(rhx, rhy, rhz, lhx, lhy, lhz, tocolor ( 0, 0, 0, 255 ), 2)
				dxDrawLine3D(rhx, rhy, rhz, gz[1], gz[2], gz[3], tocolor ( 0, 0, 0, 255 ), 2)
			end
		end
	end
end
addEventHandler("onClientRender", root, drawGrapplingLines)