local wComputer
local screenWidth, screenHeight = guiGetScreenSize()
local launcherIconSize = 48
local launcherIconPadding = 20

local computerWidth = 800
local computerHeight = 500
local computerX = (screenWidth - computerWidth)/2
local computerY = (screenHeight - computerHeight)/2 + 10

function createComputerGUI(computerName, websiteToStartOn)
    if wComputer then
        return
    end

    -- ¿Qué sitio queremos que abra nuestra computadora al iniciar?
    websiteToStartOn = websiteToStartOn or 'www.google.sa'

    wComputer = guiCreateWindow(computerX, computerY, computerWidth, computerHeight + 29, computerName or "Computadora", false)
    guiWindowSetSizable(wComputer, false)
    desktopImage = guiCreateStaticImage(0, 20, computerWidth, computerHeight, "wallpaper.jpg", false, wComputer)

    local launcherButtons = {
        { icon = 'chromium.png', fn = function() openBrowser(websiteToStartOn) end },
        { icon = 'mail.png', fn = openEmailWindow },
        { icon = 'shutdown.png', fn = closeComputerWindow },
    }

    local launcherX = (computerWidth - (#launcherButtons * (launcherIconSize + launcherIconPadding) + launcherIconPadding)) / 2
    local launcherY = computerHeight - launcherIconSize - launcherIconPadding
    for i, button in ipairs(launcherButtons) do
        local image = guiCreateStaticImage(launcherX + (i-1) * (launcherIconSize + launcherIconPadding), launcherY, launcherIconSize, launcherIconSize, "icons/" .. button.icon, false, desktopImage)
        if button.fn then
            addEventHandler("onClientGUIClick", image, button.fn, false)
        else
            outputDebugString('El botón ' .. button.icon .. ' no tiene función asignada')
        end
    end

    local toggleInput = guiCreateButton(0, computerHeight - 24, 90, 24, "Alternar Entrada", false, desktopImage)
    addEventHandler("onClientGUIClick", toggleInput, toggleChatboxComputer)

    showCursor(true)
    guiSetInputEnabled(true)
end
-- addCommandHandler("pc", function() createComputerGUI("PC de Prueba", "www.mdc.gov") end)
addEvent("useCompItem", true)
addEventHandler("useCompItem", root, createComputerGUI)

-- ¿Es necesario esto?
function toggleChatboxComputer(key, state)
    if key == "left" and state == "down" then
        if (source == chatButton) then
            if (guiGetInputEnabled()) then
                guiSetInputEnabled(false)
                showCursor(false)
                outputChatBox("Chatbox activo", 0, 255, 0, true)
                outputChatBox("Presiona M en el teclado para volver y usar la computadora")
            else
                guiSetInputEnabled(true)
                showCursor(false)
                outputChatBox("Ventana de computadora activa", 0, 255, 0, true)
            end
        end
    end
end

-- ¿Es necesario esto?
function toggleChatboxComputer2(key, keyState)
    if (key == "m") then
        if (wComputer and isElement(wComputer) and guiGetVisible(wComputer)) then
            if (guiGetInputEnabled()) then
                guiSetInputEnabled(false)
                outputChatBox("Chatbox activo", 0, 255, 0, true)
                outputChatBox("Presiona M en el teclado para volver y usar la computadora")
            else
                guiSetInputEnabled(true)
                outputChatBox("Ventana de computadora activa", 0, 255, 0, true)
            end
        end
    end
end
bindKey("m", "down", toggleChatboxComputer2)

function closeComputerWindow()
    close_email_window()
    closeBrowser()
    -- GUI de Escritorio de la Computadora.
    if wComputer then
        destroyElement(wComputer)
        wComputer = nil
    end

    guiSetInputEnabled(false)
    showCursor(false)
end
addCommandHandler("ctl+alt+del", closeComputerWindow) -- Comando de cierre de emergencia.

----------------------------------------

addEventHandler("onClientResourceStop", getResourceRootElement(),
    function()
        closeComputerWindow()
    end
)
