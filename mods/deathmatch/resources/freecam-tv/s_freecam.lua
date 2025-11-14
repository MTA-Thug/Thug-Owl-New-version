-- Default position on start of the resource
local x = 1662.669921875
local y = -1646.29296875
local z = 87.375
local int = 0
local dim = 0

--
local LSN_MONEY = 20

-- Some variables needed
local marker = nil
local cameraRadius = 15

function setPlayerFreecamEnabled(player)
	if not isPlayerFreecamEnabled(player) then
		removePedFromVehicle(player)
		setElementData(player, "realinvehicle", 0, false)

		setElementAlpha(player, 0)
		setElementData(player, "reconx", true)

		local startX, startY, startZ = getElementPosition(player)
		setElementData(player, "tv:dim", getElementDimension(player), false)
		setElementData(player, "tv:int", getElementInterior(player), false)
		setElementData(player, "tv:x", startX, false)
		setElementData(player, "tv:y", startY, false)
		setElementData(player, "tv:z", startZ, false)
		setElementDimension(player, dim)
		setElementInterior(player, int)

		return triggerClientEvent(player,"doSetFreecamEnabledTV", root, x,y,z, false)
	else
		return false
	end
end

function moveCamera(newx, newy, newz, newint, newdim)
	if (marker) then
		destroyElement(marker)
	end
	marker = createMarker( newx, newy, newz, 'corona', 4, 255, 127, 0, 127)
	setElementInterior(marker, newint)
	setElementDimension(marker, 65535)
	
	x = newx
	y = newy
	z = newz
	int = newint
	dim = newdim
	return true
end

-- Move to the default position
moveCamera(x, y, z, int, dim)

function setPlayerFreecamDisabled(player)
	if isPlayerFreecamEnabled(player) then
		setElementDimension(player, getElementData(player, "tv:dim"))
		setElementInterior(player, getElementData(player, "tv:int"))
		setElementAlpha(player, 255)
		removeElementData(player, "reconx", true)
		
		return triggerClientEvent(player,"doSetFreecamDisabledTV", root, false)
	else
		return false
	end
end

function setPlayerFreecamOption(player, theOption, value)
	return triggerClientEvent(player,"doSetFreecamOptionTV", root, theOption, value)
end

function isPlayerFreecamEnabled(player)
	return getElementData(player,"freecamTV:state")
end



-- 

local earnings = 0
local watching = 0

--
function tv(player)
	local tieneTV = exports.global:hasItem(player, 104, 1)
	local dim = getElementDimension(player)
	if tieneTV or (dim > 0) or isPlayerFreecamEnabled(player) then
		if isPlayerFreecamEnabled(player) then
			setPlayerFreecamDisabled(player)
		elseif getCameraTarget(player) ~= player then
			outputChatBox("No puedo ponerte en modo TV en este momento.", player, 255, 0, 0)
		elseif isTVRunning() then
			setPlayerFreecamEnabled(player)
		else
			outputChatBox("No hay ningún programa de TV en curso.", player, 255, 194, 14)
		end
	else
		outputChatBox("No hay una TV cerca de ti.", player, 255, 194, 14)
	end
end
addCommandHandler("tv", tv)
addEvent("useTV", true)
addEventHandler("useTV", root, tv)

addCommandHandler("movetv",
	function(player)
		if exports.factions:isPlayerInFaction(player, 20) then
			if isTVRunning() then
				outputChatBox("Ya hay un programa de TV en curso.", player, 255, 0, 0)
			else
				-- ¡Me gusta moverlo!
				local posX, posY, posZ = getElementPosition(player)
				local dim = getElementDimension(player)
				local int = getElementInterior(player)
				if moveCamera(posX, posY, posZ + 1, int, dim) then
					for k, v in ipairs(getElementsByType("player")) do
						if getElementData(v, "faction") == 20 then
							outputChatBox("[TV] ".. getPlayerName(player):gsub("_", " ") .. " movió la posición de la cámara.", v, 200, 100, 200)
						end
					end
				else
					outputChatBox("¡Error!", player, 255, 0, 0)
				end
			end
		end
	end
)

addCommandHandler("starttv",
	function(player)
		if exports.factions:isPlayerInFaction(player, 20) then
			if not isTVRunning() then
				outputChatBox("[TV] " .. getPlayerName(player):gsub("_", " ") .. " inició un programa de TV. (( /tv para ver ))", getRootElement(), 200, 100, 200)
				exports.logs:dbLog(player, 23, player, "TV START")
				watching = 0
				earnings = 0
				setElementDimension(marker, dim)
			else
				outputChatBox("Ya hay un programa de TV en curso.", player, 255, 0, 0)
			end
		end
	end
)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
addCommandHandler("endtv",
	function(player)
		if exports.factions:isPlayerInFaction(player, 20) then
			if isTVRunning() then
				setElementDimension(marker, 65535)
				outputChatBox("[TV] " .. getPlayerName(player):gsub("_", " ") .. " terminó el programa de TV.", getRootElement(), 200, 100, 200)
				
				for k, v in ipairs(getElementsByType("player")) do
					if isPlayerFreecamEnabled(v) then
						setPlayerFreecamDisabled(v)
					end
					
					if getElementData(v, "faction") == 20 then
						outputChatBox("[TV] Max. Espectadores: " .. watching .. ", Ganancias: "..currencyCharacter.."" .. exports.global:formatMoney(earnings), v, 200, 100, 200)
					end
				end
				
				exports.logs:dbLog(player, 23, player, "TV STOP - ESPECTADORES: " .. watching .. " GANANCIAS: " .. earnings)
				exports.bank:addBankTransactionLog(nil, -getElementData(exports.factions:getFactionFromID(20), "id"), earnings, 6, "Ganancias del programa de TV")
			else
				outputChatBox("No hay ningún programa de TV en curso.", player, 255, 0, 0)
			end
		end
	end
)

addCommandHandler("watchers",
	function(player)
		if exports.factions:isPlayerInFaction(player, 20) then
			if isTVRunning() then
				local count = 0
				for k, v in ipairs(getElementsByType("player")) do
					if isPlayerFreecamEnabled(v) then
						count = count + 1
					end
				end
				
				outputChatBox("[TV] Espectadores: " .. count .. " en TV.", player, 200, 100, 200)
				outputChatBox("[TV] Max. Espectadores: " .. watching .. ", Ganancias: "..currencyCharacter.."" .. exports.global:formatMoney(earnings), player, 200, 100, 200)
			else
				outputChatBox("No hay ningún programa de TV en curso.", player, 255, 0, 0)
			end
		end
	end
)

function isTVRunning()
	return getElementDimension(marker) ~= 65535
end

--[[
function isPlayerInCameraRadius(sourceplayer)
	local x,y,z = getElementPosition(sourceplayer)  
	local xx, xy, xz = getElementPosition(marker) 
	if (getDistanceBetweenPoints2D(x, y, xx, xy) < 15) then
		return true
	end
	return false
end
]]

isPlayerInCameraRadius = isPlayerFreecamEnabled

function add(affectedPlayers)
	if type(affectedPlayers) ~= 'table' then
		return
	end

	local shownto = 0
	for i, player in ipairs(affectedPlayers) do
		if type(player) == 'userdata' and isPlayerFreecamEnabled(player) then
			shownto = shownto + 1
		end
	end

	if isTVRunning() and shownto > 0 then
		watching = math.max(shownto, watching)
		earnings = earnings + LSN_MONEY * shownto
		
		exports.global:giveMoney(exports.factions:getFactionFromID(20), LSN_MONEY * shownto)
		--exports.logs:dbLog(player, 23, player, "TV "..currencyCharacter.."" .. (10 * shownto) .. " " .. message)
	else
		--exports.logs:dbLog(player, 23, player, "TV OFF " .. message)
	end
end
