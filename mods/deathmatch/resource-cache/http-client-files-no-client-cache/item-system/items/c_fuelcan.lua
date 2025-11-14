local sx, sy = guiGetScreenSize()
local currentlyFilled = 0
local selectedElement = nil
local fuelTypeInHand = false
local fuelInHand = false
local fillVehicleTimer = false
local cancelled = false

local serverColour = exports["global"]:getServerColour()

function drawRefuelling()
    local fillElement = getElementData(localPlayer, "fueling:element")
    if fillElement then
        if not serverColour then
            serverColour = exports["global"]:getServerColour()
            return
        end
        
        if isElement(fillElement) then
            selectedElement = fillElement
        else
            return
        end
        
        if not fillVehicleTimer then
            fillVehicleTimer = getTickCount()
        else
            if getTickCount() - fillVehicleTimer > 1000 then
                fillVehicle()
            end
        end
        
        toggleControl("fire", false)
        local titleHeight = 30
        local boxHeight = 100
        
        dxDrawRectangle(sx-265, sy-300+150, 250, titleHeight, tocolor(serverColour[1], serverColour[2], serverColour[3], 200), false) -- FONDO
        dxDrawRectangle(sx-265, sy-270+150, 250, boxHeight, tocolor(20, 20, 20, 150)) -- FONDO
        dxDrawText("Progreso del Combustible:", sx-255, sy-290+150, 100, 40, tocolor(255, 255, 255, 255), 1, 1, "default-bold")
        
        fuelMeasurement = "galón(es)"
        
        dxDrawText("Total Rellenado:", sx-255, sy-260+150, 100, 40, tocolor(255, 255, 255), 1, 1, "default-bold")
        dxDrawText(currentlyFilled .. " " .. fuelMeasurement, sx-255, sy-240+150, 100, 40, tocolor(255, 255, 255), 1, 1)
        
        dxDrawText("Controles:", sx-255, sy-220+150, 100, 40, tocolor(255, 255, 255), 1, 1, "default-bold")
        dxDrawText("Clic Derecho - Detener Rellenado", sx-255, sy-200+150, 100, 40, tocolor(255, 255, 255), 1, 1)
        
        if selectedElement then
            local px, py, pz = getElementPosition(localPlayer)
            local tx, ty, tz = getElementPosition(selectedElement)
            local distance = getDistanceBetweenPoints2D(px, py, tx, ty)
            
            if distance > 5 then
                triggerServerEvent("stopFillVehicleWithCan", localPlayer, localPlayer, selectedElement)
            elseif getKeyState("mouse2") and not cancelled then
                cancelled = true
                triggerServerEvent("stopFillVehicleWithCan", localPlayer, localPlayer, selectedElement)
            end
        end
    end
end


function fillVehicle()
	if selectedElement then
		fillVehicleTimer = false
			
		triggerServerEvent("addFuelToVehicleCan", localPlayer, localPlayer, selectedElement)
		
		if currentlyFilled < fuelInHand then
			currentlyFilled = currentlyFilled + 1
		end
	end
end

function stopFilling()
	triggerServerEvent("stopFillVehicleWithCan", localPlayer, localPlayer, selectedElement)
end

setElementData(localPlayer, "fueltypeinhand", false, true)
setElementData(localPlayer, "fuelamountinhand", false, true)
setElementData(localPlayer, "fueling:element", false, true)

function checkForFuelCanHUDState(theKey, oldValue, newValue)
	if source == localPlayer and theKey == "fueling:element" then
		if newValue then
			fuelInHand = getElementData(localPlayer, "fuelamountinhand")
			fuelTypeInHand = getElementData(localPlayer, "fueltypeinhand")
			addEventHandler("onClientRender", root, drawRefuelling)
		else
			removeEventHandler("onClientRender", root, drawRefuelling)
			
			toggleControl("fire", true)
			selectedElement = nil
			
			currentlyFilled = 0
			currentlyFueling = false
			
			cancelled = false
		end
    end
end
addEventHandler("onClientElementDataChange", root, checkForFuelCanHUDState)