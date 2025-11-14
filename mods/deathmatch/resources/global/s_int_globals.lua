function getInteriorsOwnedByCharacter(thePlayer)
	local dbid = tonumber(getElementData(thePlayer, "dbid"))
	
	local intids = { }
	local numints = 0

	for key, value in ipairs(getElementsByType("interior")) do
		local stt = getElementData(value, "status")
		if stt.owner and stt.owner==dbid then
			local id = getElementData(value, "dbid")
			intids[numints+1] = id
			numints = numints + 1
		end
	end
	return numints, intids
end
function canPlayerBuyInterior(thePlayer)
	if (isElement(thePlayer)) then
		if getElementData(thePlayer, "loggedin") == 1 then
			local maxinteriors = getElementData(thePlayer, "maxinteriors") or 0
			local noInteriors, intArray = getInteriorsOwnedByCharacter(thePlayer)
			if (noInteriors < maxinteriors) then
				return true
			end
			return false, "Demasiados interiores." 
			
		end
		return false, "Jugador no conectado."
	end
	return false, "Elemento no encontrado."
end

function getInteriorsOwnByFaction(theFaction)
	local ints = {}
	local factionId = getElementData(theFaction, "id")
	local possibleInteriors = exports.pool:getPoolElementsByType("interior")
	for key, interior in pairs(possibleInteriors) do
		if getElementData(interior, "status").faction == factionId then
			table.insert(ints, interior)
		end
	end
	return ints
end

function canPlayerFactionBuyInterior(thePlayer, cost, factionId) -- Maxime
	local theFaction = exports.pool:getElement("team", factionId)

	local can, reason = canFactionBuyInterior(theFaction, cost)
	if not can then
		return can, reason
	end

	local hasSpace = hasSpaceForItem(thePlayer, 4 or 5, 1)
	if not hasSpace then
		return false, "No tienes espacio para las llaves."
	end
	return theFaction
end

function canFactionBuyInterior(theFaction, cost) -- Maxime
	if not theFaction then
		return false, "Facción no encontrada."
	end

	local max_interiors = getElementData(theFaction, "max_interiors") or 15
	local cur = #getInteriorsOwnByFaction(theFaction)
	--outputDebugString(cur)
	--outputDebugString(max_interiors)
	if cur >= max_interiors then
		return false, getTeamName(theFaction).." ya ha alcanzado el número máximo de interiores ("..cur.."/"..max_interiors..")."
	end

	if cost and tonumber(cost) then
		local hasMoney = hasMoney(theFaction, cost)
		if not hasMoney then
			return hasMoney, getTeamName(theFaction).." no tiene suficiente dinero para comprar esta propiedad."
		end
	end
	return theFaction
end
