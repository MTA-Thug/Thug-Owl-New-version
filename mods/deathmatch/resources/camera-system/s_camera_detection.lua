function getVehicleName(veh)
	return exports.global:getVehicleName(veh)
end

function monitorSpeed(theVehicle, matchingDimension)
	if (matchingDimension) and (getElementType(theVehicle)=="vehicle") then
		local enabled = getElementData(source, "speedcam:enabled")
		if (enabled) then
			local thePlayer = getVehicleOccupant(theVehicle)
			if thePlayer then
				local maxSpeed = getElementData(source, "speedcam:maxspeed")
				local timer = setTimer(checkSpeed, 100, 30, theVehicle, thePlayer, source, maxSpeed)
				exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:timer", timer, false)
			end
		end
	end
end

function stopMonitorSpeed(theVehicle, matchingDimension)
	if (matchingDimension) and (getElementType(theVehicle)=="vehicle") then
		local thePlayer = getVehicleOccupant(theVehicle)
		if thePlayer then
			local timer = getElementData(thePlayer, "speedcam:timer")
			if isTimer( timer ) then
				killTimer( timer )
			end
			exports.anticheat:changeProtectedElementDataEx( thePlayer, "speedcam:timer",false, false)
		end
	end
end

function checkSpeed(theVehicle, thePlayer, colshape, maxSpeed)
	local currentSpeed = math.floor(exports.global:getVehicleVelocity(theVehicle))
	
	-- add a 10% buffer
	currentSpeed = currentSpeed - (currentSpeed/10)

	if (currentSpeed > maxSpeed) then
		local timer = getElementData(thePlayer, "speedcam:timer")
		if timer then
			killTimer(timer)
		end
		exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:timer",false, false)

		--[[ Flash! DISABLED by Anthony
		for i = 0, getVehicleMaxPassengers(theVehicle) do
			local p = getVehicleOccupant(theVehicle, i)
			if p then
				triggerClientEvent(p, "speedcam:cameraEffect", p)
			end
		end]]
		local x, y, z = getElementPosition(thePlayer)
		setTimer(sendWarningToCops, 500, 1, theVehicle, thePlayer, currentSpeed, x, y, z)
	end
end


--Color Names
local colors = {
    "blanco", "azul", "rojo", "verde oscuro", "púrpura",
    "amarillo", "azul", "gris", "azul", "plateado",
    "gris", "azul", "gris oscuro", "plateado", "gris",
    "verde", "rojo", "rojo", "gris", "azul",
    "rojo", "rojo", "gris", "gris oscuro", "gris oscuro",
    "plateado", "marrón", "azul", "plateado", "marrón",
    "rojo", "azul", "gris", "gris", "gris oscuro",
    "negro", "verde", "verde claro", "azul", "negro",
    "marrón", "rojo", "rojo", "verde", "rojo",
    "pálido", "marrón", "gris", "plateado", "gris",
    "verde", "azul", "azul oscuro", "azul oscuro", "marrón",
    "plateado", "pálido", "rojo", "azul", "gris",
    "marrón", "rojo", "plateado", "plateado", "verde",
    "rojo oscuro", "azul", "pálido", "rosa claro", "rojo",
    "azul", "marrón", "verde claro", "rojo", "negro",
    "plateado", "pálido", "rojo", "azul", "rojo oscuro",
    "púrpura", "rojo oscuro", "verde oscuro", "marrón oscuro", "púrpura",
    "verde", "azul", "rojo", "pálido", "plateado",
    "azul oscuro", "gris", "azul", "azul", "azul",
    "plateado", "azul claro", "gris", "pálido", "azul",
    "negro", "pálido", "azul", "pálido", "gris",
    "azul", "pálido", "azul", "gris oscuro", "marrón",
    "plateado", "azul", "marrón oscuro", "verde oscuro", "rojo",
    "azul oscuro", "rojo", "plateado", "marrón oscuro", "marrón",
    "rojo", "gris", "marrón", "rojo", "azul",
    "rosa", [0] = "negro" }


local function vehicleColor( c1, c2 )
	local color1 = colors[ c1 ] or "Unknown"
	local color2 = colors[ c2 ] or "Unknown"

	if color1 ~= color2 then
		return color1 .. " & " .. color2
	else
		return color1
	end
end

local function canCameraSee(theVehicle, thePlayer)
	if getElementData(thePlayer, "fullfacehelmet") then 
		return false
	elseif getElementData(theVehicle, "tinted") and getElementData(theVehicle, "vehicle:windowstat") ~= 1 then
		return false
	end

	return true
end

function sendWarningToCops(theVehicle, thePlayer, speed, x, y, z)
    local direction = "en una dirección desconocida"
    local areaName = getZoneName(x, y, z)
    local nx, ny, nz = getElementPosition(thePlayer)
    local vehicleName = getVehicleName(theVehicle)
    local vehicleID = getElementData(theVehicle, "dbid")
    local color1, color2 = getVehicleColor(theVehicle)
    
    -- Verifica si el vehículo tiene un ID válido y es negativo (lo excluye si es el caso)
    if vehicleID and tonumber(vehicleID) and vehicleID < 0 then return end

    local dx = nx - x
    local dy = ny - y

    -- Determina la dirección del movimiento basado en la posición
    if dy > math.abs(dx) then
        direction = "Norte"
    elseif dy < -math.abs(dx) then
        direction = "Sur"
    elseif dx > math.abs(dy) then
        direction = "Este"
    elseif dx < -math.abs(dy) then
        direction = "Oeste"
    end

    -- Verifica si el vehículo es de una facción específica o tiene un modelo específico (lo excluye si es el caso)
    if tonumber(getElementData(theVehicle, "faction")) == 1 or tonumber(getElementData(theVehicle, "faction")) == 45 or tonumber(getElementData(theVehicle, "dbid")) == 331 or tonumber(getElementData(theVehicle, "faction")) == 2 or getElementModel(theVehicle) == 481 or getElementModel(theVehicle) == 509 or getElementModel(theVehicle) == 510 then
        return
    else
        local teamPlayers = { }
        
        -- Agrega jugadores de la facción 1 que tengan un ítem específico (por ejemplo, una radio)
        for a, b in ipairs(exports.factions:getPlayersInFaction(1)) do
            for _, itemRow in ipairs(exports['item-system']:getItems(b)) do
                local setIn = false
                if (not setIn) and (itemRow[1] == 6 and itemRow[2] > 0) then
                    table.insert(teamPlayers, b)
                    setIn = true
                    break
                end
            end
        end
        
        -- Agrega jugadores de la facción 59 que tengan un ítem específico
        for a, b in ipairs(exports.factions:getPlayersInFaction(59)) do
            for _, itemRow in ipairs(exports['item-system']:getItems(b)) do
                local setIn = false
                if (not setIn) and (itemRow[1] == 6 and itemRow[2] > 0) then
                    table.insert(teamPlayers, b)
                    setIn = true
                    break
                end
            end
        end

        local plateText = "Ninguno"
        if getElementData(theVehicle, "registered") == 1 and getElementData(theVehicle, "show_plate") == 1 and exports.vehicle:hasVehiclePlates(theVehicle) then
            plateText = getVehiclePlateText(theVehicle)
        end
        
        -- Envía un mensaje a todos los jugadores en el equipo que están de servicio
        for key, value in ipairs(teamPlayers) do
            local duty = tonumber(getElementData(value, "duty"))
            if (duty == 1) then
                local vehicleOfficerIsIn = getPedOccupiedVehicle(value)
                if vehicleOfficerIsIn then
                    local speedName = "MPH"
                    local speedType = exports["global"]:getGlobalSpeedType()
                    if speedType ~= "mph" then
                        speedName = "KMH"
                    else
                        speed = speed * 0.621371
                    end
                    
                    triggerClientEvent(value, "beep", value)
                    outputChatBox("[RADIO] Todas las unidades, hemos detectado una infracción de tráfico en el " .. areaName .. " cámara de velocidad.", value, 0, 210, 255)
                    outputChatBox("[RADIO] El vehículo era un " .. vehicleColor(color1, color2) .. " " .. vehicleName .. " viajando a " .. tostring(math.ceil(speed)) .. " " .. speedName .. ".", value, 0, 210, 255)
                    
                    if plateText ~= "Ninguno" then
                        outputChatBox("[RADIO] Las placas son '"..  plateText .."' y el vehículo se dirigía hacia " .. direction .. ".", value, 0, 210, 255)
                    elseif getElementData(theVehicle, "registered") == 0 and getElementData(theVehicle, "show_plate") == 1 and exports.vehicle:hasVehiclePlates(theVehicle) then
                        outputChatBox("[RADIO] El vehículo no está registrado y se dirigía hacia " .. direction .. ".", value, 0, 210, 255)
                    else
                        outputChatBox("[RADIO] El vehículo no tiene placas y se dirigía hacia " .. direction .. ".", value, 0, 210, 255)
                    end
                end
            end
        end

        local playerseen = -1
        if canCameraSee(theVehicle, thePlayer) then
            playerseen = getElementData(thePlayer, "dbid") or -1
        end
        
        -- Inserta los datos de la infracción en la base de datos
        dbExec(exports.mysql:getConn("mta_owl"), "INSERT INTO `speedingviolations` (`carID`, `time`, `speed`, `area`, `personVisible`, `plate`) VALUES (?, NOW(), ?, ?, ?, ?)", vehicleID, tostring(math.ceil(speed)), areaName .. " " .. direction, playerseen, plateText)
    end
end
