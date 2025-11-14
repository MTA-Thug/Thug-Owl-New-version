-- change this to only appear when entering vehicles etc

local serverColour = exports["global"]:getServerColour()
local drawHud = true
local sx, sy = guiGetScreenSize()

local left = sx - 320
local bottomOffset = 20
local font = dxCreateFont("files/font.ttf", 16, false, "cleartype") or "default"
local bigFont = dxCreateFont("files/font.ttf", 50, false, "cleartype") or "default"

--FUNCTIONS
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

function getVehicleRPM(vehicle)
    local vehicleRPM = 0
    if (vehicle) then
        if (getVehicleEngineState(vehicle) == true) then
            if getVehicleCurrentGear(vehicle) > 0 then
                vehicleRPM = math.floor(((getElementSpeed(vehicle, "km/h") / getVehicleCurrentGear(vehicle)) * 160) + 0.5)
                if (vehicleRPM < 650) then
                    vehicleRPM = math.random(650, 750)
                elseif (vehicleRPM >= 9000) then
                    vehicleRPM = math.random(9000, 9900)
                end
            else
                vehicleRPM = math.floor((getElementSpeed(vehicle, "km/h") * 160) + 0.5)
                if (vehicleRPM < 650) then
                    vehicleRPM = math.random(650, 750)
                elseif (vehicleRPM >= 9000) then
                    vehicleRPM = math.random(9000, 9900)
                end
            end
        else
            vehicleRPM = 0
        end

        return tonumber(vehicleRPM)
    else
        return 0
    end
end

function drawTheHud()
	if drawHud then -- if the hud is enabled
		if getPedOccupiedVehicle(localPlayer) then
			if not serverColour then
				serverColour = exports["global"]:getServerColour()
			end
			
			if getElementData(localPlayer, "viewing:inventory") then return end
			if getElementData(localPlayer, "exclusiveGUI") then return end
			
			local vehicle = getPedOccupiedVehicle(localPlayer)
			
			dxDrawRectangle(left+60, sy - bottomOffset -  210, 250, 190, tocolor(0, 0, 0, 100), false) -- MAIN BG
			
			local whiteColour = tocolor(255, 255, 255)
			if getVehicleOverrideLights(vehicle) ~= 2 then
				whiteColour = tocolor(255, 255, 255, 150)
			end
			
			local redColour = tocolor(255, 0, 0)
			if getVehicleOverrideLights(vehicle) ~= 2 then
				redColour = tocolor(255, 0, 0, 150)
			end
			
			--STREETNAME START
			local streetname = exports["gps"]:getPlayerStreetLocation(localPlayer)
			if streetname and getVehicleType(vehicle) ~= "Boat" and getVehicleType(vehicle) ~= "Helicopter" and getVehicleType(vehicle) ~= "Plane" then
				local theText = streetname
				local fontSize = 1
				local width = dxGetTextWidth( theText, fontSize, "default-bold")
				if width > 230 then
					theText =  streetname
				end
				if dxGetTextWidth( theText, fontSize, "default-bold") > 230 then
					fontSize = 0.75
				end
				dxDrawRectangle(left+60, sy - bottomOffset -  260 + 20, 250, 30, tocolor(0, 0, 0, 100))
				dxDrawRectangle(left+65, sy - bottomOffset -  256+ 20, 240, 28, tocolor(0, 0, 0, 100))
				dxDrawText( theText, left+65, sy - bottomOffset -  250+ 20, left+70+230, 30, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), fontSize, "default-bold", "center", "top")
				
				dxDrawLine(left+60, sy - bottomOffset -  260-1+ 20, left+60+250, sy - bottomOffset -  260-1+ 20, tocolor(serverColour[1], serverColour[2], serverColour[3]), 1)
			elseif getVehicleType(vehicle) ~= "Boat" and getVehicleType(vehicle) ~= "Helicopter" and getVehicleType(vehicle) ~= "Plane" then
				local theText = getZoneName(Vector3(getElementPosition(localPlayer)))
				local width = dxGetTextWidth(theText, 1, "default-bold")
				dxDrawRectangle(left+60, sy - bottomOffset -  260+ 20, 250, 30, tocolor(0, 0, 0, 100))
				dxDrawRectangle(left+65, sy - bottomOffset -  256+ 20, 240, 28, tocolor(0, 0, 0, 100))
				dxDrawText( theText, left+65, sy - bottomOffset -  250+ 20, left+70+230, 30, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), fontSize, "default-bold", "center", "top")
				
				dxDrawLine(left+60, sy - bottomOffset -  260-1+ 20, left+60+250, sy - bottomOffset -  260-1+ 20, tocolor(serverColour[1], serverColour[2], serverColour[3]), 1)
			else
				dxDrawLine(left+60, sy - bottomOffset -  230-1+ 20, left+60+250, sy - bottomOffset -  230-1+ 20, tocolor(serverColour[1], serverColour[2], serverColour[3]), 1)
			end
			--STREETNAME END
			
			--ODOMETER BAR START
			local mileageCount = (getElementData(vehicle, "odometer") or 0)/1000
			
			dxDrawText(("%011d"):format(tonumber(mileageCount)), left+125, sy - bottomOffset -  220+ 20, left + 267, 35, whiteColour, 0.6, font, "left")
			
			dxDrawText("MILES", left+268, sy - bottomOffset -  220+ 20, left + 267, 35, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 0.6, font, "left")
			--ODOMETER BAR END
			
			--RPM BAR START
			dxDrawRectangle(left+62, sy - bottomOffset -  198+ 20, 200, 20, tocolor(0, 0, 0, 100), false)
			dxDrawRectangle(left+64, sy - bottomOffset -  196+ 20, math.min(196 / 8500 * math.floor(getVehicleRPM(vehicle)), 196), 16, whiteColour, false)
			
			dxDrawText("RPM", left+268, sy - bottomOffset -  196+ 20, left + 267, 35, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 0.7, font, "left")
			--RPM BAR END
			
			--[[--BATT BAR START
			dxDrawRectangle(left+62, sy - bottomOffset -  43, 200, 20, tocolor(0, 0, 0, 100), false)
			dxDrawRectangle(left+64, sy - bottomOffset -  41, 196, 16, whiteColour, false)
			
			dxDrawText("BATT", left+268, sy - bottomOffset -  41, left + 267, 35, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 0.7, font, "left")
			--BATT BAR END]]
			
			--FUEL BAR START
			local fuelPer = (tonumber(getElementData(vehicle, "fuel") or 0)/exports["tm_veh_fuel"]:getMaxFuel(vehicle))*100
			--local fuelPer = 20
			local barLength = 196 / 100
			local barPlace = fuelPer * barLength
			
			if barPlace > 196 then
				barPlace = 196
			end
			
			dxDrawRectangle(left+62, sy - bottomOffset -  65+ 20, 200, 20, tocolor(0, 0, 0, 100), false)
			dxDrawRectangle(left+64, sy - bottomOffset -  63+ 20, barPlace, 16, whiteColour, false)
			
			dxDrawText("FUEL", left+268, sy - bottomOffset -  63+ 20, left + 267, 35, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 0.7, font, "left")
			--FUEL BAR END
			
			--SPEED START
			local currentSpeed = exports["global"]:getVehicleVelocity(vehicle, localPlayer)
			
			local speedName = "MPH"
			local speedType = exports["global"]:getGlobalSpeedType()
			if speedType ~= "mph" then
				speedName = "KMH"
			else
				currentSpeed = currentSpeed * 0.621371
			end
			
			local gear = getVehicleCurrentGear(vehicle)
			if currentSpeed < 1 then
				gear = "N"
			elseif gear == 1 then	
				gear = "1"
			elseif gear == 2 then
				gear = "2"
			elseif gear == 3 then
				gear = "3"
			elseif gear == 4 then
				gear = "4"
			elseif gear == 5 then
				gear = "5"
			elseif gear == 6 then
				gear = "6"
			else
				gear = "R"
			end
			
			dxDrawText(gear, left+260, sy - bottomOffset -  150, left + 267, 35, whiteColour, 0.75, font, "left")
			dxDrawText("GEAR", left+260, sy - bottomOffset -  125, left + 267, 35, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 0.75, font, "left")
			
			dxDrawText(speedName, left+260, sy - bottomOffset -  100+ 20, left + 267, 35, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 1, font, "left")
			dxDrawText(("%03d"):format(tonumber(math.floor(currentSpeed))), left+80, sy - bottomOffset -  165+ 20, left + 292, 35, whiteColour, 1.2, bigFont, "left")
			
			local x, y = guiGetScreenSize()
			local speedlimit = getElementData(localPlayer, "speedo:limit")
			local ax, ay = left + 60, y - bottomOffset - 300 + 25
			if speedlimit and getVehicleType(vehicle) ~= "Boat" and getVehicleType(vehicle) ~= "Plane" and getVehicleType(vehicle) ~= "Helicopter" then
				if tonumber(currentSpeed) > tonumber(speedlimit) then
					dxDrawImage(ax,ay,64,64,"files/iconbg.png", 0, 0, 0, tocolor(255, 255, 255, 100))
					dxDrawImage(ax,ay,64,64,"files/accident.png", 0, 0, 0, redColour)
					ax = ax + 32
				end
				
				dxDrawImage(ax,ay,64,64,"files/iconbg.png", 0, 0, 0, tocolor(255, 255, 255, 100))
				dxDrawImage(ax,ay,64,64,"files/speed" .. speedlimit .. ".png", 0, 0, 0, whiteColour)
				ax = ax + 32
			end
			
			if barPlace < 40 then
				dxDrawImage(ax,ay,64,64,"files/iconbg.png", 0, 0, 0, tocolor(255, 255, 255, 100))
				dxDrawImage(ax,ay,64,64,"files/fuel.png", 0, 0, 0, (getElementData(vehicle, "fuel") and getElementData(vehicle, "fuel") < 10 and tocolor(222, 131, 31)) or whiteColour)
				ax = ax + 32
			end
			
			dxDrawImage(ax,ay,64,64,"files/iconbg.png", 0, 0, 0, tocolor(255, 255, 255, 100))
			dxDrawImage(ax,ay,64,64,"files/locks.png", 0, 0, 0, isVehicleLocked(vehicle) and tocolor(200, 0, 0) or whiteColour)
			ax = ax + 32
			
			dxDrawImage(ax,ay,64,64,"files/iconbg.png", 0, 0, 0, tocolor(255, 255, 255, 100))
			dxDrawImage(ax,ay,64,64,"files/handbrake.png", 0, 0, 0, (getElementData(vehicle, "handbrake") and getElementData(vehicle, "handbrake") == 1 and tocolor(222, 131, 31)) or whiteColour)
			ax = ax + 32
		end
	end
end
addEventHandler("onClientRender", root, drawTheHud)

function dxDrawBorderedText (outline, text, left, top, right, bottom, color, scale, font, alignX, alignY, clip, wordBreak, postGUI, colorCoded, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    local outline = (scale or 1) * (1.333333333333334 * (outline or 1))
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left - outline, top - outline, right - outline, bottom - outline, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left + outline, top - outline, right + outline, bottom - outline, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left - outline, top + outline, right - outline, bottom + outline, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left + outline, top + outline, right + outline, bottom + outline, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left - outline, top, right - outline, bottom, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left + outline, top, right + outline, bottom, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left, top - outline, right, bottom - outline, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text:gsub("#%x%x%x%x%x%x", ""), left, top + outline, right, bottom + outline, tocolor (0, 0, 0, 225), scale, font, alignX, alignY, clip, wordBreak, postGUI, false, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText (text, left, top, right, bottom, color, scale, font, alignX, alignY, clip, wordBreak, postGUI, colorCoded, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
end

function hideSpeedo()
	drawHud = false
end	

function showSpeedo()
	drawHud = true
end 