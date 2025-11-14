function buildingAnimationOn(thePlayer)
	if thePlayer then
		setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", -1, false, false, false, true, 250, false)
	end
end
addEvent("buildingAnimationOn", true)
addEventHandler("buildingAnimationOn", root, buildingAnimationOn)

function buildingAnimationOff(thePlayer)
	if thePlayer then
		setPedAnimation(thePlayer)
	end
end
addEvent("buildingAnimationOff", true)
addEventHandler("buildingAnimationOff", root, buildingAnimationOff)

function addRoadBlockObject(thePlayer, rbID, x, y, z, rz)
	if rbID and x and y and z and rz then		
		local insert = mysql:query_free("INSERT INTO roadblocks SET rbID='" .. rbID .. "', creation = NOW(), x = " .. x .. ", y = " .. y .. ", z= " .. z .. ", rz = " .. rz .. ", creator=" .. getElementData(thePlayer, "dbid"))
		if insert then
			local id = mysql:insert_id()
			
			setPedAnimation(thePlayer, "CARRY", "putdwn", 600, false, false, true, false, 250, true)
			
			loadOneRoadBlock(id)

			triggerEvent("sendAme", thePlayer, "coloca un(a) "..roadBlocks[rbID].name..".")
		end
	end
end
addEvent("addRoadBlockObject", true)
addEventHandler("addRoadBlockObject", root, addRoadBlockObject)

function removeRoadBlockObject(thePlayer, theRoadBlock)
	if thePlayer and theRoadBlock then
		local dbid = tonumber(getElementData(theRoadBlock, "rbs:dbid"))
		local rbID = tonumber(getElementData(theRoadBlock, "rbs:rbsID"))
		if dbid then
			local query = mysql:query_free("DELETE FROM roadblocks WHERE id = " .. dbid)
			if query then
				triggerEvent("sendAme", thePlayer, "guarda un(a) "..roadBlocks[rbID].name..".")
				setPedAnimation(thePlayer, "CARRY", "putdwn", 1000, false, false, true, false, 250, true)
			
				destroyElement(theRoadBlock)
			end
		end
	end	
end
addEvent("removeRoadBlockObject", true)
addEventHandler("removeRoadBlockObject", root, removeRoadBlockObject)
