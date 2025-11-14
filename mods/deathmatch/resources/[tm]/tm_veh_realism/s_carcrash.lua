function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

local __temp = createObject(2000, 0, 0, 0)
setElementAlpha(__temp, 0)
setElementCollisionsEnabled(__temp, false)

function xyzFromDirection(dir, distance)
    setElementRotation(__temp, 0, 0, dir)
    return getPositionFromElementOffset(__temp, 0, distance, 0)
end

function crashThroughWindow(thePlayer, force)
	if thePlayer then
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		
		if theVehicle then
			setVehiclePanelState(theVehicle, 4, 3)
		end
		
		removePedFromVehicle(thePlayer)
		local px, py, pz = getElementPosition(thePlayer)
		setElementPosition(thePlayer, px, py, pz + 3)
		
		setPedAnimation(thePlayer, "CRACK", "crckdeth2", 10000, true, false, false)
		
		local rx, ry, rz = getElementRotation(thePlayer)
		local vx, vy, vz = xyzFromDirection(rz, 0.6)
		setElementVelocity(thePlayer, vx, vy, vz + 0.00001 * force)
		
		--setElementData(thePlayer, "injuriedanimation", true, true)
	end
end
addEvent("crashThroughWindow", true)
addEventHandler("crashThroughWindow", root, crashThroughWindow)

function bikeDmgMult(loss)
	if randomlyKillEngineLowHealth then
		local vehHealth = getElementHealth(source)
		if vehHealth < 500 then
			local randomChance = math.random(1, 5)
			if randomChance == 1 then
				-- add key/engine data stuff
				setVehicleEngineState(source, false)
			end
		end
	end
	
	if advancedBikeDamage then
		if getVehicleType(source) == "Bike" or getVehicleType(source) == "Quadbike" then			
			local occupants = getVehicleOccupants(source)
			--if occupants and #occupants > 0 and not getElementData(source, "crashed") then
			if not getElementData(source, "crashed") then
				setElementData(source, "crashed", true)
				
				loss = loss * 5
				
				local currHealth = getElementHealth(source)
				if currHealth - loss > 351 then
					setElementHealth(source, currHealth - loss)
				else
					setElementHealth(source, 350)
				end
				
				if loss > 500 then
					local frontLeft, rearLeft, frontRight, rearRight = getVehicleWheelStates ( source )
					local randomWheels = math.random(1, 2)
					
					if randomWheels == 1 and rearLeft ~= 2 then
						setVehicleWheelStates(source, frontLeft, 1, frontRight, 1)
					elseif randomWheels == 2 and frontLeft ~= 2 then
						setVehicleWheelStates(source, 1, rearLeft, 1, rearLeft)				
					end
				elseif loss > 700 then
					local frontLeft, rearLeft, frontRight, rearRight = getVehicleWheelStates ( theVehicle )
					local randomWheels = math.random(1, 2)
					
					if randomWheels == 1 then
						setVehicleWheelStates(source, frontLeft, 2, frontRight, 2)
					elseif randomWheels == 2 then
						setVehicleWheelStates(source, 2, rearLeft, 2, rearLeft)				
					end
				end
				
				setTimer(function(theVeh)
					setElementData(theVeh, "crashed", false)
				end, 1000, 1, source)
				
				cancelEvent()
			end
		end
	end
end
addEventHandler("onVehicleDamage", root, bikeDmgMult)