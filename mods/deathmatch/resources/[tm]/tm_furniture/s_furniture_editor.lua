function toggleFurnitureEditorFunction(thePlayer)
	local currentlyEditing = getElementData(thePlayer, "interior:furniture:editing")
	
	local interiorID = getElementDimension(thePlayer)
	local interiorElement = getElementByID("int"..interiorID)
	if interiorElement and not currentlyEditing then
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		if theVehicle then
			exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", "Debes salir de tu vehículo para editar el interior ID# "..interiorID.." En Editor de muebles.")
			return
		end
		
		local checkForEditingPlayers = false
		for k, v in pairs(getElementsByType("player")) do
			local isEditing = getElementData(v, "interior:furniture:editing:id")
			if isEditing and isEditing == interiorID then
				exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", ""..getPlayerName(v):gsub("_", " ").." Actualmente está editando Interior ID# "..interiorID.." En Editor de muebles.")
				return
			end
		end
		
		local theExit = getElementData(interiorElement, "exit")
		
		setElementPosition(thePlayer, theExit.x, theExit.y, theExit.z)
		
		setElementData(thePlayer, "interior:furniture:editing", interiorElement, true)
		setElementData(thePlayer, "interior:furniture:editing:id", interiorID, true)
		
		exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", "Has abierto el interior ID# "..interiorID.." En Editor de muebles.")
	else
		local interiorElement = getElementData(thePlayer, "interior:furniture:editing")
		
		setElementData(thePlayer, "interior:furniture:editing", false, true)
		setElementData(thePlayer, "interior:furniture:editing:id", false, true)
		
		local dimension = getElementDimension(thePlayer)
		setElementDimension(thePlayer, 0)
		setElementDimension(thePlayer, dimension)
		
		if interiorElement then
			local theExit = getElementData(interiorElement, "salir")
			if theExit then
				setElementPosition(thePlayer, theExit.x, theExit.y, theExit.z)
			end
		end
		
		exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", "Saliste del interior ID# "..interiorID.." En el Editor de muebles, cualquier cambio se guarda automáticamente.")
	end
end
addEvent("toggleFurnitureEditor", true)
addEventHandler("toggleFurnitureEditor", root, toggleFurnitureEditorFunction)

function saveCurrentFurnitureFunction(thePlayer, furniture)
	local currentlyEditing = getElementData(thePlayer, "interior:furniture:editing")
	
	local interiorID = getElementDimension(thePlayer)
	local interiorElement = getElementByID("int"..interiorID)
	if interiorElement and currentlyEditing then
		local result = mysql:query_free("UPDATE interiors SET customFurniture= '"..toJSON(furniture).."' WHERE id='"..interiorID.."'")
		if result then		
			setElementData(interiorElement, "interior:furniture", furniture, true)
			
			--exports.hud:sendBottomNotification(thePlayer, "TM Furniture Editor", "You saved the Interior ID# "..interiorID.." in Furniture Editor.")
		end
	end
end
addEvent("saveCurrentFurniture", true)
addEventHandler("saveCurrentFurniture", root, saveCurrentFurnitureFunction)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function buyFurnitureObjectFunction(thePlayer, furnitureID, newPos)
	if thePlayer and furnitureID and furnitureObjectsTable[tonumber(furnitureID)] then
		local furnitureInfo = furnitureObjectsTable[tonumber(furnitureID)]
		local interiorID = getElementDimension(thePlayer)
		local interiorElement = getElementByID("int"..interiorID)
		
		if interiorElement then
			if not exports["global"]:takeMoney(thePlayer, furnitureInfo.price) then
				exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", "No puedes permitirte un "..furnitureInfo.name.." Para "..currencyCharacter..""..exports["global"]:formatMoney(furnitureInfo.price)..".")
				
				return
			end
			
			local currentFurniture = getElementData(interiorElement, "interior:furniture")
			
			if not currentFurniture then 
				currentFurniture = {}
			end
			
			local newSlot = #currentFurniture+1
			--local _, _, _, myX, myY, myZ = getCameraMatrix(thePlayer)
			
			currentFurniture[newSlot] = {
				objectID = furnitureID,
				rotx = 0,
				roty = 0,
				rotz = 0,
				slot = newSlot,
				x = newPos[1], 
				y = newPos[2], 
				z = newPos[3]
			}
			
			setElementData(interiorElement, "interior:furniture", currentFurniture, true)
			
			local result = mysql:query_free("UPDATE interiors SET customFurniture= '"..toJSON(currentFurniture).."' WHERE id='"..interiorID.."'")
			
			exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", "Has comprado un "..furnitureInfo.name.." Para el interior ID# "..interiorID.." Para "..currencyCharacter..""..exports["global"]:formatMoney(furnitureInfo.price)..".")
			
			triggerClientEvent(thePlayer, "playHammerSoundEvent", thePlayer)
		end
	end
end
addEvent("buyFurnitureObject", true)
addEventHandler("buyFurnitureObject", root, buyFurnitureObjectFunction)

function sellFurnitureObjectFunction(thePlayer, oldFurnitureID, oldFurnitureSlot)
	if thePlayer and oldFurnitureSlot and oldFurnitureID then
		local furnitureInfo = furnitureObjectsTable[tonumber(oldFurnitureID)]
		local interiorID = getElementDimension(thePlayer)
		local interiorElement = getElementByID("int"..interiorID)
		
		if interiorElement then
			local interiorFurniture = getElementData(interiorElement, "interior:furniture")
			local salePrice = math.floor(furnitureInfo.price*furnitureSellRatio)
					
			if not exports["global"]:giveMoney(thePlayer, salePrice) then
				return
			end
			
			if interiorFurniture and interiorFurniture[oldFurnitureSlot] then interiorFurniture[oldFurnitureSlot] = nil end
			
			local newTable = convertFurnitureTable(interiorFurniture)
			
			setElementData(interiorElement, "interior:furniture", newTable, true)
			
			local result = mysql:query_free("UPDATE interiors SET customFurniture= '"..toJSON(newTable).."' WHERE id='"..interiorID.."'")
			
			exports.hud:sendBottomNotification(thePlayer, "Editor de muebles H:RP", "Has vendido un "..furnitureInfo.name.." Desde el interior ID# "..interiorID.." Para "..currencyCharacter..""..exports["global"]:formatMoney(salePrice)..".")
			
			triggerClientEvent(thePlayer, "playSawSoundEvent", thePlayer)
		end
	end
end
addEvent("sellFurnitureObject", true)
addEventHandler("sellFurnitureObject", root, sellFurnitureObjectFunction)