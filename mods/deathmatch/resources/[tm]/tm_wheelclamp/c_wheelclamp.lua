wheelClamps = {}

function clampVehicleWheel(theVehicle)
	if not wheelClamps[theVehicle] then
		local x, y, z = nil, nil, nil
		if getVehicleType(theVehicle) == "Bike" then
			x, y, z = getVehicleComponentPosition(theVehicle, "wheel_front", "root")
		else
			x, y, z = getVehicleComponentPosition(theVehicle, "wheel_lf_dummy", "root")
		end
		
		if x and y and z then
			wheelClamps[theVehicle] = createObject(1337, 0, 0, 0)
			setElementData(wheelClamps[theVehicle], "objectID", clampModelID)
			
			setElementInterior(wheelClamps[theVehicle], getElementInterior(theVehicle))
			setElementDimension(wheelClamps[theVehicle], getElementDimension(theVehicle))
			
			attachElements(wheelClamps[theVehicle], theVehicle, x-0.05, y + 0, z + 0.1, 0, 0, 0)
		end
	end
end

addEventHandler( "onClientElementDataChange", root,
    function (theKey, oldValue, newValue)
        if getElementType(source) == "vehicle" and theKey == "clamped" then
			if newValue == 1 then
				clampVehicleWheel(source)
				
				if source == getPedOccupiedVehicle(localPlayer) then
					toggleControl("vehicle_left", false)
					toggleControl("vehicle_right", false)
					
					clampControls = true
				end
			else
				if wheelClamps[source] then
					destroyElement(wheelClamps[source])
					wheelClamps[source] = nil
				end
				
				if source == getPedOccupiedVehicle(localPlayer) then
					toggleControl("vehicle_left", true)
					toggleControl("vehicle_right", true)
					
					clampControls = false
				end
			end
        end
    end
)

addEventHandler( "onClientElementStreamIn", root,
    function ()
        if getElementType(source) == "vehicle" then
            if getElementData(source, "clamped") == 1 and not wheelClamps[theVehicle] then
				local theVehicle = source
				setTimer(function()
					clampVehicleWheel(theVehicle)
				end, 500, 1)
			end
        end
    end
)

addEventHandler("onClientElementDestroy", root, 
	function ()
	if getElementType(source) == "vehicle" and wheelClamps[source] then
		destroyElement(wheelClamps[source])
		wheelClamps[source] = nil
	end
end)

local clampControls = false
addEventHandler("onClientVehicleEnter", root,
    function(thePlayer, seat)
        if thePlayer == localPlayer then
            if getElementData(source, "clamped") and getElementData(source, "clamped") == 1 then
				toggleControl("vehicle_left", false)
				toggleControl("vehicle_right", false)
				
				clampControls = true
			else
				toggleControl("vehicle_left", true)
				toggleControl("vehicle_right", true)
			end
        end
    end
)
addEventHandler("onClientVehicleExit", root,
    function(thePlayer, seat)
        if thePlayer == localPlayer then
			if getElementData(source, "clamped") and getElementData(source, "clamped") == 1 and clampControls then
				toggleControl("vehicle_left", true)
				toggleControl("vehicle_right", true)
				
				clampControls = false
			end
        end
    end
)