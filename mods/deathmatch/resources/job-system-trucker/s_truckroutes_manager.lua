--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * Todos los derechos reservados. Este programa y los materiales acompañantes son propiedad privada de Owl Gaming Community
 * La copia no autorizada de este archivo, por cualquier medio, está estrictamente prohibida
 * Propietario y confidencial
 * ***********************************************************************************************************************
 ]]

routes = { --[[(1,2,3)coordenadas (4)Peso Requerido (5)ConductorEnRuta (6)Nombre de Ubicación (7)ID de Pedido (8)Interior del Pedido (9)Distancia desde el conductor]]
}

local function SmallestID() -- encuentra el ID más pequeño en la SQL en lugar de usar auto incremento
	local result1 = mysql:query_fetch_assoc("SELECT MIN(e1.orderID+1) AS nextID FROM jobs_trucker_orders AS e1 LEFT JOIN jobs_trucker_orders AS e2 ON e1.orderID +1 = e2.orderID WHERE e2.orderID IS NULL")
	if result1 then
		return result1["nextID"] ~= mysql_null() and tonumber(result1["nextID"]) or 1
	end
	return false
end

local function addRouteIfNotExisted(route)
	local existed = false
	for i, r in pairs(routes) do
		if r[7] == route[7] then
			existed = true
			break
		end
	end
	if not existed then
		return table.insert(routes, route)
	end
end

local function hasOrder(int)
	for i, r in pairs(routes) do
		if tonumber(r[8]) == tonumber(int) then
			return true
		end
	end
end

function fetchOrders()
	dbQuery( function ( qh )
		local res, nums, id = dbPoll( qh, 0 )
		if res then
			for i, row in ipairs( res ) do
				addRouteIfNotExisted( { row["orderX"], row["orderY"], row["orderZ"], row["orderWeight"], false, row["orderName"], row["orderID"], row["orderInterior"] } )
			end
			outputDebugString("[TRUCKER] Se han refrescado "..nums.." pedidos.")
		else
			dbFree( qh )
		end
	end, exports.mysql:getConn('mta_owl'), "SELECT * FROM jobs_trucker_orders " )
end

function addOrder(int, supplies, x, y, z, name)
	if int and hasOrder(int) then
		return false, "Ya tienes un pedido pendiente. Por favor, espera hasta que se entregue antes de colocar uno nuevo."
	else
		local qh = dbQuery( exports.mysql:getConn('mta_owl'), "INSERT INTO jobs_trucker_orders SET orderX=?, orderY=?, orderZ=?, orderName=?, orderInterior=?, orderSupplies=?", x, y, z, name, int or 0, toJSON(supplies) )
		local res, nums, id = dbPoll( qh, 10000 )
		if res and nums > 0 then
			local r = { tonumber(x), tonumber(y), tonumber(z) , supplies, false, name, id, int or 0 }
			-- insertar en la tabla de rutas.
			table.insert(routes, r)
			return true
		else
			return false, "Error en la base de datos. Código 76"
		end
	end
end

function checkActiveRoutes(thePlayer, commandName)
	if (exports.integration:isPlayerScripter(thePlayer)) then
		local count = 0
		outputChatBox("Todas las Rutas Activas:", thePlayer)
		for i = 1, #routes do
			if routes[i] and routes[i][5] then
				outputChatBox("    "..getPlayerName(routes[i][5]):gsub("_", " ").." está trabajando en la Ruta #"..i.." - "..(routes[i][6] or "Desconocida").." ("..(routes[i][4] or "0").." kg)", thePlayer)
				count = count + 1
			end
		end
		outputChatBox(count.." rutas activas.", thePlayer)
	else
		outputChatBox("Solo Administradores y superiores pueden acceder a /"..commandName..".", thePlayer, 255,0,0)
	end
end
addCommandHandler("checkactiveroutes", checkActiveRoutes, false, false)

function showActualOrders(thePlayer, commandName)
	if (exports.integration:isPlayerScripter(thePlayer)) then
		local count = 0
		local tempRoutes = {}
		outputChatBox("[TRUCKER] Todos los Pedidos Actuales:", thePlayer)
		for i = 1, #routes do
			if routes[i] and tonumber(routes[i][8]) and (tonumber(routes[i][8]) > 0) then
				table.insert(tempRoutes, routes[i])
				outputChatBox("     ID de Pedido #"..routes[i][7].." - "..(routes[i][6] or "Desconocido").." (ID Int#"..routes[i][8]..", "..(routes[i][4] or "0").." kg)", thePlayer)
				if debugmode then
					outputDebugString("     ID de Pedido #"..routes[i][7].." - "..(routes[i][6] or "Desconocido").." (ID Int#"..routes[i][8]..", "..(routes[i][4] or "0").." kg)")
				end
				count = count + 1
			end
		end
		outputChatBox(count.." pedidos actuales", thePlayer)
		if debugmode then
			outputDebugString(count.." pedidos actuales")
		end
		if count > 0 then
			triggerClientEvent(thePlayer, "job-system-trucker:displayAllMarkers", thePlayer, tempRoutes)
		end
	else
		outputChatBox("Solo Administradores pueden acceder a /"..commandName..".", thePlayer, 255,0,0)
	end
end
addCommandHandler("showActualOrders", showActualOrders, false, false)

function showAllTruckMarkers(thePlayer, commandName, ...)
	if (exports.integration:isPlayerScripter(thePlayer)) then
		local count = 0
		local tempRoutes = {}
		local search = ... and table.concat({...}, ' '):lower() or nil
		outputChatBox("[TRUCKER] Todos los Marcadores de Camiones:", thePlayer)
		for i = 1, #routes do
			if routes[i] then
				table.insert(tempRoutes, routes[i])

				if not search or (routes[i][6] and routes[i][6]:lower():find(search, nil, true)) then
					outputChatBox("ID de Pedido #"..routes[i][7]..", Nombre: "..(routes[i][6] or " ")..", Trabajador: "..(routes[i][5] and getPlayerName(routes[i][5]) or " ")..", Kg: "..(routes[i][4] or "0")..", ID Int#: "..(routes[i][8] == 0 and "Genérico" or routes[i][8]), thePlayer)
					if debugmode then
						outputDebugString("ID de Pedido #"..routes[i][7]..", Nombre: "..(routes[i][6] or " ")..", Trabajador: "..(routes[i][5] and getPlayerName(routes[i][5]) or " ")..", Kg: "..(routes[i][4] or "0")..", ID Int#: "..(routes[i][8] == 0 and "Genérico" or routes[i][8]))
					end
				end
				count = count + 1
			end
		end
		outputChatBox(count.." Marcadores", thePlayer)
		if debugmode then
			outputDebugString(count.." Marcadores")
		end
		if count > 0 then
			triggerClientEvent(thePlayer, "job-system-trucker:displayAllMarkers", thePlayer, tempRoutes)
		end
	else
		outputChatBox("Solo Administradores pueden acceder a /"..commandName..".", thePlayer, 255,0,0)
	end
end
addCommandHandler("showAllTruckMarkers", showAllTruckMarkers, false, false)

function scripterFetchActualOrders(thePlayer, commandName)
	if (exports.integration:isPlayerScripter(thePlayer)) then
		fetchOrders()
		outputChatBox("Hecho", thePlayer)
	end
end
addCommandHandler("fetchActualOrders", scripterFetchActualOrders, false, false)

function addOrderManually(thePlayer, commandName , ...)
	if (exports.integration:isPlayerScripter(thePlayer)) then
		if not (...) then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nombre de la Ubicación]", thePlayer, 255, 194, 14)
			return false
		end
		local orderName = table.concat({...}, " ")
		local x, y, z = getElementPosition(thePlayer)
		if addOrder(nil, {}, x, y, z, orderName ) then
			outputChatBox("Pedido ("..orderName..") añadido exitosamente a la base de datos manualmente.", thePlayer, 0,255,0)
		else
			outputChatBox("No se pudo añadir el pedido '"..orderName.."' a la base de datos manualmente.", thePlayer, 255,0,0)
		end
	end
end
addCommandHandler("addtruckerjobmarker", addOrderManually, false, false)

function delMarker(id)
	for i, route in pairs( routes ) do
		if route[7] == tonumber(id) then
			if routes[5] and isElement(routes[5]) then
				outputChatBox(getPlayerName(routes[5]):gsub("_", " ").." está trabajando actualmente en esta ruta. Por favor, espera a que la complete.", client, 255,0,0)
			else
				table.remove( routes, i )
				dbExec( exports.mysql:getConn('mta_owl'), "DELETE FROM jobs_trucker_orders WHERE orderID=?", id )
				outputChatBox("Marcador ID #"..id.." eliminado.", client, 0,255,0)
			end
			break
		end
	end
end
addEvent("truckerjob:delMarker", true)
addEventHandler("truckerjob:delMarker", root, delMarker)

local function getFreeActualOrder()
	for i, route in pairs(routes) do
		if route[8] and tonumber(route[8]) and tonumber(route[8]) > 0 then -- es un pedido actual
			if not (route[5] and isElement(route[5]) and getElementType(route[5]) == "player") then -- está desocupado
				return i
			end
		end
	end
end

local attempts = {}
function selectAFreeSpot(thePlayer)
	-- verificar y obtener algunos parámetros necesarios
	if #routes < 1 then
		return false
	end
	local vehicle = getPedOccupiedVehicle(thePlayer)
	if not vehicle then
		return false
	end

	-- verificar si excedió los intentos máximos
	local pid = getElementData(thePlayer, "dbid")
	attempts[pid] = (attempts[pid] or 0)+1

	-- siempre verificar el pedido actual en el primer intento.
	local rand, isActualOrder = nil
	if attempts[pid] == 1 then
		rand = getFreeActualOrder()
	end

	-- si no se encuentra un pedido actual, aleatorizar un pedido genérico.
	if not rand then
		rand = math.random(1, #routes)
	end
	local route = routes[rand]

	-- verificar si la ruta está ocupada
	if route[5] and isElement(route[5]) and getElementType(route[5]) == "player" then
		return selectAFreeSpot(thePlayer) -- comenzar de nuevo con otra ruta.
	end

	-- desde aquí hacia abajo, debería haber obtenido una ruta libre. Vamos a terminarlo.
	-- liberar la ruta anterior.
	freeSpot(thePlayer)

	-- asignar a la nueva ruta
	routes[rand][5] = thePlayer

	if route[8] and tonumber(route[8]) and tonumber(route[8]) > 0 then -- si es un pedido actual de otros jugadores
		isActualOrder = "Actual (Para ID interior#"..route[8]..")"
		-- notificar a los camioneros
		local jobLevel = getElementData(thePlayer, 'jobLevel')
		notifyTruckers("Operador RS Haul: Pedido #"..routes[rand][7].." - Entrega en "..routes[rand][6].." ha sido asignado al Camionero "..jobLevel.." - "..exports.global:getPlayerName(thePlayer)..".", true)
	else
		-- si por alguna razón, los marcadores no tienen el peso requerido establecido, entonces generemos algunos.
		if not route[4] or not tonumber(route[4]) or tonumber(route[4]) <= 0 then
			routes[rand][4] = getRandomRequiredWeight(getElementModel(vehicle))
		end
		isActualOrder = "Simulado (Suministros: "..routes[rand][4]..")"
	end

	--outputDebugString("[TRUCKER] Jugador "..getPlayerName(thePlayer):gsub("_", " ").." aceptó el pedido '"..tostring(route[6]).."' , Información del Marcador: "..isActualOrder)

	-- establecer su índice, reiniciar intentos, y luego retornar
	routes[rand].index = rand
	attempts[pid] = nil

	return routes[rand]
end
