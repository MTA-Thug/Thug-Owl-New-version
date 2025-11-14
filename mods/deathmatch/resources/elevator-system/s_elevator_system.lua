local timerLoadAllElevators = 50

mysql = exports.mysql

-- Defines
INTERIOR_X = 1
INTERIOR_Y = 2
INTERIOR_Z = 3
INTERIOR_INT = 4
INTERIOR_DIM = 5
INTERIOR_ANGLE = 6
INTERIOR_FEE = 7

INTERIOR_TYPE = 1
INTERIOR_DISABLED = 2
INTERIOR_LOCKED = 3
INTERIOR_OWNER = 4
INTERIOR_COST = 5
INTERIOR_SUPPLIES = 6

-- Small hack
function setElementDataEx(source, field, parameter, streamtoall, streamatall)
	exports.anticheat:changeProtectedElementDataEx( source, field, parameter, streamtoall, streamatall)
end
-- End small hack
function createElevator(thePlayer, commandName, oneway)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not getElementData(thePlayer, "adm:addelevator") then
			local x, y, z = getElementPosition(thePlayer)
			local rx, ry, rz = getElementRotation(thePlayer)
			local dim = getElementDimension(thePlayer)
			local int = getElementInterior(thePlayer)
			setElementData(thePlayer, "adm:addelevator", {x, y, z, rz, int, dim})
			outputChatBox("[ADDELEVATOR] Punto de origen guardado. Por favor, /" .. commandName .. " nuevamente en el punto de destino.", thePlayer, 0, 255, 0)
			return false
		else
			if oneway == "abort" then
				removeElementData(thePlayer, "adm:addelevator")
				outputChatBox("[ADDELEVATOR] Operación cancelada.", thePlayer, 255, 0, 0)
				return false
			end
		end

		local sourceP = getElementData(thePlayer, "adm:addelevator")

		local x1, y1, z1 = getElementPosition(thePlayer)
		local rx1, ry1, rz1 = getElementRotation(thePlayer)
		local interiorwithin = getElementInterior(thePlayer)
		local dimensionwithin = getElementDimension(thePlayer)
		local ix = tonumber(ix)
		local iy = tonumber(iy)
		local iz = tonumber(iz)
		local id = SmallestElevatorID()
		if id then
			if oneway then
				if (oneway == "1") then
					oneway = "1"
				else
					oneway = "0"
				end
			else
				oneway = "0"
			end
			local query = mysql:query_free("INSERT INTO elevators SET id='" .. mysql:escape_string(id) .. "', x='" .. mysql:escape_string(x1) .. "', y='" .. mysql:escape_string(y1) .. "', z='" .. mysql:escape_string(z1) .. "', tpx='" .. mysql:escape_string(sourceP[1]) .. "', tpy='" .. mysql:escape_string(sourceP[2]) .. "', tpz='" .. mysql:escape_string(sourceP[3]) .. "', dimensionwithin='" .. mysql:escape_string(dimensionwithin) .. "', interiorwithin='" .. mysql:escape_string(interiorwithin) .. "', dimension='" .. mysql:escape_string(sourceP[6]) .. "', interior='" .. mysql:escape_string(sourceP[5]) .. "', rot='" .. mysql:escape_string(rz1) .. "', tprot='" .. mysql:escape_string(sourceP[4]) .. "', oneway=" .. mysql:escape_string(oneway) .. " ")
			if (query) then
				--reloadOneElevator(id, true)
				loadOneElevator(id)
				outputChatBox("[ADDELEVATOR] Ascensor y control del ascensor creados con ID #" .. id .. ". ¡Revisa tu inventario!", thePlayer, 0, 255, 0)
				exports.global:giveItem(thePlayer, 73, id)
				removeElementData(thePlayer, "adm:addelevator")
			end
		else
			outputChatBox("[ADDELEVATOR] Hubo un error al crear el ascensor. Inténtalo de nuevo.", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("addelevator", createElevator, false, false)
addCommandHandler("adde", createElevator, false, false)

function createElevatorWithFriend(thePlayer, commandName, targetPlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if not (targetPlayer) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial o ID del Objetivo]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			local x, y, z = getElementPosition(thePlayer)
			local interiorwithin = getElementInterior(thePlayer)
			local dimensionwithin = getElementDimension(thePlayer)
			local ix, iy, iz = getElementPosition(targetPlayer)
			local interior = getElementInterior(targetPlayer)
			local dimension = getElementDimension(targetPlayer)
			local rx1, ry1, rz1 = getElementPosition(thePlayer)
			local rx2, ry2, rz2 = getElementPosition(targetPlayer)
			local id = SmallestElevatorID()
			if id then
				local query = mysql:query_free("INSERT INTO elevators SET id='" .. mysql:escape_string(id) .. "', x='" .. mysql:escape_string(x) .. "', y='" .. mysql:escape_string(y) .. "', z='" .. mysql:escape_string(z) .. "', tpx='" .. mysql:escape_string(ix) .. "', tpy='" .. mysql:escape_string(iy) .. "', tpz='" .. mysql:escape_string(iz) .. "', dimensionwithin='" .. mysql:escape_string(dimensionwithin) .. "', interiorwithin='" .. mysql:escape_string(interiorwithin) .. "', dimension='" .. mysql:escape_string(dimension) .. "', interior='" .. mysql:escape_string(interior) .. "', rot='" .. mysql:escape_string(rz1) .. "', tprot='" .. mysql:escape_string(rz2) .. "' ")
				if (query) then
					loadOneElevator(id)
					outputChatBox("Ascensor creado con ID #" .. id .. "!", thePlayer, 0, 255, 0)
					outputChatBox(getPlayerName(thePlayer):gsub("_", " ") .. " creó un ascensor con ID " .. id .. "!", targetPlayer, 0, 255, 0)
				end
			else
				outputChatBox("Hubo un error al crear el ascensor. Inténtalo de nuevo.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("aelevator", createElevatorWithFriend, false, false)
addCommandHandler("adde2", createElevatorWithFriend, false, false)

function getOposite(rot)
	if not rot or not tonumber(rot) then
		return 0
	end
	rot = tonumber(rot)
	if rot > 180 then
		return rot - 180
	else
		return rot + 180
	end
end

function findElevator(elevatorID)
	elevatorID = tonumber(elevatorID)
	if elevatorID and elevatorID > 0 then
		local possibleInteriors = getElementsByType("elevator")
		for _, elevator in ipairs(possibleInteriors) do
			local eleID = getElementData(elevator, "dbid")
			if eleID == elevatorID then
				local elevatorEntrance = getElementData(elevator, "entrance")
				local elevatorExit = getElementData(elevator, "exit")
				local elevatorStatus = getElementData(elevator, "status")

				return elevatorID, elevatorEntrance, elevatorExit, elevatorStatus, elevator
			end
		end
	end
	return 0
end

function findElevatorElement(elevatorID)
	elevatorID = tonumber(elevatorID)
	if elevatorID > 0 then
		local possibleInteriors = getElementsByType("elevator")
		for _, elevator in ipairs(possibleInteriors) do
			local eleID = getElementData(elevator, "dbid")
			if eleID == elevatorID then
				return elevator
			end
		end
	end
	return false
end

function reloadOneElevator(elevatorID, skipcheck)
	local dbid, entrance, exit, status, elevatorElement = findElevator(elevatorID)
	if (dbid > 0 or skipcheck) then
		local realElevatorElement = findElevatorElement(dbid)
		if not realElevatorElement then
			outputDebugString("[reloadOneElevator] No se puede encontrar el elemento")
		end
		--triggerClientEvent("deleteInteriorElement", realElevatorElement, tonumber(dbid))
		destroyElement(realElevatorElement)
		loadOneElevator(tonumber(dbid), false)
	else
		--outputDebugString("You suckx2")
		outputDebugString("Se intentó recargar un ascensor sin ID.")
	end
end

local loadedElevators = 0
local initializeSoFarDetector = 0
local stats_numberOfElevators = 0
local timerDelay = 0
function loadOneElevator(elevatorID, massLoad)
	local row = mysql:query_fetch_assoc("SELECT rot, tprot, id, x, y, z, tpx, tpy, tpz, dimensionwithin, interiorwithin, dimension, interior, car, disabled, oneway FROM `elevators` WHERE id = " .. elevatorID)
	if row then

		if row then
			for k, v in pairs(row) do
				if v == null then
					row[k] = nil
				else
					row[k] = tonumber(v) or v
				end
			end

			local elevatorElement = createElement("elevator", "ele" .. tostring(row.id))
			setElementDataEx(elevatorElement, "dbid", row.id, true)

			--												X				Y				Z				Interior				Dimension				Ángulo		Tarifa de entrada
			setElementDataEx(elevatorElement, "entrance", {row.x, row.y, row.z, row.interiorwithin, row.dimensionwithin,
			row.rot, 0}, true)
			setElementDataEx(elevatorElement, "exit", {row.tpx, row.tpy, row.tpz, row.interior, row.dimension, row.tprot, 0}, true)

			--												Tipo 		Está desactivado?
			setElementDataEx(elevatorElement, "status", {row.car, row.disabled == 1}, true)
			setElementDataEx(elevatorElement, "name", row.name, true)
			setElementDataEx(elevatorElement, "oneway", row.oneway == 1 or false, true)

			local colSize = 1
			if tonumber(row.car) == 1 then
				colSize = 1.5
			end

			-- Nuevas colisiones
			local outsideColShape = createColSphere(row.tpx, row.tpy, row.tpz, colSize)
			setElementParent(outsideColShape, elevatorElement)
			setElementInterior(outsideColShape, row.interior)
			setElementDimension(outsideColShape, row.dimension)
			setElementData(outsideColShape, "entrance", true, true)

			local insideColShape = createColSphere(row.x, row.y, row.z, colSize)
			setElementParent(insideColShape, elevatorElement)
			setElementInterior(insideColShape, row.interiorwithin)
			setElementDimension(insideColShape, row.dimensionwithin)
			setElementData(insideColShape, "entrance", false, true)

			-- Marcadores interiores
			if tonumber(row.car) == 1 then
				setElementData(insideColShape, "intmarker:type", "car")
				setElementData(outsideColShape, "intmarker:type", "car")
			else
				setElementData(insideColShape, "intmarker:type", "normal")
				setElementData(outsideColShape, "intmarker:type", "normal")
			end

			if massLoad then
				loadedElevators = loadedElevators + 1
				local newInitializeSoFarDetector = math.ceil(loadedElevators / (stats_numberOfElevators / 100))
				if loadedElevators == 1 or loadedElevators == stats_numberOfElevators or initializeSoFarDetector ~= newInitializeSoFarDetector then
					triggerLatentClientEvent("elevator:initializeSoFar", resourceRoot)
					initializeSoFarDetector = newInitializeSoFarDetector
				end
			else
				triggerClientEvent("interior:schedulePickupLoading", root, elevatorElement)
			end
			exports.pool:allocateElement(elevatorElement, tonumber(row.id), true)
			return true
		end
	end
end

function loadAllElevators(res)
	triggerClientEvent("interior:clearElevators", root)
	local result = mysql:query("SELECT id FROM elevators")
	if (result) then
		while true do
			local row = mysql:fetch_assoc(result)
			if not row then break end
			timerDelay = timerDelay + 100
			stats_numberOfElevators = stats_numberOfElevators + 1
			setTimer(loadOneElevator, timerDelay, 1, row.id, true)
		end
		mysql:free_result(result)
		outputDebugString("[ELEVATOR] La generación de " .. stats_numberOfElevators .. " ascensores terminará en aproximadamente " .. math.ceil(timerDelay / 1000) .. " segundos.")
	end
end
setTimer(loadAllElevators, timerLoadAllElevators, 1)


--addEventHandler("onResourceStart", getResourceRootElement(), loadAllElevators)

--[[function resumeCo()
	for _, value in ipairs(threads) do
		coroutine.resume(value)
	end
end]]
function isInteriorLocked(dimension)
	local result = mysql:query_fetch_assoc("SELECT type, locked FROM `interiors` WHERE id = " .. mysql:escape_string(dimension))
	local locked = false
	if result then
		if tonumber(result["type"]) ~= 2 and tonumber(result["locked"]) == 1 then
			locked = true
		end
	end
	return locked
end

-- MÉTODO NUEVO DE MAXIME
local elevatorTimer = {}
function enterElevator(goingin)
	local pickup = source
	local player = client

	if getElementType(pickup) ~= "elevator" then
		return false
	end

	local elevatorStatus = getElementData(pickup, "status")
	if elevatorStatus[INTERIOR_TYPE] == 3 then
		outputChatBox("Intentas girar el pomo de la puerta, pero parece estar bloqueada.", player, 255, 0, 0, true)
		return false
	end

	vehicle = getPedOccupiedVehicle(player)
	if ( ( vehicle and elevatorStatus[INTERIOR_TYPE] ~= 0 and getVehicleOccupant(vehicle) == player ) or not vehicle ) then
		if not vehicle and elevatorStatus[INTERIOR_TYPE] == 2 then
			outputChatBox("Esta entrada es solo para vehículos.", player, 255, 0, 0)
			return false
		end

		if elevatorStatus[INTERIOR_DISABLED] then
			outputChatBox("Este interior está actualmente desactivado.", player, 255, 0, 0)
			return false
		end

		local currentCP = nil
		local otherCP = nil
		if goingin then
			currentCP = getElementData(pickup, "entrance")
			otherCP = getElementData(pickup, "exit")
		else
			currentCP = getElementData(pickup, "exit")
			otherCP = getElementData(pickup, "entrance")
		end

		local locked = false
		local movingInSameInt = false
		if currentCP[INTERIOR_DIM] == 0 and otherCP[INTERIOR_DIM] ~= 0 then -- entrando a una casa
			locked = isInteriorLocked(otherCP[INTERIOR_DIM])
		elseif currentCP[INTERIOR_DIM] ~= 0 and otherCP[INTERIOR_DIM] == 0 then -- saliendo de una casa
			locked = isInteriorLocked(currentCP[INTERIOR_DIM])
		elseif currentCP[INTERIOR_DIM] ~= 0 and otherCP[INTERIOR_DIM] ~= 0 and currentCP[INTERIOR_DIM] ~= otherCP[INTERIOR_DIM] then -- cambiando entre dos casas
			locked = isInteriorLocked(currentCP[INTERIOR_DIM]) or isInteriorLocked(otherCP[INTERIOR_DIM])
		else -- Moviéndose en la misma dimensión
			locked = false
			movingInSameInt = true
		end

		local oneway = getElementData(pickup, "oneway")
		if oneway then
			if goingin then
				outputChatBox("Parece que esta puerta solo se puede abrir desde el otro lado.", player, 255, 0, 0, true)
				return false
			end
		end

		if locked then
			outputChatBox("Intentas girar el pomo de la puerta, pero parece estar bloqueada.", player, 255, 0, 0, true)
			return false
		end

		local dbid, entrance, exit, interiorType, interiorElement = call(getResourceFromName("interior_system"), "findProperty", player, otherCP[INTERIOR_DIM])
		if dbid > 0 then

		else
			dbid, entrance, exit, interiorType, interiorElement = call(getResourceFromName("interior_system"), "findProperty", player, currentCP[INTERIOR_DIM])
		end

		if vehicle and getElementData(player, "realinvehicle") == 1 then
			setTimer(warpVehicleIntoInteriorfunction, 500, 1, vehicle, otherCP[INTERIOR_INT], otherCP[INTERIOR_DIM], 2, otherCP[INTERIOR_X], otherCP[INTERIOR_Y], otherCP[INTERIOR_Z], currentCP, otherCP, interiorElement, movingInSameInt)
			if interiorElement and isElement(interiorElement) and getElementType(interiorElement) == "interior" then
				exports.anticheat:changeProtectedElementDataEx(interiorElement, "lastused", exports.datetime:now(), true)
				mysql:query_free("UPDATE interiors SET lastused=NOW() WHERE id=" .. dbid)
				-- Bien, es hora de dar pistas a los administradores sobre lo que acaba de ocurrir
				exports.logs:dbLog(player, 31, { interiorElement, player, vehicle }, "ENTRADO/SALIDO")
				exports["interior-manager"]:addInteriorLogs(dbid, "ENTRADO/SALIDO", player)
				local lastPos = table.concat({ otherCP[INTERIOR_X], otherCP[INTERIOR_Y], otherCP[INTERIOR_Z] }, ",")
				exports.anticheat:setEld(vehicle, "vehicle_respawn_pos", lastPos, 'all')
			end
		elseif isElement(player) then
			if movingInSameInt then
				setElementPosition(player, otherCP[INTERIOR_X], otherCP[INTERIOR_Y], otherCP[INTERIOR_Z], true)
			else
				exports.interior_system:setPlayerInsideInterior(interiorElement, player, otherCP, movingInSameInt, pickup)
			end
			return true
		else
			outputChatBox("Este ascensor está bloqueado.", player, 255, 0, 0, true)
			return false
		end
	end

	-- outputChatBox("Este ascensor necesita ser configurado usando un control remoto.", player, 255, 0, 0)
	return false
end
addEvent("elevator:enter", true)
addEventHandler("elevator:enter", root, enterElevator)

function warpVehicleIntoInteriorfunction(vehicle, interior, dimension, offset, x, y, z, pickup, other, interiorElement, movingInSameInt)
	if isElement(vehicle) then
		if elevatorTimer[vehicle] then
			return false
		end

		elevatorTimer[vehicle] = true

		setElementFrozen(vehicle, true)
		setElementVelocity(vehicle, 0, 0, 0)
		setElementAngularVelocity(vehicle, 0, 0, 0)

		local offset = getElementData(vehicle, "groundoffset") or 2
		local rx, ry, rz = getVehicleRotation(vehicle)

		setVehicleRotation(vehicle, 0, 0, rz)
		setElementPosition(vehicle, x, y, z - 1 + offset)
		setElementInterior(vehicle, interior)
		setElementDimension(vehicle, dimension)
		setElementRotation(vehicle, 0, 0, getOposite(other[INTERIOR_ANGLE] or other.rot))

		exports.anticheat:changeProtectedElementDataEx(vehicle, "health", getElementHealth(vehicle), false)
		for i = 0, getVehicleMaxPassengers(vehicle) do
			local player = getVehicleOccupant(vehicle, i)
			if player then
				-- fadeToBlack(player)
				triggerClientEvent(player, "CantFallOffBike", player)
				-- exports["interior_system"]:setPlayerInsideInterior(interiorElement, player, other)
				setElementDimension(player, dimension)
				setElementInterior(player, interior)
				setCameraInterior(player, interior)
				triggerClientEvent(player, "setPlayerInsideInterior", root, other, interiorElement)
				-- fadeFromBlack(player)
			end
		end

		setTimer(function()
			setElementAngularVelocity(vehicle, 0, 0, 0)
			setElementHealth(vehicle, getElementData(vehicle, "health") or 1000)
			exports.anticheat:changeProtectedElementDataEx(vehicle, "health")
			setElementFrozen(vehicle, false)
			elevatorTimer[vehicle] = false
		end, 1000, 1)
	end
end

function fadeToBlack(player)
	fadeCamera(player, true, 0, 0, 0, 0)
	fadeCamera(player, false, 1, 0, 0, 0)
end

function fadeFromBlack(player)
	setTimer(fadeCamera, 2000, 1, player, true, 1, 0, 0, 0)
end

function deleteElevator(thePlayer, commandName, id)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) or commandName == "PROPERTYCLEANUP" then
		if not (tonumber(id)) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [ID]", thePlayer, 255, 194, 14)
		else
			id = tonumber(id)

			local dbid, entrance, exit, status, elevatorElement = findElevator(id)

			if elevatorElement then
				local query = mysql:query_free("DELETE FROM elevators WHERE id='" .. mysql:escape_string(dbid) .. "'")
				if query then
					reloadOneElevator(dbid)
					if commandName ~= "PROPERTYCLEANUP" then
						outputChatBox("¡Ascensor #" .. id .. " eliminado!", thePlayer, 0, 255, 0)
					end
				else
					if commandName ~= "PROPERTYCLEANUP" then
						outputChatBox("ELE0015 Error, por favor repórtalo a un scripter.", thePlayer, 255, 0, 0)
					end
				end
			else
				if commandName ~= "PROPERTYCLEANUP" then
					outputChatBox("¡ID de ascensor no existe!", thePlayer, 255, 0, 0)
				end
			end
		end
	end
end
addCommandHandler("delelevator", deleteElevator, false, false)
addCommandHandler("dele", deleteElevator, false, false)

function getNearbyElevators(thePlayer, commandName)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		local posX, posY, posZ = getElementPosition(thePlayer)
		local dimension = getElementDimension(thePlayer)
		outputChatBox("Ascensores cercanos:", thePlayer, 255, 126, 0)
		local found = false

		local possibleElevators = getElementsByType("elevator")
		for _, elevator in ipairs(possibleElevators) do
			local elevatorEntrance = getElementData(elevator, "entrance")
			local elevatorExit = getElementData(elevator, "exit")

			for _, point in ipairs({ elevatorEntrance, elevatorExit }) do
				if (point[INTERIOR_DIM] == dimension) then
					local distance = getDistanceBetweenPoints3D(posX, posY, posZ, point[INTERIOR_X], point[INTERIOR_Y], point[INTERIOR_Z])
					if (distance <= 11) then
						local dbid = getElementData(elevator, "dbid")
						if point == elevatorEntrance then
							outputChatBox(" ID " .. dbid .. ", que lleva a la dimensión " .. elevatorExit[INTERIOR_DIM], thePlayer, 255, 126, 0)
						else
							outputChatBox(" ID " .. dbid .. ", que lleva a la dimensión " .. elevatorEntrance[INTERIOR_DIM], thePlayer, 255, 126, 0)
						end

						found = true
					end
				end
			end
		end

		if not found then
			outputChatBox("   Ninguno.", thePlayer, 255, 126, 0)
		end
	end
end
addCommandHandler("nearbyelevators", getNearbyElevators, false, false)
addCommandHandler("nearbye", getNearbyElevators, false, false)

-- SOLUCIÓN TEMPORAL ASCENSOR PARA JUGADORES / MAXIME
function fixNearbyElevator(thePlayer)
	local posX, posY, posZ = getElementPosition(thePlayer)
	local dimension = getElementDimension(thePlayer)
	outputChatBox("Reparando Ascensores Cercanos:", thePlayer, 255, 126, 0)
	local found = false
	local possibleElevators = getElementsByType("elevator")
	for _, elevator in ipairs(possibleElevators) do
		local elevatorEntrance = getElementData(elevator, "entrance")
		local elevatorExit = getElementData(elevator, "exit")

		for _, point in ipairs({ elevatorEntrance, elevatorExit }) do
			if (point[INTERIOR_DIM] == dimension) then
				local distance = getDistanceBetweenPoints3D(posX, posY, posZ, point[INTERIOR_X], point[INTERIOR_Y], point[INTERIOR_Z])
				if (distance <= 11) then
					if elevator then
						local dbid = getElementData(elevator, "dbid")
						if point == elevatorEntrance then
							reloadOneElevator(dbid)
							outputChatBox(" Ascensor ID #" .. dbid .. " reparado, llevando a int ID #" .. elevatorExit[INTERIOR_DIM], thePlayer, 255, 126, 0)
						else
							reloadOneElevator(dbid)
							outputChatBox(" Ascensor ID #" .. dbid .. " reparado, llevando a int ID #" .. elevatorEntrance[INTERIOR_DIM], thePlayer, 255, 126, 0)
						end
					end

					found = true
				end
			end
		end
	end

	if not found then
		outputChatBox("   No hay ascensores alrededor, por favor solicita a un administrador que cree uno nuevo.", thePlayer, 255, 126, 0)
	end
end
addCommandHandler("fixnearbyelevators", fixNearbyElevator, false, false)
addCommandHandler("fixnearbye", fixNearbyElevator, false, false)

function delNearbyElevators(thePlayer, commandName)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		local posX, posY, posZ = getElementPosition(thePlayer)
		local dimension = getElementDimension(thePlayer)
		outputChatBox("Eliminando Ascensores Cercanos:", thePlayer, 255, 126, 0)
		local found = false

		local possibleElevators = getElementsByType("elevator")
		for _, elevator in ipairs(possibleElevators) do
			local elevatorEntrance = getElementData(elevator, "entrance")
			local elevatorExit = getElementData(elevator, "exit")

			for _, point in ipairs({ elevatorEntrance, elevatorExit }) do
				if (point[INTERIOR_DIM] == dimension) then
					local distance = getDistanceBetweenPoints3D(posX, posY, posZ, point[INTERIOR_X], point[INTERIOR_Y], point[INTERIOR_Z])
					if (distance <= 11) then
						local dbid = getElementData(elevator, "dbid")
						if point == elevatorEntrance then
							if deleteElevator(thePlayer, "dele", dbid) then
								outputChatBox(" Ascensor ID #" .. dbid .. " ha sido eliminado.", thePlayer, 255, 126, 0)
							end
						else
							if deleteElevator(thePlayer, "dele", dbid) then
								outputChatBox(" Ascensor ID #" .. dbid .. " ha sido eliminado.", thePlayer, 255, 126, 0)
							end
						end
						found = true
					end
				end
			end
		end
		if not found then
			outputChatBox("   Ninguno fue eliminado.", thePlayer, 255, 126, 0)
		end
	end
end
addCommandHandler("delnearbyelevators", delNearbyElevators, false, false)
addCommandHandler("delnearbye", delNearbyElevators, false, false)

function delElevatorsFromInterior(thePlayer, commandName, intID)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) or commandName == "PROPERTYCLEANUP" then
		if (not tonumber(intID) or tonumber(intID) % 1 ~= 0) and commandName ~= "PROPERTYCLEANUP" then
			outputChatBox("SINTAXIS: /" .. commandName .. " [ID]", thePlayer, 255, 194, 14)
			outputChatBox("Elimina todos los ascensores dentro de un interior. Int 0 = Mapa mundial.", thePlayer, 220, 170, 0)
		else
			if tonumber(intID) == 0 and not exports.integration:isPlayerLeadAdmin(thePlayer) then
				outputChatBox("Solo los administradores de nivel Jefe o superior pueden eliminar todos los ascensores del mapa mundial.", thePlayer, 255, 0, 0)
				return false
			end

			if commandName ~= "PROPERTYCLEANUP" then
				outputChatBox("Eliminando Ascensores del Interior ID #" .. intID .. ":", thePlayer, 255, 126, 0)
			end
			local found = false

			local query = exports.mysql:query("SELECT `id` FROM `elevators` WHERE `dimensionwithin` = '" .. mysql:escape_string(intID) .. "' OR `dimension` = '" .. mysql:escape_string(intID) .. "'")
			if query then
				while true do
					local row = mysql:fetch_assoc(query)
					if not row then break end
					if deleteElevator(thePlayer, "PROPERTYCLEANUP", tonumber(row["id"])) then
						if commandName ~= "PROPERTYCLEANUP" then
							outputChatBox(" Ascensor ID #" .. tonumber(row["id"]) .. " ha sido eliminado.", thePlayer, 255, 126, 0)
							found = true
						end
					end
				end
				mysql:free_result(query)
			end

			if not found and commandName ~= "PROPERTYCLEANUP" then
				outputChatBox("   Ninguno fue eliminado.", thePlayer, 255, 126, 0)
			end
		end
	end
end
addCommandHandler("delefromint", delElevatorsFromInterior, false, false)
addCommandHandler("delelevatorsfrominterior", delElevatorsFromInterior, false, false)

function SmallestElevatorID() -- encuentra el ID más pequeño en el SQL en lugar de auto-incrementar
	local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM elevators AS e1 LEFT JOIN elevators AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
	if result then
		return tonumber(result["nextID"])
	end
	return false
end

addEvent("toggleCarTeleportMode", false)
addEventHandler("toggleCarTeleportMode", root,
	function(player)
		local elevatorStatus = getElementData(source, "status")
		local mode = (elevatorStatus[INTERIOR_TYPE] + 1) % 4
		local query = mysql:query_free("UPDATE elevators SET car = " .. mysql:escape_string(mode) .. " WHERE id = " .. mysql:escape_string(getElementData(source, "dbid")))
		if query then
			elevatorStatus[INTERIOR_TYPE] = mode
			exports.anticheat:changeProtectedElementDataEx(source, "status", elevatorStatus, false)
			if mode == 0 then
				outputChatBox("Has cambiado el modo a 'solo jugadores'.", player, 0, 255, 0)
			elseif mode == 1 then
				outputChatBox("Has cambiado el modo a 'jugadores y vehículos'.", player, 0, 255, 0)
			elseif mode == 2 then
				outputChatBox("Has cambiado el modo a 'solo vehículos'.", player, 0, 255, 0)
			else
				outputChatBox("Has cambiado el modo a 'sin entrada'.", player, 0, 255, 0)
			end
		else
			outputChatBox("Error 9019 - Reporta en Discord @ " .. exports["global"]:getServerDiscordLink() .. ".", player, 255, 0, 0)
		end
	end
)

function toggleElevator(thePlayer, commandName, id)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		id = tonumber(id)
		if not id then
			outputChatBox("SINTAXIS: /" .. commandName .. " [ID]", thePlayer, 255, 194, 14)
		else
			local dbid, entrance, exit, status, elevatorElement = findElevator(id)

			if elevatorElement then
				if status[INTERIOR_DISABLED] then
					mysql:query_free("UPDATE elevators SET disabled = 0 WHERE id = " .. mysql:escape_string(dbid))
				else
					mysql:query_free("UPDATE elevators SET disabled = 1 WHERE id = " .. mysql:escape_string(dbid))
				end
				reloadOneElevator(dbid)

			else
				outputChatBox("Ascensor no encontrado.", thePlayer, 255, 194, 14)
			end
		end
	end
end
addCommandHandler("toggleelevator", toggleElevator)
addCommandHandler("togglee", toggleElevator)
