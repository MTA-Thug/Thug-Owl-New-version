function isVehicleOffroader(theVehicle)	
	return false
end

function setOffroadHandling(theVehicle, newState, libID, vtype, rain)	
	if theVehicle and newState then
		local currentState = newState
		if isElement(theVehicle) then			
			local theHandlingTable = getElementData(theVehicle, "handling:line")
			
			if theHandlingTable then
				--iprint(theHandlingTable.tractionMultiplier)
				
				local ogTraction = theHandlingTable.tractionMultiplier
				
				if ogTraction then
					if getResourceFromName("shader_snow_ground") and getResourceState(getResourceFromName("shader_snow_ground")) == "running" then 
						local hasSnowTires = exports["item-system"]:hasItem(theVehicle, 212)
						
						if not hasSnowTires then
							ogTraction = ogTraction - 0.3
						end
					end
					
					if rain and offroadAbility then
						newTraction = ogTraction / (1.5 * tractionFactorMultiplier)
					elseif rain then
						newTraction = ogTraction / (2.4 * tractionFactorMultiplier)
					else
						newTraction = ogTraction / (2 * tractionFactorMultiplier)
					end
				
					if currentState == "offroad" then
						setVehicleHandling(theVehicle, "tractionMultiplier", newTraction)
						--print("Set offroad handling")
					else
						--print("Set road handling")
						if rain then
							setVehicleHandling(theVehicle, "tractionMultiplier", ogTraction/(1.25*tractionFactorMultiplier))
						else
							setVehicleHandling(theVehicle, "tractionMultiplier", ogTraction)
						end
					end
				end
			end
		end
	end
end
addEvent("setOffroadHandling", true)
addEventHandler("setOffroadHandling", root, setOffroadHandling)