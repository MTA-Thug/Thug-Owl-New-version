vehicleCategories = {
	["4x4"] = {
		[80006] = true,
	}
}

customVehicleParts = {
	--custom parts
	[1] = {longName = "4x4 Winch Bumper", name="Winch Bumper", fits={[80006]=true, [579]=true, [80011]=true, [80012]=true, [80011]=true, [80012]=true, [80021]=true, [80022]=true, [80026]=true, [80113]=true}, modelID = 20007, partType = "frontbumper", collisions=false},
	[2] = {longName = "Police Push Bar", name="Push Bar", modelID = 20001, partType = "frontbumper", collisions=false},
	[3] = {longName = "Bush Guard", name="Bush Guard", fits={[80006]=true, [579]=true, [80011]=true, [80012]=true, [80021]=true, [80022]=true, [80026]=true, [80113]=true}, modelID = 20002, partType = "frontbumper", collisions=false},
	[4] = {longName = "Pickup Roll Bar", name="Roll Bar", fits={[579]=true, [80011]=true, [80012]=true, [80026]=true, [80113]=true}, modelID = 20003, partType = "rollbar", collisions=false},
	[5] = {longName = "4x4 Snorkel", name="Snorkel", fits={[80006]=true, [579]=true, [80011]=true, [80012]=true, [80021]=true, [80022]=true, [80026]=true, [80113]=true}, modelID = 20004, partType = "snorkel", collisions=false},
	[6] = {longName = "4x4 Spare Wheel", name="Spare Wheel", fits={[80006]=true, [579]=true, [80011]=true, [80012]=true, [80021]=true, [80022]=true, [80026]=true}, modelID = 20005, partType = "sparewheel", collisions=false, allowRotations=true},
	[7] = {longName = "Tow Hitch Kit", name="Tow Hitch", fits={[80006]=true, [579]=true, [80011]=true, [80012]=true, [80026]=true, [80087]=true, [80021]=true, [80022]=true, [80025]=true, [80113]=true, [578]=true, [490]=true}, modelID = 20006, partType = "towhitch", collisions=false},
	[8] = {longName = "Yellow & Black Taxi Light", name="Taxi Light", modelID = 19308, partType = "taxilight", collisions=false},
	[9] = {longName = "Black & White Taxi Light", name="Taxi Light", modelID = 19309, partType = "taxilight", collisions=false},
	[10] = {longName = "White & Black Taxi Light", name="Taxi Light", modelID = 19310, partType = "taxilight", collisions=false},
	[11] = {longName = "Black & Yellow Taxi Light", name="Taxi Light", modelID = 19311, partType = "taxilight", collisions=false, allowRotations=true},
	[12] = {longName = "Pizza Box", name="Pizza Box", modelID = 20008, partType = "pizzabox", collisions=false, allowRotations=false},
}

customPartSlots = {
	["frontbumper"] = true,
	["rollbar"] = true,
	["snorkel"] = true,
	["sparewheel"] = true,
	["towhitch"] = true,
	["taxilight"] = true,
	["pizzabox"] = true,
}

function getVehiclePartName(partID)
	if partID and tonumber(partID) and customVehicleParts[tonumber(partID)] then
		return customVehicleParts[tonumber(partID)].longName
	else
		return false
	end
end

function getVehiclePartSlot(partID)
	if partID and tonumber(partID) and customVehicleParts[tonumber(partID)] then
		return customVehicleParts[tonumber(partID)].partType
	else
		return false
	end
end

function canVehicleAcceptPart(theVehicle, theSlot)
	if theVehicle and theSlot then
		local vehUpgrades = getElementData(theVehicle, "custom:upgrades")
		if vehUpgrades then
			if vehUpgrades[theSlot] then
				return false
			else
				return true
			end
		else
			return true
		end
	end
end

function doesVehicleHavePartOnSlot(theVehicle, theSlot)
	if theVehicle and theSlot then
		local vehUpgrades = getElementData(theVehicle, "custom:upgrades")
		local partElement = false
		local partModel = false
		
		if vehUpgrades then
			if vehUpgrades[theSlot] then
				local attachedElements = getAttachedElements(theVehicle)
				if attachedElements then
					for k, v in pairs(attachedElements) do
						if getElementData(v, "custom:upgrades:slot") == theSlot then
							partElement = v
							partModel = getElementData(v, "custom:upgrades:model")
							break
						end
					end
				end
				
				return true, partElement, partModel
			end
		end
	end
	
	return false
end

function getCustomVehicleParts()
	return customVehicleParts
end