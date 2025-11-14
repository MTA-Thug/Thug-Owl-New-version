function fitPartToVehicle(thePlayer, theVehicle, partID, ox, oy, oz, orx, ory, orz, scale)
	if thePlayer and theVehicle and tonumber(partID) and tonumber(ox) and tonumber(oy) and tonumber(oz) and tonumber(scale) then
		local thePart = customVehicleParts[tonumber(partID)]
		if thePart then
			if exports["item-system"]:takeItem(thePlayer, 333, tonumber(partID)) then
				if not canVehicleAcceptPart(theVehicle, thePart.partType) then
					exports.hud:sendBottomNotification(thePlayer, "Parte Vehiculo", "Ya hay una parte en este espacio.")
					return
				end
				
				local vehUpgrades = getElementData(theVehicle, "custom:upgrades")
				if not vehUpgrades then
					vehUpgrades = {}
				end
				
				vehUpgrades[thePart.partType] = {id=partID, slot=thePart.partType, ox=ox, oy=oy, oz=oz, orx=orx, ory=ory, orz=orz, scale=scale}
				
				setElementData(theVehicle, "custom:upgrades", vehUpgrades)
				
				local partName = customVehicleParts[partID].longName
				triggerEvent("sendAme", thePlayer, "adapta un "..partName.." al vehículo.")
				
				reloadVehicleParts(theVehicle)
				
				exports['vehicle']:saveVehicle(theVehicle, true)
			end
		end
	end
end
addEvent("fitPartToVehicle", true)
addEventHandler("fitPartToVehicle", root, fitPartToVehicle)

function reloadVehicleParts(theVehicle)
	if theVehicle then		
		local vehUpgrades = getElementData(theVehicle, "custom:upgrades")
		if vehUpgrades then
			for k, v in pairs(vehUpgrades) do
				local thePart = customVehicleParts[tonumber(v.id)]
				if thePart then
					if customPartSlots[thePart.partType] then
						local vehiclePart = createObject(1337, 0, 0, 0, 0, 0, 0)
						
						if exports.newmodels:isCustomModID(tonumber(thePart.modelID)) then
							setElementData(vehiclePart, "objectID", thePart.modelID)
						else
							setElementModel(vehiclePart, thePart.modelID)
						end
						
						if thePart.collisions then
							setElementCollisionsEnabled(vehiclePart, true)
						else
							setElementCollisionsEnabled(vehiclePart, false)
						end

						setElementInterior(vehiclePart, getElementInterior(theVehicle))
						setElementDimension(vehiclePart, getElementDimension(theVehicle))
						
						local ox = tonumber(v.ox)
						local oy = tonumber(v.oy)
						local oz = tonumber(v.oz)
						local orx = tonumber(v.orx) or 0 
						local ory = tonumber(v.ory) or 0 
						local orz = tonumber(v.orz) or 0
						local scale = tonumber(v.scale)
						
						local yo = attachElements(vehiclePart, theVehicle, ox, oy, oz, orx, ory, orz)
						setObjectScale(vehiclePart, scale)
						
						setElementData(vehiclePart, "custom:upgrades:slot", thePart.partType)
						setElementData(vehiclePart, "custom:upgrades:model", thePart.modelID)
					end
				end
			end
		end
	end
end

function reloadOnStart()
	local vehicles = getElementsByType("vehicle")
	if vehicles then
		for k, v in pairs(vehicles) do
			if getElementData(v, "custom:upgrades") then
				reloadVehicleParts(v)
			end
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, reloadOnStart)

function removeVehiclePart(thePlayer, theVehicle, partSlot)
	local vehUpgrades = getElementData(theVehicle, "custom:upgrades")
	
	vehUpgradeID = tonumber(vehUpgrades[partSlot].id)
	vehUpgrades[partSlot] = nil
	
	if customPartSlots[partSlot] then
		local attachedElements = getAttachedElements(theVehicle)
		if attachedElements then
			for k, v in pairs(attachedElements) do
				if getElementData(v, "custom:upgrades:slot") == partSlot then
					destroyElement(v)
					break
				end
			end
		end
	end
	
	local partName = customVehicleParts[vehUpgradeID].longName
	triggerEvent("sendAme", thePlayer, "Remueve "..partName.." del vehiculo.")

	setElementData(theVehicle, "custom:upgrades", vehUpgrades)
	
	exports['vehicle']:saveVehicle(theVehicle, true)
	
	return true
end
addEvent("removeVehiclePart", true)
addEventHandler("removeVehiclePart", root, removeVehiclePart)

function checkVehiclePartInterior(newInterior)
	if getElementType(source) == "vehicle" then
		local attachedElements = getAttachedElements(source)
		local currentDim = getElementDimension(source)
		if attachedElements and #attachedElements > 0 then
			local theVehicle = source
			for k, v in pairs(attachedElements) do
				setTimer(function()
					local theVehicle = theVehicle
					local currentInt = getElementInterior(theVehicle)
					local currentDim = getElementDimension(theVehicle)
					
					setElementInterior(v, currentInt)
					setElementDimension(v, currentDim)
				end, 100, 1)
			end
		end
	end
end
addEventHandler("onElementInteriorChange", root, checkVehiclePartInterior)

addEventHandler("onElementDestroy", getRootElement(), function ()
	if getElementType(source) == "vehicle" then
		local attachedElements = getAttachedElements(source)
		if attachedElements then
			for k, v in pairs(attachedElements) do
				if isElement(v) and getElementType(v) == "object" then
					destroyElement(v)
				end
			end
		end
	end
end)