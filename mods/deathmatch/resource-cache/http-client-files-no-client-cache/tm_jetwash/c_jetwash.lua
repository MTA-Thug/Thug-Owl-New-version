jetWashOpen = false

local clickedJetWash = nil

-- REPLACE MODELS
function replaceModels()
	txd = engineLoadTXD("files/fire_ex.txd")
	engineImportTXD(txd, 366)

	dff = engineLoadDFF("files/fire_ex.dff", 366)
	engineReplaceModel(dff, 366)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceModels)
------------------

function clickJetWasher(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
	if jetWashOpen then
		return
	end
	
    if button == 'right' and state == 'down' and clickedElement then
		if getElementData(clickedElement, "jetwasher") == true then
			if getPedOccupiedVehicle(localPlayer) then
				outputChatBox(cantReachText, 255, 0, 0)
				return
			end
			
			local pumpType = getElementData(clickedElement, "type")
			local px, py, pz = getElementPosition(localPlayer)
			local tx, ty, tz = getElementPosition(clickedElement)
			local distance = getDistanceBetweenPoints3D(px, py, pz, tx, ty, tz)
			if distance <= 5 then
				openJetWashGUI()
				clickedJetWash = clickedElement
			end
		end
    end
end
addEventHandler('onClientClick', root, clickJetWasher)

DGS = exports["dgs"]

jetWash = {
    button = {},
    window = {},
    label = {}
}

function openJetWashGUI()
	if jetWashOpen == false then
		jetWashOpen = true
		
		local screenW, screenH = guiGetScreenSize()
		jetWash.window[1] = DGS:dgsCreateWindow((screenW - 203) / 2, (screenH - 164) / 2, 203, 164, jetWashTitleText, false)
		DGS:dgsWindowSetCloseButtonEnabled(jetWash.window[1], false)
        DGS:dgsWindowSetSizable(jetWash.window[1], false)

        jetWash.label[1] = DGS:dgsCreateLabel(8, 5, 185, 34, jetWashLabelText, false, jetWash.window[1])
		DGS:dgsSetProperty(jetWash.label[1], "wordBreak", true)
        DGS:dgsLabelSetHorizontalAlign(jetWash.label[1], "center", true)
		
		if getElementData(localPlayer, "player:jetwash") == true then
			jetWash.button["replacegun"] = DGS:dgsCreateButton(9, 60, 184, 36, putBackText, false, jetWash.window[1])
			addEventHandler("onDgsMouseClickDown", jetWash.button["replacegun"], function()
				if source == jetWash.button["replacegun"] then			
					if clickedJetWash and isElement(clickedJetWash) then
						triggerServerEvent("startJetWash", localPlayer, localPlayer, clickedJetWash)
						
						setTimer(function()
							clickedJetWash = nil
							jetWashOpen = false
						end, 1000, 1)
						
						if isTimer(jetWashTimer) then
							killTimer(jetWashTimer)
							jetWashTimer = nil
						end
							
						DGS:dgsCloseWindow(jetWash.window[1])
						executeCommandHandler("togglecursor")
						removeEventHandler("onClientRender", root, checkPlayerJetWashState)
						
						
						if usingTMControls then exports["tm_controls"]:removeControlPack("jet-wash") end
					end
				end
			end)
		else
			jetWash.button[1] = DGS:dgsCreateButton(9, 60, 184, 36, startButtonText, false, jetWash.window[1])
			addEventHandler("onDgsMouseClickDown", jetWash.button[1], function()
				if source == jetWash.button[1] then					
					triggerServerEvent("startJetWash", localPlayer, localPlayer, clickedJetWash)
					
					setTimer(function()
						clickedJetWash = nil
						jetWashOpen = false
					end, 1000, 1)
					
					DGS:dgsCloseWindow(jetWash.window[1])
					executeCommandHandler("togglecursor")
				end
			end)
		end
		
        jetWash.button[2] = DGS:dgsCreateButton(9, 100, 184, 36, closeButtonText, false, jetWash.window[1])  
		addEventHandler("onDgsMouseClickDown", jetWash.button[2], function()
			if source == jetWash.button[2] then	
				setTimer(function()
					clickedJetWash = nil
					jetWashOpen = false
				end, 1000, 1)
				
				DGS:dgsCloseWindow(jetWash.window[1])
				executeCommandHandler("togglecursor")
			end
		end)
	else
		triggerServerEvent("startJetWash", localPlayer, localPlayer, clickedJetWash)
	end
end

jetWashTimer = nil

function loadJetWashRender()
	addEventHandler("onClientRender", root, checkPlayerJetWashState)
	
	if usingTMControls then
		if not exports["tm_controls"]:areControlsImported("jet-wash") then
			exports["tm_controls"]:importControlPack("jet-wash", controlsTable, "tm_jetwash")
		end
		
		exports["tm_controls"]:showControlPack("jet-wash")
	end
	
	jetWashTimer = setTimer(function()
		if getElementData(localPlayer, "player:jetwash") == true then
			outputChatBox(jetWashExpireText, 255, 0, 0)
			triggerServerEvent("startJetWash", localPlayer, localPlayer, getElementData(localPlayer, "player:jetwashmachine"))
			removeEventHandler("onClientRender", root, checkPlayerJetWashState)
			
			if usingTMControls then
				exports["tm_controls"]:removeControlPack("jet-wash")
			end
		end
	end, 1000 * 60 * jetWashMinutes, 1)
end
addEvent("loadJetWashRender", true)
addEventHandler("loadJetWashRender", root, loadJetWashRender)

function checkPlayerJetWashState()
	if getKeyState("mouse1") and not isCursorShowing() then -- is player aiming?
		drawJetWashDistance()
	end
	
	if isControlEnabled("next_weapon") then
		toggleControl("next_weapon", false)
	end
	
	if isControlEnabled("previous_weapon") then
		toggleControl("previous_weapon", false)
	end
end

local water = nil
local size = 0.5
local washingVehicle = nil
local washAmount = 0
local jetwashSprayDistance = 8
local washTimeRatio = 200 -- 150-250 is a good timer

function drawJetWashDistance()
	local x, y, z = getElementPosition(localPlayer)
    local _, _, rz = getElementRotation(localPlayer)
    local tx = x + - (jetwashSprayDistance)* math.sin(math.rad(rz))
    local ty = y + jetwashSprayDistance * math.cos(math.rad(rz))
	
	local hit, hitX, hitY, hitZ, hitElement = processLineOfSight(x, y, z, tx, ty, z)
	
	if hitElement then
		if getElementType(hitElement) == "vehicle" then
			if hitElement ~= washingVehicle then
				washAmount = 0
			end
			washingVehicle = hitElement
			washAmount = washAmount + 1
			
			if washAmount > washTimeRatio then
				washAmount = 0
				triggerServerEvent("lowerVehicleDirtLevel", localPlayer, washingVehicle)
			end
		end
	end
end

-- JETWASH CABLE

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

local puttingBack = false

function drawJetWashCable()
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "player:jetwash") == true then
			local jetWashMachine = getElementData(v, "player:jetwashmachine")
			
			if jetWashMachine then
				local attachedObjects = exports['pAttach']:getAttacheds(v)
				rhx, rhy, rhz = nil, nil, nil
				if attachedObjects then
					for k, v in pairs(attachedObjects) do
						if getElementData(v, "jetwashgun") == true then
							rhx, rhy, rhz = getPositionFromElementOffset(v, 0, 0, 0)
						end
					end
					
					tx, ty, tz = getPositionFromElementOffset(jetWashMachine, -0.28, -0.48, 1.85)
					
					if tx and ty and tz and rhx and rhy and rhz then
						if tonumber(rhx) then
							dxDrawLine3D(tx, ty, tz, rhx, rhy, rhz, tocolor ( 0, 0, 0, 255 ), 1.3)
						end
						
						if v == localPlayer then
							local distance = getDistanceBetweenPoints3D(tx, ty, tz, rhx, rhy, rhz)
							if distance then
								if distance > 9 and distance < 900 then
									if puttingBack == false then
										puttingBack = true
										triggerServerEvent("startJetWash", v, v, getElementData(v, "player:jetwashmachine"))
										removeEventHandler("onClientRender", root, checkPlayerJetWashState)
										
										if usingTMControls then
											exports["tm_controls"]:removeControlPack("jet-wash")
										end
										
										setTimer(function()
											puttingBack = false
										end, 1500, 1)
									end
								end
							end
						end
					end
				end
			end
		end
	end
end
addEventHandler("onClientRender", root, drawJetWashCable)

-- extinguisher fixes
function setExtinguisherData(prevSlot, curSlot)
	if source == localPlayer then
		if getPedWeapon(localPlayer, curSlot) == 42 then
			setElementData(localPlayer, "player:extinguisher", true, true)
		else
			setElementData(localPlayer, "player:extinguisher", false, true)
		end
	end
end
addEventHandler("onClientPlayerWeaponSwitch", localPlayer, setExtinguisherData)

local showExtinguishers = {}

addEventHandler("onClientElementDataChange", root, function(theKey, oldValue, newValue)
	if getElementType(source) == "player" and theKey == "player:extinguisher" then
		if not getElementData(source, "player:jetwash") then
			local thePlayer = source
			
			if newValue then
				showExtinguisher(thePlayer)
			else
				hideExtinguisher(thePlayer)
			end
		end
	elseif getElementType(source) == "player" and theKey == "player:jetwash" then
		if getPedWeapon(source, getPedWeaponSlot(source)) == 42 then
			if newValue then
				hideExtinguisher(source)
			else
				showExtinguisher(source)
			end
		end
	end
end)

function showExtinguisher(thePlayer)
	if showExtinguishers[thePlayer] then return end
	
	--print("on")

	-- on
	showExtinguishers[thePlayer] = {}
	showExtinguishers[thePlayer].shader = dxCreateShader("files/texreplace.fx", 0, 0, false, "all")
	showExtinguishers[thePlayer].tex = dxCreateTexture("files/w_am_fire_exting.png", "argb")
	
	dxSetShaderValue(showExtinguishers[thePlayer].shader, "gTexture", showExtinguishers[thePlayer].tex)
	
	--w_am_fire_exting
	engineApplyShaderToWorldTexture(showExtinguishers[thePlayer].shader, "w_am_fire_exting", thePlayer)
end

function hideExtinguisher(thePlayer)
	if not showExtinguishers[thePlayer] then return end
	
	--print("off")

	engineRemoveShaderFromWorldTexture(showExtinguishers[thePlayer].shader, "w_am_fire_exting", thePlayer)

	if showExtinguishers[thePlayer].shader and isElement(showExtinguishers[thePlayer].shader) then destroyElement(showExtinguishers[thePlayer].shader) end
	if showExtinguishers[thePlayer].tex and isElement(showExtinguishers[thePlayer].tex) then destroyElement(showExtinguishers[thePlayer].tex) end
	
	showExtinguishers[thePlayer] = nil
end

-- fix for world extinguishers
function onStreamIn()
	if getElementType(source) == "object" and getElementModel(source) == 366 then
		showExtinguisher(source)
	end
end
addEventHandler("onClientElementStreamIn", root, onStreamIn)

function onStreamOut()
	if getElementType(source) == "object" and getElementModel(source) == 366 then
		hideExtinguisher(source)
	end
end
addEventHandler("onClientElementStreamOut", root, onStreamOut)

-- functions
function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

dirtyVehicles = {}

dirtTextures = {
	[0] = {tex="files/0.png"},
	[1] = {tex="files/1.png"},
	[2] = {tex="files/2.png"},
	[3] = {tex="files/3.png"},
	[4] = {tex="files/4.png"},
	[5] = {tex="files/5.png"},
}

function setVehicleDirtLevel(theVehicle)
	if theVehicle then
		if dirtyVehicles[theVehicle] then
			destroyElement(dirtyVehicles[theVehicle].shader)
			dirtyVehicles[theVehicle].shader = nil
			
			if isElement(dirtyVehicles[theVehicle].tex) then
				destroyElement(dirtyVehicles[theVehicle].tex)
				dirtyVehicles[theVehicle].tex = nil
			end

			dirtyVehicles[theVehicle] = nil
		end
			
		local polished = getElementData(theVehicle, "polished")
		local dirtLevel = getElementData(theVehicle, "vehicle:dirt")
		if polished and tonumber(polished) > 0 then
			dirtyVehicles[theVehicle] = {}
			dirtyVehicles[theVehicle].shader = dxCreateShader("files/car_polish.fx")
			
			for k, v in pairs(replaceTextures) do
				engineApplyShaderToWorldTexture(dirtyVehicles[theVehicle].shader, v[1], theVehicle)
			end
			
			timer = setTimer( function()
				if dirtyVehicles[theVehicle] and dirtyVehicles[theVehicle].shader then
					local r,g,b,a = getWaterColor()
					dxSetShaderValue(dirtyVehicles[theVehicle].shader, "gVehicleColor", r/255, g/255, b/255, a/255);
				end
			end, 5000, 0)
		elseif dirtLevel then
			local dirtLevel = tonumber(dirtLevel)
			dirtyVehicles[theVehicle] = {}
			dirtyVehicles[theVehicle].shader = dxCreateShader("files/texoverlay.fx", 0, 0, false, "vehicle")
			dirtyVehicles[theVehicle].tex = dxCreateTexture(dirtTextures[dirtLevel].tex)

			dxSetShaderValue(dirtyVehicles[theVehicle].shader, "overlayTexture", dirtyVehicles[theVehicle].tex)
			
			for k, v in pairs(replaceTextures) do
				if (v.noWhite and dirtLevel ~= 0) or not v.noWhite then
					engineApplyShaderToWorldTexture(dirtyVehicles[theVehicle].shader, v[1], theVehicle)
				end
			end
		end
	end
end

addEventHandler("onClientElementStreamIn", root, function()
	if getElementType(source) == "vehicle" then
		if not dirtyVehicles[source] or dirtyVehicles[source] == nil then
			setVehicleDirtLevel(source)
		end
	end
end)

addEventHandler("onClientElementStreamOut", root, function()
	if getElementType(source) == "vehicle" then
		if dirtyVehicles[source] then
			destroyElement(dirtyVehicles[source].shader)
			dirtyVehicles[source].shader = nil
			
			if isElement(dirtyVehicles[source].tex) then
				destroyElement(dirtyVehicles[source].tex)
				dirtyVehicles[source].tex = nil
			end
			
			dirtyVehicles[source] = nil
		end
	end
end)

addEventHandler("onClientResourceStart", root, function(startedRes)
	if getResourceName(startedRes) == "tm_jetwash" then
		local x, y, z = getElementPosition(localPlayer)
		local vehs = getElementsWithinRange(x, y, z, 100, "vehicle")
		for _, veh in pairs( vehs) do
			setVehicleDirtLevel(veh)
		end			
	end
end)

addEventHandler("onClientElementDataChange", root, function(theKey, oldValue, newValue)
	if (getElementType(source) == "vehicle") and (theKey == "vehicle:dirt" or theKey == "polished") then
		if newValue and tonumber(newValue) then
			setVehicleDirtLevel(source)
		end
	end
end)

---------------------------------------------------------------------------------------------

function getSurfaceVehicleIsOn(vehicle)
    if isElement(vehicle) and (isVehicleOnGround(vehicle) or isElementInWater(vehicle)) then -- Is an element and is touching any surface?
        local cx, cy, cz = getElementPosition(vehicle) -- Get the position of the vehicle
		local x, y, z = getPositionFromElementOffset(localPlayer, 0, 5, 0)
        local gz = getGroundPosition(x, y, z) -- Get the Z position of the ground the vehicle is on (-0.001 because of processLineOfSight)
        local hit, _, _, _, _, _, _, _, surface = processLineOfSight(x, y, z, x, y, gz - 10) -- This will get the material of the thing the car is standing on
        if hit then
            return surface -- If everything is correct, stop executing this function and return the surface type
        end
    end
    return false -- If something isn't correct, return false
end

offroadMaterials = { 
	[9] = true,
	[10] = true,
	[11] = true,
	[12] = true,
	[13] = true, 
	[14] = true, 
	[15] = true,
	[16] = true, 
	[17] = true, 
	[20] = true,
	[80] = true, 
	[81] = true, 
	[82] = true, 
	[115] = true, 
	[116] = true,
	[117] = true, 
	[118] = true, 
	[119] = true, 
	[120] = true, 
	[121] = true, 
	[122] = true, 
	[125] = true, 
	[146] = true, 
	[147] = true, 
	[148] = true, 
	[149] = true, 
	[150] = true, 
	[151] = true, 
	[152] = true,
	[153] = true, 
	[160] = true,
	[19] = true, 
	[21] = true,
	[22] = true, 
	[24] = true,
	[25] = true, 
	[26] = true, 
	[27] = true, 
	[40] = true, 
	[83] = true, 
	[84] = true,
	[87] = true, 
	[88] = true, 
	[100] = true,
	[110] = true,
	[123] = true,
	[124] = true, 
	[126] = true, 
	[128] = true, 
	[129] = true, 
	[130] = true,
	[132] = true, 
	[133] = true,
	[141] = true,
	[142] = true, 
	[145] = true,
	[155] = true, 
	[156] = true, 
	[28] = true, 
	[29] = true, 
	[30] = true, 
	[31] = true, 
	[32] = true, 
	[33] = true, 
	[74] = true, 
	[75] = true, 
	[76] = true, 
	[77] = true,
	[78] = true, 
	[79] = true, 
	[86] = true, 
	[96] = true, 
	[97] = true, 
	[98] = true, 
	[99] = true, 
	[131] = true, 
	[143] = true,
	[157] = true,
 }
currentState = nil
currentMaterial = nil

function getElementSpeed(theElement, unit)
    -- Check arguments for errors
    assert(isElement(theElement), "Bad argument 1 @ getElementSpeed (element expected, got " .. type(theElement) .. ")")
    local elementType = getElementType(theElement)
    assert(elementType == "player" or elementType == "ped" or elementType == "object" or elementType == "vehicle" or elementType == "projectile", "Invalid element type @ getElementSpeed (player/ped/object/vehicle/projectile expected, got " .. elementType .. ")")
    assert((unit == nil or type(unit) == "string" or type(unit) == "number") and (unit == nil or (tonumber(unit) and (tonumber(unit) == 0 or tonumber(unit) == 1 or tonumber(unit) == 2)) or unit == "m/s" or unit == "km/h" or unit == "mph"), "Bad argument 2 @ getElementSpeed (invalid speed unit)")
    -- Default to m/s if no unit specified and 'ignore' argument type if the string contains a number
    unit = unit == nil and 0 or ((not tonumber(unit)) and unit or tonumber(unit))
    -- Setup our multiplier to convert the velocity to the specified unit
    local mult = (unit == 0 or unit == "m/s") and 50 or ((unit == 1 or unit == "km/h") and 180 or 111.84681456)
    -- Return the speed by calculating the length of the velocity vector, after converting the velocity to the specified unit
    return (Vector3(getElementVelocity(theElement)) * mult).length
end

function getDrivingMaterial()
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	
	if theVehicle then
		if getVehicleType(theVehicle) ~= "Boat" and getVehicleType(theVehicle) ~= "Helicopter" and getVehicleType(theVehicle) ~= "Plane" then
			local surface = getSurfaceVehicleIsOn(theVehicle)
			if currentMaterial == nil or offroadMaterials[surface] then
				currentMaterial = surface
				
				if offroadMaterials[surface] and getElementSpeed(theVehicle) > 1 then
					currentState = "offroad"
					
					triggerLatentServerEvent("updateVehDirtLevel", root, theVehicle)
				end
				
			end
		end
	else
		currentState = nil
	end
end
setTimer(getDrivingMaterial, 5000, 0)