--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]
function modifyWeapon(dbid, values, customModel)
    local weap, inv_slot = getPlayerWeaponFromDbid(client, dbid, true)

    local finale = nil
    if weap then
        local finale = nil
        for i, v in pairs(values) do
            finale = modifyWeaponValue((finale or weap[2]), i, v)
        end
        if finale then
            local isCustom, details, elementType = exports["newmodels"]:isCustomModID(customModel)
            
            if customModel and tonumber(customModel) then
                if isCustom and elementType == "object" then
                    exports["item-system"]:updateMetadata(client, inv_slot, "customModel", tonumber(customModel))
                else
                    outputChatBox("No se pudo pasar las verificaciones del ID del modelo personalizado.", client, 255, 0, 0)
                end
            end
            
            exports['item-system']:updateItemValue(client, inv_slot, finale)
            
            updateLocalGuns(client)
        end
    end
end

addEvent("weapon:modify", true)
addEventHandler("weapon:modify", resourceRoot, modifyWeapon)
