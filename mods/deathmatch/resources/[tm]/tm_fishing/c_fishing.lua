--[[function getAColPos()
	local x, y, z = getElementPosition(localPlayer)
	local stringText = ""..x..", "..y..","
	
	setClipboard(stringText)
end
addCommandHandler("col", getAColPos)]]

reelingProgress = 20
local pFish = nil
local state = 0
local sound = false

function getRGBColorBar(percentage)
    if percentage < 0 then
        percentage = 0
    elseif percentage > 100 then
        percentage = 100
    end

    local r = math.floor(255 * (100 - percentage) / 100)
    local g = math.floor(255 * percentage / 100)
    local b = 0

    return {r, g, b}
end

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

function reelSound(sState)
	if sState == true then
		sound = playSound("reeling.mp3")
		setSoundVolume(sound, 0.1, true) -- Ajustar el volumen del sonido al 10%
	elseif sState == false then
		if isElement(sound) then
			destroyElement(sound)
		end
	end
end

function checkForWater()
	if getElementDimension(localPlayer) ~= 0 then
		outputChatBox("¡No puedes pescar en interiores!", 255, 0, 0)
		return
	end
	
	local x, y, z = getPositionFromElementOffset(localPlayer, 0, 9, 1)
	local x2, y2, z2 = getPositionFromElementOffset(localPlayer, 0, 14, -2)
	
	if isLineOfSightClear(x, y, z, x2, y2, z2, true, false, false, true) then -- comprobar que no haya obstrucción
		local x, y, z = getPositionFromElementOffset(localPlayer, 0, 10, 1)
		local x2, y2, z2 = getPositionFromElementOffset(localPlayer, 0, 15, -10)
		
		if testLineAgainstWater(x, y, z, x2, y2, z2) then -- comprobar que haya agua enfrente
			-- comprobar si el jugador está en una zona donde no se puede pescar
			for _, colshape in ipairs(getElementsByType("colshape")) do
				if isElementWithinColShape(localPlayer, colshape) then
					if getElementData(colshape, "fishing:no") then
						return outputChatBox("¡No puedes pescar aquí!", 255, 0, 0)
					end
				end
			end
			
			local elementStandingOn = getPedContactElement(localPlayer)
			if elementStandingOn and getElementType(elementStandingOn) == "vehicle" then
				triggerServerEvent("castFishingRod", localPlayer, localPlayer, false, false, "yes", elementStandingOn)
			else
				triggerServerEvent("castFishingRod", localPlayer, localPlayer, false, false, "yes", false)
			end
		else
			triggerServerEvent("castFishingRod", localPlayer, localPlayer, false, false, "no")
		end
	else
		triggerServerEvent("castFishingRod", localPlayer, localPlayer, false, false, "block")
	end
end
addEvent("checkForWaterFishing", true)
addEventHandler("checkForWaterFishing", root, checkForWater)

function castRodClient()
	local x, y, z = getElementPosition(localPlayer)
	
	if (catchTimer) then -- ¿Ya están pescando?
		if isTimer(catchTimer) then
			killTimer(catchTimer)
		end
		
		if isTimer(fightTimer) then
			killTimer(fightTimer)
		end
	else
		setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
		
		local weatherID = getWeather()
		if weatherID == 8 or weatherID == 16 then -- si está lloviendo
			biteTimer = math.random(5, 30) -- 15 segundos a 1 minuto y medio para una mordida.
		else
			biteTimer = math.random(10, 25) -- 30 segundos a 3 minutos para una mordida.
		end
		
		--print(biteTimer)
		
		catchTimer = setTimer(fishOnLine, biteTimer * 1000, 1)
	end
end
addEvent("castRodClient", true)
addEventHandler("castRodClient", getRootElement(), castRodClient)

function fishOnLine()
	killTimer(catchTimer)
	catchTimer = nil
	
	if getElementData(localPlayer, "fishing:state") ~= 2 then
		outputDebugString("No está pescando")
		return -- mi hombre ni siquiera está pescando ya
	end
	
	setTimer(function()
		fightTimer = setTimer(fishFightOnLine, 300, 0)
		bindKey("space", "down", reelItIn)
	end, 1500, 1)
	
	local x, y, z = getElementPosition(localPlayer)
	
	triggerServerEvent("fishOnLine", localPlayer) -- outputs /me
	
	reelingProgress = 20 -- comenzar al 20% de progreso para que no pierdas el pez instantáneamente
	setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
	
	if (pFish) then
		destroyElement(pFish)
	end
		
	pFish = dgsCreateProgressBar(0.425, 0.85, 0.2, 0.035, true)
	local barColor = getRGBColorBar(reelingProgress)
	dgsSetProperty(pFish, "indicatorColor", tocolor(barColor[1], barColor[2], barColor[3]))
	dgsProgressBarSetProgress(pFish, reelingProgress)
	
	reelSound(true)
end

function fishFightOnLine()
	local fishWeight = getElementData(localPlayer, "currentfishweight")
	local trophyFishOn = getElementData(localPlayer, "trophyfishon")
	
	if fishWeight and tonumber(fishWeight) and tonumber(fishWeight) > 0 then
		if reelingProgress < 1 then -- perder el pez
			reelingProgress = 0
			
			setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
			
			killTimer(fightTimer)
			destroyElement(pFish)
			pFish = nil
			unbindKey("space", "down", reelItIn)
			reelSound(false)
			state = 0
			
			triggerServerEvent("lostFishRod", localPlayer, localPlayer)
			return
		end
		
		if trophyFishOn then -- ¿tienes un pez trofeo? sé un poco más suave con ellos
			reelingProgress = reelingProgress - ((math.random(0.1, 1) * fishWeight) / 35)
		else
			reelingProgress = reelingProgress - ((math.random(0.1, 1) * fishWeight) / 10)
		end
		
		local barColor = getRGBColorBar(reelingProgress)
		dgsSetProperty(pFish, "indicatorColor", tocolor(barColor[1], barColor[2], barColor[3]))
		dgsProgressBarSetProgress(pFish, reelingProgress)
		
		setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
	end
end

function reelItIn()
	if getElementData(localPlayer, "fishing:state") == 0 then return end
	
	reelingProgress = reelingProgress + 3.5
	local barColor = getRGBColorBar(reelingProgress)
	dgsSetProperty(pFish, "indicatorColor", tocolor(barColor[1], barColor[2], barColor[3]))
	dgsProgressBarSetProgress(pFish, reelingProgress)
	
	setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
	
	if (reelingProgress >= 100) then
		killTimer(fightTimer)
		fightTimer = nil
		destroyElement(pFish)
		pFish = nil
		unbindKey("space", "down", reelItIn)
		reelSound(false)
		state = 0
		
		triggerServerEvent("pickFishUp", localPlayer, localPlayer)
	end
end

catchGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
	image = {},
}

local sx, sy = guiGetScreenSize()

local catchGUIShowing = false
function showCatchGUI(theFish)
	if not catchGUIShowing then
		catchGUIShowing = true
		showCursor(true)
		
		local width, height = 350, 350
		
		local fishItemNameThing = "Pez"
		if theFish.type == "randomItems" then
			fishItemNameThing = "Item"
		end
		
		catchGUI.window["main"] = dgsCreateWindow(sx / 2 - width / 2, sy / 2 - height / 2, width, height, "Reporte de Captura", false)
		dgsWindowSetCloseButtonEnabled(catchGUI.window["main"], false)
		
		catchGUI.label["speciestitle"] = dgsCreateLabel(20, 5, 310, 30, "Especie:", false, catchGUI.window["main"])
		dgsLabelSetVerticalAlign(catchGUI.label["speciestitle"], "center")
		dgsLabelSetHorizontalAlign(catchGUI.label["speciestitle"], "left")
		dgsSetFont(catchGUI.label["speciestitle"], "default-bold")
		
		catchGUI.label["species"] = dgsCreateLabel(20, 30, 155, 30, theFish.name, false, catchGUI.window["main"])
		dgsLabelSetVerticalAlign(catchGUI.label["species"], "center")
		dgsLabelSetHorizontalAlign(catchGUI.label["species"], "center")
		dgsSetFont(catchGUI.label["species"], "default-bold")
		
		catchGUI.label["weighttitle"] = dgsCreateLabel(195, 5, 310, 30, "Peso:", false, catchGUI.window["main"])
		dgsLabelSetVerticalAlign(catchGUI.label["weighttitle"], "center")
		dgsLabelSetHorizontalAlign(catchGUI.label["weighttitle"], "left")
		dgsSetFont(catchGUI.label["weighttitle"], "default-bold")
		
		catchGUI.label["weighttitle"] = dgsCreateLabel(195, 30, 155, 30, theFish.weight .. "lbs", false, catchGUI.window["main"])
		dgsLabelSetVerticalAlign(catchGUI.label["weighttitle"], "center")
		dgsLabelSetHorizontalAlign(catchGUI.label["weighttitle"], "center")
		dgsSetFont(catchGUI.label["weighttitle"], "default-bold")
		
		local imgSize = 200
		catchGUI.image["catchimage"] = dgsCreateImage(350 / 2 - imgSize / 2, 60, imgSize, imgSize, getFishImage(theFish.type, theFish.id), false, catchGUI.window["main"])
		
		catchGUI.button["releasefish"] = dgsCreateButton(20, 270, 100, 30, "Soltar " .. fishItemNameThing .. "", false, catchGUI.window["main"])
		addEventHandler("onDgsMouseClickDown", root, function()
			if source == catchGUI.button["releasefish"] then
				dgsCloseWindow(catchGUI.window["main"])
				showCursor(false)
				catchGUIShowing = false
				
				triggerServerEvent("throwFishBack", localPlayer, localPlayer)
				
				reelingProgress = 20
				
				setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
			end
		end)
		
		catchGUI.button["keepfish"] = dgsCreateButton(350 - 20 - 100, 270, 100, 30, "Guardar " .. fishItemNameThing .. "", false, catchGUI.window["main"])
		addEventHandler("onDgsMouseClickDown", root, function()
			if source == catchGUI.button["keepfish"] then
				dgsCloseWindow(catchGUI.window["main"])
				showCursor(false)
				catchGUIShowing = false
				
				triggerServerEvent("takeFish", localPlayer, localPlayer)
				
				reelingProgress = 20
				
				setElementData(localPlayer, "fishing:reel:progress", reelingProgress, true)
			end
		end)
	end
end
addEvent("showCatchGUI", true)
addEventHandler("showCatchGUI", root, showCatchGUI)

local controlsTable = {
	controlsTitle = "Caña de Pescar",
	
	controls = {
		[1] = {key="C", name="Lanzar línea", tooltip="Lanza tu anzuelo hacia el agua."},
		[2] = {key="SPACE", name="Enrollar línea", tooltip="Enrolla tu línea."},
	}
}

function updateFishingHUD(theKey, oldValue, newValue)
    if (getElementType(source) == "player") and source == localPlayer and (theKey == "equipped") then
        if newValue == "fishingrod" then
			if not exports["tm_controls"]:areControlsImported("fishing") then
				exports["tm_controls"]:importControlPack("fishing", controlsTable, "tm_fishing")
			end
			
			exports["tm_controls"]:showControlPack("fishing")
			
			if fishingControlFade and isTimer(fishingControlFade) then killTimer(fishingControlFade) end
			
			fishingControlFade = setTimer(function()
				exports["tm_controls"]:removeControlPack("fishing")
				
				fishingControlFade = false
			end, 7500, 1)
			
			addEventHandler("onClientRender", root, fixFishingControls)
		elseif oldValue and oldValue == "fishingrod" then
			removeEventHandler("onClientRender", root, fixFishingControls)
		end
    end
end
addEventHandler("onClientElementDataChange", root, updateFishingHUD)


function fixFishingControls()
	if isControlEnabled("crouch") then
		toggleControl("crouch", false)
	end
	if isControlEnabled("fire") then
		toggleControl("fire", false)
	end
	if isControlEnabled("next_weapon") then
		toggleControl("next_weapon", false)
	end
	if isControlEnabled("previous_weapon") then
		toggleControl("previous_weapon", false)
	end
end