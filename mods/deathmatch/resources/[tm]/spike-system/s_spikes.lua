-- Nando 07/01/2022

local spikeStripsWait = {}
local WAIT_DELAY = 1500 -- ms
local spikeStrips = {} -- obj, shapes

function commandThrowSpikes(thePlayer, command)
	if not getElementData(thePlayer, "loggedin") == 1 then return end
	if not exports["factions"]:isInFactionType(thePlayer, 2) and not (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		return outputChatBox("No estás en una facción que pueda usar este comando.", thePlayer, 255, 0, 0)
	end

	if isTimer(spikeStripsWait[thePlayer]) then
		return outputChatBox("Aún estás lanzando una tira de pinchos.", thePlayer, 187, 187, 187)
	end

	triggerEvent('sendAme', thePlayer, "empieza a lanzar una tira de pinchos.")
	
	setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false) -- no interrumpible

	spikeStripsWait[thePlayer] = setTimer(finishThrowingDownNewSpikestrip, WAIT_DELAY, 1, thePlayer)
end
addCommandHandler("tirarclavos", commandThrowSpikes)
addCommandHandler("tc", commandThrowSpikes)

function finishThrowingDownNewSpikestrip(thePlayer)
	spikeStripsWait[thePlayer] = nil
	if not isElement(thePlayer) then
		return
	end

	local pint, pdim = getElementInterior(thePlayer), getElementDimension(thePlayer)
	local px, py, pz = getElementPosition(thePlayer)
	local rx, ry, rz = getElementRotation(thePlayer)

	local id = #spikeStrips + 1

	-- algunos cálculos para encontrar el lugar para el objeto
	local x, y, z = getPositionFromElementOffset(thePlayer, 0, 5, -1)

	local obj = createObject(2892, x, y, z, 0, 0, rz)
	setElementInterior(obj, pint)
	setElementDimension(obj, pdim)

	exports["anticheat"]:changeProtectedElementDataEx(obj, "type", "spikes", true)
	exports["anticheat"]:changeProtectedElementDataEx(obj, "dbid", id, true)

	-- esferas puntos /showcol 1
	local radius = 1
	local amount = 10
	local zz = -0.8
	local cury = 0.5

	local shapes = {}

	for k = 1, amount do
		local sx, sy, sz = getPositionFromElementOffset(thePlayer, 0, cury, zz)
		local sphere = createColSphere(sx, sy, sz, radius)
		setElementInterior(sphere, pint)
		setElementDimension(sphere, pdim)
		exports["anticheat"]:changeProtectedElementDataEx(sphere, "type", "spikes", true)
		table.insert(shapes, sphere)
		cury = cury + radius
	end

	spikeStrips[id] = {
		obj = obj,
		shapes = shapes
	}

	setElementData(thePlayer, "spikes:lastPlacedID", id)

	setPedAnimation(thePlayer)

	outputChatBox("Tira de pinchos #" .. id .. " creada. #ffffff/rs para eliminar rápidamente la última colocada.", thePlayer, 0, 194, 0, true)
	exports.logs:dbLog(thePlayer, 28, thePlayer, "Creó la tira de pinchos ID "..id)
end

function commandNearbySpikes(thePlayer)
	if not getElementData(thePlayer, "loggedin") == 1 then return end
	if not exports["factions"]:isInFactionType(thePlayer, 2) and not (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		return outputChatBox("No estás en una facción que pueda usar este comando.", thePlayer, 255, 0, 0)
	end

	local counter = 0
	outputChatBox("Tiras de pinchos cercanas: ", thePlayer, 255, 194, 14)

	local px, py, pz = getElementPosition(thePlayer)
	local pdim = getElementDimension(thePlayer)

	for k, el in ipairs(getElementsByType("object", resourceRoot)) do
		if getElementData(el, "type") == "spikes" then
			local x, y, z = getElementPosition(el)
			if getElementDimension(el) == pdim and getDistanceBetweenPoints3D(x, y, z, px, py, pz) < 30 then
				local sid = getElementData(el, "dbid")
				if sid then
					outputChatBox(" Tira de pinchos #" .. sid, thePlayer, 255, 126, 0)
					counter = counter + 1
				end
			end
		end
	end

	if counter == 0 then
		outputChatBox(" Ninguna.", thePlayer, 255, 126, 0)
	end
end
addCommandHandler("clavoscercanos", commandNearbySpikes)
addCommandHandler("nearbyclavos", commandNearbySpikes)
addCommandHandler("nearbyspikes", commandNearbySpikes)

function commandDelSpikes(thePlayer, command, ID)
	if not getElementData(thePlayer, "loggedin") == 1 then return end
	if not exports["factions"]:isInFactionType(thePlayer, 2) and not (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		return outputChatBox("No estás en una facción que pueda usar este comando.", thePlayer, 255, 0, 0)
	end
	
	ID = tonumber(ID)
	if not ID then
		outputChatBox("SINTAXIS: /" .. command .. " [ID]", thePlayer, 255, 194, 14)
		return
	end

	if not spikeStrips[ID] then
		outputChatBox("La tira de pinchos #" .. ID .. " no existe.", thePlayer, 255, 194, 14)
		return
	end

	local x2, y2, z2 = getElementPosition(spikeStrips[ID].obj)
	local x1, y1, z1 = getElementPosition(thePlayer)

	if (getElementDimension(spikeStrips[ID].obj) == getElementDimension(thePlayer)) and (getDistanceBetweenPoints3D(x1, y1, z1, x2, y2, z2) <= 10) then

		destroyElement(spikeStrips[ID].obj)
		for k, shape in pairs(spikeStrips[ID].shapes) do
			destroyElement(shape)
		end
		spikeStrips[ID] = nil
		removeElementData(thePlayer, "spikes:lastPlacedID")

		outputChatBox("Eliminada la tira de pinchos #" .. ID .. ".", thePlayer, 25, 194, 0)
		triggerEvent('sendAme', thePlayer, "recoge una tira de pinchos.")

		exports.logs:dbLog(thePlayer, 28, thePlayer, "Eliminó la tira de pinchos ID "..ID)
		
	else
		outputChatBox("Estás demasiado lejos de la tira de pinchos #" .. ID .. ".", thePlayer, 255, 194, 14)
	end
end

addCommandHandler("removespikes", commandDelSpikes)
addCommandHandler("removespike", commandDelSpikes)
addCommandHandler("delspikes", commandDelSpikes)
addCommandHandler("delspike", commandDelSpikes)
addCommandHandler("qclavos", commandDelSpikes)
addCommandHandler("borrarclavos", commandDelSpikes)
addCommandHandler("recogerclavos", commandDelSpikes)
addCommandHandler("quitarclavos", commandDelSpikes)


addCommandHandler("rs", function(thePlayer)
	local lastPlacedID = getElementData(thePlayer, "spikes:lastPlacedID")
	if lastPlacedID then
		commandDelSpikes(thePlayer, "delspike", lastPlacedID)
	end
end)

function commandRemoveAllSpikes(thePlayer, command)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		
		local count = #spikeStrips
		for id, data in pairs(spikeStrips) do

			destroyElement(data.obj)
			for k, shape in ipairs(data.shapes) do
				destroyElement(shape)
			end
		end
		spikeStrips = {}

		for k, player in ipairs(getElementsByType("player")) do
			local lastPlacedID = getElementData(player, "spikes:lastPlacedID")
			if lastPlacedID then
				removeElementData(player, "spikes:lastPlacedID")
			end
		end

		outputChatBox("Eliminadas " .. count .. " tiras de pinchos creadas.", thePlayer, 0, 194, 0)

		exports.logs:dbLog(thePlayer, 28, thePlayer, "Eliminó " .. count .. " tiras de pinchos creadas")
	end
end
addCommandHandler("aeliminarclavos", commandRemoveAllSpikes)

function getPositionFromElementOffset(element, offX, offY, offZ)
	local m = getElementMatrix(element)  -- Obtén la matriz
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Aplica la transformación
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z  -- Retorna el punto transformado
end
