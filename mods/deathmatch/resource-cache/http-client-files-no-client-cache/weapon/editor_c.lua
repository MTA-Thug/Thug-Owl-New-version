--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

local GUIEditor = {
    label = {},
    edit = {},
    button = {},
    window = {},
    combobox = {},
    memo = {}
}
local sx, sy = guiGetScreenSize()

function openEditor(item)
    local item_values = exports.global:explode(":", item[2])
    closeEditor()
    guiSetInputEnabled(true)
    local wo = 50

    -- Crear ventana de edición
    GUIEditor.window[1] = guiCreateWindow(sx/2-(280+wo)/2, sy/2-237-2, 280+wo, 237, "Modificando '"..(item_values[3] or "").."'", false)
    guiWindowSetSizable(GUIEditor.window[1], false)

    -- Etiqueta y campo de texto para el nombre
    GUIEditor.label[1] = guiCreateLabel(16, 32, 62, 24, "Nombre:", false, GUIEditor.window[1])
    guiLabelSetVerticalAlign(GUIEditor.label[1], "center")
    GUIEditor.edit[1] = guiCreateEdit(78, 32, 187+wo, 24, item_values[3] or "", false, GUIEditor.window[1])
    guiEditSetMaxLength(GUIEditor.edit[1], 50)

    -- Etiqueta y campo de texto para el modelo
    GUIEditor.label[150] = guiCreateLabel(16, 62, 62, 24, "Modelo:", false, GUIEditor.window[1])
    guiLabelSetVerticalAlign(GUIEditor.label[150], "center")
    GUIEditor.edit[150] = guiCreateEdit(78, 62, 187+wo, 24, item[6] and item[6].customModel or "", false, GUIEditor.window[1])
    guiEditSetMaxLength(GUIEditor.edit[150], 50)
    guiSetEnabled(GUIEditor.edit[150], false)

    -- Etiqueta y combo box para el cartucho
    GUIEditor.label[2] = guiCreateLabel(16, 92, 62, 24, "Cartucho:", false, GUIEditor.window[1])
    guiLabelSetVerticalAlign(GUIEditor.label[2], "center")
    local ammo, ammo_id = getAmmoForWeapon(tonumber(item_values[1]))
    GUIEditor.combobox[1] = guiCreateComboBox(78, 92, 187+wo, 24, ammo and ammo.cartridge or "N/A", false, GUIEditor.window[1])
    guiSetEnabled(GUIEditor.combobox[1], false)

    -- Etiqueta y memo para otros detalles
    GUIEditor.label[3] = guiCreateLabel(16, 122, 62, 24, "Otros:", false, GUIEditor.window[1])
    guiLabelSetVerticalAlign(GUIEditor.label[3], "center")

    local serials = exports.global:retrieveWeaponDetails(item_values[2])
    local gun_source = tonumber(serials[2])
    local buffer = ''
    if gun_source then
        buffer = buffer.."Serial: '"..item_values[2].."': \n"
        local gun_creator = tonumber(serials[3])
        local characterName = gun_creator and exports.cache:getCharacterNameFromID(gun_creator) or "Desconocido"

        if gun_source == 1 then
            buffer = buffer.." - Fuente: Creado por un administrador.\n"
            buffer = buffer.." - Creado por: "..characterName.."\n"
        elseif gun_source == 2 then
            buffer = buffer.." - Fuente: Deber de facción\n"
            buffer = buffer.." - Creado para: "..characterName.."\n"
        elseif gun_source == 3 then
            buffer = buffer.." - Fuente: Armería\n"
            buffer = buffer.." - Autorizado bajo licencia de armas de: "..characterName.."\n"
        elseif gun_source == 4 then
            buffer = buffer.." - Fuente: NPC de Drop de facción\n"
            buffer = buffer.." - Creado por: "..characterName..")\n"
        else
            buffer = buffer.." - No se pudo recuperar información.\n"
        end
    end
    GUIEditor.memo[1] = guiCreateMemo(78, 122, 187+wo, 97, buffer, false, GUIEditor.window[1])
    guiMemoSetReadOnly(GUIEditor.memo[1], true)

    -- Botones de guardar y cerrar
    GUIEditor.button[1] = guiCreateButton(16, 152, 52, 30, "Guardar", false, GUIEditor.window[1])
    GUIEditor.button[2] = guiCreateButton(16, 182, 52, 30, "Cerrar", false, GUIEditor.window[1])

    -- Manejar eventos de clic en botones
    addEventHandler('onClientGUIClick', GUIEditor.window[1], function()
        if source == GUIEditor.button[2] then
            closeEditor()
        elseif source == GUIEditor.button[1] then
            triggerServerEvent('weapon:modify', resourceRoot, item[3], {[3] = guiGetText(GUIEditor.edit[1]), [5] = 1}, guiGetText(GUIEditor.edit[150]))
            closeWeaponInteract()
        end
    end)

    -- Manejar el cambio de personaje y cerrar el editor si es necesario
    addEventHandler('account:changingchar', root, closeEditor)
end

function closeEditor()
    if GUIEditor.window[1] and isElement(GUIEditor.window[1]) then
        destroyElement(GUIEditor.window[1])
        GUIEditor.window[1] = nil
        guiSetInputEnabled(false)
        removeEventHandler('account:changingchar', root, closeEditor)
    end
end
