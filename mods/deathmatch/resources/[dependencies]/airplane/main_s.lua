--[[

	Aircart height

]] local aircraftSourceMap = Cluster:new()
aircraftSourceMap:forEachCell( function( cell, x, y ) if mapHeight[x] then cell:setData( "mapHeight", mapHeight[x][y] or 0 ) end end )

local rotorCollection = {}

--[[

	Your own aircraft spawn configuration

]]
if not config.demoMode then rotorCollection = config.aircraftSpawnList end

--[[

	Aircraft behaviour configuration

]]
local aircraftConfiguration = config.aircraftConfiguration

--[[

	Sub resourceRoot elements

]]

local aircraftRoot = createElement( "resourceSubRootElements", "aircraftRoot" )
local aircraftRotorRoot = createElement( "resourceSubRootElements", "aircraftRotorRoot" )

--[[

	List for demo randomize aircraft

]]
local aircraftModels = config.aircraftModels

if config.demoMode then
	local demoLoadStartTime
	if config.debugMode then demoLoadStartTime = getTickCount() end
	math.randomseed( getRealTime().timestamp + getTickCount() )
	for i = 1, config.aircraftQuantity do
		local x, y = (math.random( 5500 ) % 5500) - 2750, (math.random( 5500 ) % 5500) - 2750
		local z = 100 + math.random( 40 )
		local centerCell = aircraftSourceMap:getCellFromWorldMap( x, y )

		local nearByCells = aircraftSourceMap:getCellsBetweenCells( aircraftSourceMap:getCellFromSourceMap( centerCell.x - 10, centerCell.y - 10 ),
		                                                            aircraftSourceMap:getCellFromSourceMap( centerCell.x + 10, centerCell.y + 10 ) )

		local minHeight = 0
		for cellIndex = 1, #nearByCells do
			local cell = nearByCells[cellIndex]

			local cellWorldPositionX, cellWorldPositionY = aircraftSourceMap:getCellWorldPosition( cell )
			local distance = getDistanceBetweenPoints2D( cellWorldPositionX, cellWorldPositionY, x, y )
			if distance < 600 and distance > 400 then minHeight = math.max( minHeight, cell:getData( "mapHeight" ) ) end

		end
		if z - 20 < minHeight then z = minHeight + 20 end
		rotorCollection[#rotorCollection + 1] = { vehicle_id = aircraftModels[math.random( #aircraftModels )], x = x, y = y, z = z }
	end
	if config.debugMode then iprint( "DemoLoadTime:", getTickCount() - demoLoadStartTime ) end
end

if config.debugMode then
	addCommandHandler( "getMapHeight", function( thePlayer )
		local x, y = getElementPosition( thePlayer )
		if x < 3000 and y < 3000 and y > -3000 and x > -3000 then
			local cell = aircraftSourceMap:getCellFromWorldMap( x, y )
			outputChatBox( "Map height: " .. tostring( cell:getData( "mapHeight" ) or "<Not set>" ), thePlayer )
		else
			outputChatBox( "Can't find height. Out of map.", thePlayer )
		end
	end, false, false )
end

--[[

	Create the elements and apply configuration

]]

for i = 1, #rotorCollection do
	local rotorData = rotorCollection[i]
	local config = aircraftConfiguration[rotorData.vehicle_id]
	local rotor = createObject( rotorObject_id, rotorData.x, rotorData.y, rotorData.z - 100, 0, 0, 0, true )
	setElementData( rotor, "vehicle_id", rotorData.vehicle_id )
	setElementData( rotor, "duration", config.duration )
	setElementData( rotor, "initialRotation", math.random( 100000 ) % 360 )
	setElementData( rotor, "aircraftType", config.type )

	setElementParent( rotor, aircraftRotorRoot )
	setObjectScale( rotor, 0 )
end

setElementCollisionsEnabled( aircraftRotorRoot, false )
setElementAlpha( aircraftRotorRoot, 0 )
