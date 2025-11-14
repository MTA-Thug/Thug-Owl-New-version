local debugModelOutput = false

local noMenuFor = {
	[0] = true, --nothing
}
local noPickupFor = {
}
local noPropertiesFor = {

}
function clickObject(button, state, absX, absY, wx, wy, wz, element)
    if getElementData(localPlayer, "exclusiveGUI") then
        return
    end
    
    local hoverElement = exports["tm_cursor"]:getHoverElement()
    if hoverElement and getElementType(hoverElement) == "object" then
        element = hoverElement
    end
    
    if (element) and (getElementType(element)=="object") and (button=="right") and (state=="down") then
        local x, y, z = getElementPosition(localPlayer)
        local eX, eY, eZ = getElementPosition(element)
        local minX, minY, minZ, maxX, maxY, maxZ = getElementBoundingBox(element)
        local addDistance = 0 --compensate for object size
        if minX then
            local boundingBoxBiggestDist = 0
            if minX > boundingBoxBiggestDist then
                boundingBoxBiggestDist = minX
            end
            if minY > boundingBoxBiggestDist then
                boundingBoxBiggestDist = minY
            end
            if maxX > boundingBoxBiggestDist then
                boundingBoxBiggestDist = maxX
            end
            if maxY > boundingBoxBiggestDist then
                boundingBoxBiggestDist = maxY
            end
            addDistance = boundingBoxBiggestDist
        end
        local maxDistance = 3 + addDistance
        if (getDistanceBetweenPoints3D(x, y, z, wx, wy, wz)<=maxDistance) then
            local rcMenu
            local row = {}

            if getElementParent(getElementParent(element)) == getResourceRootElement(getResourceFromName("item-world")) then
                local itemID = tonumber(getElementData(element, "itemID")) or 0
                if noMenuFor[itemID] then return end
                local itemValue = getElementData(element, "itemValue")
                local metadata = getElementData(element, "metadata") or {}
                local itemName = tostring(exports.global:getItemName(itemID, itemValue, metadata))

                if exports['item-world']:can(localPlayer, "use", element) then
                    if not rcMenu then rcMenu = exports.rightclick:create(itemName) end
                    if itemID == 81 then --fridge
                        row.a = exports.rightclick:addrow("Abrir nevera")
                        addEventHandler("onClientGUIClick", row.a,  function (button, state)
                            if not getElementData ( localPlayer, "exclusiveGUI" ) then
                                triggerServerEvent( "openFreakinInventory", localPlayer, element, absX, absY )
                            end
                        end, false)
                    elseif itemID == 103 then --shelf
                        row.a = exports.rightclick:addrow("Revisar estante")
                        addEventHandler("onClientGUIClick", row.a,  function (button, state)
                            if not getElementData ( localPlayer, "exclusiveGUI" ) then
                                triggerServerEvent( "openFreakinInventory", localPlayer, element, absX, absY )
                            end
                        end, false)
                    elseif exports['item-system']:isStorageItem(itemID, itemValue) then -- Storage
                        row.a = exports.rightclick:addrow("Revisar almacenamiento")
                        addEventHandler("onClientGUIClick", row.a,  function (button, state)
                            if not getElementData ( localPlayer, "exclusiveGUI" ) then
                                triggerServerEvent( "openFreakinInventory", localPlayer, element, absX, absY )
                            end
                        end, false)
                    elseif itemID == 166 then --video system
                        if exports.global:hasItem(element, 165) then --if disc in
                            row.a = exports.rightclick:addrow("Expulsar disco")
                            addEventHandler("onClientGUIClick", row.a,  function (button, state)
                                triggerServerEvent("clubtec:vs1000:ejectDisc", localPlayer, element)
                            end, false)
                        end
                        row.b = exports.rightclick:addrow("Controlar")
                        addEventHandler("onClientGUIClick", row.b,  function (button, state)
                            triggerServerEvent("clubtec:vs1000:gui", localPlayer, element)
                        end, false)
                    elseif itemID == 54 or itemID == 176 then -- Ghettoblaster
                        row.a = exports.rightclick:addrow("Editar sonido")
                        addEventHandler("onClientGUIClick", row.a,  function (button, state)
                            triggerEvent("item:showMenu", localPlayer, element, absX, absY)
                        end, false)
                    elseif itemID == 96 then
                        row.a = exports.rightclick:addrow("Usar")
                        addEventHandler("onClientGUIClick", row.a,  function (button, state)
                            triggerEvent("useCompItem", localPlayer)
                            triggerServerEvent("computers:on", localPlayer)
                        end, false)
                    elseif(exports.sittablechairs:isSittableChair(element)) then
                        if(exports.sittablechairs:canSitOnChair(element)) then
                            row.a = exports.rightclick:addrow("Sentarse")
                            addEventHandler("onClientGUIClick", row.a,  function (button, state)
                                exports.sittablechairs:attemptToSitOnChair(element)
                            end, false)
                        end
                    end
                end

                if (getElementDimension(element) ~= 0 or exports.integration:isPlayerTrialAdmin(localPlayer, true) or getElementData(localPlayer, "admin:tempmove")) and exports['item-world']:can(localPlayer, "move", element) and not getElementData(localPlayer, "jailed") then
                    if not rcMenu then rcMenu = exports.rightclick:create(itemName) end
                    row.move = exports.rightclick:addrow("Mover")
                    addEventHandler("onClientGUIClick", row.move,  function (button, state)
                        triggerEvent("item:move", root, element)
                    end, false)
                end
                if not noPickupFor[itemID] and exports['item-world']:can(localPlayer, "pickup", element) then
                    if not rcMenu then rcMenu = exports.rightclick:create(itemName) end
                    row.pickup = exports.rightclick:addrow("Recoger")
                    addEventHandler("onClientGUIClick", row.pickup,  function (button, state)
                        if itemID ~= 223 and itemID ~= 103 then
                            if exports.global:hasSpaceForItem(localPlayer, itemID, itemValue, metadata) then
                                triggerServerEvent("pickupItem", localPlayer, element)
                            else
                                outputChatBox("No tienes espacio suficiente en tu inventario para recoger este objeto.", 255, 0, 0)
                            end
                        else
                            areYouSure(element)
                        end
                    end, false)
                end
                if not noPropertiesFor[itemID] and exports['item-world']:canEditItemProperties(localPlayer, element) then
                    if not rcMenu then rcMenu = exports.rightclick:create(itemName) end
                    row.properties = exports.rightclick:addrow("Propiedades")
                    addEventHandler("onClientGUIClick", row.properties,  function (button, state)
                        triggerEvent("showItemProperties", localPlayer, element)
                    end, false)
                end
            else
                if(exports.sittablechairs:isSittableChair(element)) then
                    if(exports.sittablechairs:canSitOnChair(element)) then
                        if not rcMenu then rcMenu = exports.rightclick:create("Silla") end
                        row.a = exports.rightclick:addrow("Sentarse")
                        addEventHandler("onClientGUIClick", row.a,  function (button, state)
                            exports.sittablechairs:attemptToSitOnChair(element)
                        end, false)
                    end
                end
            end

            local model = getElementModel(element)
            if(model == 2517) then --SHOWERS
                if not rcMenu then  rcMenu = exports.rightclick:create("Ducha") end
                if showering[1] then
                    row.a = exports.rightclick:addrow("Dejar de ducharse")
                    addEventHandler("onClientGUIClick", row.a,  function (button, state)
                        takeShower(element)
                    end, false)
                else
                    row.a = exports.rightclick:addrow("Ducharse")
                    addEventHandler("onClientGUIClick", row.a,  function (button, state)
                        takeShower(element)
                    end, false)
                end
            elseif(model == 2146) then --Stretcher (ES)
                if not rcMenu then  rcMenu = exports.rightclick:create("Camilla") end
                row.a = exports.rightclick:addrow("Tomar camilla")
                addEventHandler("onClientGUIClick", row.a,  function (button, state)
                    triggerServerEvent("stretcher:takeStretcher", localPlayer, element)
                end, true)
            elseif(model == 962) then --Airport gate control box
                local airGateID = getElementData(element, "airport.gate.id")
                if airGateID then
                    if not rcMenu then  rcMenu = exports.rightclick:create("Caja de Control") end
                    row.a = exports.rightclick:addrow("Controlar Puerta")
                    addEventHandler("onClientGUIClick", row.a,  function (button, state)
                        triggerEvent("airport-gates:controlGUI", localPlayer, element)
                    end, false)
                end
            elseif(model == 1819) then --Airport fuel
                local airFuel = getElementData(element, "airport.fuel")
                if airFuel then
                    outputDebugString("Combustible de aeropuerto: TODO")
                end
            else
                if debugModelOutput then
                    lastDebugModelElement = element
                    outputChatBox("ID del modelo "..tostring(model))
                    outputChatBox("Rompible: "..tostring(isObjectBreakable(element)))
                    local objectIdentity = getElementData(element, "id")
                    if objectIdentity then
                        outputChatBox("ID: "..tostring(objectIdentity))
                    end
                    local objectPosX, objectPosY, objectPosZ = getElementPosition(element)
                    local objectRotX, objectRotY, objectRotZ = getElementRotation(element)
                    local mapformat = '<object id="object" breakable="'..tostring(isObjectBreakable(element))..'" interior="'..tostring(getElementInterior(element))..'" alpha="'..tostring(getElementAlpha(element))..'" model="'..tostring(model)..'" doublesided="'..tostring(getElementData(element, "doublesided") and true)..'" scale="'..tostring(getObjectScale(element) or 0)..'" dimension="'..tostring(getElementDimension(element))..'" posX="'..tostring(objectPosX)..'" posY="'..tostring(objectPosY)..'" posZ="'..tostring(objectPosZ)..'" rotX="'..tostring(objectRotX)..'" rotY="'..tostring(objectRotY)..'" rotZ="'..tostring(objectRotZ)..'"></object>'
                    outputConsole(mapformat)
                end
            end
        end
    end
end
addEventHandler("onClientClick", root, clickObject, true)

function areYouSure(element)
    local SCREEN_X, SCREEN_Y = guiGetScreenSize()
    local check = { }
    local width = 300 -- The width of our window
    local height = 140 -- The height of our window
    local x = SCREEN_X / 2 - width / 2
    local y = SCREEN_Y / 2 - height / 2
    check.window = guiCreateWindow(x, y, width, height, "Recoger Objeto", false)

    check.message = guiCreateLabel(10, 30, width - 20, 20, "¿Estás seguro de que quieres recoger este objeto?", false, check.window)
    check.this = guiCreateLabel(10, 50, width - 20, 30, "¡Esto eliminará todos los objetos dentro del contenedor de almacenamiento!", false, check.window)
    guiLabelSetHorizontalAlign(check.this, "center", true)
    guiLabelSetHorizontalAlign(check.message, "center", true)

    check.closeButton = guiCreateButton(10, 87, width / 2 - 15, 40, "Cancelar", false, check.window)
    addEventHandler("onClientGUIClick", check.closeButton,
        function()
            destroyElement(check.window)
            check = { }
        end
    )

    check.deleteButton = guiCreateButton(width / 2 + 5, 87, width / 2 - 15, 40, "¡Estoy Seguro!", false, check.window)
    addEventHandler("onClientGUIClick", check.deleteButton,
        function()
            triggerServerEvent("pickupItem", localPlayer, element)
            destroyElement(check.window)
            check = { }
        end
    )
end

function debugToggleModelOutput(thePlayer, commandName)
    debugModelOutput = not debugModelOutput
    outputChatBox("DBG: ModelOutput configurado en "..tostring(debugModelOutput))
end
addCommandHandler("debugmodeloutput", debugToggleModelOutput)

function debugDeleteLastModel(thePlayer, commandName)
    if debugModelOutput then
        if exports.integration:isPlayerTrialAdmin(thePlayer) then
            if lastDebugModelElement then
                if isElement(lastDebugModelElement) then
                    destroyElement(lastDebugModelElement)
                end
            end
            debugModelOutput = not debugModelOutput
            outputChatBox("DBG: ModelOutput configurado en "..tostring(debugModelOutput))
        end
    end
end
addCommandHandler("deletelastdebugmodel", debugDeleteLastModel)


addEventHandler("onClientObjectBreak", root,
	function()
		--local isBreakable = isObjectBreakable(source)
		--if not isBreakable then
			cancelEvent()
		--end
		--outputDebugString("object-interaction/c_objects_rightclick: Object breakable "..tostring(isBreakable))
	end
)
