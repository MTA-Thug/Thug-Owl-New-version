fuelCanObjects = {}
fuelCanTimers = {}
fuelCanItems = {}

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

function fillNearestVehicleWithCan(thePlayer, item, itemSlot, metadata)
    if thePlayer and metadata then
        local theVehicle = false
        local x, y, z = getElementPosition(thePlayer)
        local nearbyVehicles = getElementsWithinRange(x, y, z, 5, "vehicle", getElementInterior(thePlayer), getElementDimension(thePlayer))
        if nearbyVehicles then
            local shortestDistance = 5
            for k, v in ipairs(nearbyVehicles) do
                local vx, vy, vz = getElementPosition(v)
                
                if getDistanceBetweenPoints3D(x, y, z, vx, vy, vz) < shortestDistance then
                    shortestDistance = getDistanceBetweenPoints3D(x, y, z, vx, vy, vz)
                    theVehicle = v
                end
            end
        end
        
        if theVehicle then
            if isVehicleLocked(theVehicle) then
                exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "El "..exports.global:getVehicleName(theVehicle).." está bloqueado.")
                return    
            end
            
            local vehFuelType = getVehicleHandling(theVehicle)["engineType"]
            
            if vehFuelType and metadata.fueltype and exports["tm_veh_fuel"]:isFuelCorrect(metadata.fueltype, theVehicle) then
                local fuel = getElementData(theVehicle, "fuel")
                local maxFuel = exports["tm_veh_fuel"]:getMaxFuel(theVehicle)
                if (tonumber(fuel) + 1 > tonumber(maxFuel)) then
                    exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "¡El tanque de combustible se desbordaría!")
                    return
                elseif tonumber(item[5].fuelamount) == 0 then
                    exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "¿Este bidón está vacío?")
                    return
                end
                fuelCanItems[thePlayer] = item
                
                setElementData(thePlayer, "fuelamountinhand", metadata.fuelamount, true)
                setElementData(thePlayer, "fueltypeinhand", metadata.fueltype, true)
                setElementData(thePlayer, "fueling:element", theVehicle, true)
                
                takeItemFromSlot(thePlayer, itemSlot)
                
                triggerEvent('sendAme', thePlayer, "empieza a llenar el "..exports.global:getVehicleName(theVehicle)..".")
                
                local x, y, z = getElementPosition(thePlayer)
                local vx, vy, vz = getElementPosition(theVehicle)
                setElementRotation(thePlayer, 0, 0, findRotation(x, y, vx, vy))
                
                fuelCanObjects[thePlayer] = createObject(1650, 0, 0, 0, 0, 0, 0)
            
                exports.pAttach:attach(fuelCanObjects[thePlayer], thePlayer, "weapon", 0.12, 0.02, 0.04, 0, -90, 0)
                
                setPedAnimation(thePlayer, "CHAINSAW", "csaw_part", -1, false, false, false, true, 500, true)
                
                exports.pAttach:setPositionOffset(fuelCanObjects[thePlayer], 0.13, 0, 0.35)
                exports.pAttach:setRotationOffset(fuelCanObjects[thePlayer], 0, 15, 35)
            else
                exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "Este tipo de combustible no es adecuado para este vehículo.")
                return
            end
        else
            exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "No hay vehículos cerca.")
            return
        end
    end
end

function fillVehicleFromCan(thePlayer, theVehicle)
    if thePlayer and theVehicle then
        --outputDebugString("rellenando")
        local currFuel = getElementData(theVehicle, "fuel")
        local maxFuel = exports["tm_veh_fuel"]:getMaxFuel(theVehicle)
        
        if (tonumber(currFuel) + 1 > tonumber(maxFuel)) then
            stopFillVehicleFromCan(thePlayer, theVehicle)
            
            exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "El tanque de combustible del vehículo está lleno.")
            
            return
        elseif tonumber(fuelCanItems[thePlayer][5].fuelamount) == 0 then
            fuelCanItems[thePlayer][5].fuelamount = nil
            fuelCanItems[thePlayer][5].fueltype = nil
            
            stopFillVehicleFromCan(thePlayer, theVehicle)
            
            exports.hud:sendBottomNotification(thePlayer, "Bidón de combustible", "El bidón está vacío.")
            
            return
        end
        
        setElementData(theVehicle, "fuel", currFuel + 1, true)
        fuelCanItems[thePlayer][5].fuelamount = tonumber(fuelCanItems[thePlayer][5].fuelamount) - 1
    else
        --outputDebugString("¿no rellenando?")
    end
end
addEvent("addFuelToVehicleCan", true)
addEventHandler("addFuelToVehicleCan", root, fillVehicleFromCan)

function stopFillVehicleFromCan(thePlayer, theVehicle)
    --outputDebugString("detener llenado")
    
    exports.pAttach:setPositionOffset(fuelCanObjects[thePlayer], 0.12, 0.02, 0.04)
    exports.pAttach:setRotationOffset(fuelCanObjects[thePlayer], 0, -90, 0)
    
    triggerEvent('sendAme', thePlayer, "deja de llenar el "..exports.global:getVehicleName(theVehicle)..".")
    setPedAnimation(thePlayer, "python", "python_reload", 1000, false, false, false, false, 500, true)
    
    local item = fuelCanItems[thePlayer]
    local itemID = fuelCanItems[thePlayer][1]
    local itemValue = fuelCanItems[thePlayer][2]
    local metadata = fuelCanItems[thePlayer][5]
    
    if isTimer(fuelCanTimers[thePlayer]) then killTimer(fuelCanTimers[thePlayer]) end
    fuelCanTimers[thePlayer] = nil
    
    setElementData(thePlayer, "fueltypeinhand", false, true)
    setElementData(thePlayer, "fuelamountinhand", false, true)
    setElementData(thePlayer, "fueling:element", false, true)
    
    setTimer(function(thePlayer)
        giveItem(thePlayer, itemID, itemValue, nil, nil, metadata)
        setPedAnimation(thePlayer)
        
        destroyElement(fuelCanObjects[thePlayer])
        fuelCanObjects[thePlayer] = nil
        fuelCanItems[thePlayer] = nil
    end, 1050, 1, thePlayer)
end
addEvent("stopFillVehicleWithCan", true)
addEventHandler("stopFillVehicleWithCan", root, stopFillVehicleFromCan)

function removeShitOnQuit()
    if fuelCanObjects[source] then
        if isElement(fuelCanObjects[source]) then destroyElement(fuelCanObjects[source]) end
        fuelCanObjects[source] = nil
    end
    
    if fuelCanItems[source] then
        local item = fuelCanItems[source]
        local itemID = fuelCanItems[source][1]
        local itemValue = fuelCanItems[source][2]
        local metadata = fuelCanItems[source][5]
        
        giveItem(source, itemID, itemValue, nil, nil, metadata)
        fuelCanItems[source] = nil
    end
    
    if fuelCanTimers[source] then
        if isTimer(fuelCanTimers[source]) then killTimer(fuelCanTimers[source]) end
        fuelCanTimers[source] = nil
    end
end
addEventHandler("onPlayerQuit", root, removeShitOnQuit)
addEventHandler("onPlayerChangeCharacter", root, removeShitOnQuit)

addCommandHandler("gimme", function(thePlayer)
    exports["item-system"]:giveItem(thePlayer, 57, 0, false, false, {fuelamount=5, fueltype="Diesel"})
end)
