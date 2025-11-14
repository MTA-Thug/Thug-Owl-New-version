local showedLogs, targetPlayer = nil
local isWeaponAmountValid = true
local isAmmoAmountValid = true
local isAmmoPerClipValid = true
local isTargetPlayerValid = false
local spawnCooldown = true

--local logs = ""
local targetPlayerName = ""
local wSelectedWepID = nil
local aSelectedWepID = nil


local getPlayerName_ = getPlayerName
getPlayerName = function( ... )
	s = getPlayerName_( ... )
	return s and s:gsub( "_", " " ) or s
end



local adminTitle = exports.global:getPlayerAdminTitle(localPlayer)
local adminName = getPlayerName(localPlayer)
local adminUsername = getElementData( localPlayer, "account:username" )

function openWeaponCreatorMain(commandName, category)
    if exports.integration:isPlayerAdmin(localPlayer) and getElementData(localPlayer, "loggedin") == 1 then
        if wWeaponsMain then
            closeWeaponCreatorMain()
        end
        
        isWeaponAmountValid = true
        isAmmoAmountValid = true
        isAmmoPerClipValid = true
        isTargetPlayerValid = false
        spawnCooldown = false
        
        GUIEditor_Checkbox = {}
        GUIEditor_Label = {}
        GUIEditor_Image = {}
        
        showCursor(true)
        guiSetInputEnabled(true)
        
        local sx, sy = guiGetScreenSize()
        local wWeaponsMain_x = sx/2-280
        local wWeaponsMain_y = sy/2-115
        wWeaponsMain = guiCreateWindow(wWeaponsMain_x, wWeaponsMain_y, 560, 230, "Creador de Armas Admin v2.0 - MODO RÁPIDO", false)
            guiWindowSetSizable(wWeaponsMain, false)
            lCredit1 = guiCreateLabel(10, 28, 300, 18, "Creador de Armas Admin", false, wWeaponsMain)
                guiSetFont(lCredit1, "default-small")
                guiLabelSetHorizontalAlign(lCredit1, "left", false)
            lCoolDown = guiCreateLabel(130, 28, 300, 18, "", false, wWeaponsMain)
                guiSetFont(lCoolDown, "default-small")
                guiLabelSetHorizontalAlign(lCoolDown, "center", false)
                guiLabelSetColor(lCoolDown, 255, 0, 0)
            verLine = guiCreateStaticImage(279, 42, 1, 100, "images/whitedot.jpg", false, wWeaponsMain)
            HorLine = guiCreateStaticImage(9, 42, 542, 1, "images/whitedot.jpg", false, wWeaponsMain)
            HorLine = guiCreateStaticImage(9, 142, 542, 1, "images/whitedot.jpg", false, wWeaponsMain)
            
            iWeapons = guiCreateStaticImage(30, 55, 57, 62, "weapIcons/gun.png", false, wWeaponsMain)
            GUIEditor_Label[2] = guiCreateLabel(30, 114, 102, 18, "Armas", false, wWeaponsMain)
                guiSetFont(GUIEditor_Label[2], "default-bold-small")
            boxWeapons = guiCreateComboBox(100, 55, 116, 21, "Ninguna", false, wWeaponsMain)
                guiComboBoxAdjustHeight(boxWeapons, 30)
                guiComboBoxAddItem(boxWeapons, "Ninguna")
                guiComboBoxAddItem(boxWeapons, "(22) Colt 45")
                guiComboBoxAddItem(boxWeapons, "(24) Deagle")
                guiComboBoxAddItem(boxWeapons, "(23) Silenciado")
                guiComboBoxAddItem(boxWeapons, "(25) Escopeta")
                guiComboBoxAddItem(boxWeapons, "(32) Tec-9")
                guiComboBoxAddItem(boxWeapons, "(28) Uzi")
                guiComboBoxAddItem(boxWeapons, "(29) MP5")
                guiComboBoxAddItem(boxWeapons, "(30) AK-47")
                guiComboBoxAddItem(boxWeapons, "(31) M4A1")
                guiComboBoxAddItem(boxWeapons, "(18) Molotov")
                guiComboBoxAddItem(boxWeapons, "(03) Palo de Noche")
                guiComboBoxAddItem(boxWeapons, "(08) Katana")
                guiComboBoxAddItem(boxWeapons, "(09) Motosierra")
                guiComboBoxAddItem(boxWeapons, "(01) Nudillos de Bronce")
                guiComboBoxAddItem(boxWeapons, "(34) Francotirador")
                guiComboBoxAddItem(boxWeapons, "(26) Recortada")
                guiComboBoxAddItem(boxWeapons, "(33) Rifle de Caza")
                guiComboBoxAddItem(boxWeapons, "(27) Escopeta de Combate")
                guiComboBoxAddItem(boxWeapons, "(35) Lanzacohetes")
            guiCreateLabel(220, 58, 8, 15, "X", false, wWeaponsMain)
            eWeapons = guiCreateEdit(230, 55, 40, 21, "1", false, wWeaponsMain)
                guiSetEnabled(eWeapons, false)
                guiEditSetReadOnly(eWeapons, true)
                guiSetAlpha(eWeapons, 0.3)
            lErrorWeap = guiCreateLabel(100, 80, 170, 18, "", false, wWeaponsMain)
                guiLabelSetVerticalAlign(lErrorWeap, "top")
                guiSetFont(lErrorWeap, "default-small")
                guiLabelSetHorizontalAlign(lErrorWeap, "right")
                guiLabelSetColor(lErrorWeap, 255, 255, 0)
            
            iAmmo = guiCreateStaticImage(300, 57, 57, 57, "weapIcons/ammo.png", false, wWeaponsMain)
            lAmmo = guiCreateLabel(300, 114, 102, 18, "Munición", false, wWeaponsMain)
                guiSetFont(lAmmo, "default-bold-small")
            boxAmmo = guiCreateComboBox(360, 55, 116, 21, "Ninguna", false, wWeaponsMain)
                guiComboBoxAdjustHeight(boxAmmo, 30)
                guiComboBoxAddItem(boxAmmo, "Ninguna")
                guiComboBoxAddItem(boxAmmo, "(22) Colt 45")
                guiComboBoxAddItem(boxAmmo, "(24) Deagle")
                guiComboBoxAddItem(boxAmmo, "(23) Silenciado")
                guiComboBoxAddItem(boxAmmo, "(25) Escopeta")
                guiComboBoxAddItem(boxAmmo, "(32) Tec-9")
                guiComboBoxAddItem(boxAmmo, "(28) Uzi")
                guiComboBoxAddItem(boxAmmo, "(29) MP5")
                guiComboBoxAddItem(boxAmmo, "(30) AK-47")
                guiComboBoxAddItem(boxAmmo, "(31) M4A1")
                guiComboBoxAddItem(boxAmmo, "(18) Molotov")
                guiComboBoxAddItem(boxAmmo, "(03) Palo de Noche")
                guiComboBoxAddItem(boxAmmo, "(08) Katana")
                guiComboBoxAddItem(boxAmmo, "(09) Motosierra")
                guiComboBoxAddItem(boxAmmo, "(01) Nudillos de Bronce")
                guiComboBoxAddItem(boxAmmo, "(34) Francotirador")
                guiComboBoxAddItem(boxAmmo, "(26) Recortada")
                guiComboBoxAddItem(boxAmmo, "(33) Rifle de Caza")
                guiComboBoxAddItem(boxAmmo, "(27) Escopeta de Combate")
                guiComboBoxAddItem(boxAmmo, "(35) Lanzacohetes")
            guiCreateLabel(480, 58, 8, 15, "X", false, wWeaponsMain)
            eAmmo = guiCreateEdit(495, 55, 40, 21, "1", false, wWeaponsMain)
                guiSetEnabled(eAmmo, false)
                guiEditSetReadOnly(eAmmo, true)
                guiSetAlpha(eAmmo, 0.3)
            lErrorAmmo = guiCreateLabel(367, 78, 170, 18, "", false, wWeaponsMain)
                guiLabelSetVerticalAlign(lErrorAmmo, "top")
                guiSetFont(lErrorAmmo, "default-small")
                guiLabelSetHorizontalAlign(lErrorAmmo, "right")
                guiLabelSetColor(lErrorAmmo, 255, 255, 0)
            
            lAmmoPerClip = guiCreateLabel(380, 90, 70, 17, "Balas/Mag:", false, wWeaponsMain)
                guiSetEnabled(lAmmoPerClip, false)
                guiSetAlpha(lAmmoPerClip, 0.3)
                guiLabelSetHorizontalAlign(lAmmoPerClip, "right")
            eAmmoPerClip = guiCreateEdit(450, 90, 85, 17, "-1 (Cargador Completo)", false, wWeaponsMain)
                guiSetEnabled(eAmmoPerClip, false)
                guiEditSetReadOnly(eAmmoPerClip, true)
                guiSetAlpha(eAmmoPerClip, 0.3)
            addEventHandler("onClientGUIClick", eAmmoPerClip, function()
                guiSetText(eAmmoPerClip, "")
            end, false)
            lErroreAmmoPerClip = guiCreateLabel(367, 108, 170, 18, "", false, wWeaponsMain)
                guiLabelSetVerticalAlign(lErroreAmmoPerClip, "top")
                guiSetFont(lErroreAmmoPerClip, "default-small")
                guiLabelSetHorizontalAlign(lErroreAmmoPerClip, "right")
                guiLabelSetColor(lErroreAmmoPerClip, 255, 255, 0)
            
            guiCreateLabel(13, 153, 326, 28, "Jugador al que deseas dar el arma (Nombre parcial o ID):", false, wWeaponsMain)
            ePlayerName = guiCreateEdit(335, 149, 294, 23, "", false, wWeaponsMain)
            lError = guiCreateLabel(280, 169, 326, 28, "", false, wWeaponsMain)
                guiLabelSetVerticalAlign(lError, "top")
                guiSetFont(lError, "default-small")
                guiLabelSetHorizontalAlign(lError, "center")
                
            -- GUIEditor_Label[15] = guiCreateLabel(10, 180, 118, 19, "Mostrar registros después de dar el arma: ", false, wWeaponsMain)
                -- guiSetFont(GUIEditor_Label[15], "default-small")
                -- guiLabelSetHorizontalAlign(GUIEditor_Label[15], "right")
            -- cbShowLogs = guiCreateCheckBox(130, 177, 22, 19, "", false, false, wWeaponsMain)
            
            bHelp = guiCreateButton(65, 190, 100, 30, "MODO COMPLETO", false, wWeaponsMain)
                guiSetFont(bHelp, "default-bold-small")
            
            bSpawn = guiCreateButton(175, 190, 100, 30, "DAR", false, wWeaponsMain)
                guiSetFont(bSpawn, "default-bold-small")
                guiSetEnabled(bSpawn, false)
            bSpawnc = guiCreateButton(285, 190, 100, 30, "DAR & CERRAR", false, wWeaponsMain)
                guiSetFont(bSpawnc, "default-bold-small")
                guiSetEnabled(bSpawnc, false)
            bClose = guiCreateButton(395, 190, 100, 30, "CANCELAR", false, wWeaponsMain)
                guiSetFont(bClose, "default-bold-small")
            
        addEventHandler("onClientGUIChanged", ePlayerName, checkNameExists)
        addEventHandler("onClientGUIComboBoxAccepted", boxWeapons, boxWeaponsEnableOtherStuff)
        addEventHandler("onClientGUIChanged", eWeapons, validateWeaponAmount)
        addEventHandler("onClientGUIComboBoxAccepted", boxAmmo, boxAmmoEnableOtherStuff)
        addEventHandler("onClientGUIChanged", eAmmo, validateAmmoAmount)
        addEventHandler("onClientGUIChanged", eAmmoPerClip, validateAmmoPerClip)
        addEventHandler("onClientGUIChanged", eAmmoPerClip, validateAround)
        addEventHandler("onClientGUIComboBoxAccepted", boxWeapons, validateAround)
        addEventHandler("onClientGUIChanged", eWeapons, validateAround)
        addEventHandler("onClientGUIComboBoxAccepted", boxAmmo, validateAround)
        addEventHandler("onClientGUIChanged", eAmmo, validateAround)
        addEventHandler("onClientGUIChanged", ePlayerName, validateAround)
        addEventHandler("onClientGUIClick", root, onGuiClick)
    end
end
addCommandHandler("gunmaker", openWeaponCreatorMain, false, false)

--bindKey ( "F4", "up", openWeaponCreatorMain )     -- bind the player's F4 up key

function switchToFullMode()
    local sx, sy = guiGetScreenSize()
    local wWeaponsMain_y = sy/2-115
    local sizex, sizey = guiGetSize(wWeaponsMain, false)
    local x, y = guiGetPosition(wWeaponsMain, false)
    guiSetPosition(wWeaponsMain, x, wWeaponsMain_y-225, false) 
    guiSetSize(wWeaponsMain, sizex, sizey + 450, false)
    guiSetText(wWeaponsMain, "Creador de Armas Admin v2.0 - MODO COMPLETO")
    guiSetVisible(bHelp, false)
    bCloseChart = guiCreateButton(335, 190, 100, 30, "MODO RÁPIDO", false, wWeaponsMain)
        guiSetFont(bCloseChart, "default-bold-small")    
    
    guiSetPosition(bClose, 450, 190, false)
    
    guiSetVisible(bSpawn, false)
    guiSetVisible(bSpawnc, false)
    
    guiSetVisible(boxWeapons, false)
    guiSetVisible(boxAmmo, false)
    
    guiSetEnabled(eWeapons, true)
    guiEditSetReadOnly(eWeapons, false)
    guiSetAlpha(eWeapons, 1)
    
    guiSetEnabled(eAmmo, true)
    guiEditSetReadOnly(eAmmo, false)
    guiSetAlpha(eAmmo, 1)
    
    guiSetEnabled(lAmmoPerClip, true)
    guiSetAlpha(lAmmoPerClip, 1)
    
    guiSetEnabled(eAmmoPerClip, true)
    guiEditSetReadOnly(eAmmoPerClip, false)
    guiSetAlpha(eAmmoPerClip, 1)
    
    eWeaponBox = guiCreateEdit(100, 55, 116, 21, "Haz doble clic izquierdo en la lista", false, wWeaponsMain)
        guiEditSetReadOnly(eWeaponBox, true)
    eAmmoBox = guiCreateEdit(360, 55, 116, 21, "Haz doble clic derecho en la lista abajo", false, wWeaponsMain)
        guiEditSetReadOnly(eAmmoBox, true)
    
    HorLine = guiCreateStaticImage(9, 180, 542, 1, "images/whitedot.jpg", false, wWeaponsMain)
    HorLine = guiCreateStaticImage(9, 230, 542, 1, "images/whitedot.jpg", false, wWeaponsMain)
    verLine = guiCreateStaticImage(279, 180, 1, 51, "images/whitedot.jpg", false, wWeaponsMain)
    local lhelp = guiCreateLabel(30, 185, 250, 50, "- Doble clic izquierdo para spawn de arma\n- Doble clic derecho para spawn de munición\n- Clic medio para copiar información del arma", false, wWeaponsMain)
        guiSetFont(lhelp, "default-bold-small")
        guiLabelSetHorizontalAlign(lhelp, "left", false)
        guiLabelSetVerticalAlign(lhelp, "top", false)
        --guiLabelSetColor(lhelp, 100, 100 , 100)
    local gunChart1 = guiCreateGridList(10, 231, 560, 460, false, wWeaponsMain)
    local columnID = guiGridListAddColumn(gunChart1, "ID", 0.1)
    local columnName = guiGridListAddColumn(gunChart1, "Nombre", 0.3)
    local columnAmmoPerClip = guiGridListAddColumn(gunChart1, "Munición/Clip", 0.1)
    local columnDamage = guiGridListAddColumn(gunChart1, "Daño", 0.1)
    local columnRange = guiGridListAddColumn(gunChart1, "Alcance", 0.1)
    local columnAccuracy = guiGridListAddColumn(gunChart1, "Precisión", 0.1)
    local columnFiringSpeed = guiGridListAddColumn(gunChart1, "Velocidad de Disparo", 0.15)
    
    if columnID then 
        for id = 1, 46, 1 do
            if id == 20 or id == 21 or id == 19 or id == 40 or id == 39 or id == 37 or id == 38 or id == 35 or id == 36 or id == 45 or id == 44 or id == 13 then
                --No hacer nada
            else
                local row = guiGridListAddRow(gunChart1)
                local weapName = getWeaponNameFromID(id):gsub(" ", "")
                
                local weapRange = ""
                if getWeaponProperty(id, "std", "weapon_range") then
                    if getWeaponProperty(id, "std", "weapon_range") > 1.7 then 
                        weapRange = string.format("%.1f", getWeaponProperty(id, "std", "weapon_range"))
                    else
                        weapRange = ""
                    end
                else
                    weapRange = "Masivo"
                end
                
                local weapDamage = ""
                if getWeaponProperty(id, "std", "damage") then
                    if getWeaponProperty(id, "std", "damage") > 1.7 then 
                        weapDamage = getWeaponProperty(id, "std", "damage")
                    else
                        weapDamage = ""
                    end
                else
                    weapDamage = "Masivo"
                end
                
                local weapAmmoPerClip = ""
                if getWeaponProperty(id, "std", "maximum_clip_ammo") then
                    weapAmmoPerClip = getWeaponProperty(id, "std", "maximum_clip_ammo")
                    if weapAmmoPerClip == 0 then
                        weapAmmoPerClip = ""
                    end
                    if weapAmmoPerClip == 1 then
                        weapAmmoPerClip = 2
                    end
                else
                    weapAmmoPerClip = ""
                end
                
                local weapAccuracy = ""
                if getWeaponProperty(id, "std", "accuracy") then
                    weapAccuracy = string.format("%d", getWeaponProperty(id, "std", "accuracy") * 100) .. "%"
                end
                local weapFiringSpeed = ""
                if getWeaponProperty(id, "std", "firing_speed") then
                    weapFiringSpeed = getWeaponProperty(id, "std", "firing_speed")
                    if weapFiringSpeed == 0 then 
                        weapFiringSpeed = "Instantáneo"
                    else
                        weapFiringSpeed = string.format("%.2f", getWeaponProperty(id, "std", "firing_speed")) .. "s"
                    end
                end
                
                guiGridListSetItemText(gunChart1, row, columnID, id, false, false)
                guiGridListSetItemText(gunChart1, row, columnName, weapName, false, false)
                guiGridListSetItemText(gunChart1, row, columnAmmoPerClip, weapAmmoPerClip, false, false)
                guiGridListSetItemText(gunChart1, row, columnDamage, weapDamage, false, false)
                guiGridListSetItemText(gunChart1, row, columnRange, weapRange, false, false)
                guiGridListSetItemText(gunChart1, row, columnAccuracy, weapAccuracy, false, false)
                guiGridListSetItemText(gunChart1, row, columnFiringSpeed, weapFiringSpeed, false, false)
                
            end
        end
        
        function copyToBoxes(button)
            if button == "left" then
                local row, col = guiGridListGetSelectedItem(source)
                if row ~= -1 and col ~= -1 then
                    local weapID = guiGridListGetItemText(source, row, col)
                    local weapName = guiGridListGetItemText(source, row, col + 1)
                    --outputChatBox(weapID.. "-"..weapName)
                    guiSetText(eWeaponBox, "(" .. weapID .. ") " .. weapName)
                else
                    --outputChatBox("[CREADOR DE ARMAS] Necesitas elegir un elemento antes de hacer clic derecho.", 255, 0, 0)
                end
            end
            
            if button == "middle" then
                local row, col = guiGridListGetSelectedItem(source)
                if row ~= -1 and col ~= -1 then
                    local weapID = guiGridListGetItemText(source, row, col)
                    --triggerServerEvent("admin:removehistory", localPlayer, gridID, name)
                    -- destroyElement(wHist)
                    -- wHist = nil
                    
                    -- showCursor(false)
                    weapName = guiGridListGetItemText(source, row, col + 1)
                    weapAmmoPerClip = guiGridListGetItemText(source, row, col + 2)
                    weapDamage = guiGridListGetItemText(source, row, col + 3)
                    weapAccuracy = guiGridListGetItemText(source, row, col + 4)
                    weapFiringSpeed = guiGridListGetItemText(source, row, col + 5)    
                    
                    local tmp = weapName .. " (" .. weapID .. ")"
                    if weapAmmoPerClip ~= "" then
                        tmp = tmp .. " - Munición/clip: " .. weapAmmoPerClip
                    end
                    if weapDamage ~= "" then
                        tmp = tmp .. ", Daño: " .. weapDamage
                    end
                    if weapAccuracy ~= "" then
                        tmp = tmp .. ", Precisión: " .. weapAccuracy
                    end
                    if weapFiringSpeed ~= "" then
                        tmp = tmp .. ", Velocidad de Disparo: " .. weapFiringSpeed .. "."
                    end
                    if setClipboard(tmp) then
                        --outputChatBox("[CREADOR DE ARMAS] Información del arma copiada al portapapeles.")
                        guiSetText(lCoolDown, "Información del arma copiada al portapapeles.")
                        guiLabelSetColor(lCoolDown, 0, 255, 0)
                        setTimer(function ()
                            guiSetText(lCoolDown, "")
                        end, 2000, 1)
                    end
                else
                    --outputChatBox("[CREADOR DE ARMAS] Necesitas seleccionar un arma primero.", 255, 0, 0)
                    guiSetText(lCoolDown, "Necesitas seleccionar un arma primero.")
                    guiLabelSetColor(lCoolDown, 255, 255, 0)
                    setTimer(function ()
                        guiSetText(lCoolDown, "")
                    end, 2000, 1)
                end
            end
            
            if button == "right" then
                local row, col = guiGridListGetSelectedItem(source)
                if row ~= -1 and col ~= -1 then
                    local weapID = guiGridListGetItemText(source, row, col)
                    local weapName = guiGridListGetItemText(source, row, col + 1)
                    --outputChatBox(weapID.. "-"..weapName)
                    guiSetText(eAmmoBox, "(" .. weapID .. ") " .. weapName)
                else
                    --outputChatBox("[CREADOR DE ARMAS] Necesitas seleccionar un arma primero.", 255, 0, 0)
                    guiSetText(lCoolDown, "Necesitas seleccionar un arma primero.")
                    guiLabelSetColor(lCoolDown, 255, 255, 0)
                    setTimer(function ()
                        guiSetText(lCoolDown, "")
                    end, 2000, 1)
                end
            end
        end
        addEventHandler("onClientGUIClick", gunChart1, copyToBoxes)
        
        function spawnWeaponAndAmmo(button)
            if button == "left" then
                local row, col = guiGridListGetSelectedItem(source)
                if row ~= -1 and col ~= -1 then
                    local weapID = guiGridListGetItemText(source, row, col)
                    if not targetPlayer then 
                        guiSetText(lCoolDown, "Por favor, ingresa el Jugador Objetivo.")
                        guiLabelSetColor(lCoolDown, 255, 255, 0)
                        setTimer(function ()
                            guiSetText(lCoolDown, "")
                        end, 2000, 1)
                    elseif not tonumber(guiGetText(eWeapons)) then
                        guiSetText(lCoolDown, "Cantidad de armas inválida.")
                        guiLabelSetColor(lCoolDown, 255, 255, 0)
                        setTimer(function ()
                            guiSetText(lCoolDown, "")
                        end, 2000, 1)
                    else
                        triggerServerEvent("onMakeGun", localPlayer, localPlayer, "makegun", targetPlayer, weapID, tostring(guiGetText(eWeapons)))
                        spawnCooldown = true
                        onCoolDown()
                    end
                else
                    outputChatBox("[CREADOR DE ARMAS] Necesitas elegir un arma", 255, 0, 0)
                end
            end
            
            if button == "right" then
                local row, col = guiGridListGetSelectedItem(source)
                if row ~= -1 and col ~= -1 then
                    local weapID = guiGridListGetItemText(source, row, col)
                    if not targetPlayer then 
                        guiSetText(lCoolDown, "Por favor, ingresa el Jugador Objetivo.")
                        guiLabelSetColor(lCoolDown, 255, 255, 0)
                        setTimer(function ()
                            guiSetText(lCoolDown, "")
                        end, 2000, 1)
                    elseif not tonumber(guiGetText(eAmmo)) then
                        guiSetText(lCoolDown, "Cantidad de paquetes de munición inválida.")
                        guiLabelSetColor(lCoolDown, 255, 255, 0)
                        setTimer(function ()
                            guiSetText(lCoolDown, "")
                        end, 2000, 1)
                    else
                        triggerServerEvent("onMakeAmmo", localPlayer, localPlayer, "makeammo", targetPlayer, weapID, tostring(guiGetText(eAmmoPerClip)), tostring(guiGetText(eAmmo)))
                        spawnCooldown = true
                        onCoolDown()
                    end
                else
                    outputChatBox("[CREADOR DE ARMAS] Necesitas elegir un arma", 255, 0, 0)
                end
            end
        end
        addEventHandler("onClientGUIDoubleClick", gunChart1, spawnWeaponAndAmmo)
    end
end


function closeWeaponCreatorMain()
	removeEventHandler("onClientGUIClick", root, onGuiClick)
	removeEventHandler("onClientGUIChanged", ePlayerName, checkNameExists)
	removeEventHandler("onClientGUIChanged", ePlayerName, validateAround )
	-----
	removeEventHandler ( "onClientGUIComboBoxAccepted", boxWeapons, boxWeaponsEnableOtherStuff)
	removeEventHandler ( "onClientGUIComboBoxAccepted", boxWeapons, validateAround)
	
	removeEventHandler("onClientGUIChanged", eWeapons, validateWeaponAmount)
	removeEventHandler("onClientGUIChanged", eWeapons,  validateAround )
	-----
	removeEventHandler ("onClientGUIComboBoxAccepted", boxAmmo, boxAmmoEnableOtherStuff)
	removeEventHandler ("onClientGUIComboBoxAccepted", boxAmmo, validateAround)
	
	removeEventHandler("onClientGUIChanged", eAmmo, validateAmmoAmount)
	removeEventHandler("onClientGUIChanged", eAmmo, validateAround)
	
	removeEventHandler("onClientGUIChanged", eAmmoPerClip, validateAmmoPerClip)
	removeEventHandler("onClientGUIChanged", eAmmoPerClip, validateAround)
	if wWeaponsMain then
		--killTimer(validateAroundTimer)
		destroyElement(wWeaponsMain)
		wWeaponsMain = nil
	end

	if gunChart1 then
		removeEventHandler("onClientGUIClick", bCloseChart, openWeaponCreatorMain)
		removeEventHandler( "onClientGUIDoubleClick", gunChart,copyToClipBoard)
	end
	showedLogs = nil
	showedLogs, targetPlayer = nil
	isWeaponAmountValid = nil
	isAmmoAmountValid = nil
	isAmmoPerClipValid = nil
	isTargetPlayerValid = nil
	targetPlayerName = nil
	wSelectedWepID = nil
	aSelectedWepID = nil
	spawnCooldown = nil
	
	showCursor(false)
	guiSetInputEnabled(false)
end

function showGunChart()
	if (exports.integration:isPlayerTrialAdmin(localPlayer)) then
		showCursor(true)
		if wWeaponsMain then 
			outputChatBox("[CREADOR DE ARMAS] Por favor, cierra primero el Creador de Armas.", 255, 0, 0)
		elseif wWeaponsChart then
			closeGunChart()
		else
			local sx, sy = guiGetScreenSize()
			local wWeaponsChart_x = sx / 2 - 280
			local wWeaponsChart_y = sy / 2 - 225
			wWeaponsChart = guiCreateWindow(wWeaponsChart_x, wWeaponsChart_y, 560, 450, "Tabla de Armas Admin", false)
				guiWindowSetSizable(wWeaponsChart, false)
			bCloseChart = guiCreateButton(490, 20, 70, 20, "Cerrar", false, wWeaponsChart)
				guiSetFont(bCloseChart, "default-bold-small")
			addEventHandler("onClientGUIClick", bCloseChart, closeGunChart, false)
			
			gunChart1 = guiCreateGridList(0, 0.1, 1, 0.9, true, wWeaponsChart)
			local columnID = guiGridListAddColumn(gunChart1, "ID", 0.1)
			local columnName = guiGridListAddColumn(gunChart1, "Nombre", 0.3)
			local columnAmmoPerClip = guiGridListAddColumn(gunChart1, "Munición/Clip", 0.1)
			local columnDamage = guiGridListAddColumn(gunChart1, "Daño", 0.1)
			local columnRange = guiGridListAddColumn(gunChart1, "Alcance", 0.1)
			local columnAccuracy = guiGridListAddColumn(gunChart1, "Precisión", 0.1)
			local columnFiringSpeed = guiGridListAddColumn(gunChart1, "Velocidad de Disparo", 0.15)
			
			if columnID then 
				for id = 1, 46, 1 do
					if id == 20 or id == 21 or id == 19 or id == 40 or id == 39 or id == 37 or id == 38 or id == 35 or id == 36 or id == 45 or id == 44 or id == 13 then
					--No hacer nada
					else
						local row = guiGridListAddRow(gunChart1)
						local weapName = getWeaponNameFromID(id):gsub(" ", "")
						
						local weapRange = ""
						if getWeaponProperty(id, "std", "weapon_range") then
							if getWeaponProperty(id, "std", "weapon_range") > 1.7 then 
								weapRange = string.format("%.1f", getWeaponProperty(id, "std", "weapon_range"))
							else
								weapRange = ""
							end
						else
							weapRange = "Masivo"
						end
						
						local weapDamage = ""
						if getWeaponProperty(id, "std", "damage") then
							if getWeaponProperty(id, "std", "damage") > 1.7 then 
								weapDamage = getWeaponProperty(id, "std", "damage")
							else
								weapDamage = ""
							end
						else
							weapDamage = "Masivo"
						end
						
						local weapAmmoPerClip = ""
						if getWeaponProperty(id, "std", "maximum_clip_ammo") then
							weapAmmoPerClip = getWeaponProperty(id, "std", "maximum_clip_ammo")
							if weapAmmoPerClip == 0 then
								weapAmmoPerClip = ""
							end
							if weapAmmoPerClip == 1 then
								weapAmmoPerClip = 2
							end
						else
							weapAmmoPerClip = ""
						end
						
						local weapAccuracy = ""
						if getWeaponProperty(id, "std", "accuracy") then
							weapAccuracy = string.format("%d", getWeaponProperty(id, "std", "accuracy") * 100) .. "%"
						end
						
						local weapFiringSpeed = ""
						if getWeaponProperty(id, "std", "firing_speed") then
							weapFiringSpeed = getWeaponProperty(id, "std", "firing_speed")
							if weapFiringSpeed == 0 then 
								weapFiringSpeed = "Instantáneo"
							else
								weapFiringSpeed = string.format("%.2f", getWeaponProperty(id, "std", "firing_speed")) .. "s"
							end
						end
						
						guiGridListSetItemText(gunChart1, row, columnID, id, false, false)
						guiGridListSetItemText(gunChart1, row, columnName, weapName, false, false)
						guiGridListSetItemText(gunChart1, row, columnAmmoPerClip, weapAmmoPerClip, false, false)
						guiGridListSetItemText(gunChart1, row, columnDamage, weapDamage, false, false)
						guiGridListSetItemText(gunChart1, row, columnRange, weapRange, false, false)
						guiGridListSetItemText(gunChart1, row, columnAccuracy, weapAccuracy, false, false)
						guiGridListSetItemText(gunChart1, row, columnFiringSpeed, weapFiringSpeed, false, false)
						
					end
				end
				
				function copyToClipBoard(button)
					if button == "left" then
						local row, col = guiGridListGetSelectedItem(source)
						if row ~= -1 and col ~= -1 then
							local weapID = guiGridListGetItemText(source, row, col)
							--triggerServerEvent("admin:removehistory", localPlayer, gridID, name)
							-- destroyElement(wHist)
							-- wHist = nil
							
							-- showCursor(false)
							weapName = guiGridListGetItemText(source, row, col + 1)
							weapAmmoPerClip = guiGridListGetItemText(source, row, col + 2)
							weapDamage = guiGridListGetItemText(source, row, col + 3)
							weapAccuracy = guiGridListGetItemText(source, row, col + 4)
							weapFiringSpeed = guiGridListGetItemText(source, row, col + 5)
							
							local tmp = weapName .. " (" .. weapID .. ")"
							if weapAmmoPerClip ~= "" then
								tmp = tmp .. " - Munición/clip: " .. weapAmmoPerClip
							end
							if weapDamage ~= "" then
								tmp = tmp .. ", Daño: " .. weapDamage
							end
							if weapAccuracy ~= "" then
								tmp = tmp .. ", Precisión: " .. weapAccuracy
							end
							if weapFiringSpeed ~= "" then
								tmp = tmp .. ", Velocidad de Disparo: " .. weapFiringSpeed .. "."
							end
							if setClipboard(tmp) then
								outputChatBox("[CREADOR DE ARMAS] Información del arma copiada al portapapeles.")
								-- guiSetText(lCoolDown, "Información del arma copiada al portapapeles.")
								-- guiLabelSetColor(lCoolDown, 0, 255, 0)
								-- setTimer(function ()
									-- guiSetText(lCoolDown, "")
								-- end, 2000, 1)
							end
						end
					end
				end
				addEventHandler("onClientGUIClick", gunChart1, copyToClipBoard, false)
			end		
		end
	end
end
addCommandHandler("gunids", showGunChart, false, false)
addCommandHandler("gunlist", showGunChart, false, false)
addCommandHandler("gunchart", showGunChart, false, false)
addCommandHandler("weaponchart", showGunChart, false, false)

function closeGunChart()
	removeEventHandler("onClientGUIClick", gunChart1, copyToClipBoard)
	removeEventHandler("onClientGUIClick", bCloseChart, closeGunChart)
	if wWeaponsChart then 
		destroyElement(wWeaponsChart)
	end
	showCursor(false)
	wWeaponsChart = nil
end

function onGuiClick(button, state)
	if button == "left" then
		if source == bClose then
			closeWeaponCreatorMain()
		elseif source == bSpawnc then		
			triggerEvent("onCoolDown", root)
			if wSelectedWepID ~= nil then
				triggerServerEvent("onMakeGun", localPlayer, localPlayer, "makegun", targetPlayer, wSelectedWepID, tostring(guiGetText(eWeapons)))
				--spawnCooldown = true
			end
			if aSelectedWepID ~= nil then
				triggerServerEvent("onMakeAmmo", localPlayer, localPlayer, "makeammo", targetPlayer, aSelectedWepID, tostring(guiGetText(eAmmoPerClip)), tostring(guiGetText(eAmmo)))
				--spawnCooldown = true
			end
			closeWeaponCreatorMain()
		elseif source == bSpawn then	
			triggerEvent("onCoolDown", root)
			if wSelectedWepID ~= nil then
				triggerServerEvent("onMakeGun", localPlayer, localPlayer, "makegun", targetPlayer, wSelectedWepID, tostring(guiGetText(eWeapons)))
				spawnCooldown = true
			end
			if aSelectedWepID ~= nil then
				triggerServerEvent("onMakeAmmo", localPlayer, localPlayer, "makeammo", targetPlayer, aSelectedWepID, tostring(guiGetText(eAmmoPerClip)), tostring(guiGetText(eAmmo)))
				spawnCooldown = true
			end
		elseif source == bHelp then
			switchToFullMode()
		elseif source == bCloseChart then
			openWeaponCreatorMain()
		end
	end
end

function checkNameExists(theEditBox)
	local found = nil
	local count = 0
	
	local text = guiGetText(theEditBox)
	if text and #text > 0 then
		local players = getElementsByType("player")
		if tonumber(text) then
			local id = tonumber(text)
			for key, value in ipairs(players) do
				if getElementData(value, "playerid") == id then
					found = value
					count = 1
					break
				end
			end
		else
			for key, value in ipairs(players) do
				local username = string.lower(tostring(getPlayerName(value)))
				if string.find(username, string.lower(text)) then
					count = count + 1
					found = value
					break
				end
			end
		end
	end
	
	if (count > 1) then
		isTargetPlayerValid = false
		
		guiSetText(lError, "Múltiples encontrados.")
		guiLabelSetColor(lError, 255, 255, 0)
	elseif (count == 1) then
		isTargetPlayerValid = true
		targetPlayerName = getPlayerName(found)
		guiSetText(lError, "Jugador encontrado: " .. getPlayerName(found) .. " (ID #" .. getElementData(found, "playerid") .. ")")
		guiLabelSetColor(lError, 0, 255, 0)
		targetPlayer = getElementData(found, "playerid") 
	elseif (count == 0) then
		isTargetPlayerValid = false
		
		guiSetText(lError, "Jugador no encontrado.")
		guiLabelSetColor(lError, 255, 0, 0)
	end
end


function validateWeaponAmount(theEditBox)
	if tonumber(guiGetText(theEditBox)) == nil then
		guiSetText(lErrorWeap, "Debe ser numerico!")
		isWeaponAmountValid = false
		
	else
		isWeaponAmountValid = true
		guiSetText(lErrorWeap,"")
	end
end

function validateAmmoAmount(theEditBox)
	if tonumber(guiGetText(theEditBox)) == nil then
		guiSetText(lErrorAmmo, "Debe ser numerico!")
		isAmmoAmountValid = false
		
	else
		isAmmoAmountValid = true
		guiSetText(lErrorAmmo,"")
	end
end

function validateAmmoPerClip(theEditBox)
	if tonumber(guiGetText(theEditBox)) == nil then
		guiSetText(lErroreAmmoPerClip, "Debe ser numerico!")
		isAmmoPerClipValid = false
		
	else
		isAmmoPerClipValid = true
		guiSetText(lErroreAmmoPerClip,"")
	end
end

function boxWeaponsEnableOtherStuff(boxWeapons)
	wSelectedWepID = tonumber(string.sub(guiComboBoxGetItemText ( boxWeapons, guiComboBoxGetSelected(boxWeapons)), 2, 3))
	if wSelectedWepID == nil then
		guiSetEnabled(eWeapons, false)
		guiSetAlpha(eWeapons, 0.3)
		guiEditSetReadOnly(eWeapons, true)
	else
		guiSetEnabled(eWeapons, true)
		guiSetAlpha(eWeapons, 1)
		guiEditSetReadOnly(eWeapons, false)
	end
end

function boxAmmoEnableOtherStuff(boxAmmo)
	aSelectedWepID = tonumber(string.sub(guiComboBoxGetItemText ( boxAmmo, guiComboBoxGetSelected(boxAmmo)), 2, 3))
	if aSelectedWepID == nil then
		guiSetEnabled(eAmmo, false)
		guiSetAlpha(eAmmo, 0.3)
		guiEditSetReadOnly(eAmmo, true)
		
		guiSetEnabled(lAmmoPerClip, false)
		guiSetAlpha(lAmmoPerClip, 0.3)
		
		guiSetEnabled(eAmmoPerClip, false)
		guiSetAlpha(eAmmoPerClip, 0.3)
		guiEditSetReadOnly(eAmmoPerClip, true)
		
	else
		guiSetEnabled(eAmmo, true)
		guiSetAlpha(eAmmo, 1)
		guiEditSetReadOnly(eAmmo, false)
		
		guiSetEnabled(lAmmoPerClip, true)
		guiSetAlpha(lAmmoPerClip, 1)
		
		guiSetEnabled(eAmmoPerClip, true)
		guiSetAlpha(eAmmoPerClip, 1)
		guiEditSetReadOnly(eAmmoPerClip, false)
	end
end

function validateAround()
	if spawnCooldown == false then 
		if wSelectedWepID ~= nil and aSelectedWepID ~= nil and isTargetPlayerValid then
			if isWeaponAmountValid and isAmmoAmountValid and isTargetPlayerValid then
				guiSetEnabled(bSpawnc, true)
				guiSetEnabled(bSpawn, true)
			else
				guiSetEnabled(bSpawnc, false)
				guiSetEnabled(bSpawn, false)
			end
		end
		
		if wSelectedWepID ~= nil and aSelectedWepID == nil and isTargetPlayerValid then
			if isWeaponAmountValid and isTargetPlayerValid then
				guiSetEnabled(bSpawnc, true)
				guiSetEnabled(bSpawn, true)
			else
				guiSetEnabled(bSpawnc, false)
				guiSetEnabled(bSpawn, false)
			end
		end
		
		if aSelectedWepID ~= nil and wSelectedWepID == nil and isTargetPlayerValid then
			if isAmmoAmountValid and isTargetPlayerValid then
				guiSetEnabled(bSpawnc, true)
				guiSetEnabled(bSpawn, true)
			else
				guiSetEnabled(bSpawnc, false)
				guiSetEnabled(bSpawn, false)
			end
		end
		
		if aSelectedWepID == nil and wSelectedWepID == nil and isTargetPlayerValid then
			guiSetEnabled(bSpawnc, false)
			guiSetEnabled(bSpawn, false)
		end
	else
		guiSetEnabled(bSpawnc, false)
		guiSetEnabled(bSpawn, false)
	end
end

addEvent("onCoolDown", true)
function onCoolDown()
	spawnCooldown = true
	if wWeaponsMain and isElement(wWeaponsMain) then
		guiSetEnabled(wWeaponsMain, false)
	end
	if lCoolDown and isElement(lCoolDown) then
		guiSetText(lCoolDown, "Cooldown...")
	end
	function timer()
		spawnCooldown = false
		if wWeaponsMain and isElement(wWeaponsMain) then
			guiSetEnabled(wWeaponsMain, true)
		end
		if lCoolDown and isElement(lCoolDown) then
			guiSetText(lCoolDown, "")
		end
	end
	timerCool2 = setTimer(timer, 1000, 1)
end
addEventHandler("onCoolDown", root, onCoolDown)

function guiComboBoxAdjustHeight ( combobox, itemcount )
    if getElementType ( combobox ) ~= "gui-combobox" or type ( itemcount ) ~= "number" then error ( "Invalid arguments @ 'guiComboBoxAdjustHeight'", 2 ) end
    local width = guiGetSize ( combobox, false )
    return guiSetSize ( combobox, width, ( itemcount * 20 ) + 20, false )
end


