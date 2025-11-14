local mysql = exports.mysql
local playersWithCustomWheels = {}

function loadVehicleCustomWheels(theVehicle)
    if theVehicle then
        local dbid = getElementData(theVehicle, "dbid")
        
        if dbid and tonumber(dbid) and tonumber(dbid) > 0 then
            local query = mysql:query_fetch_assoc("SELECT * FROM vehicles WHERE id='" .. mysql:escape_string(dbid) .. "' LIMIT 1")
            local wheelStats = query["customwheels"]
            local wheelID = query["customwheelsid"]
            
            if wheelStats and wheelID and tonumber(wheelID) ~= 0 then
                local wheelStatsTable = wheelStats ~= mysql_null() and fromJSON(wheelStats)
                
                if not wheelStatsTable then
                    wheelStatsTable = {
                        ["camber_front"] = 0,
                        ["width_front"] = 0,
                        ["size_front"] = 0,
                        ["offset_front"] = 0,
                        ["camber_rear"] = 0,
                        ["width_rear"] = 0,
                        ["size_rear"] = 0,
                        ["offset_rear"] = 0,
                    }
                end
                
                local gtaWheels = getVehicleUpgradeOnSlot(theVehicle, 12)
                if gtaWheels then
                    removeVehicleUpgrade(theVehicle, gtaWheels)
                end
                                
                setElementData(theVehicle, "wheelData", wheelStatsTable, true)
                setElementData(theVehicle, "wheelID", tonumber(wheelID) or 0, true)
            end
        end
    end
end

function addCustomWheelsToVehicle(thePlayer, theVehicle, wheelID)
    if thePlayer and theVehicle and tonumber(wheelID) then
        local vehicleType = getVehicleType(theVehicle)
        if (vehicleType == "Automobile") and (getCustomWheelType(wheelID) == vehicleType) then
            local dbid = getElementData(theVehicle, "dbid")
            if dbid and tonumber(dbid) > 0 then
            else
                outputChatBox(noTempVehText, thePlayer, 255, 194, 14)
                return
            end
            
            if setElementData(theVehicle, "wheelID", tonumber(wheelID), true) then
                exports.mysql:query_free("UPDATE `vehicles` SET `customwheelsid` = "..wheelID.." WHERE `id` = "..dbid)
                
                return true
            else
                return false
            end
        else
            outputChatBox(notCompatibleText, thePlayer, 255, 194, 14)
            return false
        end
    end
    return false
end

function removeCustomWheelsFromVehicle(thePlayer, theVehicle)
    if thePlayer and theVehicle then
        local currentWheelID = getElementData(theVehicle, "wheelID")
        if currentWheelID and tonumber(currentWheelID) > 0 then            
            local dbid = getElementData(theVehicle, "dbid")
            if dbid and tonumber(dbid) > 0 then
            else
                outputChatBox(noTempVehText, thePlayer, 255, 194, 14)
                return
            end
            
            setElementData(theVehicle, "wheelID", 0, true)
            setElementData(theVehicle, "wheelData", false, true)
            
            exports.mysql:query_free("UPDATE `vehicles` SET customwheelsid = 0 WHERE `id` = "..dbid)
            exports.mysql:query_free("UPDATE `vehicles` SET customwheels = 'NULL' WHERE `id` = "..dbid)
            return true
        else
            outputChatBox(noCustomWheelsText, thePlayer, 255, 194, 14)
            return false
        end
    end
    return false
end

function addWheelsCmd(thePlayer, cmd, wheelID)
   if exports.factions:isPlayerInFaction(thePlayer, 9) then
        if wheelID and tonumber(wheelID) and customWheelTypes[tonumber(wheelID)] then
            addCustomWheelsToVehicle(thePlayer, getPedOccupiedVehicle(thePlayer), tonumber(wheelID))
            playersWithCustomWheels[thePlayer] = true
        else
            if tonumber(wheelID) == 0 then
                removeCustomWheelsFromVehicle(thePlayer, getPedOccupiedVehicle(thePlayer))
                playersWithCustomWheels[thePlayer] = nil
            else
                outputChatBox("SYNTAX: /"..cmd.." [0=Remove, 1-"..#customWheelTypes.."=Custom Wheels]", thePlayer, 255, 194, 14)
            end
        end
    else
        outputChatBox("Necesitas ser mecánico para poder usar este comando", thePlayer, 255, 0, 0)
    end
end
addCommandHandler("setwheels", addWheelsCmd)

function saveNewCustomWheelStatsFunction(thePlayer, theVehicle, wheelStats)
    if thePlayer and theVehicle and wheelStats then
        local dbid = getElementData(theVehicle, "dbid")
        
        if setElementData(theVehicle, "wheelData", wheelStats, true) then
            exports.mysql:query_free("UPDATE `vehicles` SET customwheels = '".. toJSON(wheelStats).."' WHERE `id` = "..dbid)
            
            triggerEvent('sendAme', thePlayer, ""..trackingAdjustText.." "..exports["global"]:getVehicleName(theVehicle)..".")
            
            exports.global:applyAnimation(thePlayer, "BOMBER", "BOM_Plant_Loop", 5000, false, true, true)
            
            triggerClientEvent("playRatchetSoundEventWheels", thePlayer, thePlayer)
            
            setTimer(function()
                triggerClientEvent("killPlayerSoundsEventWheels", thePlayer, thePlayer)
            end, 4500, 1)
            
            return true
        else
            return false
        end
    end
    return false
end
addEvent("saveNewCustomWheelStats", true)
addEventHandler("saveNewCustomWheelStats", root, saveNewCustomWheelStatsFunction)

function fitCustomWheelsToVehicleFunction(thePlayer, theVehicle, wheelID)
    if thePlayer and theVehicle and wheelID then
        if not exports["item-system"]:hasItem(thePlayer, 59001) then
            outputChatBox(noImpactText, thePlayer, 255, 0, 0)
            return
        end
        
        if not exports["item-system"]:takeItem(thePlayer, 78001, tonumber(wheelID)) then
            outputChatBox(failedTakeWheelsText, thePlayer, 255, 0, 0)
            return
        end
        
        local dbid = getElementData(theVehicle, "dbid")
        
        if setElementData(theVehicle, "wheelID", tonumber(wheelID), true) then
            triggerEvent('sendAme', thePlayer, ""..fitsSetPart1.." "..customWheelTypes[tonumber(wheelID)].name.." "..fitsSetPart2.." "..exports["global"]:getVehicleName(theVehicle)..".")
            
            exports.global:applyAnimation(thePlayer, "BOMBER", "BOM_Plant_Loop", 5000, false, true, true)
            
            exports.mysql:query_free("UPDATE `vehicles` SET customwheelsid = '".. wheelID.."' WHERE `id` = "..dbid)
            
            triggerClientEvent("playImpactSoundEventWheels", thePlayer, thePlayer)
            
            setTimer(function()
                triggerClientEvent("killPlayerSoundsEventWheels", thePlayer, thePlayer)
            end, 4500, 1)
            
            return true
        else
            return false
        end
    end
    return false
end
addEvent("fitCustomWheelsToVehicle", true)
addEventHandler("fitCustomWheelsToVehicle", root, fitCustomWheelsToVehicleFunction)

function removeCustomWheelsFromVehicleFunction(thePlayer, theVehicle)
    if thePlayer and theVehicle then
        local wheelID = getElementData(theVehicle, "wheelID") or 1
        
        if not exports["item-system"]:hasItem(thePlayer, 59001) then
            outputChatBox(noImpactText, thePlayer, 255, 0, 0)
            return
        end
        
        if not exports["item-system"]:giveItem(thePlayer, 78001, tonumber(wheelID)) then
            outputChatBox(failedGiveWheelsText, thePlayer, 255, 0, 0)
            return
        end
        
        local dbid = getElementData(theVehicle, "dbid")
        
        if setElementData(theVehicle, "wheelID", 0, true) then
            setElementData(theVehicle, "wheelData", false, true)
            triggerEvent('sendAme', thePlayer, ""..removeSetPart1.." "..customWheelTypes[tonumber(wheelID)].name.." "..removeSetPart2.." "..exports["global"]:getVehicleName(theVehicle)..".")
            
            exports.global:applyAnimation(thePlayer, "BOMBER", "BOM_Plant_Loop", 5000, false, true, true)
            
            exports.mysql:query_free("UPDATE `vehicles` SET customwheelsid = '0' WHERE `id` = "..dbid)
            exports.mysql:query_free("UPDATE `vehicles` SET customwheels = 'NULL' WHERE `id` = "..dbid)
            
            triggerClientEvent("playImpactSoundEventWheels", thePlayer, thePlayer)
            
            setTimer(function()
                triggerClientEvent("killPlayerSoundsEventWheels", thePlayer, thePlayer)
            end, 4500, 1)
            
            return true
        else
            return false
        end
    end
    return false
end
addEvent("removeCustomWheelsFromVehicle", true)
addEventHandler("removeCustomWheelsFromVehicle", root, removeCustomWheelsFromVehicleFunction)

function removeCustomWheelsOnExit(thePlayer)
    if isElement(thePlayer) and playersWithCustomWheels[thePlayer] then
        local theVehicle = getPedOccupiedVehicle(thePlayer)
        
        if theVehicle then
            local currentWheelID = getElementData(theVehicle, "wheelID")
            
            if currentWheelID and tonumber(currentWheelID) > 0 then
                setElementData(theVehicle, "wheelID", 0, true)
                setElementData(theVehicle, "wheelData", false, true)
                
                local dbid = getElementData(theVehicle, "dbid")
                if dbid and tonumber(dbid) > 0 then
                    exports.mysql:query_free("UPDATE `vehicles` SET customwheelsid = 0 WHERE `id` = "..dbid)
                    exports.mysql:query_free("UPDATE `vehicles` SET customwheels = 'NULL' WHERE `id` = "..dbid)
                end
                
                outputChatBox("Las llantas personalizadas se han removido automáticamente al salir del vehículo.", thePlayer, 255, 194, 14)
                playersWithCustomWheels[thePlayer] = nil
            end
        end
    end
end

addEventHandler("onPlayerVehicleExit", root, function(vehicle, seat)
    local player = source
    if seat == 0 then
        removeCustomWheelsOnExit(player)
    end
end)