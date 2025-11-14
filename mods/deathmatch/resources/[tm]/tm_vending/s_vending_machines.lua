function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix (element)  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

local mysql = exports.mysql

function SmallestID ()
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM vendingmachines AS e1 LEFT JOIN vendingmachines AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

function onServerStart()
	local sqlHandler = mysql:query("SELECT * FROM vendingmachines")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc(sqlHandler)
			if not row then break end
			
			createVendingMachine(tonumber(row["posX"]), tonumber(row["posY"]), tonumber(row["posZ"]), tonumber(row["rotX"]), tonumber(row["rotY"]), tonumber(row["rotZ"]), tonumber(row["id"]), row["creator"], tonumber(row["type"]), tonumber(row["interior"]), tonumber(row["dimension"]), tonumber(row["state"]))
		end
		
	end
	mysql:free_result(sqlHandler)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), onServerStart)

function createVendingMachine(posX, posY, posZ, rotX, rotY, rotZ, id, creator, vendType, int, dim, state)
	if vendingMachineDetails[tonumber(vendType)] and vendingMachineDetails[tonumber(vendType)].modelID == 1776 then
		posZ = posZ - 0.125
	else
		posZ = posZ - 1.25
	end
	
	newMachine = createObject(1337, posX, posY, posZ)
	
	if getResourceFromName("newmodels") and exports["newmodels"]:isCustomModID(vendingMachineDetails[tonumber(vendType)].modelID) then
		local result, mod, modType = exports["newmodels"]:isCustomModID(vendingMachineDetails[tonumber(vendType)].modelID)
		if mod then
			setElementData(newMachine, "objectID", vendingMachineDetails[tonumber(vendType)].modelID)
		else
			setElementModel(newMachine, vendingMachineDetails[tonumber(vendType)].modelID)
		end
	else
		setElementModel(newMachine, vendingMachineDetails[tonumber(vendType)].modelID)
	end
	
	exports.pool:allocateElement(newMachine)
	setElementRotation(newMachine, rotX, rotY, rotZ - 90)
	setElementFrozen(newMachine, true)
	setElementInterior(newMachine, int)
	setElementDimension(newMachine, dim)
	exports["anticheat"]:changeProtectedElementDataEx(newMachine, "vendingmachine", true, true)
	exports["anticheat"]:changeProtectedElementDataEx(newMachine, "vendingmachine:type", vendType, true)
	exports["anticheat"]:changeProtectedElementDataEx(newMachine, "creator", creator, true)
	exports["anticheat"]:changeProtectedElementDataEx(newMachine, "database:id", id, true)
	exports["anticheat"]:changeProtectedElementDataEx(newMachine, "state", state, true)
	
	return newMachine
end

function insertVendingMachine(p, cmd, vendType)
	if exports["integration"]:isPlayerAdmin(p) then
		if not vendType or not tonumber(vendType) then
			outputChatBox("SINTAXIS: /"..cmd.." [Tipo]", p, 150, 150, 150)
			for k, v in ipairs(vendingMachineDetails) do
				outputChatBox("- Tipo "..k.." - "..v.name.."", p, 255, 255, 255)
			end
			return
		end
		
		if not vendingMachineDetails[tonumber(vendType)] then
			outputChatBox("Tipo de maquina expendedora invalido.", p, 150, 150, 150)
			for k, v in ipairs(vendingMachineDetails) do
				outputChatBox("- Tipo "..k.." - "..v.name.."", p, 255, 255, 255)
			end
			return
		end
		
		local x, y, z = getElementPosition(p)
		local int = getElementInterior(p)
		local dim = getElementDimension(p)
		local z = z + 0.2
		local rx = 0
		local ry = 0
		local rz = getPedRotation(p) - 90 -- Ajuste para la rotacion
		local id = SmallestID()
		
		local query = mysql:query_free("INSERT INTO vendingmachines SET id='"..tonumber(id).."', interior='"..tonumber(int).."', dimension='"..tonumber(dim).."', type='"..tonumber(vendType).."', posX='"..x.."', posY='"..y.."', posZ='"..z.."', rotX='"..rx.."', rotY='"..ry.."', rotZ='"..rz.."', creator='"..getElementData(p, "account:username").."'")
		if query then
			outputChatBox("[ADMIN] Maquina expendedora creada exitosamente con ID # "..id..".", p, 0, 255, 0)
			createVendingMachine(x, y, z, rx, ry, rz, id, getElementData(p, "account:username"), vendType, int, dim)
			
			local newX, newY, newZ = getPositionFromElementOffset(p, 0, 2, 0)
			setElementPosition(p, newX, newY, newZ)
		end
	end
end
addCommandHandler("addvendingmachine", insertVendingMachine)
addCommandHandler("addvm", insertVendingMachine)

function getNearbyVendingMachine(p)
	if exports["integration"]:isPlayerAdmin(p) then
		local px, py, pz = getElementPosition(p)
		local dimension = getElementDimension(p)
		local count = 0
		
		outputChatBox("Maquinas expendedoras cercanas:", p, 0, 255, 0, false)
		
		for i, v in pairs(getElementsByType("object")) do
			if getElementData(v, "vendingmachine") and getElementDimension(v) == dimension then
				local x, y, z = getElementPosition(v)
				local distance = getDistanceBetweenPoints3D(px, py, pz, x, y, z)
				
				if distance < 10 then
					local dbid = getElementData(v, "database:id")
					local creator = getElementData(v, "creator")
					
					outputChatBox(" ID "..dbid.." - Creador: "..creator.."", p, 255, 126, 0, false)
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox("   Ninguna.", p, 255, 126, 0, false)
		end
	end
end
addCommandHandler("nearbyvm", getNearbyVendingMachine)
addCommandHandler("nearbyvendingmachines", getNearbyVendingMachine)

function gotoVendingMachine(p, commandName, target)
	if exports["integration"]:isPlayerAdmin(p) then
		if not target then
			outputChatBox("SINTAXIS: /"..commandName.." [ID de la maquina expendedora]", p, 150, 150, 150)
		else
			for i, v in pairs(getElementsByType("object")) do
				if getElementData(v, "vendingmachine") then
					local dbid = getElementData(v, "database:id")
					if (tonumber(target) == tonumber(dbid)) then
						local x, y, z = getElementPosition(v)
						local int = getElementInterior(v)
						local dim = getElementDimension(v)
							
						setElementPosition(p, x, y + 3, z)
						setElementInterior(p, int)
						setElementDimension(p, dim)
						
						outputChatBox("Te has teletransportado a la maquina expendedora ID "..dbid..".", p, 255, 126, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("gotovm", gotoVendingMachine)
addCommandHandler("gotovendingmachine", gotoVendingMachine)

function deleteVendingMachine(p, cmd, id)
	if exports["integration"]:isPlayerAdmin(p) then
		if not tonumber(id) then
			outputChatBox("SINTAXIS: /"..cmd.." [ID de la maquina expendedora]", p, 150, 150, 150)
		else
			local query = mysql:query_free("DELETE FROM vendingmachines WHERE id = "..id)
			
			if query then
				local deleter = string.gsub(getPlayerName(p), "_", " ")
					
				local destroyed = false
				for i, v in pairs(getElementsByType("object")) do
					if isElement(v) and getElementData(v, "vendingmachine") and getElementData(v, "database:id") == tonumber(id) then
						destroyElement(v)
						
						destroyed = true
					end
				end
				
				if destroyed then
					outputChatBox("Maquina expendedora con ID "..id.." eliminada.", p, 255, 0, 0, false)
					exports.global:sendMessageToAdmins(""..deleter.." elimino una maquina expendedora con ID "..id)
				else
					outputChatBox("La maquina expendedora con ID "..id.." no existe.", p, 255, 0, 0, false)
				end
			else
				outputChatBox("ID de la maquina expendedora especificado invalido.", p, 255, 0, 0, false)
			end
		end
	end
end
addCommandHandler("delvm", deleteVendingMachine)
addCommandHandler("delvendingmachine", deleteVendingMachine)

function buyItemFromVendingMachine(thePlayer, theMachine, itemID, itemValue, cost, meLine)
	if thePlayer and itemID and theMachine and cost then
		if exports["global"]:hasMoney(thePlayer, tonumber(cost)) then
			if exports["item-system"]:giveItem(thePlayer, itemID, itemValue) then
				local itemName = exports["item-system"]:getItemName(itemID, itemValue)
				local x, y, z = getElementPosition(thePlayer)
				local vx, vy, vz = getElementPosition(theMachine)
				local vendingID = getElementData(theMachine, "database:id")
				local vendingType = getElementData(theMachine, "vendingmachine:type")
				local vendingName = getVendingMachineName(vendingType)
				local itemFirst = vendingMachineDetails[tonumber(vendingType)].itemFirst
				
				setElementRotation(thePlayer, 0, 0, findRotation(x, y, vx, vy))
				
				exports["global"]:takeMoney(thePlayer, tonumber(cost))
				
				if itemFirst then
					triggerEvent('sendAme', thePlayer, string.format(tostring(meLine), itemName, vendingName))
				else
					triggerEvent('sendAme', thePlayer, string.format(tostring(meLine), vendingName, itemName))
				end
				
				exports["global"]:applyAnimation(thePlayer, "vending", "vend_use", 5000, false, false, true)
				
				triggerClientEvent(thePlayer, "vendingSFX", thePlayer, vendingType)
			else
				exports.hud:sendBottomNotification(thePlayer, "Maquina expendedora", "¡No tienes suficiente espacio para eso!")
				return
			end
		else
			exports.hud:sendBottomNotification(thePlayer, "Maquina expendedora", "¡No tienes suficiente dinero para eso!")
			return
		end
	end
end
addEvent("buyItemFromVendingMachine", true)
addEventHandler("buyItemFromVendingMachine", root, buyItemFromVendingMachine)
