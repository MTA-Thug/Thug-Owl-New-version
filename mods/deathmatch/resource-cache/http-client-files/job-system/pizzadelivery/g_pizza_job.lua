function isPizzaVehicle(theVehicle, thePlayer)
	if theVehicle then
		if getElementData(thePlayer, "job") == 7 and getElementData(theVehicle, "job") == 7 then
			return true, "job"
		--[[elseif getElementData(thePlayer, "job") == 7 and exports["customparts"]:doesVehicleHavePartOnSlot(theVehicle, "pizzabox") then
			if exports["job-system-xp"]:getPlayerJobLevel(thePlayer, 7) >= 10 then 
				return true, "personal"
			else
				if isElement(localPlayer) then
					exports["notifications"]:addNotification("You can't deliver pizzas with a personal vehicle till Class 10!", "error")
				end
				return false
			end]]
		end
	end
	return false
end

function isEventHandlerAdded( sEventName, pElementAttachedTo, func )
    if type( sEventName ) == 'string' and isElement( pElementAttachedTo ) and type( func ) == 'function' then
        local aAttachedFunctions = getEventHandlers( sEventName, pElementAttachedTo )
        if type( aAttachedFunctions ) == 'table' and #aAttachedFunctions > 0 then
            for i, v in ipairs( aAttachedFunctions ) do
                if v == func then
                    return true
                end
            end
        end
    end
    return false
end