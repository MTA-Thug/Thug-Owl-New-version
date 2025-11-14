local cableMat = dxCreateTexture("files/cable.png")

setElementData(localPlayer, "placing:winch:veh", false, true)
setElementData(localPlayer, "controlling:vehicle", false, true)

puttingBack = {}

local sx, sy = guiGetScreenSize()
local syncerCheck = false
local winchSound = false

function drawWinchCables()
	local px, py, pz = getElementPosition(localPlayer)
	local nearbyVehs = getElementsWithinRange(px, py, pz, 75, "vehicle", getElementInterior(localPlayer), getElementDimension(localPlayer))
	if nearbyVehs then
		for k, v in pairs(nearbyVehs) do
			if getElementData(v, "winching") == true then
				local winchDummy = getElementData(v, "winchbumper")
				local winchPoint = getElementData(v, "winch:point")
				local winchVehicle = getElementData(winchPoint, "winch:vehicle")

				if isElement(winchPoint) and isElement(winchDummy) then
					--VISUAL CABLE
					local x, y, z = getElementPosition(winchPoint)
					local ox, oy, oz = getElementPosition(winchDummy)
					local offsetOX, offsetOY, offsetOZ = getPositionFromElementOffset(winchDummy, 0, 0, 0.2)
					local offsetX, offsetY, offsetZ = getPositionFromElementOffset(winchPoint, 0, -0.55, 0)
					dxDrawMaterialLine3D(offsetX, offsetY, offsetZ, offsetOX, offsetOY, offsetOZ, false, cableMat, 0.04666) -- draw the cable
					--VISUAL CABLE
					
					local controlPlayer = getElementData(v, "controlling:player")
					local dist = getDistanceBetweenPoints3D(x, y, z, ox, oy, oz) -- how far is the winch point from the winch dummy?
					
					-- CONTROLS AND MOVEMENT START
					if isElement(controlPlayer) and controlPlayer == localPlayer  then -- do i exist? is it me?												
						local ox, oy, oz = getElementPosition(winchDummy)
						local _, _, winchRot = getElementRotation(winchDummy)
						
						local x, y, z = getElementPosition(winchVehicle)
						local winchVehRotX, winchVehRotY, winchVehRotZ = getElementRotation(winchVehicle)
						local rotDiff = rotation_difference(winchVehRotZ, winchRot)
						local rot = findRotation(x, y, ox, oy)
												
						-- winch debug monitor
						--[[dxDrawText("Distance: "..dist, sx-255, sy-290, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
						dxDrawText("Veh Rot: "..winchVehRotZ, sx-255, sy-260, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
						dxDrawText("Winch Rot: "..winchRot, sx-255, sy-230, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
						dxDrawText("Rot Diff: "..rotDiff, sx-255, sy-200, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
						dxDrawText("Rot: "..rotDiff, sx-255, sy-170, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")]]
						
						if getKeyState(winchControlKey) then
							if not winchSound or not isElement(winchSound) then
								winchSound = playSound("files/winch.mp3", true)
								setSoundVolume(winchSound, 0.5)
							else
								
							end 
							
							if not syncerCheck then
								syncerCheck = getTickCount()
							end
							if getTickCount() - syncerCheck > 250 then
								syncerCheck = getTickCount()
								triggerServerEvent("winchVehicleSyncerCheckEv", localPlayer, localPlayer, winchVehicle, {x, y, z, winchVehRotX, winchVehRotY, winchVehRotZ})
							end
							
							if dist > 1 then
								local vx, vy, vz = ox - x, oy - y, oz - z
								setElementVelocity(winchVehicle, vx/(dist*50), vy/(dist*50), vz/(dist*50))

								if (rotDiff > 1) and dist > 1.2 then -- continue rotating until its aligned
									rc = ((rotDiff) - winchVehRotZ)
									if winchRot > winchVehRotZ then
										setElementAngularVelocity(winchVehicle, 0, 0, -(rc / 25000))
									else
										setElementAngularVelocity(winchVehicle, 0, 0, rc / 25000)
									end
								end
							else
								if not puttingBack[controlPlayer] then
									puttingBack[controlPlayer] = controlPlayer
									triggerServerEvent("putWinchCableBack", controlPlayer, false, false, false, v)
									
									local px, py, pz = getElementPosition(v)
									local vx, vy, vz = getElementPosition(winchVehicle)
									local sx = px - vx
									local sy = py - vy
									local sz = pz - vz
									
									local rotpX, rotpY, rotpZ = getElementRotation(v)
									local rotvX, rotvY, rotvZ = getElementRotation(winchVehicle)
									
									local t = math.rad(rotvX)
									local p = math.rad(rotvY)
									local f = math.rad(rotvZ)
									
									local ct = math.cos(t)
									local st = math.sin(t)
									local cp = math.cos(p)
									local sp = math.sin(p)
									local cf = math.cos(f)
									local sf = math.sin(f)

									local z = ct*cp*sz + (sf*st*cp + cf*sp)*sx + (-cf*st*cp + sf*sp)*sy
									local x = -ct*sp*sz + (-sf*st*sp + cf*cp)*sx + (cf*st*sp + sf*cp)*sy
									local y = st*sz - sf*ct*sx + cf*ct*sy
									
									local rotX = rotpX - rotvX
									local rotY = rotpY - rotvY
									local rotZ = rotpZ - rotvZ
									triggerServerEvent("glueVehicle", winchVehicle, v, x*-1, y*-1, z*-1.5, rotX, rotY, rotZ)
									
									setTimer ( function()
										puttingBack[controlPlayer] = nil
									end, 1000, 1 )
								end
							end
						else
							syncerCheck = false
							
							if winchSound and isElement(winchSound) then
								stopSound(winchSound)
							end
						end
					end
					
					-- add player distance check too....
					if (dist > maxWinchDistance or not isElementFrozen(v)) and not puttingBack[controlPlayer] then
						puttingBack[controlPlayer] = controlPlayer
						triggerServerEvent("putWinchCableBack", controlPlayer, false, false, false, v)
				
						setTimer ( function()
							puttingBack[controlPlayer] = nil
						end, 1000, 1 )
					end
					-- CONTROLS AND MOVEMENT END
				end
			end
		end
	end
	
	--VISUAL CABLE TO HAND START
	local nearbyPlayers = getElementsWithinRange(px, py, pz, 25, "player")
	if nearbyPlayers then
		for k, p in pairs(nearbyPlayers) do
			if getElementData(p, "placing:winch:veh") then
				local theVehicle = getElementData(p, "placing:winch:veh")
				local winchDummy = getElementData(theVehicle, "winchbumper")
				if winchDummy then
					local x2, y2, z2 = getElementPosition(winchDummy)
					local x, y, z = getPedBonePosition(p, 25)
					dxDrawMaterialLine3D (x, y, z, x2, y2, z2+0.2, false, cableMat, 0.04666)
					
					local dist = getDistanceBetweenPoints3D(x, y, z, x2, y2, z2)
					if (dist > maxWinchDistance or getPedOccupiedVehicle(p)) and not puttingBack[p] and p == localPlayer then
						puttingBack[p] = p
						triggerServerEvent("putWinchCableBack", p, false, false, false, theVehicle)
				
						setTimer ( function()
							puttingBack[p] = nil
						end, 1000, 1 )
					end
				end
			end
		end
	end
	--VISUAL CABLE TO HAND END
end
addEventHandler("onClientRender", root, drawWinchCables)

local placingWinch = false
local pos1 = nil

function startWinchPrompt(theWinch)
	local theVehicle = getElementAttachedTo(theWinch)
	local winching = getElementData(theWinch, "winching")
	local controlPlayer = getElementData(theVehicle, "controlling:player")
	
	if controlPlayer and controlPlayer ~= localPlayer then
		outputChatBox(someoneUsingText, 255, 0, 0) 
		exports.hud:sendBottomNotification(localPlayer, "Winch", someoneUsingText)
		
		return
	end
	
	if usingTMControls then
		if not exports["tm_controls"]:areControlsImported("tow-winch") then
			exports["tm_controls"]:importControlPack("tow-winch", controlsTable, "tm_winch")
		end
	end
	
	if winching == true then
		setElementData(theWinch, "winching", false, true)
		triggerServerEvent("putWinchCableBack", localPlayer, false, false, false, theVehicle)
		
		placingWinch = false
		
		syncerCheck = false -- cancel syncer check now
	else
		if not isElementFrozen(theVehicle) then
			exports.hud:sendBottomNotification(localPlayer, "Winch", handbrakeText)
			
			return
		end
		
		if usingTMControls then
			exports["tm_controls"]:showControlPack("tow-winch")
		end
		
		setTimer(function()
			placingWinch = true
		end, 100, 1)
		setElementData(theWinch, "winching", true, true)
		setElementData(localPlayer, "placing:winch:veh", theVehicle, true)
		
		triggerServerEvent("grabWinchCable", localPlayer, localPlayer)
	end
end
addEvent("startWinchPrompt", true)
addEventHandler("startWinchPrompt", root, startWinchPrompt)

function disableWinchingQuit()
	placingWinch = false
	
	if winchSound and isElement(winchSound) then
		stopSound(winchSound)
	end
	
	if usingTMControls then
		exports["tm_controls"]:removeControlPack("tow-winch")
	end
end
addEvent("disableWinchingQuit", true)
addEventHandler("disableWinchingQuit", root, disableWinchingQuit)

function addLabelOnClick(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
	if getElementData(localPlayer, "exclusiveGUI") then return end
	
	if button == "left" and state == "down" and placingWinch == true then
		if getPedOccupiedVehicle(localPlayer) then
			exports.hud:sendBottomNotification(localPlayer, "Winch", noVehicleText)
			
			return
		end
		
		local worldX = worldX
		local worldY = worldY
		local worldZ = worldZ
		
		local theVehicle = getElementData(localPlayer, "placing:winch:veh")
		local winchBumper = getElementData(theVehicle, "winchbumper")
		
		local x, y, z = getElementPosition(localPlayer)
		local dist = getDistanceBetweenPoints3D(x, y, z, worldX, worldY, worldZ)
		
		if dist < 2 then
			if clickedElement and getElementType(clickedElement) == "vehicle" then
				if clickedElement == theVehicle then
					return
				end
				
				triggerServerEvent("addWinchCable", localPlayer, localPlayer, clickedElement)
				
				placingWinch = false
				
				return
			elseif clickedElement and getElementType(clickedElement) == "ped" or clickedElement and getElementType(clickedElement) == "player" then
				exports.hud:sendBottomNotification(localPlayer, "Winch", noPersonText)
				
				return
			else
				exports.hud:sendBottomNotification(localPlayer, "Winch", noHereText)
				
				return
			end
		else
			exports.hud:sendBottomNotification(localPlayer, "Winch", tooFarText)
			
			return
		end
	end
end
addEventHandler("onClientClick", root, addLabelOnClick)