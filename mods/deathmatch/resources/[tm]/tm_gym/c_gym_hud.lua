local playGymSound = false

local showingHUD = false

function usingEquipmentHUDCheck(theKey, oldValue, newValue)
    if source == localPlayer and (theKey == "gym:using") then
        if newValue and isElement(newValue) then
			local gymType = getElementData(newValue, "gym:type")
			if gymType == "bench" then
				playGymSound = playSound("files/"..gymType..".mp3", true, false)
			elseif gymType == "bike" then
				playGymSound = playSound("files/"..gymType..".mp3", true, false)
				setSoundVolume(playGymSound, 0)
			elseif gymType == "treadmill" then
				playGymSound = playSound("files/"..gymType..".mp3", true, false)
				setSoundVolume(playGymSound, 0)
			end
			
			addEventHandler("onClientRender", root, showGymHUD)
			showingHUD = true
		else
			if showingHUD then
				if playGymSound and isElement(playGymSound) then destroyElement(playGymSound) end
				removeEventHandler("onClientRender", root, showGymHUD)
				
				currentEquipment = false
				currentEquipmentType = false
				currentEquipmentValue = 0
				currentEquipmentDistance = 0
				currentEquipmentDistanceTick = false
			end
		end
    end
end
addEventHandler("onClientElementDataChange", root, usingEquipmentHUDCheck)

local sx, sy = guiGetScreenSize()

currentEquipment = false
currentEquipmentType = false
currentEquipmentValue = 0
currentEquipmentDistance = 0
currentEquipmentDistanceTick = false

function showGymHUD()
	local gymEquipment = getElementData(localPlayer, "gym:using")
	if not gymEquipment then
		-- add some cancellation shit here
		return
	end
	currentEquipment = gymEquipment
	
	local equipmentType = getElementData(gymEquipment, "gym:type")
	currentEquipmentType = equipmentType
	
	if currentEquipmentValue ~= 0 or equipmentType == "bench" then
		if not currentEquipmentDistanceTick then
			currentEquipmentDistanceTick = getTickCount()
		end
	
		if currentEquipmentDistanceTick and (getTickCount() - currentEquipmentDistanceTick) > equipmentTypes[equipmentType].tickPerAmount then
			currentEquipmentDistanceTick = getTickCount()
			
			if equipmentType == "bench" then
				currentEquipmentDistance = currentEquipmentDistance + 1
			else
				currentEquipmentDistance = currentEquipmentDistance + tonumber("0.0"..math.random(1, 3).."")*currentEquipmentValue
			end
		end
	else
		currentEquipmentDistanceTick = false
	end
	
	--CONTROLS GUI
	if equipmentType == "bike" then
		local offset = 370
		dxDrawRectangle(10, sy-offset, 250, 30, tocolor(100, 100, 100, 200, 230), false) -- BACKGROUND
		dxDrawText("Gym Controls:", 20, sy-(offset-10), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawRectangle(10, sy-(offset-30), 250, 110, tocolor(20, 20, 20, 150)) -- BACKGROUND
		
		dxDrawText("Velocidad actual: "..currentEquipmentValue.."", 20, sy-(offset-40), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("Distancia recorrida: "..currentEquipmentDistance.."mi", 20, sy-(offset-60), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("W ~ Acelerar", 20, sy-(offset-80), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("S ~ Disminuir la velocidad", 20, sy-(offset-100), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("Shift izquierdo ~ Salir", 20, sy-(offset-120), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	elseif equipmentType == "treadmill" then
		local offset = 370
		dxDrawRectangle(10, sy-offset, 250, 30, tocolor(100, 100, 100, 200, 230), false) -- BACKGROUND
		dxDrawText("Gym Controls:", 20, sy-(offset-10), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawRectangle(10, sy-(offset-30), 250, 110, tocolor(20, 20, 20, 150)) -- BACKGROUND
		
		dxDrawText("Velocidad actual: "..currentEquipmentValue.."", 20, sy-(offset-40), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("Distancia recorrida: "..currentEquipmentDistance.."mi", 20, sy-(offset-60), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("W ~ Acelerar", 20, sy-(offset-80), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("S ~ Disminuir la velocidad", 20, sy-(offset-100), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("Shift izquierdo ~ Salir", 20, sy-(offset-120), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	elseif equipmentType == "bench" then
		local offset = 370
		dxDrawRectangle(10, sy-offset, 250, 30, tocolor(100, 100, 100, 200, 230), false) -- BACKGROUND
		dxDrawText("Gym Controls:", 20, sy-(offset-10), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawRectangle(10, sy-(offset-30), 250, 60, tocolor(20, 20, 20, 150)) -- BACKGROUND
		
		dxDrawText("Repeticiones de banco: "..currentEquipmentDistance.."", 20, sy-(offset-40), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		dxDrawText("Shift izquierdo ~ Salir", 20, sy-(offset-60), 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	end
end

function pressGymKey(button, state)
	if isChatBoxInputActive() then return end
	if isConsoleActive() then return end
	
	if state then
		if currentEquipment then
			if button == "lshift" then
				triggerServerEvent("leaveGymEquipment", localPlayer, localPlayer, currentEquipment)
			end
			
			if currentEquipmentType == "bike" then
				local minValue = 0
				local maxValue = 3
				
				if button == "w" then
					ods("speed up")
					
					if currentEquipmentValue + 1 <= maxValue then
						currentEquipmentValue = currentEquipmentValue + 1
						
						triggerServerEvent("useGymBikeEvent", localPlayer, localPlayer, currentEquipment, currentEquipmentValue)
					end
					
					if currentEquipmentValue == 0 then
						setSoundVolume(playGymSound, 0)
					elseif currentEquipmentValue == 1 then
						setSoundVolume(playGymSound, 0.33)
					elseif currentEquipmentValue == 2 then
						setSoundVolume(playGymSound, 0.66)
					elseif currentEquipmentValue == 3 then
						setSoundVolume(playGymSound, 0.99)
					end
				elseif button == "s" then
					ods("speed down")
					
					if currentEquipmentValue - 1 >= minValue then
						currentEquipmentValue = currentEquipmentValue - 1
						
						triggerServerEvent("useGymBikeEvent", localPlayer, localPlayer, currentEquipment, currentEquipmentValue)
					end
					
					if currentEquipmentValue == 0 then
						setSoundVolume(playGymSound, 0)
					elseif currentEquipmentValue == 1 then
						setSoundVolume(playGymSound, 0.33)
					elseif currentEquipmentValue == 2 then
						setSoundVolume(playGymSound, 0.66)
					elseif currentEquipmentValue == 3 then
						setSoundVolume(playGymSound, 0.99)
					end
				end
			elseif currentEquipmentType == "treadmill" then
				local minValue = 0
				local maxValue = 3
				
				if button == "w" then
					ods("speed up")
					
					if currentEquipmentValue + 1 <= maxValue then
						currentEquipmentValue = currentEquipmentValue + 1
						
						triggerServerEvent("useGymTreadmillEvent", localPlayer, localPlayer, currentEquipment, currentEquipmentValue)
					end
					
					if currentEquipmentValue == 0 then
						setSoundVolume(playGymSound, 0)
					elseif currentEquipmentValue == 1 then
						setSoundVolume(playGymSound, 0.33)
					elseif currentEquipmentValue == 2 then
						setSoundVolume(playGymSound, 0.66)
					elseif currentEquipmentValue == 3 then
						setSoundVolume(playGymSound, 0.99)
					end
				elseif button == "s" then
					ods("speed down")
					
					if currentEquipmentValue - 1 >= minValue then
						currentEquipmentValue = currentEquipmentValue - 1
						
						triggerServerEvent("useGymTreadmillEvent", localPlayer, localPlayer, currentEquipment, currentEquipmentValue)
					end
					
					if currentEquipmentValue == 0 then
						setSoundVolume(playGymSound, 0)
					elseif currentEquipmentValue == 1 then
						setSoundVolume(playGymSound, 0.33)
					elseif currentEquipmentValue == 2 then
						setSoundVolume(playGymSound, 0.66)
					elseif currentEquipmentValue == 3 then
						setSoundVolume(playGymSound, 0.99)
					end
				end
			end
		end
	end
end
addEventHandler("onClientKey", root, pressGymKey)