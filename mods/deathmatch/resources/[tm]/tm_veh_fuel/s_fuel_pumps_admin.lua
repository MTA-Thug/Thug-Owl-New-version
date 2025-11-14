function addFuelPump(p, cmd, pumptype)
	if exports.integration:isPlayerAdmin(p) then
		if not pumptype or not tonumber(pumptype) or tonumber(pumptype) < 0 or tonumber(pumptype) > 2 then
			outputChatBox("SYNTAX: /"..cmd.." [Type, 0=Petrol, 1=Diesel, 2=Electric]", p, 255, 194, 14)
			return
		end
		
		local x, y, z = getElementPosition(p)
		local z = z + 0.2
		local rx = 0
		local ry = 0
		local rz = getPedRotation(p) - 90 -- Adjustment for the rotation of it
		local id = SmallestID()
		local interior = getElementInterior(p)
		local dimension = getElementDimension(p)
		
		local query = mysql:query_free("INSERT INTO fuelpumps SET pumptype='"..pumptype.."', id='"..tonumber(id).."', posX='" .. x .. "', posY='" .. y .. "', posZ='" .. z .. "', rotZ='" .. rz .. "', interior='" .. interior .. "', dimension='" .. dimension .. "', creator='"..getElementData(p, "account:username").."'")
		if query then
			outputChatBox("Created a Fuel Pump with ID "..id..".", p)
			createFuelPump(x, y, z, rz, interior, dimension, id, getElementData(p, "account:username"), 0, pumptype)
			
			exports.global:sendMessageToAdmins("" .. getElementData(p, "account:username") .. " created a Fuel Pump with ID " .. id.."", false, "fuel")
			
			local newX, newY, newZ = getPositionFromElementOffset(p, 0, 2, 0)
			setElementPosition(p, newX, newY, newZ)
		end
	end
end
addCommandHandler("addpump", addFuelPump)

function addFuelPumpXYZ(p, cmd, pumptype, x, y, z, rz, interior, dimension)
	if exports.integration:isPlayerAdmin(p) then
		if not pumptype or not tonumber(pumptype) or tonumber(pumptype) < 0 or tonumber(pumptype) > 2 or not x or not y or not z or not rz or not interior or not dimension then
			outputChatBox("SYNTAX: /" .. cmd .. " [Type, 0=Petrol, 1=Diesel, 2=Electric] [x] [y] [z] [rotation] [interior] [dimension]", p, 255, 194, 14)
		else
			local x, y, z = getElementPosition(p)
			local z = z + 0.2
			local rx = 0
			local ry = 0
			local rz = rz
			local id = SmallestID()
			local interior = interior
			local dimension = dimension
			
			local query = mysql:query_free("INSERT INTO fuelpumps SET pumptype='"..pumptype.."', id='"..tonumber(id).."', posX='" .. x .. "', posY='" .. y .. "', posZ='" .. z .. "', rotZ='" .. rz .. "', interior='" .. interior .. "', dimension='" .. dimension .. "', creator='"..getElementData(p, "account:username").."'")
			if query then
				outputChatBox("Created a Fuel Pump with ID "..id..".", p)
				createFuelPump(x, y, z, rz, interior, dimension, id, getElementData(p, "account:username"), 0, pumptype)
				
				exports.global:sendMessageToAdmins("" .. getElementData(p, "account:username") .. " created a Fuel Pump with ID " .. id.."", false, "fuel")
				
				local newX, newY, newZ = getPositionFromElementOffset(p, 0, 2, 0)
				setElementPosition(p, newX, newY, newZ)
			end
		end
	end
end
addCommandHandler("addpumpxyz", addFuelPumpXYZ)

function getNearbyPumps(p)
	if exports.integration:isPlayerAdmin(p) then
		local px, py, pz = getElementPosition (p)
		local dimension = getElementDimension (p)
		local count = 0
		
		outputChatBox("Nearby Fuel Pumps:", p, 255, 126, 0, false)
		
		for i, v in pairs(getElementsByType("object")) do
			if getElementData(v, "pump:fuelpump") and getElementDimension(v) == dimension then
				local x, y, z = getElementPosition (v)
				local distance = getDistanceBetweenPoints3D (px, py, pz, x, y, z)
				
				if distance < 11 then
					local dbid = getElementData (v, "dbid")
					local creator = getElementData (v, "creator")
					
					outputChatBox(" ID " .. dbid .. " | Creator: " .. creator.."", p, 255, 255, 255, false)
					count = count + 1
				end
			end
		end
		
		if count == 0 then
			outputChatBox("   None.", p, 255, 0, 0, false)
		end
	end
end
addCommandHandler("nearbypumps", getNearbyPumps)

function deleteFuelPump(p, cmd, id)
	if exports.integration:isPlayerAdmin(p) then
		if not tonumber(id) then
			outputChatBox("SYNTAX: /" .. cmd .. " [Fuel Pump ID]", p, 255, 194, 14)
		else
			local query = mysql:query_free("DELETE FROM fuelpumps WHERE id = " .. id)
			
			if query then
				local deleter = getElementData(p, "account:username")
					
				for i,v in pairs(getElementsByType("object" )) do
					if isElement(v) and getElementData(v, "pump:fuelpump") and getElementData (v, "dbid") == tonumber (id) then
						destroyElement (v)
						if fuelPumpGuns[v] and isElement(fuelPumpGuns[v]) then
							destroyElement(fuelPumpGuns[v])
						end
					end
				end
				
				outputChatBox("Deleted Fuel Pump with ID " .. id ..".", p, 255, 0, 0, false)
				exports.global:sendMessageToAdmins("" .. deleter .. " deleted Fuel Pump ID " .. id.."", false, "fuel")
			else
				outputChatBox("No Fuel Pump was found with that ID.", p, 255, 0, 0, false)
			end
		end
	end
end
addCommandHandler("delpump", deleteFuelPump)

function setPumpLinked( p, cmd, id, intID )
	if exports.integration:isPlayerAdmin(p) then
		if not tonumber(id) or not tonumber(intID) then
			outputChatBox("SYNTAX: /" .. cmd .. " [Fuel Pump ID] [Interior ID]", p, 255, 194, 14)
		else
			local findShop = exports.mysql:query('SELECT `id`, `sIncome` FROM `shops` WHERE `shoptype` = 15 AND `dimension` = ' .. tonumber(intID) .. ' LIMIT 1')
					
			local row = exports.mysql:fetch_assoc(findShop)
			if row then
				local update = exports.mysql:query_free("UPDATE `fuelpumps` SET `shop_link` = " .. tonumber(intID) .. " WHERE `id` = " .. id)
				if update then
					local updater = getElementData(p, "account:username")
					outputChatBox("Successfully linked Fuel Pump ID "..id.." to Interior ID "..intID..".", thePlayer, 0, 255, 0)
					exports.global:sendMessageToAdmins("" .. updater .. " linked Fuel Pump ID "..id.." to Interior ID "..intID..".", false, "fuel")
					
					for i,v in pairs(getElementsByType("object")) do
						if isElement(v) and getElementData(v, "pump:fuelpump") and getElementData (v, "dbid") == tonumber (id) then
							setElementData(v, "shop_link", tonumber(intID))
							break
						end
					end
				else
					outputChatBox("No Fuel Pump was found with that ID.", p, 255, 0, 0)
				end
			else
				outputChatBox("This interior requires a Shop NPC with ID 15.", p, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("setpumplink", setPumpLinked)

function toggleFuelStatus(p, cmd, state)
	if exports.integration:isPlayerHeadAdmin(p) then
		if not tonumber(state) then
			outputChatBox("SYNTAX: /" .. cmd .. " [State (0=Off/1=On)]", p, 255, 194, 14)
		else
			local state = tonumber(state)
			
			if state then
				if state == 1 then
					local update = exports.mysql:query_free("UPDATE `settings` SET `value` = 1 WHERE `name` = 'fuel'")
					if update then
						if fuelDummy then
							setElementData(fuelDummy, "status", 1, true)
						end
					end
					
					outputChatBox("You have toggled all fueling stations [ON].", p, 0, 255, 0)
					
					local updater = getElementData(p, "account:username")
					exports.global:sendMessageToAdmins("" .. updater .. " toggled fueling stations [ON].", false, "fuel")
				elseif state == 0 then
					local update = exports.mysql:query_free("UPDATE `settings` SET `value` = 0 WHERE `name` = 'fuel'")
					if update then
						if fuelDummy then
							setElementData(fuelDummy, "status", 0, true)
						end
					end
					
					outputChatBox("You have toggled all fueling stations [OFF].", p, 255, 0, 0)
					
					local updater = getElementData(p, "account:username")
					exports.global:sendMessageToAdmins("" .. updater .. " toggled fueling stations [OFF].", false, "fuel")
				else
					outputChatBox("SYNTAX: /" .. cmd .. " [State (0=Off/1=On)]", p, 255, 194, 14)
					return
				end
			end
		end
	end
end
addCommandHandler("togglefuel", toggleFuelStatus)
addCommandHandler("togfuel", toggleFuelStatus)