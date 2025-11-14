local radarEnabled = false
local radarData = {
    plate = "Desconhecido",
    name = "Desconhecido",
    speed = "Desconhecida"
}

local detectedVehicles = {}

local allowedVehicleIDs = {
    597,
}

function isPlayerInAllowedVehicle()
    local playerVehicle = getPedOccupiedVehicle(localPlayer)
    if playerVehicle then
        local vehicleID = getElementModel(playerVehicle)
        for _, allowedID in ipairs(allowedVehicleIDs) do
            if vehicleID == allowedID then
                return true
            end
        end
    end
    return false
end

function onPlayerEnterPoliceCar(previousVehicle, currentVehicle)
    if isPlayerInAllowedVehicle() then
        outputChatBox("Entraste en el vehículo policial. Presione . para ver el radar.")
        bindKey("H", "down", toggleRadar)
    end
end
addEventHandler("onClientVehicleEnter", root, onPlayerEnterPoliceCar)

function onPlayerExitPoliceCar(previousVehicle, currentVehicle)
    unbindKey("H", "down", toggleRadar)
    radarEnabled = false
    radarData = {
        plate = "Desconhecido",
        name = "Desconhecido",
        speed = "Desconhecida"
    }
    detectedVehicles = {}
end
addEventHandler("onClientVehicleExit", root, onPlayerExitPoliceCar)

function toggleRadar()
    if isPlayerInAllowedVehicle() then
        radarEnabled = not radarEnabled

        if radarEnabled then
            outputChatBox(" radar ativado.")
            addEventHandler("onClientRender", root, drawMiniRadar)
        else
            outputChatBox("radar desativado.")
            removeEventHandler("onClientRender", root, drawMiniRadar)
        end
    end
end

function drawMiniRadar()
    local playerVehicle = getPedOccupiedVehicle(localPlayer)

    if not isElement(playerVehicle) or getElementModel(playerVehicle) ~= 596 then
        radarData = {
            plate = "Desconhecido",
            name = "Desconhecido",
            speed = "Desconhecida"
        }
        return
    end

    local x, y, z = getElementPosition(playerVehicle)

    local nearbyCars = getElementsByType("vehicle")
    local closestCar, closestDistance = nil, math.huge

    for _, car in ipairs(nearbyCars) do
        if car ~= playerVehicle then
            local cx, cy, cz = getElementPosition(car)
            local distance = getDistanceBetweenPoints3D(x, y, z, cx, cy, cz)

            if distance <= 10 and distance < closestDistance then
                closestCar = car
                closestDistance = distance
            end
        end
    end

    if closestCar then
        radarData.plate = getVehiclePlateText(closestCar) or "Desconhecido"
        radarData.name = getVehicleName(closestCar) or "Desconhecido"
        local speed = getElementSpeed(closestCar, "km/h")
        radarData.speed = speed and math.floor(speed) or "Desconhecida"

        detectedVehicles[closestCar] = {
            plate = radarData.plate,
            name = radarData.name,
            speed = radarData.speed
        }
    else
        radarData = {
            plate = "Desconhecido",
            name = "Desconhecido",
            speed = "Desconhecida"
        }
    end

    local screenWidth, screenHeight = guiGetScreenSize()
    local xPosition = screenWidth - 220
    local yPosition = screenHeight - 80
    local fontSize = 1.2

    dxDrawText("Placa: " .. radarData.plate .. "\nVeículo: " .. radarData.name .. "\nVelocidad: " .. radarData.speed .. " km/h", xPosition, yPosition, xPosition, yPosition, tocolor(255, 255, 255), fontSize)
end

function getElementSpeed(element, unit)
    local elementType = getElementType(element)
    if (elementType == "vehicle") then
        local vx, vy, vz = getElementVelocity(element)
        if (unit == nil or unit == "m/s") then
            return math.sqrt(vx * vx + vy * vy + vz * vz)
        elseif (unit == "km/h") then
            return math.sqrt(vx * vx + vy * vy + vz * vz) * 180
        elseif (unit == "mph") then
            return math.sqrt(vx * vx + vy * vy + vz * vz) * 111.846814
        end
    end
    return false
end