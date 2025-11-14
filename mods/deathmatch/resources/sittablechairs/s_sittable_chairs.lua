function sitOnChair(x, y, z, rz, chair, offset)
	setPedRotation(source, rz-180)
	setElementFrozen(client, true)
	exports.global:applyAnimation( source, "FOOD", "FF_Sit_Look", -1, true, false, true)
	exports.global:sendLocalMeAction(source, "se sienta en la silla.")
	for k,v in ipairs(getElementsByType("player")) do
		if (v~=source) then
			triggerClientEvent(v,"csit",source,x,y,z)
		end
	end
end
addEvent("sit", true)
addEventHandler("sit", root, sitOnChair)

function removeAnim(player)
	exports.global:removeAnimation( player )
end

function standUp(chair)
	checkWastedChairs(client)
	removeAnim( client )
	setTimer(removeAnim, 200, 1, client)
	setElementFrozen(client, false)
	exports.global:sendLocalMeAction(client, "se levanta de la silla.")
	
	for k,v in ipairs(getElementsByType("player")) do
		if (v~=client) then
			triggerClientEvent(v,"cstand",source)
		end
	end
end
addEvent("stand", true)
addEventHandler("stand", root, standUp)

--

local haxChairs = {}
function checkWastedChairs(source)
	if haxChairs[source] then
		destroyElement(haxChairs[source].e)
		haxChairs[source] = nil
	end
end

local function same(a,b)
	return math.abs(a-b)<0.1
end
addEvent("chair:allocate", true)
addEventHandler("chair:allocate", root,
	function(model, x, y, z, rx, ry, rz)
		checkWastedChairs(client)
		
		-- check if this chair is used
		for k, v in pairs(haxChairs) do
			if v.d == getElementDimension(client) and v.i == getElementInterior(client) then
				if same(v.x, x) and same(v.y, y) and same(v.z, z) then
					outputChatBox("¡Ese asiento ya está ocupado!", client, 255, 0, 0)
					return
				end
			end
		end
		
		-- create a chair
		local data = {x = x, y = y, z = z, i = getElementInterior(client), d = getElementDimension(client)}
		data.e = createObject(model, x, y, z, rx, ry, rz)
		setElementDimension(data.e, data.d)
		setElementInterior(data.e, data.i)
		setElementAlpha(data.e, 0)
		haxChairs[client] = data
		
		triggerClientEvent(client, "chair:selfsit", data.e)
	end
)

addEventHandler("onPlayerQuit", root, function() checkWastedChairs(source) end)
