spawnedEquipment = {}
equipmentUsing = {}

function useGymEquipmentFunction(thePlayer, theEquipment)
	if thePlayer and theEquipment then
		if equipmentUsing[theEquipment] then
			outputChatBox("Este equipo se encuentra actualmente en uso.", thePlayer, 255, 0, 0)
			return
		end
		
		local equipmentType = getElementData(theEquipment, "gym:type") 
		
		if equipmentType then
			if equipmentType == "bike" then
				useGymBike(thePlayer, theEquipment)
			elseif equipmentType == "treadmill" then
				useGymTreadmill(thePlayer, theEquipment)
			elseif equipmentType == "bench" then
				useGymBench(thePlayer, theEquipment)
			else
				return
			end
			
			setElementData(thePlayer, "gym:using", theEquipment, true)
		end
	end
end
addEvent("useGymEquipment", true)
addEventHandler("useGymEquipment", root, useGymEquipmentFunction)

function leaveGymEquipmentFunction(thePlayer, theEquipment)
	if thePlayer and theEquipment then
		ods("Leave gym")
		
		detachElements(thePlayer, theEquipment)
		setPedAnimation(thePlayer)
		
		equipmentUsing[theEquipment] = nil
		
		local equipmentType = getElementData(theEquipment, "gym:type")
		if equipmentType == "bike" then
			local x, y, z = getPositionFromElementOffset(theEquipment, 1, 0, 1)
			setElementPosition(thePlayer, x, y, z)
		elseif equipmentType == "treadmill" then
			local x, y, z = getPositionFromElementOffset(theEquipment, -1, 0, 1)
			setElementPosition(thePlayer, x, y, z)
		elseif equipmentType == "bench" then
			local x, y, z = getPositionFromElementOffset(theEquipment, -1, 0, 1)
			setElementPosition(thePlayer, x, y, z)
		end
		
		if liftTimers[thePlayer] then
			if isTimer(liftTimers[thePlayer]) then
				killTimer(liftTimers[thePlayer])
			end
			
			liftTimers[thePlayer] = nil
		end
		
		if liftWeights[thePlayer] then
			if isElement(liftWeights[thePlayer]) then
				destroyElement(liftWeights[thePlayer])
			end
			
			liftWeights[thePlayer] = nil
		end
		
		setElementData(thePlayer, "gym:using", false, true)
	end
end
addEvent("leaveGymEquipment", true)
addEventHandler("leaveGymEquipment", root, leaveGymEquipmentFunction)

function useGymBike(thePlayer, theBike, value)
	local rx, ry, rz = getElementRotation(theBike)
	
	if not value then
		equipmentUsing[theBike] = thePlayer
		
		setElementRotation(thePlayer, 0, 0, rz-180)
		attachElements(thePlayer, theBike, 0, 0.55, 1.1)
		
		setPedAnimation(thePlayer, "gymnasium", "gym_bike_still", -1, true, true, false, false, 0, false)
	else
		if value == 0 then
			setPedAnimation(thePlayer, "gymnasium", "gym_bike_still", -1, true, true, false, false, 0, false)
		elseif value == 1 then
			setPedAnimation(thePlayer, "gymnasium", "gym_bike_pedal", -1, true, true, false, false, 0, false)
		elseif value == 2 then
			setPedAnimation(thePlayer, "gymnasium", "gym_bike_slow", -1, true, true, false, false, 0, false)
		elseif value == 3 then		
			setPedAnimation(thePlayer, "gymnasium", "gym_bike_fast", -1, true, true, false, false, 0, false)
		end
	end
end
addEvent("useGymBikeEvent", true)
addEventHandler("useGymBikeEvent", root, useGymBike)

function useGymTreadmill(thePlayer, theTreadmill, value)
	local rx, ry, rz = getElementRotation(theTreadmill)
	
	if not value then
		equipmentUsing[theTreadmill] = thePlayer
		
		setElementRotation(thePlayer, 0, 0, rz)
		attachElements(thePlayer, theTreadmill, 0, -0.2, 1.1)
		
		setPedAnimation(thePlayer)
	else
		if value == 0 then
			setPedAnimation(thePlayer)
		elseif value == 1 then
			setPedAnimation(thePlayer, "gymnasium", "gym_tread_walk", -1, true, true, false, false, 0, false)
		elseif value == 2 then
			setPedAnimation(thePlayer, "gymnasium", "gym_tread_jog", -1, true, true, false, false, 0, false)
		elseif value == 3 then		
			setPedAnimation(thePlayer, "gymnasium", "gym_tread_sprint", -1, true, true, false, false, 0, false)
		end
	end
end
addEvent("useGymTreadmillEvent", true)
addEventHandler("useGymTreadmillEvent", root, useGymTreadmill)

liftTimers = {}
liftWeights = {}

function useGymBench(thePlayer, theBench, value)
	local x, y, z = getElementPosition(theBench)
	local rx, ry, rz = getElementRotation(theBench)
	
	if not value then
		equipmentUsing[theBench] = thePlayer
		
		liftWeights[thePlayer] = createObject(2913, x, y, z+1, rx, 90, rz)
		exports.pAttach:attach(liftWeights[thePlayer], thePlayer, "weapon", 0, 0, -0.1)
		 
		setElementRotation(thePlayer, 0, 0, rz)
		attachElements(thePlayer, theBench, 0, -0.2, 1.1)
		
		setPedAnimation(thePlayer, "benchpress", "gym_bp_down", -1, false, true, false, true, 0, false)
		
		liftTimers[thePlayer] = setTimer(function()
			useGymBench(thePlayer, theBench, 2)
		end, 2000, 1)
	elseif value == 1 then
		setPedAnimation(thePlayer, "benchpress", "gym_bp_down", -1, false, true, false, true, 0, false)
		
		liftTimers[thePlayer] = setTimer(function()
			useGymBench(thePlayer, theBench, 2)
		end, 2000, 1)
	elseif value == 2 then
		local randomAnim = math.random(1, 3)
			
		if randomAnim == 1 then
			setPedAnimation(thePlayer, "benchpress", "gym_bp_up_a", -1, false, true, false, true, 0, false)
		elseif randomAnim == 2 then
			setPedAnimation(thePlayer, "benchpress", "gym_bp_up_b", -1, false, true, false, true, 0, false)
		elseif randomAnim == 3 then
			setPedAnimation(thePlayer, "benchpress", "gym_bp_up_smooth", -1, false, true, false, true, 0, false)
		end
		
		liftTimers[thePlayer] = setTimer(function()
			useGymBench(thePlayer, theBench, 1)
		end, 2000, 1)
	end
end
addEvent("useGymBenchEvent", true)
addEventHandler("useGymBenchEvent", root, useGymBench)