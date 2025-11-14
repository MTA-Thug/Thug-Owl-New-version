local currentAssignedPed = nil
local lowriderOnSounds = {}
local lowriderOffSounds = {}
local puttingBack = false

buttonTranslations = {
	["num_4"] = "special_control_right",	
	["num_6"] = "special_control_left",	
	["num_8"] = "special_control_up",	
	["num_2"] = "special_control_down",	
	["num_add"] = "horn",	
}

buttonTranslations2 = {
	[1] = "num_8",	
	[2] = "num_2",	
	[3] = "num_4",	
	[4] = "num_6",	
	[5] = "num_add",	
}

function startLowriderControls(thePed)
	if thePed and not currentAssignedPed then
		currentAssignedPed = thePed
		
		openLowriderSwitchBoxGUI()
		
		addEventHandler("onClientRender", root, lowriderDistanceCheck)
	else
		currentAssignedPed = nil
		puttingBack = false
		
		closeLowriderSwitchBoxGUI()
		
		removeEventHandler("onClientRender", root, lowriderDistanceCheck)
	end
end
addEvent("startLowriderControls", true)
addEventHandler("startLowriderControls", root, startLowriderControls)

function onLowriderControl(button, press)
    if button then
		if buttonTranslations[button] then
			triggerServerEvent("syncControlStateLowrider", localPlayer, localPlayer, button, press)
		end
    end
end

function sendBackLowriderControl(thePed, button, press)
	if thePed and button then
		if isElement(thePed) then
			if press then
				pressText = "true"
			else
				pressText = "false"
			end
				
			if buttonTranslations[button] then
				if buttonTranslations[button] == "horn" then
					setPedControlState(thePed, buttonTranslations[button], not getPedControlState(thePed, "horn"))
					setTimer(function()
						setPedControlState(thePed, buttonTranslations[button], not getPedControlState(thePed, "horn"))
					end, 50, 1)
				else
					setPedControlState(thePed, buttonTranslations[button], press)
				end
				
				playHydraulicSound(thePed, press)
			end
		end
	end
end
addEvent("sendBackLowriderControl", true)
addEventHandler("sendBackLowriderControl", root, sendBackLowriderControl)

function playHydraulicSound(thePed, state)
	if thePed then		
		if state then
			fileName = "on"
		else
			fileName = "off"
		end
		
		local x, y, z = getElementPosition(thePed)
		
		if state then
			if lowriderOnSounds[thePed] then
				if isElement(lowriderOnSounds[thePed]) then
					destroyElement(lowriderOnSounds[thePed])
				end
			end
			
			lowriderOnSounds[thePed] = playSound3D("files/"..fileName..".wav", x, y, z, false)
			setElementInterior(lowriderOnSounds[thePed], getElementInterior(thePed))
			setElementDimension(lowriderOnSounds[thePed], getElementDimension(thePed))
			setSoundVolume(lowriderOnSounds[thePed], 0.5)
		else
			if lowriderOffSounds[thePed] then
				if isElement(lowriderOffSounds[thePed]) then
					destroyElement(lowriderOffSounds[thePed])
				end
			end
		
			lowriderOffSounds[thePed] = playSound3D("files/"..fileName..".wav", x, y, z, false)
			setElementInterior(lowriderOffSounds[thePed], getElementInterior(thePed))
			setElementDimension(lowriderOffSounds[thePed], getElementDimension(thePed))
			setSoundVolume(lowriderOffSounds[thePed], 0.5)
		end
	end
end

function lowriderDistanceCheck()
	if currentAssignedPed and isElement(currentAssignedPed) then
		local px, py, pz = getElementPosition(currentAssignedPed)
		local x, y, z = getElementPosition(localPlayer)
		local distance = getDistanceBetweenPoints3D(x, y, z, px, py, pz)
		if distance > 10 then
			if not puttingBack then
				puttingBack = true
				triggerServerEvent("stopHydraulics", localPlayer, localPlayer)
			end
		end
	end
end

function setLowriderControlAnim(player)
	setElementBoneRotation(player, 21, 64.858123779297, -123.92811584473, 82.103370666504)
	setElementBoneRotation(player, 22, -2.8814418315887, -34.277278900146, -76.424827575684)
	setElementBoneRotation(player, 23, -5.6212894605778e-07, -67.04566192627, 9.9999990463257)
	setElementBoneRotation(player, 24, 136.05712890625, 6.4960160255432, 19.948587417603)
	setElementBoneRotation(player, 25, 0.42805814743042, 69.017868041992, -2.0940234661102)
	setElementBoneRotation(player, 26, 0, 89.109565734863, -0)
	setElementBoneRotation(player, 31, -60.900897979736, -128.61506652832, -74.504234313965)
	setElementBoneRotation(player, 32, 29.129758834839, -1.7157807350159, 70.245803833008)
	setElementBoneRotation(player, 33, -40, -74.698501586914, -10.000001907349)
	setElementBoneRotation(player, 34, -87.124046325684, -8.828462600708, 2.5043661594391)
	setElementBoneRotation(player, 35, -4.9371123313904, 37.068176269531, 0.94729298353195)
	setElementBoneRotation(player, 36, 0, 16.141500473022, -0)
    
    updateElementRpHAnim(player)
end

function updateCustomAnimPlayers( )
    for _,p in pairs(getElementsByType("player")) do
        if getElementData(p, "player:lowrider") then
            setLowriderControlAnim(p)
        end
    end
end
addEventHandler("onClientPreRender", root, updateCustomAnimPlayers)

-- GUI DOWN

DGS = exports["dgs"]

hydraulicsGUI = {
    button = {},
    image = {},
    window = {},
    label = {}
}

hydraulicsGUIOpen = false
switch1State = false
switch2State = false
switch3State = false
switch4State = false
switch5State = false

local sx, sy = guiGetScreenSize()
local clickSound = nil

function openLowriderSwitchBoxGUI()
	if hydraulicsGUIOpen == false then
		hydraulicsGUIOpen = true
		
		local screenW, screenH = guiGetScreenSize()
		hydraulicsGUI.window[1] = DGS:dgsCreateImage(sx/2 - (507/1.5) / 2, sy-200, 507/1.5, 263/1.5, "files/switchbox.png", false)
		
		local startY = 35
		local startX = 48
		for i=1, 5 do
			hydraulicsGUI.image[i] = DGS:dgsCreateImage(startX, startY, (57/1.5), (154/1.5), "files/switchoff.png", false, hydraulicsGUI.window[1])
			
			hydraulicsGUI.button[i] = DGS:dgsCreateButton(startX, startY+70, (57/1.5), (57/1.5), "", false, hydraulicsGUI.window[1])
			DGS:dgsSetProperty(hydraulicsGUI.button[i], "color", {tocolor(0,0,0,0),tocolor(0,0,0,0),tocolor(0,0,0,0)})
			addEventHandler("onDgsMouseClickDown", hydraulicsGUI.button[i], function()
				if source == hydraulicsGUI.button[i] then
					if isElement(clickSound) then
						destroyElement(clickSound)
					end
					clickSound = playSound("files/click.mp3", false)
					if getSwitchState(i) then
						onLowriderControl(buttonTranslations2[i], false)

						DGS:dgsImageSetImage(hydraulicsGUI.image[i], "files/switchoff.png")
					else
						onLowriderControl(buttonTranslations2[i], true)

						DGS:dgsImageSetImage(hydraulicsGUI.image[i], "files/switchon.png")
					end
				end
			end)
			startX = startX + 52
		end
	end
end

function closeLowriderSwitchBoxGUI()
	if hydraulicsGUI.window[1] and isElement(hydraulicsGUI.window[1]) then
		destroyElement(hydraulicsGUI.window[1])
	else
		return
	end
	
	hydraulicsGUIOpen = false
	if isElement(clickSound) then
		destroyElement(clickSound)
	end
	clickSound = nil
	
	switch1State = false
	switch2State = false
	switch3State = false
	switch4State = false
	switch5State = false
	
	hydraulicsGUI.window[1] = nil
end
addEventHandler("onClientChangeChar", root, closeLowriderSwitchBoxGUI)

function getSwitchState(switch)
	if tonumber(switch) == 1 then
		switch1State = not switch1State
		return not switch1State
	elseif tonumber(switch) == 2 then
		switch2State = not switch2State
		return not switch2State
	elseif tonumber(switch) == 3 then
		switch3State = not switch3State
		return not switch3State
	elseif tonumber(switch) == 4 then
		switch4State = not switch4State
		return not switch4State
	elseif tonumber(switch) == 5 then
		switch5State = not switch5State
		return not switch5State
	end
end