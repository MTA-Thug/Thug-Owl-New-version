local radius = 3

function ramp_add(p, cmd)
    if exports.integration:isPlayerTrialAdmin(p) then
		local x, y, z = getElementPosition(p)
		local _, _, rz = getElementRotation(p)
		local interior = getElementInterior(p)
		local dimension = getElementDimension(p)
		local tx = x + - (radius) * math.sin(math.rad(rz))
		local ty = y + radius * math.cos(math.rad(rz))
    
		local id = SmallestID()
		local position = toJSON ({tx, ty, z - 1})
		local creator = string.gsub(getPlayerName ( p ), "_", " ")
		local query = mysql:query_free("INSERT INTO ramps SET id=" .. id .. ",position='" .. position .. "',interior='" .. interior .. "',dimension='" .. dimension .. "',rotation=" .. math.ceil ( rz ) .. ",creator='" .. creator .. "', state=0")
		
		if query then
			ramp_load(id)
			outputChatBox("Created Ramp with ID " .. id ..".", p, 255, 194, 14, false)
			
			if useVGItem then
				exports.global:giveItem(p, VGItemID, id)
			end
			
			if showAdminMessages then
				exports.global:sendMessageToAdmins("" .. creator .. " created a ramp with ID " .. id)
			end
		else
			outputChatBox("Failed to create Ramp.", p, 255, 0, 0, false)
		end
	end
end
addCommandHandler("addramp", ramp_add)

function ramp_delete(p, cmd, id)
	if exports.integration:isPlayerTrialAdmin(p) then
		if rampObjects[tonumber(id)] then
			local query = mysql:query_free("DELETE FROM ramps WHERE id = " .. id)
			local deleter = getElementData(p, "account:username")
				
			if useVGItem then
				exports['item-system']:deleteAll(VGItemID, tonumber(id))
			end
			
			if rampObjects[tonumber(id)]["ramp"] and isElement(rampObjects[tonumber(id)]["ramp"]) then destroyElement(rampObjects[tonumber(id)]["ramp"]) end
			if rampObjects[tonumber(id)]["frame"] and isElement(rampObjects[tonumber(id)]["frame"]) then destroyElement(rampObjects[tonumber(id)]["frame"]) end
			if rampObjects[tonumber(id)]["col"] and isElement(rampObjects[tonumber(id)]["col"]) then destroyElement(rampObjects[tonumber(id)]["col"]) end

			outputChatBox("Deleted Ramp with ID " .. id ..".", p, 255, 0, 0, false)
			
			if showAdminMessages then
				exports.global:sendMessageToAdmins("" .. deleter .. " deleted a ramp with ID " .. id)
			end
		else
			outputChatBox("Invalid Ramp ID specified.", p, 255, 0, 0, false)
		end
	end
end
addCommandHandler("delramp", ramp_delete)