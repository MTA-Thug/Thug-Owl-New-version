--newModelsRunning = getResourceFromName("newmodels") and getResourceState (getResourceFromName("newmodels")) == "running"
currentFurniture = false

function loadInteriorFurniture(interiorID)
	local intElement = getElementByID("int"..interiorID)
	
	if intElement then
		-- got the interior element, now get the furniture, convert it, load it
		
		local interiorFurniture = getElementData(intElement, "interior:furniture")
		local theExit = getElementData(intElement, "exit")
		if interiorFurniture then
			-- got furniture in a table
			local convertedFurniture = convertFurnitureTable(interiorFurniture)
			
			currentFurniture = {}
			
			ods("[CLIENT] Loaded furniture")
			
			for k, v in pairs(convertedFurniture) do
				local info = furnitureObjectsTable[v.objectID]
				local itsANewModel = false
				local baseID = false
				
				if info then
					if info.SAMPModel or info.newModel then
						itsANewModel = true
						
						local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(v.objectID))
						if mod then
							baseID = mod.base_id
						end
					end
				
					local obj = createObject(itsANewModel and baseID or v.objectID, v.x, v.y, v.z, v.rotx, v.roty, v.rotz)
					if itsANewModel and baseID then
						setElementData(obj, "objectID", v.objectID)
					end
					
					setElementInterior(obj, theExit.int)
					setElementDimension(obj, theExit.dim)
					
					setElementFrozen(obj, true)
					setObjectBreakable(obj, false)
					
					currentFurniture[k] = obj
					
					setElementData(obj, "interior:furniture", true)
					setElementData(obj, "interior:furniture:id", v.objectID)
					setElementData(obj, "interior:furniture:name", info.name)
					setElementData(obj, "interior:furniture:slot", v.slot)
				end
			end
			
			--iprint(convertedFurniture)
		else
			ods("[CLIENT] No furniture to load")
		end
	else
		ods("[CLIENT] Couldn't find Interior Element")
	end
end

function unloadInteriorFurniture()
	-- wipe current loaded furniture

	ods("[CLIENT] Unloaded furniture")
	
	if currentFurniture and type(currentFurniture) == "table" then
		for k, v in pairs(currentFurniture) do
			if isElement(v) then
				destroyElement(v)
			end
		end
	end
	
	currentFurniture = false
end

addEventHandler("onClientResourceStart", resourceRoot, function()
	local logged = getElementData(localPlayer, "loggedin")
	if not logged or (logged==0) then
		return
	end
	
	-- add reset editing here
	
	local dimension = getElementDimension(localPlayer)
	if dimension ~= 0 then
		loadInteriorFurniture(dimension)
	end
end)

addEventHandler("onClientElementDimensionChange", root, function (oldDimension, newDimension)
	if source == localPlayer then
		if oldDimension ~= 0 then
			unloadInteriorFurniture()
		end
		
		local logged = getElementData(localPlayer, "loggedin")
		local dbid = getElementData(localPlayer, "dbid")
		if not dbid or (not logged or logged == 0) then
			return
		end
		
		if newDimension ~= 0 then
			loadInteriorFurniture(newDimension)
		end
	end
end)

function furnitureChangeEvent(theKey, oldValue, newValue)
    if (getElementType(source) == "interior") and (theKey == "interior:furniture") then
		local dimension = getElementDimension(localPlayer)
		
		if getElementData(source, "dbid") == dimension then
			unloadInteriorFurniture()
			
			if dimension ~= 0 then
				loadInteriorFurniture(dimension)
				
				-- this should reload furniture list if it's open
				if furnitureListShow then
					destroyElement(furnitureUI.window["main"])
					
					furnitureListShow = false
					showCursor(false)
					
					openFurnitureList(true)
				end
			end
		end
    end
end
addEventHandler("onClientElementDataChange", root, furnitureChangeEvent)