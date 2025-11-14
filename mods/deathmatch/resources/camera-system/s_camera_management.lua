speedCamsObjects = {}
speedCams = {}

local mysql = exports["mysql"]

function loadAllTrafficCams(res)
	dbQuery(function(qh)
		local result = dbPoll(qh, 0)
		for _, row in pairs(result) do 
			loadOneTrafficCam(row["id"])
		end
	end, exports.mysql:getConn("mta_owl"), "SELECT id FROM `speedcams` ORDER BY `id` ASC")
end
addEventHandler("onResourceStart", getResourceRootElement(), loadAllTrafficCams)

function loadOneTrafficCam(id)
	local query = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT * FROM `speedcams` WHERE `id`= ?", id)
	local result = dbPoll(query, -1)
	local row = result[1]
	if (row) then
		local id = tonumber(row["id"])
		local maxspeed = tonumber(row["maxspeed"])
		local interior = tonumber(row["interior"])
		local dimension = tonumber(row["dimension"])
		local x = tonumber(row["x"])
		local y = tonumber(row["y"])
		local z = tonumber(row["z"])-4
		local radius = tonumber(row["radius"])
		
		local enabled
		local state = tonumber(row["enabled"])
		
		if (state == 1) then
			enabled = true
		else
			enabled = false
		end

		-- And spawn it
		local colTube = createColTube(x, y, z, radius, 15)
		exports.pool:allocateElement(colTube)
		exports.anticheat:changeProtectedElementDataEx(colTube, "speedcam", true, false)
		exports.anticheat:changeProtectedElementDataEx(colTube, "speedcam:dbid", id, false)
		exports.anticheat:changeProtectedElementDataEx(colTube, "speedcam:maxspeed", maxspeed, false)
		exports.anticheat:changeProtectedElementDataEx(colTube, "speedcam:enabled", enabled, false)
		
		speedCams[id] = true
		
		if row.objx and row.objy and row.objz and row.objrz then
			speedCamsObjects[id] = createObject(1337, tonumber(row.objx), tonumber(row.objy), tonumber(row.objz), 0, 0, tonumber(row.objrz))
			
			setElementData(speedCamsObjects[id], "objectID", 18880, true)
		end
			
		setElementInterior(colTube, interior)
		setElementDimension(colTube, dimension)
		
		-- Hook it up to the event system
		addEventHandler("onColShapeHit", colTube, monitorSpeed)
		addEventHandler("onColShapeLeave", colTube, stopMonitorSpeed)
	end
end

-- Crea una cámara de tráfico en la ubicación del jugador con una velocidad máxima especificada.
function createTrafficCam(thePlayer, commandName, maxSpeed)
    if (exports.integration:isPlayerAdmin(thePlayer)) then
        if not (maxSpeed) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [velocidad límite]", thePlayer, 255, 194, 14)
        else
            if (tonumber(maxSpeed) >= 40) then
                local x, y, z = getElementPosition(thePlayer)
                local dimension = getElementDimension(thePlayer)
                local interior = getElementInterior(thePlayer)
                
                -- Guarda la información de la nueva cámara de velocidad
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new", true, false)
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new:x", x, false)
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new:y", y, false)
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new:z", z, false)
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new:dimension", dimension, false)
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new:interior", interior, false)
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new:maxspeed", tonumber(maxSpeed), false)
                
                outputChatBox("Listo, almacenado. Ahora configura el radio de la cámara de velocidad con /setradius.", thePlayer, 255, 0, 0)
            else
                outputChatBox("La velocidad límite debe ser 40 o más.", thePlayer, 255, 0, 0)
            end
        end
    end
end
addCommandHandler("addspeedcam", createTrafficCam, false, false)

-- Establece el radio de la cámara de velocidad.
function setTrafficCamRadius(thePlayer, commandName)
    if (exports.integration:isPlayerAdmin(thePlayer)) then
        local checkPoint = getElementData(thePlayer, "speedcam:new")
        if (checkPoint) then
            -- Carga los datos guardados
            local x = getElementData(thePlayer, "speedcam:new:x")
            local y = getElementData(thePlayer, "speedcam:new:y")
            local z = getElementData(thePlayer, "speedcam:new:z")
            local dimension = getElementData(thePlayer, "speedcam:new:dimension")
            local interior = getElementData(thePlayer, "speedcam:new:interior")
            local maxspeed = getElementData(thePlayer, "speedcam:new:maxspeed")
            
            -- Obtiene la nueva posición del jugador
            local newx, newy, newz = getElementPosition(thePlayer)
            
            -- Calcula el radio
            local radius = math.floor(getDistanceBetweenPoints2D(x, y, newx, newy))
            if (radius > 99) then
                outputChatBox("El radio es demasiado grande.", thePlayer, 255, 0, 0)
            else
                -- Guarda la cámara de velocidad en la base de datos
                exports.anticheat:changeProtectedElementDataEx(thePlayer, "speedcam:new", false, false)
                local query = dbQuery(exports.mysql:getConn("mta_owl"), "INSERT INTO `speedcams` SET `enabled` = 1, `radius` = ?, `maxspeed` = ?, `x` = ?, `y` = ?, `z` = ?, `interior` = ?, `dimension` = ?", radius, maxspeed, x, y, z, interior, dimension)
                local _, _, id = dbPoll(query, 1000)
                if (id) then
                    outputChatBox("Cámara de velocidad creada con ID #" .. id, thePlayer, 0, 255, 0)
                    loadOneTrafficCam(id)
                else
                    outputChatBox("No se pudo crear la cámara de velocidad.", thePlayer, 255, 0, 0)
                end
            end
        end
    end
end
addCommandHandler("setradius", setTrafficCamRadius, false, false)

-- Obtiene la posición en base a un desplazamiento desde un elemento.
function getPositionFromElementOffset(element, offX, offY, offZ)
    local m = getElementMatrix(element)  -- Obtiene la matriz del elemento
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Aplica la transformación
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z  -- Devuelve el punto transformado
end

-- Establece la ubicación del objeto de la cámara de velocidad en la base de datos.
function setSpeedCamObjectLocation(thePlayer, commandName, speedCamID)
    if speedCamID and tonumber(speedCamID) then
        if speedCams[tonumber(speedCamID)] then
            local x, y, z = getElementPosition(thePlayer)
            local _, _, rz = getElementRotation(thePlayer)
            
            -- Actualiza la ubicación del objeto de la cámara en la base de datos
            mysql:query_free("UPDATE `speedcams` SET `objx`='" .. x .. "', `objy`='" .. y .. "', `objz`='" .. z - 1 .. "', `objrz`='" .. rz - 180 .. "' WHERE `id`='" .. mysql:escape_string(speedCamID) .. "'")
            
            -- Ajusta la posición del jugador
            local x, y, z = getPositionFromElementOffset(thePlayer, 0, 2, 0)
            setElementPosition(thePlayer, x, y, z)
            
            loadOneTrafficCam(tonumber(speedCamID))
        else
            outputChatBox("No se pudo encontrar una cámara de velocidad con ID " .. speedCamID .. ".", thePlayer, 255, 194, 14)
        end
    else
        outputChatBox("SINTAXIS: /" .. commandName .. " [ID de la cámara de velocidad]", thePlayer, 255, 194, 14)
    end
end
addCommandHandler("setcamobjloc", setSpeedCamObjectLocation)

-- Elimina una cámara de tráfico.
function delTrafficCam(thePlayer, commandName)
    if (exports.integration:isPlayerAdmin(thePlayer)) then
        local colShape = nil
            
        -- Busca una cámara de velocidad cerca del jugador
        for key, possibleSpeedcam in ipairs(exports.pool:getPoolElementsByType("colshape")) do
            local isSpeedcam = getElementData(possibleSpeedcam, "speedcam")
            if (isSpeedcam) then
                if (isElementWithinColShape(thePlayer, possibleSpeedcam)) then
                    colShape = possibleSpeedcam
                end
            end
        end

        if (colShape) then
            local id = getElementData(colShape, "speedcam:dbid")
            dbExec(exports.mysql:getConn("mta_owl"), "DELETE FROM `speedcams` WHERE id = ?", id)
            outputChatBox("Cámara de velocidad #" .. id .. " eliminada.", thePlayer)
            destroyElement(colShape)
            
            if speedCamsObjects[tonumber(id)] then
                destroyElement(speedCamsObjects[tonumber(id)])
                
                speedCamsObjects[tonumber(id)] = nil
            end
        else
            outputChatBox("No estás en una cámara de velocidad.", thePlayer, 255, 0, 0)
        end
    end
end
addCommandHandler("delspeedcam", delTrafficCam, false, false)

-- Muestra las cámaras de velocidad cercanas al jugador.
function getNearbyTrafficCams(thePlayer, commandName)
    if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
        local posX, posY, posZ = getElementPosition(thePlayer)
        outputChatBox("Cámaras de velocidad cercanas:", thePlayer, 255, 126, 0)
        local found = false
        
        -- Busca cámaras de velocidad cercanas
        for k, theColshape in ipairs(exports.pool:getPoolElementsByType("colshape")) do
            local isSpeedcam = getElementData(theColshape, "speedcam")
            if (isSpeedcam) then
                local x, y = getElementPosition(theColshape)
                local distance = getDistanceBetweenPoints2D(posX, posY, x, y)
                if (distance <= 20) then
                    local dbid = getElementData(theColshape, "speedcam:dbid")
                    local enabled = getElementData(theColshape, "speedcam:enabled")
                    if (enabled) then
                        outputChatBox("   ID " .. dbid .. " - Activada.", thePlayer, 255, 126, 0)
                    else
                        outputChatBox("   ID " .. dbid .. " - Desactivada.", thePlayer, 255, 126, 0)
                    end
                    found = true
                end
            end
        end
        
        if not (found) then
            outputChatBox("   Ninguna.", thePlayer, 255, 126, 0)
        end
    end
end
addCommandHandler("nearbyspeedcams", getNearbyTrafficCams, false, false)

-- Alterna el estado (activado/desactivado) de una cámara de velocidad.
function toggleTrafficCam(theColshape)
    local isSpeedcam = getElementData(theColshape, "speedcam")
    if (isSpeedcam) then
        local currentStatus = getElementData(theColshape, "speedcam:enabled")
        local dbid = getElementData(theColshape, "speedcam:dbid")
        exports.anticheat:changeProtectedElementDataEx(theColshape, "speedcam:enabled", not currentStatus, false)
        if (newStatus == false) then
            dbExec(exports.mysql:getConn("mta_owl"), "UPDATE `speedcams` SET `enabled` = 1 WHERE `id` = ?", dbid)
            return 2  -- Indicador de que la cámara está ahora activada
        else
            dbExec(exports.mysql:getConn("mta_owl"), "UPDATE `speedcams` SET `enabled` = 0 WHERE `id` = ?", dbid)
            return 1  -- Indicador de que la cámara está ahora desactivada
        end
    end
end
