local mysql = exports["mysql"]

local lcdSigns = {}

function loadLCDSigns()
	local sqlHandler = mysql:query("SELECT id FROM lcdsigns")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc( sqlHandler )
			if not row then break end
			local lcdSign = loadOneLCDSign(row.id)
		end
	end
	mysql:free_result(sqlHandler)
end
addEventHandler("onResourceStart", resourceRoot, loadLCDSigns)

function loadOneLCDSign(signID)
	local result = mysql:query("SELECT * FROM lcdsigns WHERE id='"..mysql:escape_string(signID).."'")

	if mysql:num_rows(result)>0 then
		local signData = mysql:fetch_assoc(result)
		if signData then
			local signPos = fromJSON(signData.position)
			local sign = createObject(1338, signPos[1], signPos[2], signPos[3], signPos[4], signPos[5], signPos[6])
			
			if sign then
				local signID = tonumber(signData.id)
				if lcdSigns[signID] then
					local sign = lcdSigns[signID]
					destroyElement(sign)
					lcdSigns[signID] = nil
				end
				
				local signColour = fromJSON(signData.colour)
				setElementInterior(sign, signPos[7])
				setElementDimension(sign, signPos[8])
				
				setElementData(sign, "objectID", 50005)
				setElementData(sign, "dbid", signID, true)
				setElementData(sign, "lcd", true, true)
				setElementData(sign, "lcd:message", signData.text, true)
				setElementData(sign, "lcd:color", {signColour[1], signColour[2], signColour[3]}, true)
				setElementData(sign, "lcd:creator", signData.creator, true)
				
				lcdSigns[signID] = sign
			end
		end
	end
	
	mysql:free_result(result)
end

function setSignTextServer(thePlayer, signID, message)
	if thePlayer and signID and message then		
		destroySign(signID)
		
		local query = mysql:query_free("UPDATE lcdsigns SET text = '"..mysql:escape_string(message).."' WHERE id = "..mysql:escape_string(signID))
		if query then
			local deleter = getElementData(thePlayer, "account:username")
			
			outputChatBox("Edited LCD Sign ID " .. signID .."'s message to '"..message.."'.", thePlayer, 255, 0, 0, false)
			exports.global:sendMessageToAdmins("[LCD] " .. deleter .. " edited LCD Sign ID " .. signID.."'s message to '"..message.."'.")
		end
		
		loadOneLCDSign(signID)
	end
end
addEvent("setSignTextServerEvent", true)
addEventHandler("setSignTextServerEvent", root, setSignTextServer)

function setSignColourServer(thePlayer, signID, r, g, b)	
	if thePlayer and signID and r and g and b then
		local newColour = {r, g, b}
		local newColourJSON = toJSON(newColour)
		
		destroySign(signID)
		
		local query = mysql:query_free("UPDATE lcdsigns SET colour = '"..mysql:escape_string(newColourJSON).."' WHERE id = "..mysql:escape_string(signID))
		if query then
			local deleter = getElementData(thePlayer, "account:username")
			
			outputChatBox("Edited LCD Sign ID " .. signID .."'s colour.", thePlayer, 255, 0, 0, false)
			exports.global:sendMessageToAdmins("[LCD] " .. deleter .. " edited LCD Sign ID " .. signID.."'s colour.")
		end
		
		loadOneLCDSign(signID)
	end
end
addEvent("setSignColourServerEvent", true)
addEventHandler("setSignColourServerEvent", root, setSignColourServer)

function saveLCDSignPosition(thePlayer, signID, posTable)	
	if thePlayer and signID and posTable then
		local posTableJSON = toJSON(posTable)
		
		destroySign(signID)
		
		local query = mysql:query_free("UPDATE lcdsigns SET position = '"..mysql:escape_string(posTableJSON).."' WHERE id = "..mysql:escape_string(signID))
		if query then
			local deleter = getElementData(thePlayer, "account:username")
			
			outputChatBox("Edited LCD Sign ID " .. signID .."'s position.", thePlayer, 255, 0, 0, false)
			exports.global:sendMessageToAdmins("[LCD] " .. deleter .. " edited LCD Sign ID " .. signID.."'s position.")
		end
		
		loadOneLCDSign(signID)
	end
end
addEvent("saveLCDSignPositionEvent", true)
addEventHandler("saveLCDSignPositionEvent", root, saveLCDSignPosition)

function destroySign(signID)
	if signID and tonumber(signID) then
		local sign = lcdSigns[signID]
		destroyElement(sign)
		lcdSigns[signID] = nil
		
		return true
	end
	
	return false
end

function nearbyLCDSigns(thePlayer, cmd)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		local nearbySigns = {}
		local signCount = 0
		
		local px, py, pz = getElementPosition(thePlayer)
		local pdimension = getElementDimension(thePlayer)
		
		for k, v in pairs(lcdSigns) do
			local sx, sy, sz = getElementPosition(v)
			local sdimension = getElementDimension(v)
			
			if getDistanceBetweenPoints3D(px, py, pz, sx, sy, sz) < 25 and pdimension == sdimension then
				signCount = signCount + 1
				
				nearbySigns[signCount] = v
			end
		end
		
		outputChatBox("Nearby LCD Signs (25 metres)", thePlayer, 255, 255, 255)
		for k, v in ipairs(nearbySigns) do
			local dbid = getElementData(v, "dbid")
			local message = getElementData(v, "lcd:message")
			local creator = getElementData(v, "lcd:creator")
			
			outputChatBox("ID "..dbid.." - Text: "..message.." - Creator: "..creator, thePlayer, 200, 200, 200)
		end
	end
end
addCommandHandler("nearbylcd", nearbyLCDSigns)

function delLCDSign(thePlayer, cmd, signID)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then	
		if signID and tonumber(signID) then
			local signID = tonumber(signID)
			if lcdSigns[signID] then
				destroySign(signID)
				
				local query = mysql:query_free("DELETE FROM lcdsigns WHERE id = "..signID)
					
				if query then
					local deleter = getElementData(thePlayer, "account:username")
					
					outputChatBox("Deleted LCD Sign with ID "..signID..".", thePlayer, 255, 0, 0, false)
					exports.global:sendMessageToAdmins("[LCD] "..deleter.." deleted LCD Sign ID "..signID.."")
				end
			else
				outputChatBox("No LCD Sign was found with that DBID.", thePlayer, 255, 0, 0, false)
			end
		else
			outputChatBox("SYNTAX: /"..cmd.." [LCD ID]", thePlayer, 255, 194, 14)
			return
		end
	end
end
addCommandHandler("dellcd", delLCDSign)

function addLCDSign(thePlayer, cmd)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then		
		local x, y, z = getElementPosition(thePlayer)
		local rx, ry, rz = getElementRotation(thePlayer)
		local rz = rz + 90
		local z = z + 0.75
		local interior = getElementInterior(thePlayer)
		local dimension = getElementDimension(thePlayer)
		
		local posTable = {x, y, z, rx, ry, rz, interior, dimension}
		local posTableJSON = toJSON(posTable)
		
		local signID = mysql:query_insert_free("INSERT INTO lcdsigns SET text='New Sign, Edit Me!', colour ='[ [ 255, 255, 255 ] ]', position='"..mysql:escape_string(posTableJSON).."', creator='"..getElementData(thePlayer, "account:username").."'")
		if signID then
			loadOneLCDSign(signID)
			
			local deleter = getElementData(thePlayer, "account:username")
				
			outputChatBox("Created LCD Sign with ID " .. signID ..".", thePlayer, 255, 0, 0, false)
			exports.global:sendMessageToAdmins("[LCD] " .. deleter .. " created LCD Sign ID " .. signID.."")
		else
			outputChatBox("Failed to create an LCD Sign!", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("addlcd", addLCDSign)