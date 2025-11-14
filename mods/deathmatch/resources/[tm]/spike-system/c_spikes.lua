-- Nando  07/01/2022

function hitSpikesOnGround(theElement, matchingDimension)

	if theElement and isElement(theElement)
	and ((getElementType(theElement) == "vehicle")
	and ((getVehicleController(theElement)) == localPlayer))
	and matchingDimension
	then

		if isVehicleDamageProof(theElement) then return end

		local shapetype = getElementData(source, "type")
		if (shapetype) and shapetype == "spikes" then

			local luck
			luck = math.random(1, 4)
			if(luck ~= 1) then
				setVehicleWheelStates ( theElement, 1, -1, -1, -1 )
			end
			luck = math.random(1, 4)
			if(luck ~= 4) then
				setVehicleWheelStates ( theElement, -1, 1, -1, -1 )
			end
			luck = math.random(1, 4)
			if(luck ~= 3) then
				setVehicleWheelStates ( theElement, -1, -1, 1, -1 )
			end
			luck = math.random(1, 4)
			if(luck ~= 2) then
				setVehicleWheelStates ( theElement, -1, -1, -1, 1 )
			end
		end
	end
end
addEventHandler("onClientColShapeHit", resourceRoot, hitSpikesOnGround)
