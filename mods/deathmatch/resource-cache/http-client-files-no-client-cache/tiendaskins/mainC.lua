addEvent("N3xT.onShopSkin", true)

local atendente = createPed(41, 204.14228820801,-157.82876586914,1000.5234375, 180)
setElementInterior(atendente, 14)
setElementFrozen(atendente, true)
addEventHandler("onClientPedDamage", atendente, function() cancelEvent() end)

local screen = {guiGetScreenSize()} local x, y = (screen[1]/1366), (screen[2]/768)

local dxSkin = function()
    local moveY = interpolateBetween(0, 0, 0, 10, 0, 0, ((getTickCount() - tick) / 3000), "Linear")
    setCameraMatrix(211.7509765625, -100.986328125-10+moveY, 1005.5306396484,     217.3603515625, -98.79296875, 1005.2578125)
    dxDrawRectangleBorde(x*599, y*669, x*207, y*31, tocolor(0, 0, 0, 150), false)
    dxDrawRectangle(x*805, y*669, x*5, y*31, tocolor(0, 255, 127, 150), false)
    dxDrawText(skins[current].name.." | Valor - #006400$#ffffff"..skins[current].valor, x*610, y*676, x*710, y*686, tocolor(255, 255, 255, 255), x*1, "default-bold", "left", "top", false, false, false, true, false)
    dxDrawText("Utiliza las flechas <- para alternar -> las skins. Enter para comprar. Backspace para cancelar.", x*500, y*646, x*815, y*662, tocolor(255, 255, 255, 255), x*1, "default", "left", "top", false, false, false, false, false)
end

local shop
addEventHandler("N3xT.onShopSkin", root,
    function()
        if (shop ~= true) then
            shop = true
            current = 1
            tick = getTickCount()
            base = createPed(skins[current].id, 217.3603515625, -98.79296875, 1005.2578125)
           -- setElementInterior(base, 14)
            setElementFrozen(base, true)
            setPedAnimation(base, "CLOTHES", "CLO_Pose_Torso")
            addEventHandler("onClientRender", root, dxSkin)
            showCursor(true)
            showChat(false)
            playSoundFrontEnd(8)
        end
    end
)

function keyShop(button)
    if (shop == true) then
        if (button == "arrow_l") then
            if (current > 1) then
                current = current - 1
                setElementModel(base, skins[current].id)
                playSoundFrontEnd(1)
            end
        elseif (button == "arrow_r") then
            if (current < #skins) then
                current = current + 1
                setElementModel(base, skins[current].id)
                playSoundFrontEnd(1)
            end
        elseif (button == "enter") then
            if (getElementModel(localPlayer) ~= skins[current].id) then
                if (getPlayerMoney() >= skins[current].valor) then 
                    takePlayerMoney(skins[current].valor)
                    setElementModel(localPlayer, skins[current].id)
                    outputChatBox("Skin adquirida con éxito, revisa tu inventario!", 0, 255, 0) -- Mensaje de éxito en verde
                    playSoundFrontEnd(12)
                    closeShop()
                else
                    outputChatBox("No tienes dinero suficiente!", 255, 0, 0) -- Mensaje de error en rojo
                end
            else
                outputChatBox("¡Ya tienes esa skin!", 255, 0, 0) -- Mensaje de error en rojo
            end
        elseif (button == "backspace") then
            closeShop()
        end
    end
end

bindKey("arrow_l", "down", keyShop)
bindKey("arrow_r", "down", keyShop)
bindKey("enter", "down", keyShop)
bindKey("backspace", "down", keyShop)


function closeShop()
    fadeCamera(false, 0.1, 0, 0, 0)
    removeEventHandler("onClientRender", root, dxSkin)
    showCursor(false)
    showChat(true)
    playSoundFrontEnd(20)
    destroyElement(base)
    setTimer(fadeCamera, 100, 1, true, 0.5)
    setTimer(setCameraTarget, 100, 1, localPlayer)
    shop = nil
    current = nil
end

function dxDrawRectangleBorde(left, top, width, height, color, postgui)
    if not postgui then
        postgui = false;
    end

    left, top = left + 2, top + 2;
    width, height = width - 4, height - 4;

    dxDrawRectangle(left - 2, top, 2, height, color, postgui);
    dxDrawRectangle(left + width, top, 2, height, color, postgui);
    dxDrawRectangle(left, top - 2, width, 2, color, postgui);
    dxDrawRectangle(left, top + height, width, 2, color, postgui);

    dxDrawRectangle(left - 1, top - 1, 1, 1, color, postgui);
    dxDrawRectangle(left + width, top - 1, 1, 1, color, postgui);
    dxDrawRectangle(left - 1, top + height, 1, 1, color, postgui);
    dxDrawRectangle(left + width, top + height, 1, 1, color, postgui);

    dxDrawRectangle(left, top, width, height, color, postgui);
end