local caravanObjects = {}

addEventHandler("onClientElementStreamIn", root,
	function()
		if getElementType(source) == "vehicle" then
			--[[local shopID = getElementData(source, "vehicle_shop_id")
			if shopID then
				if tonumber(shopID) == 171 then
					if not caravanObjects[source] then
						createCaravanObject(source)
					end
				end
			end]]
			
			if getElementData(source, "parent:vehicle") then
				setElementAlpha(source, 0)
			end
			
			local theTruck = getElementData(source, "towed:by")
			if theTruck then
				attachTrailerToVehicle(theTruck, source)
			end
		end
	end
);

function createCaravanObject(theVehicle)
	caravanObjects[theVehicle] = createObject(1242, 0, 0, 0)
	
	attachElements(caravanObjects[theVehicle], theVehicle, 0, 0, 0, 0, 0, 180)
	setElementCollidableWith(caravanObjects[theVehicle], theVehicle, false)
	setElementCollidableWith(theVehicle, caravanObjects[theVehicle], false)
end

--[[function onAttach(vehicle)
	if caravanObjects[source] then
		local parent = getElementData(vehicle, "parent:vehicle")
		
		if parent then
			setElementCollidableWith(caravanObjects[source], parent, false)
			setElementCollidableWith(parent, caravanObjects[source], false)
		end
		
		setElementCollidableWith(caravanObjects[source], vehicle, false)
		setElementCollidableWith(vehicle, caravanObjects[source], false)
	end
end
addEventHandler("onClientTrailerAttach", getRootElement(), onAttach)

function moveTrailerDummy()
	local x, y, z = getVehicleModelDummyPosition(552, "trailer_attach")
	if setVehicleModelDummyPosition(552, "trailer_attach", x, y, z - 30) then
		outputDebugString("moved utility trailer attach point")
	end
end
addEventHandler("onClientResourceStart", resourceRoot, moveTrailerDummy)]]