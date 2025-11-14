--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - Todos los derechos reservados
* Todos los derechos reservados. Este programa y los materiales acompañantes son propiedad privada de Owl Gaming Community
* La copia no autorizada de este archivo, por cualquier medio, está estrictamente prohibida
* Propietario y confidencial
* ***********************************************************************************************************************
]]

local hitPickup = nil
function enterInterior()
    if not hitPickup then return end

    local localDimension = getElementDimension(localPlayer)

    -- Detectar Vehículo
    local vehicleElement = false
    local theVehicle = getPedOccupiedVehicle(localPlayer)
    if theVehicle and getVehicleOccupant(theVehicle, 0) == localPlayer then
        vehicleElement = theVehicle
    end

    local foundInterior = getElementParent(hitPickup)
    local interiorID = getElementData(foundInterior, "dbid")
    if interiorID then
        local canEnter, errorCode, errorMsg = canEnterInterior(foundInterior)
        if canEnter or isInteriorForSale(foundInterior) then
            if getElementType(foundInterior) == "interior" then
                if not vehicleElement then
                    triggerServerEvent("interior:enter", foundInterior)
                end
            else
                triggerServerEvent("elevator:enter", foundInterior, not getElementData(hitPickup, "entrance"))
            end
        else
            outputChatBox(errorMsg, 255, 0, 0)
        end
    end
end

function bindKeys()
    bindKey("enter", "down", enterInterior)
    bindKey("f", "down", enterInterior)
    toggleControl("enter_exit", false)
end

function unbindKeys()
    unbindKey("enter", "down", enterInterior)
    unbindKey("f", "down", enterInterior)
    toggleControl("enter_exit", true)
end

local isLastSourceInterior = nil
function hitInteriorPickup(theElement, matchingdimension)
    local pickup = getElementParent(source)
    if getElementType(pickup) == "interior" or getElementType(pickup) == "elevator" then
        local isVehicle = false
        local theVehicle = getPedOccupiedVehicle(localPlayer)
        if theVehicle and theVehicle == theElement and getVehicleOccupant(theVehicle, 0) == localPlayer then
            isVehicle = true
        end

        if matchingdimension and (theElement == localPlayer or isVehicle) then
            if getElementType(pickup) == "interior" or getElementType(pickup) == "elevator" then

                bindKeys()
                hitPickup = source
                playSoundFrontEnd(2)

                if getElementType(pickup) == "interior" then
                    isLastSourceInterior = true
                else
                    isLastSourceInterior = nil
                end
            end
        end
        cancelEvent()
    end
end
addEventHandler("onClientColShapeHit", root, hitInteriorPickup)

function leaveInteriorPickup(theElement, matchingdimension)
    local isVehicle = false
    local theVehicle = getPedOccupiedVehicle(localPlayer)
    if theVehicle and theVehicle == theElement and getVehicleOccupant(theVehicle, 0) == localPlayer then
        isVehicle = true
    end

    if hitPickup == source and (theElement == localPlayer or isVehicle) then
        hitPickup = nil
    end
end
addEventHandler("onClientColShapeLeave", root, leaveInteriorPickup)

function hideInteriorPickup()
    hitPickup = nil
end
addEventHandler("account:changingchar", localPlayer, hideInteriorPickup)

local scrWidth, scrHeight = guiGetScreenSize()
local yOffset = scrHeight - 130 -- MS: Ajustado de 110 a 130 para acomodar una nueva línea de texto para la dirección (Evitar recortes en la parte inferior de la pantalla)
local margin = 3
local textShadowDistance = 3
local intNameFont, BizNoteFont
local function makeFonts()
    intNameFont = intNameFont or "default-bold"
    BizNoteFont = BizNoteFont or "default-bold"
end

function renderInteriorName()
    if hitPickup and isElement(hitPickup) then
        local theInterior = hitPickup
        makeFonts()
        local intInst = "Presiona F para entrar"
        local intStatus = getElementData(theInterior, "status")
        -- Dibujar nombre del interior
        local intName = "Ascensor"
        if isLastSourceInterior then
            intName = getElementData(theInterior, "name")
        end
        local intName_width = dxGetTextWidth(intName, 3, intNameFont) + textShadowDistance * 2
        local intName_left = (scrWidth - intName_width) / 2
        local intName_height = dxGetFontHeight(4, intNameFont)
        local intName_top = (yOffset - intName_height)
        local intName_right = intName_left + intName_width
        local intName_bottom = intName_top + intName_height

        -- Determinar el color del texto / MAXIME
        local textColor = tocolor(255, 255, 255, 255)
        local protectedText, inactiveText = nil
        if canPlayerSeeActivity(theInterior) then
            local protected, details = isProtected(theInterior)
            if protected then
                textColor = tocolor(0, 255, 0, 255)
                protectedText = "[Protección por inactividad restante: " .. details .. "]"
            else
                local active, details2 = isActive(theInterior)
                if not active then
                    textColor = tocolor(150, 150, 150, 255)
                    inactiveText = "[" .. details2 .. "]"
                end
            end
        end

        -- Posiciones del nombre del interior
        local n_l = intName_left
        local n_t = intName_top
        local n_r = intName_right
        local n_b = intName_bottom

        -- Posiciones de la vista previa del interior
        local img_w, img_h = math.max(400, intName_width + 20), 125
        local img_l = (scrWidth - img_w) / 2
        local img_t = scrHeight - img_h - 40

        intName_top = intName_top + intName_height

        if isLastSourceInterior then
            -- Dibujar nota del negocio
            local intType = intStatus.type
            local bizNote = getElementData(theInterior, "business:note")
            if intType == 1 and bizNote and type(bizNote) == "string" and string.len(bizNote) > 0 then
                local bizNote_width = dxGetTextWidth(bizNote, 1, BizNoteFont) + 20
                local bizNote_left = (scrWidth - bizNote_width) / 2
                local bizNote_height = dxGetFontHeight(1, BizNoteFont)
                intName_top = intName_top - margin
                local bizNote_right = bizNote_left + bizNote_width
                local bizNote_bottom = intName_top + bizNote_height
                dxDrawText(bizNote, bizNote_left, intName_top, bizNote_right, bizNote_bottom, textColor,
                        1, BizNoteFont, "center", "center", false, true)
                intName_top = intName_top + bizNote_height
            end

            -- MS: Dibujar dirección - Solo cuenta si se ha establecido una dirección real, no cuenta para la dirección principal del interior si es un sub-interior, ya que no es realmente necesario aquí.
            local intAddress = getElementData(theInterior, "address")
            if intAddress and intAddress ~= "" then
                local intAddress = "Dirección: " .. intAddress
                local intAddress_width = dxGetTextWidth(intAddress, 1, "default")
                local intAddress_left = (scrWidth - intAddress_width) / 2
                local intAddress_height = dxGetFontHeight(1, "default")
                intName_top = intName_top + margin
                local intAddress_right = intAddress_left + intAddress_width
                local intAddress_bottom = intName_top + intAddress_height
                dxDrawText(intAddress, intAddress_left, intName_top, intAddress_right, intAddress_bottom, textColor,
                        1, "default", "center", "center", false, true)
                intName_top = intName_top + intAddress_height
            end

            -- Dibujar propietario
            if canPlayerKnowInteriorOwner(theInterior) then -- Casa o Negocio
                local intOwner = ""
                if intStatus.owner > 0 then
                    local ownerName = exports.cache:getCharacterNameFromID(intStatus.owner)
                    if intType == 3 then
                        intOwner = "Alquilado por " .. (ownerName or "..Cargando..")
                        intInst = "Presiona F para entrar"
                    elseif intType ~= 2 then
                        intOwner = "Propiedad de " .. (ownerName or "..Cargando..")
                        intInst = "Presiona F para entrar"
                    end
                elseif intStatus.faction > 0 then
                    local ownerName = exports.cache:getFactionNameFromId(intStatus.faction)
                    if intType ~= 2 then
                        intOwner = "Propiedad de " .. (ownerName or "..Cargando..")
                        intInst = "Presiona F para entrar"
                    end
                else
                    if intType == 2 then
                        intOwner = "Sin propietario"
                        intInst = "Presiona F para entrar"
                    elseif intType == 3 then
                        local intPrice = exports.global:formatMoney(intStatus.cost)
                        intOwner = "En alquiler: " .. currencyCharacter .. "" .. intPrice
                        intInst = "Presiona F para alquilar"
                    else
                        local intPrice = exports.global:formatMoney(intStatus.cost)
                        intOwner = "En venta: " .. currencyCharacter .. "" .. intPrice
                        intInst = "Presiona F para comprar"
                        --local url = getElementData(theInterior, 'interior_id') and exports.cache:getImage(-tonumber(getElementData(theInterior, 'interior_id')))
                        --dxDrawImage(img_l, img_t, img_w, img_h, url and url.tex or ':resources/loading.jpg')
                    end
                end
                local intOwner_width = dxGetTextWidth ( intOwner, 1, "default" )
                local intOwner_left = (scrWidth-intOwner_width)/2
                local intOwner_height = dxGetFontHeight ( 1, "default" )
                intName_top = intName_top + margin
                local intOwner_right = intOwner_left + intOwner_width
                local intOwner_bottom = intName_top + intOwner_height
                dxDrawText ( intOwner , intOwner_left , intName_top , intOwner_right, intOwner_bottom, textColor,
                        1, "default", "center", "center", false, true )
                intName_top = intName_top + intOwner_height
            end

            if protectedText then
                local intProtected_width = dxGetTextWidth ( protectedText, 1, "default" )
                local intProtected_left = (scrWidth-intProtected_width)/2
                local intProtected_height = dxGetFontHeight ( 1, "default" )
                intName_top = intName_top + margin
                local intProtected_right = intProtected_left + intProtected_width
                local intProtected_bottom = intName_top + intProtected_height

                dxDrawText ( protectedText , intProtected_left , intName_top , intProtected_right, intProtected_bottom, textColor,
                            1, "default", "center", "center", false, true )
                intName_top = intName_top + intProtected_height
            elseif inactiveText then
                local intProtected_width = dxGetTextWidth ( inactiveText, 1, "default" )
                local intProtected_left = (scrWidth-intProtected_width)/2
                local intProtected_height = dxGetFontHeight ( 1, "default" )
                intName_top = intName_top + margin
                local intProtected_right = intProtected_left + intProtected_width
                local intProtected_bottom = intName_top + intProtected_height

                dxDrawText ( inactiveText , intProtected_left , intName_top , intProtected_right, intProtected_bottom, textColor,
                            1, "default", "center", "center", false, true )
                intName_top = intName_top + intProtected_height
            end
        end

        --[[dxDrawText ( intName or "Unknown Interior", n_l+textShadowDistance , n_t+textShadowDistance , n_r+textShadowDistance, n_b+textShadowDistance, tocolor(0,0,0,255),
                    3, intNameFont, "center", "center", false, true )]]
        dxDrawText ( intName or "Unknown Interior", n_l , n_t , n_r, n_b, textColor,
                    3, intNameFont, "center", "center", false, true )

        --Draw instructions
        local intInst_width = dxGetTextWidth ( intInst, 1, "default-bold" )
        local intInst_left = (scrWidth-intInst_width)/2
        local intInst_height = dxGetFontHeight ( 1, "default-bold" )
        intName_top = intName_top + margin
        local intInst_right = intInst_left + intInst_width
        local intInst_bottom = intName_top + intInst_height
       --[[ dxDrawText ( intInst , intInst_left+textShadowDistance, intName_top+textShadowDistance, intInst_right+textShadowDistance, intInst_bottom+textShadowDistance, tocolor(0,0,0,255),
                1, "default-bold", "center", "center", false, true ) ]]
		dxDrawText ( intInst , intInst_left , intName_top , intInst_right, intInst_bottom, textColor,
                1, "default-bold", "center", "center", false, true )
        intName_top = intName_top + intInst_height

        -- Interior ID for admins/factions with MDC access to interior information
        if isLastSourceInterior and canPlayerSeeInteriorID(theInterior) then
            local intId = "(( ID: " .. getElementData(theInterior, "dbid") .. " ))"
            local intId_width = dxGetTextWidth ( intId, 1, "default" )
            local intId_left = (scrWidth-intId_width)/2
            local intId_height = dxGetFontHeight ( 1, "default" )
            intName_top = intName_top + margin
            local intId_right = intId_left + intId_width
            local intId_bottom = intName_top + intId_height
            dxDrawText ( intId , intId_left , intName_top , intId_right, intId_bottom, textColor,
                    1, "default", "center", "center", false, true )
            intName_top = intName_top + intId_height
        end
    else
        --removeEventHandler("onClientRender", root, renderInteriorName)
        unbindKeys()
    end
end
addEventHandler("onClientRender", root, renderInteriorName)

function canPlayerKnowInteriorOwner(theInterior)
    return  (getElementData(theInterior, "status").owner == 0) -- unown.
        or  (exports.integration:isPlayerTrialAdmin(localPlayer) and (getElementData(localPlayer, "duty_admin") == 1))
        or  (getElementData(localPlayer, "dbid") == getElementData(theInterior, "status").owner)
end

function canPlayerSeeInteriorID(theInterior)
    local factionTable = getElementData(localPlayer, "faction")
    return  factionTable[1] -- LSPD
        or  factionTable[3] -- Gov
		or  factionTable[50] -- SCoSA
        or  factionTable[59] -- SAHP
        or  (exports.integration:isPlayerTrialAdmin(localPlayer) and (getElementData(localPlayer, "duty_admin") == 1))
        or  (exports.integration:isPlayerMapper(localPlayer))
end

function canPlayerSeeActivity(theInterior)
    -- onduty admin & interior owner.
    if not (exports.integration:isPlayerTrialAdmin(localPlayer) and getElementData(localPlayer, "duty_admin") == 1) or (getElementData(localPlayer, "dbid") == getElementData(theInterior, "status").owner) then
        return false
    end

    return true
end