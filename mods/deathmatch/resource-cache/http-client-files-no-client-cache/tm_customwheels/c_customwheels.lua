renderWheelVehicles = {}

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

spawnedWheels = {
	["wheel_rf_dummy"] = {},
	["wheel_lf_dummy"] = {},
	["wheel_rb_dummy"] = {},
	["wheel_lb_dummy"] = {},
	["wheel01"] = {},
	["wheel02"] = {},
}

addEventHandler("onClientPreRender", root,
function()
	for veh in pairs(renderWheelVehicles) do
		if veh and isElement(veh) and isElementStreamedIn(veh) and isElementOnScreen(veh) then
			local customWheelID = getElementData(veh, "wheelID")
			
			if customWheelID and tonumber(customWheelID) and tonumber(customWheelID) > 0 and customWheelTypes[tonumber(customWheelID)] then
				for v in pairs(getVehicleComponents(veh)) do
					local x, y, z = getVehicleComponentPosition(veh, v, "parent")
                    local rx, ry, rz = getVehicleComponentRotation(veh, v, "parent")
					
					if spawnedWheels[v] and not spawnedWheels[v][veh] then
						local dummyType = v
						if dummyType == "wheel01" then
							dummyType = "wheel_lb_dummy"
						elseif dummyType == "wheel02" then
							dummyType = "wheel_rb_dummy"
						end
						
						local handling = getVehicleHandling(veh)
						
						if customWheelTypes[customWheelID].modelID2 then
							if getVehicleType(veh) and getVehicleType(veh) == "Automobile" then
								if handling and handling["driveType"] == "fwd" then
									if dummyType == "wheel_rf_dummy" or dummyType == "wheel_lf_dummy" or dummyType == "wheel_front" then
										modelID = customWheelTypes[customWheelID].modelID
									else
										modelID = customWheelTypes[customWheelID].modelID2
									end
								elseif handling and handling["driveType"] == "awd" then
									modelID = customWheelTypes[customWheelID].modelID
								else
									if dummyType == "wheel_rf_dummy" or dummyType == "wheel_lf_dummy" or dummyType == "wheel_front" then
										modelID = customWheelTypes[customWheelID].modelID2
									else
										modelID = customWheelTypes[customWheelID].modelID
									end
								end
							else
								if dummyType == "wheel_rf_dummy" or dummyType == "wheel_lf_dummy" or dummyType == "wheel_front" then
									modelID = customWheelTypes[customWheelID].modelID2
								else
									modelID = customWheelTypes[customWheelID].modelID
								end
							end
						else
							modelID = customWheelTypes[customWheelID].modelID
						end
						
						if editWheelID then
							modelID = customWheelTypes[editWheelID].modelID
						end

						local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(modelID))
						if mod then
							objectID = mod.base_id
						else
							objectID = modelID
						end
						
						spawnedWheels[v][veh] = createObject(objectID, 0, 0, 0)
						if mod then
							setElementData(spawnedWheels[v][veh], "objectID", modelID)
						end
						
						setVehicleComponentVisible(veh, v, false)
						setElementCollisionsEnabled(spawnedWheels[v][veh], false)
					elseif spawnedWheels[v] and spawnedWheels[v][veh] then
						local isVisible = getVehicleComponentVisible(veh, v) -- gets if it is visible or not
						if (isVisible == true) then
							setVehicleComponentVisible(veh, v, false)
						end 
						
						local dummyType = v
						if dummyType == "wheel01" then
							dummyType = "wheel_lb_dummy"
						elseif dummyType == "wheel02" then
							dummyType = "wheel_rb_dummy"
						end
						
						if getElementDimension(spawnedWheels[v][veh]) ~= getElementDimension(veh) then -- work around for travelling through interiors
							setElementInterior(spawnedWheels[v][veh], getElementInterior(veh))
							setElementDimension(spawnedWheels[v][veh], getElementDimension(veh))
						
							if v == "wheel01" then
								x = x - 1
							elseif v == "wheel02" then
								x = x + 1
							end
						end
						
						if v == "wheel01" then
							x = x - 0.3
						elseif v == "wheel02" then
							x = x + 0.3
						end
						
						local angle = 0
						local wheelData = getElementData(veh, "wheelData") or {}						
						if editingVehicle and editingVehicle == veh then
							if string.match(v, "rf") or string.match(v, "lf") then
								angle = 0 + frontCamberEdit
								offset = 0 + frontOffsetEdit
								width = 0.9 + frontWidthEdit
								size = 0.7 + frontSizeEdit
							elseif string.match(v, "rb") or string.match(v, "lb") then
								angle = 0 + rearCamberEdit
								offset = 0 + rearOffsetEdit
								width = 0.9 + rearWidthEdit
								size = 0.7 + rearSizeEdit
							end
						else
							if wheelData and wheelData["camber_front"] then -- check at least one exists
								if string.match(v, "rf") or string.match(v, "lf") then
									angle = wheelData["camber_front"]+0
									width = wheelData["width_front"]+0.9
									size = wheelData["size_front"]+0.7
									offset = wheelData["offset_front"]+0
								elseif string.match(v, "rb") or string.match(v, "lb") then
									angle = wheelData["camber_rear"]+0
									width = wheelData["width_rear"]+0.9
									size = wheelData["size_rear"]+0.7
									offset = wheelData["offset_rear"]+0
								end
							else
								if string.match(v, "rf") or string.match(v, "lf") then
									angle = 0
									width = 0.9
									size = 0.7
									offset = 0
								elseif string.match(v, "rb") or string.match(v, "lb") then
									angle = 0
									width = 0.9
									size = 0.7
									offset = 0
								end
							end
						end
						
						if string.match(v, "lb") then
							offset = -offset
						elseif string.match(v, "lf") then
							offset = -offset
						end
						
						local sx, sy, sz = getObjectScale(spawnedWheels[v][veh])
						if sx ~= width or (sy ~= size+0.03 or sz ~= size+0.03) then
							setObjectScale(spawnedWheels[v][veh], width, size+0.03, size+0.03)
						end
						
						if not z then return false end
						attachElements(spawnedWheels[v][veh], veh, x + offset, y, z+((getElementDistanceFromCentreOfMassToBaseOfModel(spawnedWheels[v][veh])*sz*1.1)-getElementDistanceFromCentreOfMassToBaseOfModel(spawnedWheels[v][veh])*sz), rx, -angle, rz)
					end
				end
			else
				for v in pairs (getVehicleComponents(veh)) do
					local isVisible = getVehicleComponentVisible(veh, v) -- gets if it is visible or not
					
					if (not isVisible) then
						setVehicleComponentVisible(veh, v, true)
					end 
				end
			end
		end
	end
end)

function startResource()
	local nearbyVehicles = getElementsWithinRange(Vector3(getElementPosition(localPlayer)), 150, "vehicle")
	for k, v in pairs(nearbyVehicles) do
		local wheelID = getElementData(v, "wheelID")
		if isElementStreamedIn(v) and wheelID and wheelID > 0 then
			renderWheelVehicles[v] = v
		end
	end
end
addEventHandler("onClientResourceStart", root, startResource)

function streamOut()
	local wheelID = getElementData(source, "wheelID")
	if (getElementType(source)=="vehicle") and wheelID and wheelID > 0 then
		removeWheelObjects(source)
	end
end
addEventHandler("onClientElementStreamOut", root, streamOut)

function streamIn()
	local wheelID = getElementData(source, "wheelID")
	if (getElementType(source)=="vehicle") and wheelID and wheelID > 0 then
		renderWheelVehicles[source] = source
	end
end
addEventHandler("onClientElementStreamIn", root, streamIn)

function elementDestroy()
	local wheelID = getElementData(source, "wheelID")
	if (getElementType(source)=="vehicle") and wheelID and wheelID > 0 then
		if renderWheelVehicles[source] then
			removeWheelObjects(source)
		end
	end
end
addEventHandler("onClientElementDestroy", root, elementDestroy)

function removeWheelObjects(theVehicle)
	if renderWheelVehicles[theVehicle] then
		if spawnedWheels["wheel_rf_dummy"][theVehicle] then
			destroyElement(spawnedWheels["wheel_rf_dummy"][theVehicle]) 
			spawnedWheels["wheel_rf_dummy"][theVehicle] = nil
			setVehicleComponentVisible(theVehicle, "wheel_rf_dummy", true)
		end
		if spawnedWheels["wheel_lf_dummy"][theVehicle] then
			destroyElement(spawnedWheels["wheel_lf_dummy"][theVehicle]) 
			spawnedWheels["wheel_lf_dummy"][theVehicle] = nil
			setVehicleComponentVisible(theVehicle, "wheel_lf_dummy", true)
		end
		if spawnedWheels["wheel_rb_dummy"][theVehicle] then
			destroyElement(spawnedWheels["wheel_rb_dummy"][theVehicle]) 
			spawnedWheels["wheel_rb_dummy"][theVehicle] = nil
			setVehicleComponentVisible(theVehicle, "wheel_rb_dummy", true)
		end
		if spawnedWheels["wheel_lb_dummy"][theVehicle] then
			destroyElement(spawnedWheels["wheel_lb_dummy"][theVehicle]) 
			spawnedWheels["wheel_lb_dummy"][theVehicle] = nil
			setVehicleComponentVisible(theVehicle, "wheel_lb_dummy", true)
		end
		if spawnedWheels["wheel01"][theVehicle] then
			destroyElement(spawnedWheels["wheel01"][theVehicle]) 
			spawnedWheels["wheel01"][theVehicle] = nil
			setVehicleComponentVisible(theVehicle, "wheel01", true)
		end
		if spawnedWheels["wheel02"][theVehicle] then
			destroyElement(spawnedWheels["wheel02"][theVehicle]) 
			spawnedWheels["wheel02"][theVehicle] = nil
			setVehicleComponentVisible(theVehicle, "wheel02", true)
		end
		
		renderWheelVehicles[theVehicle] = nil
	end
end

function dataChange(theKey, oldValue, newValue)
    if (getElementType(source) == "vehicle") and (theKey == "wheelID") then
		if newValue and tonumber(newValue) and customWheelTypes[tonumber(newValue)] then
			removeWheelObjects(source)
			
			renderWheelVehicles[source] = source
		else
			removeWheelObjects(source)
		end
    end
end
addEventHandler("onClientElementDataChange", root, dataChange)