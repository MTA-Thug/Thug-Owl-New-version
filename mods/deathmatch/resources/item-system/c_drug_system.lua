addEvent("onClientVehicleEnterDelayed")

wChemistrySet, gChemicals, colChemSlot, colChemName, chemItems, bMixItems, bChemClose = nil
local selectedItem1 = nil
local selectedItem2 = nil

function showChemistrySet()
	if not (wItems) then
		if not (wChemistrySet) then
			local width, height = 600, 500
			local scrWidth, scrHeight = guiGetScreenSize()
			local x = scrWidth/2 - (width/2)
			local y = scrHeight/2 - (height/2)
			
			wChemistrySet = guiCreateWindow(x, y, width, height, "Set de química", false)
			guiWindowSetSizable(wChemistrySet, false)
			
			local items = getItems(localPlayer)
					
			chemItems = { }
			
			if items then
				for slot, item in ipairs(items) do
					if item and item[1] >= 30 and item[1] <= 33 then
						chemItems[slot] = { }
						chemItems[slot][1] = getItemName(item[1])
						chemItems[slot][2] = item[1]
						chemItems[slot][3] = slot
					end
				end
			end
			
			-- ITEMS
			gChemicals = guiCreateGridList(0.025, 0.05, 0.95, 0.85, true, wChemistrySet)
			
			colChemSlot = guiGridListAddColumn(gChemicals, "Ranura", 0.1)
			colChemName = guiGridListAddColumn(gChemicals, "Nombre", 0.855)
			
			guiGridListSetSelectionMode(gChemicals, 0) -- Permitir selección simple
			
			for k, v in pairs(chemItems) do
				local itemid = tonumber(chemItems[k][2])

				local itemtype = getItemType(itemid)
			
				if (itemtype) then
					local row = guiGridListAddRow(gChemicals)
					guiGridListSetItemText(gChemicals, row, colChemSlot, tostring(chemItems[k][3]), false, true)
					guiGridListSetItemText(gChemicals, row, colChemName, tostring(chemItems[k][1]), false, false)
				end
			end

			-- buttons
			bMixItems = guiCreateButton(0.05, 0.91, 0.7, 0.15, "Mezcla seleccionada", true, wChemistrySet)
			addEventHandler("onClientGUIClick", bMixItems, mixItems, false)
			guiSetEnabled(bMixItems, false)
			
			bChemClose = guiCreateButton(0.8, 0.91, 0.15, 0.15, "Cerrar", true, wChemistrySet)

			addEventHandler("onClientGUIClick", gChemicals, onItemClick, false) -- Cambiado a onItemClick
			addEventHandler("onClientGUIClick", bChemClose, hideChemistrySet, false)
			showCursor(true)
		else
			hideChemistrySet()
		end
	end
end

function hideChemistrySet()
	colChemSlot = nil
	colChemName = nil
	
	destroyElement(gChemicals)
	gChemicals = nil
	
	chemItems = nil
	
	destroyElement(wChemistrySet)
	wChemistrySet = nil
	
	showCursor(false)
end

function onItemClick(button, state)
	if state == "up" then
		local selectedRow = guiGridListGetSelectedItem(gChemicals)
		if selectedRow ~= -1 then
			local selectedSlot = tonumber(guiGridListGetItemText(gChemicals, selectedRow, colChemSlot))
			
			if button == "left" then
				if selectedItem1 == selectedSlot then
					selectedItem1 = nil
				elseif selectedItem2 == selectedSlot then
					selectedItem2 = nil
				elseif selectedItem1 == nil then
					selectedItem1 = selectedSlot
				elseif selectedItem2 == nil then
					selectedItem2 = selectedSlot
				else
					selectedItem1 = selectedItem2
					selectedItem2 = selectedSlot
				end
			elseif button == "right" then
				if selectedItem2 == selectedSlot then
					selectedItem2 = nil
				elseif selectedItem1 == nil then
					selectedItem1 = selectedSlot
				elseif selectedItem2 == nil then
					selectedItem2 = selectedSlot
				else
					selectedItem2 = selectedItem1
					selectedItem1 = selectedSlot
				end
			end
			
			updateSelectionVisual()
			updateMixButton()
		end
	end
end

function updateSelectionVisual()
	-- Deseleccionar todos los ítems
	for row = 0, guiGridListGetRowCount(gChemicals) - 1 do
		guiGridListSetItemColor(gChemicals, row, colChemName, 255, 255, 255) -- Blanco (no seleccionado)
	end
	
	-- Resaltar ítems seleccionados
	if selectedItem1 then
		local row = getRowBySlot(selectedItem1)
		if row then
			guiGridListSetItemColor(gChemicals, row, colChemName, 0, 255, 0) -- Verde (seleccionado)
		end
	end
	
	if selectedItem2 then
		local row = getRowBySlot(selectedItem2)
		if row then
			guiGridListSetItemColor(gChemicals, row, colChemName, 0, 255, 0) -- Verde (seleccionado)
		end
	end
end

function getRowBySlot(slot)
	for row = 0, guiGridListGetRowCount(gChemicals) - 1 do
		if tonumber(guiGridListGetItemText(gChemicals, row, colChemSlot)) == slot then
			return row
		end
	end
	return nil
end

function updateMixButton()
	if selectedItem1 and selectedItem2 then
		guiSetEnabled(bMixItems, true)
	else
		guiSetEnabled(bMixItems, false)
	end
end

function mixItems(button, state)
	if (button == "left" and state == "up") then
		if (selectedItem1 and selectedItem2) then
			local row1item = chemItems[selectedItem1][2]
			local row2item = chemItems[selectedItem2][2]
			
			local row1name = chemItems[selectedItem1][1]
			local row2name = chemItems[selectedItem2][1]
			
			triggerServerEvent("mixDrugs", localPlayer, row1item, row2item, row1name, row2name)
		end
		
		selectedItem1 = nil
		selectedItem2 = nil
		updateSelectionVisual()
		updateMixButton()
		hideChemistrySet()
	end
end


local drugMessages = {
    "¡Vete al diablo, amigo!",
    "¡Guau, amigo, estás volando!",
    "¡Necesitamos algo de drogas, AMIGO!",
    "¡Un poco de la vieja furia de Love Fist!",
    "¡Oye, amigo, ¿por qué tus piernas están hechas papilla?",
    "¿Quieres bailar, hijo de puta?",
    "Amigo, quiero algo de esa mierda. ¿Qué es?",
    "Voy a llamar a la policía."
}

function doRandomMessage()
	local x, y, z = getElementPosition(localPlayer)
	local colSphere = createColSphere(x, y, z, 10)
	
	local players = getElementsByType("player")

	for key, value in ipairs(players) do
		if (value~=localPlayer) then
			local px, py , pz = getElementPosition(value)
			if (getDistanceBetweenPoints3D(x, y, z, px, py, pz)<15) then
				local rand2 = math.random(1, #drugMessages)
				local charname = getPlayerName(value)
				charname = string.gsub(tostring(charname), "_", " ")
				outputChatBox(charname .. " Says: " .. drugMessages[rand2], 255, 255, 255)
				break
			end
		end
	end
end


addEventHandler("onClientVehicleEnter", root, 
	function( player )
		if player == localPlayer then
			setTimer(
				function( source )
					if isPedInVehicle( localPlayer ) then
						triggerEvent( "onClientVehicleEnterDelayed", source, localPlayer )
					end
				end, 500, 1, source
			)
		end
	end
)

-- MARIHUANA EFFECT
marijuanaEffect = false
marijuanaTimer = nil

function doMarijuanaEffect()
    if not (marijuanaEffect) then
        marijuanaEffect = true
        setGameSpeed(0.9)
        setCameraShakeLevel(50)
        setSkyGradient(50, 150, 50, 50, 150, 50)

        marijuanaTimer = setTimer(resetMarijuanaEffect, 300000, 1)
    end
end

function resetMarijuanaEffect()
    marijuanaEffect = false
    setGameSpeed(1)
    setCameraShakeLevel(0)
    resetSkyGradient()
end


-- COCAINE EFFECT
cocaineEffect = false
cocaineTimer = nil
sonidococaine = nil
masvelocidadcocaine = nil
menosvelocidadcocaine = nil
masvidacocaine = nil
menosvidacocaine = nil
healthCheckTimercocaine = nil

function doCocaineEffect()
    if not cocaineEffect then
        cocaineEffect = true
        setGameSpeed(1.2)
        setSkyGradient(200, 200, 200, 255, 255, 255)
		local randomheal = math.random(1, 15)
        setElementHealth(getLocalPlayer(), getElementHealth(getLocalPlayer())-randomheal)
        sonidococaine1 = playSound(":resources/cocaine1.mp3", true)
		sonidococaine2 = playSound(":resources/cocaine2.mp3", true)
		sonidococaine3 = playSound(":resources/cocaine3.mp3", true)
		sonidococaine4 = playSound(":resources/cocaine4.mp3", true)
		sonidococaine5 = playSound(":resources/cocaine5.mp3", true)
        setSoundVolume(sonidococaine1, 0.031)
		setSoundVolume(sonidococaine2, 0.031)
		setSoundVolume(sonidococaine3, 0.031)
		setSoundVolume(sonidococaine4, 0.031)
		setSoundVolume(sonidococaine5, 0.031)

        cocaineTimer = setTimer(resetEcstasyEffect, 120000, 1)

        healthCheckTimer = setTimer(checkHealth, 1000, 0)
    end
end

function resetCocaineEffect()
    cocaineEffect = false
    setGameSpeed(1)
    resetSkyGradient()
    if masvelocidad then killTimer(masvelocidad) end
    if menosvelocidad then killTimer(menosvelocidad) end
    if masvida then killTimer(masvida) end
    if menosvida then killTimer(menosvida) end
    if cocaineTimer then killTimer(cocaineTimer) end
    if healthCheckTimer then killTimer(healthCheckTimer) end
    if sonidococaine1 then stopSound(sonidococaine1) end
	if sonidococaine2 then stopSound(sonidococaine2) end
	if sonidococaine3 then stopSound(sonidococaine3) end
	if sonidococaine4 then stopSound(sonidococaine4) end
	if sonidococaine5 then stopSound(sonidococaine5) end
end

-- ECSTASY EFFECT
ecstasyEffect = false
ecstasyTimer = nil
sonidoextasis = nil
masvelocidad = nil
menosvelocidad = nil
masvida = nil
menosvida = nil
healthCheckTimer = nil

function doEcstasyEffect()
    if not ecstasyEffect then
        ecstasyEffect = true
        masvelocidad = setTimer(function () setGameSpeed(1.4) end, 6000, 0)
        menosvelocidad = setTimer(function () setGameSpeed(0.8) end, 7500, 0)
        setSkyGradient(255, 192, 203, 255, 105, 180)
        masvida = setTimer(function () setElementHealth(getLocalPlayer(), getElementHealth(getLocalPlayer())-5) end, 5000, 7)
        menosvida = setTimer(function() setElementHealth(getLocalPlayer(), getElementHealth(getLocalPlayer())+3) end, 7500, 7)
        sonidoextasis = playSound(":resources/extasis.mp3", true)
        setSoundVolume(sonidoextasis, 0.03)

        ecstasyTimer = setTimer(resetEcstasyEffect, 120000, 1)

        healthCheckTimer = setTimer(checkHealth, 1000, 0)
    end
end

function resetEcstasyEffect()
    ecstasyEffect = false
    setGameSpeed(1)
    resetSkyGradient()
    if masvelocidad then killTimer(masvelocidad) end
    if menosvelocidad then killTimer(menosvelocidad) end
    if masvida then killTimer(masvida) end
    if menosvida then killTimer(menosvida) end
    if ecstasyTimer then killTimer(ecstasyTimer) end
    if healthCheckTimer then killTimer(healthCheckTimer) end
    if sonidoextasis then stopSound(sonidoextasis) end
end

function checkHealth()
    if getElementHealth(getLocalPlayer()) <= 0 then
        resetEcstasyEffect()
    end
end


-- HEROÍNA EFFECT
heroineEffect = false
heroineTimer = nil

function doHeroineEffect()
    if not (heroineEffect) then
        heroineEffect = true
        setGameSpeed(0.5)
        setCameraShakeLevel(100)
        setSkyGradient(50, 50, 50, 25, 25, 25)
        
        -- Deshabilitar temporalmente los controles del jugador
       -- toggleAllControls(false)
        
        heroineTimer = setTimer(resetHeroineEffect, 300000, 1)
    end
end

function resetHeroineEffect()
    heroineEffect = false
    setGameSpeed(1)
    setCameraShakeLevel(0)
    resetSkyGradient()
    
    toggleAllControls(true)
end

-- MORPHINE EFFECT
morphineEffect = false
morphineTimer = nil
healthRegenTimer = nil
healthCheckTimer = nil

function doMorphineEffect()
    if not morphineEffect then
        morphineEffect = true
        setGameSpeed(0.5)
        setCameraShakeLevel(100)
        setSkyGradient(50, 50, 50, 25, 25, 25)
    
        -- Prohibir que el jugador salte
        toggleControl("jump", false)

        -- Inicia el temporizador de regeneración de vida
        healthRegenTimer = setTimer(function ()
            local player = getLocalPlayer()
            local currentHealth = getElementHealth(player)
            if currentHealth < 100 then
                local newHealth = math.min(currentHealth + 2, 100)
                setElementHealth(player, newHealth)
            end
        end, 4000, 0)

        -- Inicia el temporizador para resetear el efecto de morfina
        morphineTimer = setTimer(resetMorphineEffect, 300000, 1)

        -- Inicia el temporizador de verificación de salud
        healthCheckTimer = setTimer(checkHealthMor, 1000, 0)
    end
end

function resetMorphineEffect()
    morphineEffect = false
    setGameSpeed(1)
    setCameraShakeLevel(0)
    resetSkyGradient()
    
    -- Permitir saltar de nuevo
    toggleControl("jump", true)

    -- Detener todos los temporizadores activos
    if healthRegenTimer then killTimer(healthRegenTimer) end
    if morphineTimer then killTimer(morphineTimer) end
    if healthCheckTimer then killTimer(healthCheckTimer) end
end

function checkHealthMor()
    if getElementHealth(getLocalPlayer()) <= 0 then
        resetMorphineEffect()
    end
end


-- Registrar los eventos en el cliente
addEvent("doMarijuanaEffect", true)
addEventHandler("doMarijuanaEffect", root, doMarijuanaEffect)

addEvent("doCocaineEffect", true)
addEventHandler("doCocaineEffect", root, doCocaineEffect)

addEvent("doEcstasyEffect", true)
addEventHandler("doEcstasyEffect", root, doEcstasyEffect)

addEvent("doMorphineEffect", true)
addEventHandler("doMorphineEffect", root, doHeroineEffect)

addEvent("doHeroineEffect", true)
addEventHandler("doHeroineEffect", root, doHeroineEffect)

function resetAllDrugs()
    -- Reinicia el efecto de la marihuana
        if isTimer(marijuanaTimer) then
            killTimer(marijuanaTimer)
        end
        resetMarijuanaEffect()
    
        if isTimer(cocaineTimer) then
            killTimer(cocaineTimer)
        end
        resetCocaineEffect()
    
        if isTimer(ecstasyTimer) then
            killTimer(ecstasyTimer)
        end
        resetEcstasyEffect()
    
        if isTimer(heroineTimer) then
            killTimer(heroineTimer)
        end
        resetHeroineEffect()
		
        if isTimer(morphineTimer) then
            killTimer(morphineTimer)
        end
        resetMorphineEffect()
end

-- Asocia el evento al manejador de la función resetAllDrugs
addEvent("resetAllDrugs", true)
addEventHandler("resetAllDrugs", root, resetAllDrugs)
