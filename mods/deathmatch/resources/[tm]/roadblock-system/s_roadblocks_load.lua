mysql = exports.mysql

local toLoad = { }
local threads = { }
local null = mysql_null()

function loadOneRoadBlock(id, hasCoroutine)
	if (hasCoroutine==nil) then
		hasCoroutine = false
	end
	
	local row = false

	row = mysql:query_fetch_assoc("SELECT * FROM roadblocks WHERE id = " .. mysql:escape_string(id) .. " LIMIT 1" )
	
	if row then
		if (hasCoroutine) then
			coroutine.yield()
		end
		
		for k, v in pairs( row ) do
			if v == null then
				row[k] = nil
			else
				row[k] = tonumber(row[k]) or row[k]
			end
		end
		
		local id = tonumber(row.id)
		local rbID = tonumber(row.rbID)
		local x = tonumber(row.x)
		local y = tonumber(row.y)
		local z = tonumber(row.z)
		local rz = tonumber(row.rz)
		local creator = tonumber(row.creator)
		local creation = tonumber(row.creation)
		
		local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(roadBlocks[rbID].id))
		if mod then
			objectID = mod.base_id
		else
			objectID = roadBlocks[rbID].id
		end
		
		local obj = createObject(objectID, x, y, z, 0, 0, rz)
		if isElement(obj) then
			if mod then
				setElementData(obj, "objectID", roadBlocks[rbID].id)
			end
			
			setElementData(obj, "rbs:object", true)
			
			setElementData(obj, "rbs:dbid", id, true)
			setElementData(obj, "rbs:rbsID", rbID, true)
			setElementPosition(obj, x, y, z)
		end
	end
end

function loadAllRoadBlocks(res)
	local result = mysql:query("SELECT id FROM `roadblocks` ORDER BY `id` ASC")
	if result then
		while true do
			local row = mysql:fetch_assoc(result)
			if not row then break end
			
			toLoad[tonumber(row["id"])] = true
		end
		mysql:free_result(result)
		
		for id in pairs( toLoad ) do
			
			local co = coroutine.create(loadOneRoadBlock)
			coroutine.resume(co, id, true)
			table.insert(threads, co)
		end
		setTimer(resume, 1000, 1)
	else
		outputDebugString( "loadAllRoadBlocks falló" )
	end
end
addEventHandler("onResourceStart", getResourceRootElement(), loadAllRoadBlocks)

function resume()
	for key, value in ipairs(threads) do
		coroutine.resume(value)
	end
end