-- VEHICLE FIRE FIX FROM NANDO
VALUE_MIN_HEALTH = 251

addEventHandler( "onClientVehicleDamage", root, 
function (theAttacker, theWeapon, loss, damagePosX, damagePosY, damagePosZ, tireID)
    local oldHP = getElementHealth(source)
    local newHP = oldHP - loss
	
	if getElementModel(source) == 552 and getElementAlpha(source) == 0 then
		cancelEvent()
	end
	
	if not (theAttacker and getElementType(theAttacker) == "player") then 
		if newHP < VALUE_MIN_HEALTH then
			cancelEvent()
			setElementHealth(source, VALUE_MIN_HEALTH)
			return
		end
	end
end)

setTimer(function()
    for k,vehicle in pairs(getElementsByType("vehicle")) do
        if isElementStreamedIn(vehicle) then
			if getElementModel(vehicle) == 611 then
				setElementHealth(vehicle, 1000)
			end
			
            -- prevent vehicle explosions
            if getElementHealth(vehicle) < VALUE_MIN_HEALTH then
                setElementHealth(vehicle, VALUE_MIN_HEALTH)
            end
        end
    end
end, 500, 0)
-- FIRE FIX