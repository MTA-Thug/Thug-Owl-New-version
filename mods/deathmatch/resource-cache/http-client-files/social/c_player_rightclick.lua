wRightClick = nil
bAddAsFriend, bFrisk, bRestrain, bCloseMenu, bInformation, bBlindfold, bStabilize = nil
sent = false
ax, ay = nil
player = nil
gotClick = false
closing = false

function clickPlayer(button, state, absX, absY, wx, wy, wz, element)
    if getElementData(localPlayer, "exclusiveGUI") then
        return
    end
    if (element) and (getElementType(element)=="player") and (button=="right") and (state=="down") and (sent==false) then
        local x, y, z = getElementPosition(localPlayer)
        
        if (getDistanceBetweenPoints3D(x, y, z, wx, wy, wz)<=5) then
            if (wRightClick) then
                hidePlayerMenu()
            end
            --showCursor(true)
            ax = absX
            ay = absY
            player = element
            sent = true
            closing = false
            
            if(element == localPlayer) then
                showPlayerSelfMenu()
            else
                showPlayerMenu(player, isFriendOf(getElementData(player, "account:id")))
            end
        end
    end
end
addEventHandler("onClientClick", root, clickPlayer, true)

function showPlayerSelfMenu()
    local row = {}
    local rcMenu
    local playerid = tonumber(getElementData(localPlayer, "playerid")) or 0

    if getElementInterior(localPlayer) == 0 and exports["weather-system"]:getSnowLevel() >= 2 then
        rcMenu = exports['rightclick']:create("Yo ("..tostring(playerid)..")")
        row.snowball = exports['rightclick']:addRow("Hacer bola de nieve")
        addEventHandler("onClientGUIClick", row.snowball, makeSnowball, false)
    end

    if getElementData(localPlayer, "realism:stretcher:hasStretcher") then
        if not rcMenu then
            rcMenu = exports['rightclick']:create("Yo ("..tostring(playerid)..")")
        end
        row.stretcher = exports['rightclick']:addRow("Dejar camilla")
        addEventHandler("onClientGUIClick", row.stretcher, leaveStretcher, false)
    end
    sent = false
end

function showPlayerMenu(targetPlayer, friend)
    local row = {}
    local rcMenu
    local playerid = tonumber(getElementData(targetPlayer, "playerid")) or 0
    rcMenu = exports.rightclick:create(string.gsub(exports.global:getPlayerName(targetPlayer), "_", " ").." ("..tostring(playerid)..")")

    -- ¿Estamos organizando actualmente un juego de cartas?
    if getElementData(localPlayer, "cards:host") then
        local bAddToGame = exports['rightclick']:addRow("Invitar a juego de cartas")
        addEventHandler("onClientGUIClick", bAddToGame, function() triggerServerEvent("cards:invite_player", localPlayer, targetPlayer) end, false)
    end
    
    if not friend then
        bAddAsFriend = exports['rightclick']:addRow("Agregar como amigo")
        addEventHandler("onClientGUIClick", bAddAsFriend, caddFriend, false)
    else
        bAddAsFriend = exports['rightclick']:addRow("Eliminar como amigo")
        addEventHandler("onClientGUIClick", bAddAsFriend, cremoveFriend, false)
    end

    local usingPhone = getElementData(targetPlayer, "using:phone")
    if usingPhone and tonumber(usingPhone) then
        local theVehicle = getPedOccupiedVehicle(localPlayer)
        local canSnatch = false
        if not theVehicle or (theVehicle and getPedOccupiedVehicleSeat(localPlayer) == 1 and getVehicleType(theVehicle) == "Bike") then
            canSnatch = true
        end 
        
        if canSnatch then
            snatchPhone = exports['rightclick']:addRow("Robar teléfono")
            addEventHandler("onClientGUIClick", root, function()
                if source == snatchPhone then
                    triggerServerEvent("social:snatchPlayerPhone", localPlayer, localPlayer, targetPlayer)
                end
            end)
        end
    end
    
    -- REGISTRO
    bFrisk = exports['rightclick']:addRow("Cacheo")
    addEventHandler("onClientGUIClick", bFrisk, cfriskPlayer, false)
    
    -- RESTRINGIR
    local cuffed = getElementData(player, "restrain")
    if cuffed == 0 then
        bRestrain = exports['rightclick']:addRow("Restringir")
        addEventHandler("onClientGUIClick", bRestrain, crestrainPlayer, false)
    else
        bRestrain = exports['rightclick']:addRow("Desrestricción")
        addEventHandler("onClientGUIClick", bRestrain, cunrestrainPlayer, false)
    end
    
    -- VENDADO
    local blindfold = getElementData(player, "blindfold")
    if (blindfold) and (blindfold == 1) then
        bBlindfold = exports['rightclick']:addRow("Quitar vendaje")
        addEventHandler("onClientGUIClick", bBlindfold, cremoveBlindfold, false)
    else
        bBlindfold = exports['rightclick']:addRow("Vendaje")
        addEventHandler("onClientGUIClick", bBlindfold, cBlindfold, false)
    end
    
    -- IMPRESIÓN DIGITAL
    if exports.global:hasItem(localPlayer, 300) then
        bStabilize = exports['rightclick']:addRow("Huella dactilar")
        addEventHandler("onClientGUIClick", bStabilize, function()
            triggerServerEvent("fingerprintPlayerEvent", localPlayer, localPlayer, player)
        end, false)
    end
    
    -- ESTABILIZAR
    if exports.global:hasItem(localPlayer, 70) and getElementData(player, "injuriedanimation") then
        bStabilize = exports['rightclick']:addRow("Estabilizar")
        addEventHandler("onClientGUIClick", bStabilize, cStabilize, false)
    end

    -- Sistema de camillas
    local stretcherElement = getElementData(localPlayer, "realism:stretcher:hasStretcher") 
    if stretcherElement then
        local stretcherPlayer = getElementData(stretcherElement, "realism:stretcher:playerOnIt")
        if stretcherPlayer and stretcherPlayer == player then
            bStabilize = exports['rightclick']:addRow("Quitar de la camilla")
            addEventHandler("onClientGUIClick", bStabilize, fTakeFromStretcher, false)
        end
        if not stretcherPlayer then
            bStabilize = exports['rightclick']:addRow("Colocar en la camilla")
            addEventHandler("onClientGUIClick", bStabilize, fLayOnStretcher, false)
        end
    end
    
    bInformation = exports['rightclick']:addRow("Información")
    addEventHandler("onClientGUIClick", bInformation, showPlayerInfo, false)

    sent = false
end
addEvent("displayPlayerMenu", true)
addEventHandler("displayPlayerMenu", root, showPlayerMenu)


function fTakeFromStretcher(button, state)
	if button == "left" and state == "up" then
		triggerServerEvent("stretcher:takePedFromStretcher", localPlayer, player)
		hidePlayerMenu()
	end
end

function fLayOnStretcher(button, state)
	if button == "left" and state == "up" then
		triggerServerEvent("stretcher:movePedOntoStretcher", localPlayer, player)
		hidePlayerMenu()
	end
end

function leaveStretcher()
	triggerServerEvent("stretcher:leaveStretcher", localPlayer)
end

function makeSnowball()
	triggerServerEvent("xmas:snowball:make", localPlayer, localPlayer)
end

function showPlayerInfo(button, state)
	if (button=="left") then
		triggerServerEvent("social:look", player)
		hidePlayerMenu()
	end
end


--------------------
--   STABILIZING  --
--------------------
function cStabilize(button, state)
    if button == "left" and state == "up" then
        if (exports.global:hasItem(localPlayer, 70)) then -- ¿Tiene botiquín de primeros auxilios?
            local knockedout = getElementData(player, "injuriedanimation")
            
            if not knockedout then
                outputChatBox("Este jugador no está inconsciente.", 255, 0, 0)
                hidePlayerMenu()
            else
                triggerServerEvent("stabilizePlayer", localPlayer, player)
                hidePlayerMenu()
            end
        else
            outputChatBox("No tienes un botiquín de primeros auxilios.", 255, 0, 0)
        end
    end
end

--------------------
--  VENDADO  --
-------------------
function cBlindfold(button, state, x, y)
    if (button=="left") then
        if (exports.global:hasItem(localPlayer, 66)) then -- ¿Tiene vendaje?
            local blindfolded = getElementData(player, "blindfold")
            local restrained = getElementData(player, "restrain")
            
            if (blindfolded==1) then
                outputChatBox("Este jugador ya está vendado.", 255, 0, 0)
                hidePlayerMenu()
            elseif (restrained==0) then
                outputChatBox("Este jugador debe estar restringido para ponerle un vendaje.", 255, 0, 0)
                hidePlayerMenu()
            else
                triggerServerEvent("blindfoldPlayer", localPlayer, player)
                hidePlayerMenu()
            end
        else
            outputChatBox("No tienes un vendaje.", 255, 0, 0)
        end
    end
end

function cremoveBlindfold(button, state, x, y)
    if (button=="left") then
        local blindfolded = getElementData(player, "blindfold")
        if (blindfolded==1) then
            triggerServerEvent("removeBlindfold", localPlayer, player)
            hidePlayerMenu()
        else
            outputChatBox("Este jugador no está vendado.", 255, 0, 0)
            hidePlayerMenu()
        end
    end
end

addEventHandler("onClientKey", root, function(button)
    if (getElementData(localPlayer, "blindfold") == 1) then
        local keys = getBoundKeys("radar")
        if keys and type(keys) == 'table' then
            for keyName, state in pairs(keys) do
                if button == keyName then
                    return cancelEvent()
                end
            end
        end
    end
end)

--------------------
--  RESTRINGIR   --
--------------------
function crestrainPlayer(button, state, x, y)
    if (button=="left") then
        if (exports.global:hasItem(localPlayer, 45) or exports.global:hasItem(localPlayer, 46)) then
            local restrained = getElementData(player, "restrain")
            
            if (restrained==1) then
                outputChatBox("Este jugador ya está restringido.", 255, 0, 0)
                hidePlayerMenu()
            else
                local restrainedObj
                
                if (exports.global:hasItem(localPlayer, 45)) then
                    restrainedObj = 45
                elseif (exports.global:hasItem(localPlayer, 46)) then
                    restrainedObj = 46
                end
                    
                triggerServerEvent("restrainPlayer", localPlayer, player, restrainedObj)
                hidePlayerMenu()
            end
        else
            outputChatBox("No tienes artículos para restringir con.", 255, 0, 0)
            hidePlayerMenu()
        end
    end
end

function cunrestrainPlayer(button, state, x, y)
    if (button=="left") then
        local restrained = getElementData(player, "restrain")
        
        if (restrained==0) then
            outputChatBox("Este jugador no está restringido.", 255, 0, 0)
            hidePlayerMenu()
        else
            local restrainedObj = getElementData(player, "restrainedObj")
            local dbid = getElementData(player, "dbid")
            
            if (exports.global:hasItem(localPlayer, 47, dbid)) or (restrainedObj==46) then -- tiene las llaves, o es una cuerda
                triggerServerEvent("unrestrainPlayer", localPlayer, player, restrainedObj)
                hidePlayerMenu()
            else
                outputChatBox("No tienes las llaves para estas esposas.", 255, 0, 0)
            end
        end
    end
end

--------------------
-- END RESTRAINING--
--------------------

--------------------
--    FRISKING    --
--------------------
gx, gy, wFriskItems, bFriskTakeItem, bFriskClose, gFriskItems, FriskColName = nil

function cfriskPlayer(button, state, x, y)
    if (button=="left") then
        local restrained = getElementData(player, "restrain")
        local injured = getElementData(player, "injuriedanimation")
        
        if restrained ~= 1 and not injured then
            outputChatBox("Este jugador no está restringido ni herido.", 255, 0, 0)
            hidePlayerMenu()
        --[[elseif getElementHealth(localPlayer) < 50 then
            outputChatBox("Necesitas al menos la mitad de salud para registrar a alguien.", 255, 0, 0)
            hidePlayerMenu()]]--
        else
            gx = x
            gy = y
            triggerServerEvent("friskShowItems", localPlayer, player)
            hidePlayerMenu()
        end
    end
end

--------------------
--  FINALIZAR REGISTRO  --
--------------------

function caddFriend()
    triggerServerEvent("addFriend", localPlayer, player)
    hidePlayerMenu()
end

function cremoveFriend()
    triggerServerEvent("social:remove", localPlayer, getElementData(player, "account:id"))
    hidePlayerMenu()
end

function hidePlayerMenu()
    if (isElement(bAddAsFriend)) then
        destroyElement(bAddAsFriend)
    end
    bAddAsFriend = nil
    
    if (isElement(bCloseMenu)) then
        destroyElement(bCloseMenu)
    end
    bCloseMenu = nil

    if (isElement(wRightClick)) then
        destroyElement(wRightClick)
    end
    wRightClick = nil

    if (isElement(wFriskItems)) then
        destroyElement(wFriskItems)
    end
    wFriskItems = nil
    
    ax = nil
    ay = nil
    
    description = nil
    age = nil
    weight = nil
    height = nil
    
    if player then
        removeEventHandler("onClientPlayerQuit", player, hidePlayerMenu)
    end
    
    sent = false
    player = nil
    
    showCursor(false)
end

function checkMenuWasted()
    if source == localPlayer or source == player then
        hidePlayerMenu()
    end
end

addEventHandler("onClientPlayerWasted", root, checkMenuWasted)
