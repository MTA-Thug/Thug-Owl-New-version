pumpSound = nil

function math.round(num, decimals)
    decimals = math.pow(10, decimals or 0)
    num = num * decimals
    if num >= 0 then num = math.floor(num + 0.5) else num = math.ceil(num - 0.5) end
    return num / decimals
end

-- FUEL CABLE START
function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

local puttingBack = false
local puttingBackTimer = nil
fuelCableDistance = 0

function drawFuelPumpCable()
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "player:refuelling") == true then
			local fuelPump = getElementData(v, "player:fuelpump")
			
			local attachedObjects = exports['pAttach']:getAttacheds(v)
			rhx, rhy, rhz = nil, nil, nil
			if attachedObjects then
				for k, v in pairs(attachedObjects) do
					if getElementData(v, "pumpgun") == true then
						rhx, rhy, rhz = getPositionFromElementOffset(v, 0, 0, 0)
					end
				end
				
				if fuelPump then
					local objID = getElementData(fuelPump, "objectID")
					local tx, ty, tz = getPositionFromElementOffset(fuelPump, -0.175, -0.36, -0.4)
			
					if tx and ty and tz and rhx and rhy and rhz then
						if tonumber(rhx) then
							dxDrawLine3D(tx, ty, tz, rhx, rhy, rhz, tocolor ( 0, 0, 0, 255 ), 3)
						end
						
						if v == localPlayer then
							fuelCableDistance = getDistanceBetweenPoints3D(tx, ty, tz, rhx, rhy, rhz)
							if fuelCableDistance then
								if fuelCableDistance > 9 and fuelCableDistance < 900 then
									if puttingBack == false then
										puttingBack = true
										triggerServerEvent("putBackFuelPump", localPlayer, localPlayer, fuelPump)
										stopPumping()
										
										puttingBackTimer = setTimer(function()
											puttingBack = false
										end, 500, 1)
									end
								end
								
								if getPedOccupiedVehicle(localPlayer) then
									if puttingBack == false then
										puttingBack = true
										triggerServerEvent("putBackFuelPump", localPlayer, localPlayer, fuelPump)
										stopPumping()
										
										puttingBackTimer = setTimer(function()
											puttingBack = false
										end, 500, 1)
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
addEventHandler("onClientRender", root, drawFuelPumpCable)
-- FUEL CABLE END

local currentlyFilled = 0

local sx, sy = guiGetScreenSize()
local selectedElement = nil

local currentlyFueling = false
local fuelTimer = nil
local pumpGuiShowing = false
local fuelTypeName = nil
local currentFuelPumpType = false

function clickPump(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
	if not currentlyFueling and pumpGuiShowing then
		if button == 'left' and state == 'down' and clickedElement then
			local currentPump = getElementData(localPlayer, "player:fuelpump")
			local objID = getElementModel(currentPump)
			local charger = false
			if objID and objID == 1244 then
				charger = true
			end
				
			local pumpTypeName = electricFuelName
			if currentPump then
				local pumpType = getElementData(currentPump, "pumptype")
				if tonumber(pumpType) == 0 then
					pumpTypeName = petrolFuelName
				elseif tonumber(pumpType) == 1 then
					pumpTypeName = dieselFuelName
				end
			end
		
			if getElementType(clickedElement) == "vehicle" then
				local px, py, pz = getElementPosition(localPlayer)
				local tx, ty, tz = getElementPosition(clickedElement)
				local distance = getDistanceBetweenPoints3D(px, py, pz, tx, ty, tz)
				if distance <= 3 then
					--setTimer(function()
						local handling = getVehicleHandling(clickedElement)
						if handling["engineType"] == "petrol" then
							fuelTypeName = petrolFuelName
						elseif handling["engineType"] == "diesel" then
							fuelTypeName = dieselFuelName
						else
							fuelTypeName = electricFuelName
						end
					
					--end, 500, 1)
					
					if pumpTypeName ~= fuelTypeName then
						outputChatBox(wrongFuelText, 255, 0, 0)
						return
					end
					
					if not selectedElement or (selectedElement and selectedElement ~= clickedElement) then
						if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
						pumpSound = playSound("files/selectvehicle.mp3", false)
					end
					
					selectedElement = clickedElement
					
					currentFuelPumpType = pumpTypeName
				end
			elseif getElementType(clickedElement) == "object" and getElementModel(clickedElement) == 1650 then
				if charger then
					outputChatBox("¡No se puede almacenar electricidad en un objeto!", 255, 0, 0)
					return
				end
				
				local px, py, pz = getElementPosition(localPlayer)
				local tx, ty, tz = getElementPosition(clickedElement)
				local distance = getDistanceBetweenPoints3D(px, py, pz, tx, ty, tz)
				if distance <= 3 then
					setTimer(function()
						fuelTypeName = currentFuelPumpType
						selectedElement = clickedElement
					end, 500, 1)
					
					if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
					pumpSound = playSound("files/selectvehicle.mp3", false)
					
					currentFuelPumpType = pumpTypeName
				end
			end
		end
	end
end
addEventHandler('onClientClick', root, clickPump)

function drawRefuelling()
	toggleControl("fire", false)
	local titleHeight = 30
	local boxHeight = 190
	local sy = sy - 40
	
	local currentPump = getElementData(localPlayer, "player:fuelpump")
	local objID = getElementModel(currentPump)
	local charger = false
	if objID and objID == 1244 then
		charger = true
	end
				
	if currentlyFueling then
		local boxHeight = 60
		dxDrawRectangle(sx-260, sy-300, 250, titleHeight, titleBgColor, false) -- BACKGROUND
		dxDrawRectangle(sx-260, sy-270, 250, boxHeight, boxBgColor) -- BACKGROUND
		dxDrawText(screenTitleText, sx-255, sy-290, 100, 40, mainTextColor, 1, 1, "default-bold")
		
		dxDrawText(pumpedText, sx-250, sy-260, 100, 40, mainTextColor, 1, 1, "default-bold")
		dxDrawText(currentlyFilled.." "..litresText.." - "..currency..""..currentlyFilled * currentFuelPrice, sx-250, sy-240, 100, 40, mainTextColor, 1, 1, "default-bold")
	end
	
	dxDrawRectangle(sx-260, sy-210, 250, titleHeight, titleBgColor, false) -- BACKGROUND
	dxDrawRectangle(sx-260, sy-180, 250, boxHeight, boxBgColor) -- BACKGROUND
	dxDrawText(charger and tostring(controlsTitleText):gsub("Bomba de combustible", "Cargador eléctrico") or controlsTitleText, sx-250, sy-200, 100, 40, mainTextColor, 1, 1, "default-bold")
	
	if selectedElement and not isElement(selectedElement) then -- check to be sure someone didn't pick up fuel can or something
		selectedElement = false
		stopPumping()
	end
	
	if not selectedElement then
		dxDrawText(mouseControlText, sx-255, sy-175, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	else
		if not currentlyFueling then
			dxDrawText(startPumpText, sx-255, sy-175, 100, 40, mainTextColor, 1, 1, "default-bold-small")
		else
			dxDrawText(stopPumpText, sx-255, sy-175, 100, 40, mainTextColor, 1, 1, "default-bold-small")
		end
	end

	-- get distance for some checks
	local distance
	
	dxDrawText(pumpTypeText, sx-255, sy-150, 100, 40, mainTextColor, 1, 1, "default-bold")
	if currentPump then
		local pumpType = getElementData(currentPump, "pumptype")
		local pumpTypeName = electricFuelName
		if tonumber(pumpType) == 0 then
			pumpTypeName = petrolFuelName
		elseif tonumber(pumpType) == 1 then
			pumpTypeName = dieselFuelName
		end
		
		dxDrawText(pumpTypeName, sx-255, sy-130, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	end
	
	local sy=sy+40 -- offset for fuel type n shit
	
	if not selectedElement then
		dxDrawText(noneText, sx-255, sy-90, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	else
		local px, py, pz = getElementPosition(localPlayer)
		local tx, ty, tz = getElementPosition(selectedElement)
		distance = getDistanceBetweenPoints2D(px, py, tx, ty)
		if distance > 3 then
			selectedElement = nil
		end
		
		if selectedElement and getElementType(selectedElement) == "vehicle" then
			dxDrawText(exports["global"]:getVehicleName(selectedElement), sx-255, sy-90, 100, 40, mainTextColor, 1, 1, "default-bold-small")
		elseif selectedElement then
			dxDrawText(fuelCanName, sx-255, sy-90, 100, 40, mainTextColor, 1, 1, "default-bold-small")
		end
	end
	
	dxDrawText(distanceText, sx-255, sy-150, 100, 40, mainTextColor, 1, 1, "default-bold")
	dxDrawText(""..math.round(fuelCableDistance, 1).."/10m", sx-255, sy-130, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	
	dxDrawText(selectedElementText, sx-255, sy-110, 100, 40, mainTextColor, 1, 1, "default-bold")
	
	dxDrawText(fuelNameText, sx-255, sy-70, 100, 40, mainTextColor, 1, 1, "default-bold")
	if selectedElement and getElementType(selectedElement) == "vehicle" then
		dxDrawText(fuelTypeName, sx-255, sy-50, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	elseif selectedElement and getElementType(selectedElement) == "object" then
		dxDrawText(fuelTypeName, sx-255, sy-50, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	else
		dxDrawText(noneText, sx-255, sy-50, 100, 40, mainTextColor, 1, 1, "default-bold-small")
	end
	
	if selectedElement then
		if not currentlyFueling then
			if getKeyState("mouse1") and not isCursorShowing() then
				if not getElementData(selectedElement, "beingrefuelled") then
					currentlyFueling = true
					triggerServerEvent("setPumpingAnimation", localPlayer, localPlayer, selectedElement)
					
					fuelTimer = setTimer(function()
						fillVehicle()
					end, 2000, 0)
				end
			end
		else
			if distance > 3 then
				stopPumping()
			end
			
			if getKeyState("mouse2") and not isCursorShowing() and currentlyFueling then
				stopPumping()
			end
		end
	end
end

function fillVehicle()
	if selectedElement then
		local paymentType = "cash"
		
		local cardOwner, cardNumber, cardOwnerCharID = nil, nil, nil
		if usingCard then
			paymentType = "card"
			cardOwner, cardNumber, cardOwnerCharID = getCardInfo(usingCard)
		end
		
		if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
		pumpSound = playSound("files/filling.mp3", false)
		
		if getElementType(selectedElement) == "vehicle" then -- FILLING A VEHICLE
			local MAX_FUEL = getMaxFuel(selectedElement)
			local currFuel = tonumber(getElementData(selectedElement, "fuel"))
			
			if currFuel + 1 > MAX_FUEL then -- hit max fuel
				stopPumping()
				
				exports.hud:sendBottomNotification(localPlayer, fuelPumpTitleText, fullFuelText)
			else
				currentlyFilled = currentlyFilled + 1
				triggerServerEvent("addFuelToVehicle", localPlayer, localPlayer, selectedElement, currentFuelPrice, currentFuelPumpType, paymentType, cardOwnerCharID)
			end
		elseif getElementType(selectedElement) == "object" then -- FILLING A FUEL CAN
			local MAX_FUEL = jerryCanMaxFuel
			local currFuel = getElementData(selectedElement, "metadata") and getElementData(selectedElement, "metadata").fuelamount or 0
			
			if tonumber(currFuel) and currFuel + 1 > MAX_FUEL then -- hit max fuel
				stopPumping()
				
				exports.hud:sendBottomNotification(localPlayer, fuelPumpTitleText, fullFuelText)
			elseif tonumber(currFuel) then
				currentlyFilled = currentlyFilled + 1
				triggerServerEvent("addFuelToVehicle", localPlayer, localPlayer, selectedElement, currentFuelPrice, currentFuelPumpType, paymentType, cardOwnerCharID)
			end
		end
	end
end

function stopPumping()
	if currentlyFueling == true then
		triggerServerEvent("stopPumpingAnimation", localPlayer, localPlayer, selectedElement)
	end
	
	if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
	pumpSound = playSound("files/selectvehicle.mp3", false)
	
	currentlyFueling = false
	selectedElement = nil
	fuelTypeName = nil
	currentlyFilled = 0
	
	if isTimer(fuelTimer) then
		killTimer(fuelTimer) 
		fuelTimer = nil
	end
end
addEvent("fuel:stopPumping", true)
addEventHandler("fuel:stopPumping", root, stopPumping)	

function checkForHUDState(theKey, oldValue, newValue)
    if (getElementType(source) == "player") and source == localPlayer and (theKey == "player:refuelling") then
        if newValue == true then
			addEventHandler("onClientRender", root, drawRefuelling)
			pumpGuiShowing = true
		else
			removeEventHandler("onClientRender", root, drawRefuelling)
			toggleControl("fire", true)
			pumpGuiShowing = false
			currentFuelPumpType = false
		end
    end
end
addEventHandler("onClientElementDataChange", root, checkForHUDState)