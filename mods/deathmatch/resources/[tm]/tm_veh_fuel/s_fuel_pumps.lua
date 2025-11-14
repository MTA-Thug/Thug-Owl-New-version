mysql = exports.mysql
db = exports.mysql:getConn("mta_owl")
fuelPumpGuns = {}

fuelDummy = createElement ( "fuel" )
setElementData(fuelDummy, "status", 1, true)
setElementData(fuelDummy, "price", currentFuelPrice, true)

dbExec(db,[[CREATE TABLE IF NOT EXISTS
	fuelpumps (
	id INTEGER PRIMARY KEY auto_increment,
	posX FLOAT,
	posY FLOAT,
	posZ FLOAT,
	rotZ FLOAT,
	interior INTEGER,
	dimension INTEGER,
	creator TEXT,
	shop_link INTEGER
)]])

factionsThatPayForFuel = { [1]=true, [2]=true, [3]=true, [4]=true, [5]=true, [6]=true, [7]=true }
jobsList = { [1]=true, [2]=true, [3]=true, [4]=true, [5]=true, [6]=true, [7]=true, [8]=true }

function createFuelPump(posX, posY, posZ, rotZ, interior, dimension, id, creator, shop_link, pumptype)
	local modelID = 3465
	local customModel = false
	if tonumber(pumptype) == 1 then
		modelID = 1686
	elseif tonumber(pumptype) == 2 then
		modelID = 1244
	end
	
	theNewPump = createObject(modelID, posX, posY, posZ+0)
	exports.pool:allocateElement(theNewPump)
	setElementRotation(theNewPump, 0, 0, rotZ)
	setElementFrozen(theNewPump, true)

	exports.anticheat:changeProtectedElementDataEx(theNewPump, "pump:fuelpump", true, true)
	exports.anticheat:changeProtectedElementDataEx(theNewPump, "dbid", id, true)
	exports.anticheat:changeProtectedElementDataEx(theNewPump, "creator", creator, true)
	exports.anticheat:changeProtectedElementDataEx(theNewPump, "shop_link", shop_link, true)
	exports.anticheat:changeProtectedElementDataEx(theNewPump, "pumptype", pumptype, true)
	setElementInterior(theNewPump, tonumber(interior))
	setElementDimension(theNewPump, tonumber(dimension))
	createBlip(posX, posY, posZ, 55, 2, 255, 255, 255, 255, 0, 300)
	
	fuelPumpGuns[theNewPump] = createObject(fuelPumpGunID, 0, 0, 0)
	setElementData(fuelPumpGuns[theNewPump], "pumpgun", true)
	--[[if customModel then
		setElementData(theNewPump, "objectID", customModel, true)
		
		attachElements(fuelPumpGuns[theNewPump], theNewPump, 0, 0.1, 1.1, 0, 0, 90)
	else]]
		attachElements(fuelPumpGuns[theNewPump], theNewPump, -0.3, -0.36, -0.45, 0, 0, 180)
	--end
	
	return theNewPump
end

function onServerStart()
	local sqlHandler = mysql:query("SELECT * FROM settings WHERE name = 'fuel' LIMIT 1")
	if (sqlHandler) then
		local row = mysql:fetch_assoc(sqlHandler)
		if row then
			if fuelDummy then
				setElementData(fuelDummy, "status", tonumber(row["value"]), true)
			end
		end
	end
	
	local sqlHandler = mysql:query("SELECT * FROM fuelpumps")
	if (sqlHandler) then
		while true do
			local row = mysql:fetch_assoc( sqlHandler )
			if not row then break end
			local thePed = createFuelPump(tonumber(row["posX"]),tonumber(row["posY"]),tonumber(row["posZ"]), tonumber(row["rotZ"]), row["interior"], row["dimension"], tonumber(row["id"]), row["creator"], tonumber(row["shop_link"]), tonumber(row["pumptype"]))
		end
	end
	mysql:free_result(sqlHandler)
	
	removeWorldModel(3465, 6000, 0, 0, 0)
	removeWorldModel(1686, 6000, 0, 0, 0)
	removeWorldModel(1676, 6000, 0, 0, 0)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), onServerStart)

function resetPlayerFuel()
	local players = getElementsByType("player")
	if players then
		for k, v in pairs(players) do
			setElementData(v, "player:fuelpump", false, true)
			setElementData(v, "player:refuelling", false, true)
		end
	end
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), resetPlayerFuel)

function takeFuelPumpFunction(thePlayer, thePump)
	if thePlayer and thePump then
		if getElementData(thePlayer, "player:refuelling") then
			exports.hud:sendBottomNotification(thePlayer, fuelPumpTitleText, usingPumpText)
			return
		end
		
		if not isElementAttached(fuelPumpGuns[thePump]) then
			exports.hud:sendBottomNotification(thePlayer, fuelPumpTitleText, pumpInUseText)
			return
		end
		
		local x,y,z = getElementPosition(thePlayer)
		local vx,vy,vz 	= getElementPosition(thePump)
		
		setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))
		
		local objID = getElementModel(thePump)
		local charger = false
		if objID and objID == 1244 then
			charger = true
		end
		
		triggerEvent('sendAme', thePlayer, charger and tostring(grabPumpAme):gsub("fuel pump", "electric charger") or grabPumpAme)
		
		exports["global"]:applyAnimation(thePlayer, "CAR_CHAT", "car_talkm_loop", 1000, true, false, false, true, 250, true)
		
		setElementData(thePlayer, "player:fuelpump", thePump, true)
		setElementData(thePlayer, "player:refuelling", true, true)
		
		setTimer(function()
			--fuelPumpGuns[thePump] = createObject(fuelPumpGunID, 0, 0, 0)
			detachElements(fuelPumpGuns[thePump], thePump)
			exports.pAttach:attach(fuelPumpGuns[thePump], thePlayer, "weapon", 0.1, 0.03, -0.1, 0, 90, 180)
		end, 500, 1)
		
		-- set player as using fuel pump, to the fuel pump
		-- add events for disconnect, switch char etc
	end
end
addEvent("takeFuelPump", true)
addEventHandler("takeFuelPump", root, takeFuelPumpFunction)

function putBackFuelPump(thePlayer, thePump)
	if thePlayer and thePump then
		setElementData(thePlayer, "player:fuelpump", false, true)
		setElementData(thePlayer, "player:refuelling", false, true)
		setElementData(thePlayer, "forcedanimation", true, true)
		
		local objID = getElementModel(thePump)
		local charger = false
		if objID and objID == 1244 then
			charger = true
		end
		
		triggerEvent('sendAme', thePlayer, charger and tostring(placePumpAme):gsub("fuel pump", "electric charger") or placePumpAme)
		
		local x,y,z 	= getElementPosition(thePlayer)
		local vx,vy,vz 	= getElementPosition(thePump)
		
		setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))
		
		exports["global"]:applyAnimation(thePlayer, "CAR_CHAT", "car_talkm_loop", 1000, true, false, false, true, 250, true)
		
		setTimer(function(thePump)
			if fuelPumpGuns[thePump] then
				exports.pAttach:detach(fuelPumpGuns[thePump])
				
				attachElements(fuelPumpGuns[thePump], thePump, -0.3, -0.36, -0.45, 0, 0, 180)
				
				return
			end
		end, 500, 1, thePump)
		
		-- set player as not using fuel pump, to the fuel pump
		-- add events for disconnect, switch char etc
	end
end
addEvent("putBackFuelPump", true)
addEventHandler("putBackFuelPump", root, putBackFuelPump)

function playerFuellingQuit()
	if fuelPumpGuns[source] then
		setElementData(source, "player:fuelpump", false, true)
		setElementData(source, "player:refuelling", false, true)
		destroyElement(fuelPumpGuns[source])
		fuelPumpGuns[source] = nil
		return
	end
end
addEventHandler("onPlayerQuit", root, playerFuellingQuit)
addEventHandler("onPlayerWasted", root, playerFuellingQuit)

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

function setPumpingAnimation(thePlayer, theVehicle)
	if thePlayer and theVehicle then		
		local x,y,z 	= getElementPosition(thePlayer)
		local vx,vy,vz 	= getElementPosition(theVehicle)
		
		setElementRotation(thePlayer, 0, 0, findRotation(x,y,vx,vy))
		
		exports["global"]:applyAnimation(thePlayer, "CAMERA", "camstnd_idleloop", -1, true, false, false, true, 500, true)
		
		setElementData(theVehicle, "beingrefuelled", true, true)
		setElementData(thePlayer, "forcedanimation", true, true)
		
		if getElementType(theVehicle) == "object" then
			triggerEvent('sendAme', thePlayer, fillFuelCanAme)
		else
			triggerEvent('sendAme', thePlayer, fillVehicleAme)
		end
	end
end
addEvent("setPumpingAnimation", true)
addEventHandler("setPumpingAnimation", root, setPumpingAnimation)

function stopPumpingAnimation(thePlayer, theVehicle)
	if thePlayer then
		exports["global"]:removeAnimation(thePlayer)
		
		if theVehicle and isElement(theVehicle) then
			if getElementType(theVehicle) == "object" then
				triggerEvent('sendAme', thePlayer, stopFillFuelCanAme)
			else
				triggerEvent('sendAme', thePlayer, stopFillVehicleAme)
			end
		end
		
		setElementData(thePlayer, "refuellinganim", false, true)
		setElementData(thePlayer, "forcedanimation", false, true)
	end
	
	if theVehicle and isElement(theVehicle) then
		setElementData(theVehicle, "beingrefuelled", false, true)
	end
end
addEvent("stopPumpingAnimation", true)
addEventHandler("stopPumpingAnimation", root, stopPumpingAnimation)

function addFuelToVehicle(thePlayer, theVehicle, fuelPrice, fuelType, paymentType, cardOwnerCharID)
	if thePlayer and theVehicle and tonumber(fuelPrice) and paymentType then
		if getElementData(theVehicle, "being:refuelled") then
			return
		end

		local factionPlayer = getElementData(thePlayer, "faction")
		local factionVehicle = getElementData(theVehicle, "faction")
		
		local JobPlayer = getElementData(thePlayer, "job")
		local JobVehicle = getElementData(theVehicle, "job")
		
		local paid = false
		if (factionPlayer == factionVehicle and factionsThatPayForFuel[factionPlayer]) then
			paid = true
		elseif (JobPlayer == JobVehicle and jobsList[JobPlayer]) then
		paid = true
		elseif exports.donators:hasPlayerPerk(thePlayer, 7) then
            paid = true
		elseif paymentType == "cash" and exports["global"]:takeMoney(thePlayer, fuelPrice) then
			paid = true
		elseif paymentType == "card" and exports["bank"]:updateBankMoney(thePlayer, cardOwnerCharID, fuelPrice, "minus") then
			paid = true
		end
		
		if paid then
			if getElementType(theVehicle) == "vehicle" then
				local currFuel = tonumber(getElementData(theVehicle, "fuel"))
				
				setElementData(theVehicle, "fuel", currFuel + 1)
			else
				local metadata = getElementData(theVehicle, "metadata")
				local currFuel = metadata.fuelamount or 0
				
				metadata.fuelamount = tonumber(currFuel) + 1
				metadata.fueltype = fuelType
				
				setElementData(theVehicle, "metadata", metadata, true)
			end
			
			--GIVE SOME TO THE OWNER IF IT HAS ONE?
			local fuelPump = getElementData(thePlayer, "player:fuelpump")
			if fuelPump then
				local shopLink = getElementData(fuelPump, 'shop_link')
				if shopLink and tonumber(shopLink) and tonumber(shopLink) > 0 then
					local money = math.floor(tonumber(fuelPrice) * 0.4) -- give 20% to shop owner
					--local findShop = exports.mysql:query('SELECT `id`, `sIncome` FROM `shops` WHERE `shoptype` = 15 AND `dimension` = ' .. getElementData(fuelPump, 'shop_link') .. ' LIMIT 1')
					local findShop = exports.mysql:query('SELECT `id`, `sIncome` FROM `shops` WHERE `dimension` = ' .. getElementData(fuelPump, 'shop_link') .. ' LIMIT 1')
					
					local row = exports.mysql:fetch_assoc(findShop)
					if row then
						for index, shopPed in pairs(getElementsByType('ped')) do
							if tonumber(getElementData( shopPed, "dbid")) == tonumber(row.id) and getElementData(shopPed, "ped:type") == 'shop' then
								exports.anticheat:changeProtectedElementDataEx(shopPed, "sIncome", tonumber(row.sIncome) + money )
							end
						end
						exports.mysql:query_free("UPDATE `shops` SET `sIncome` = `sIncome` + " .. money .. " WHERE `id` = " .. row.id)
					end
					mysql:free_result(findShop)
				end
			end
		else
			exports.hud:sendBottomNotification(thePlayer, fuelPumpTitleText, noMoneyText)
			
			triggerClientEvent(thePlayer, "fuel:stopPumping", thePlayer)
		end
	end
end
addEvent("addFuelToVehicle", true)
addEventHandler("addFuelToVehicle", root, addFuelToVehicle)

function SmallestID ( )
    local result = mysql:query_fetch_assoc("SELECT MIN(e1.id+1) AS nextID FROM fuelpumps AS e1 LEFT JOIN fuelpumps AS e2 ON e1.id +1 = e2.id WHERE e2.id IS NULL")
    if result then
        local id = tonumber(result["nextID"]) or 1
        return id
    end
    return false
end

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end