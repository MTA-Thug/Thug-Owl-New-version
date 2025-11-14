currentBlips = {}

function checkForTrackedVehicles()
	if currentPhoneNumber then
		local vehicles = getElementsByType("vehicle")
		
		if vehicles then
			for k, veh in pairs(vehicles) do
				local hasTracker = exports["item-system"]:hasItem(veh, vehicleTrackerItemID, tonumber(currentPhoneNumber))
				
				if hasTracker then
					if currentBlips[veh] then
						destroyElement(currentBlips[veh])
						currentBlips[veh] = nil
					end
					
					if getElementInterior(veh) ~= 0 or getElementDimension(veh) ~= 0 then
						if currentBlips[veh] then
							destroyElement(currentBlips[veh])
							currentBlips[veh] = nil
						end
						
						local theInterior = exports["interior-system"]:findParent(veh, getElementDimension(veh))
						if theInterior then
							interiorEntrance = getElementData(theInterior, "entrance")
							if interiorEntrance then
								currentBlips[veh] = createBlip(interiorEntrance[1], interiorEntrance[2], interiorEntrance[3], 2, 2, 255, 255, 255, 255)
								setElementData(currentBlips[veh], "thevehicle", veh)
							end
						end
					else
						currentBlips[veh] = createBlipAttachedTo(veh, 2, 2, 255, 255, 255, 255)
						setElementData(currentBlips[veh], "thevehicle", veh)
					end
				else
					if currentBlips[veh] then
						destroyElement(currentBlips[veh])
						currentBlips[veh] = nil
					end
				end
			end
		end
	end
end