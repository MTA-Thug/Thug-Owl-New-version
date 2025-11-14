mysql = exports.mysql
local currencyCharacter = exports["global"]:getCurrencyCharacter()
function buyImportVehicleFunction(thePlayer, vehDealerID, vehLibID, vehData, cash, doncoins, color1, color2, color3, color4, modelID)
	if thePlayer and vehDealerID and vehLibID and vehData and cash and tonumber(cash) and doncoins and tonumber(doncoins) then
		if exports["global"]:takeMoney(thePlayer, cash) then
			local spawnX, spawnY, spawnZ = 506.4580078125, -1300.5927734375, 17.2421875
			local int = getElementInterior(thePlayer)
			local dim = getElementDimension(thePlayer)
			local odometer = 0
			local powners = 0
		
			local letter1 = string.char(math.random(65,90))
			local letter2 = string.char(math.random(65,90))
			local plate = letter1 .. letter2 .. math.random(0, 9) .. " " .. math.random(1000, 9999)
			local locked = 0
			local dbid = getElementData(thePlayer, "dbid")
			local accountID = getElementData(thePlayer, "account:id")
			
			local insertid = mysql:query_insert_free("INSERT INTO vehicles SET fuel='100', model='" .. mysql:escape_string(modelID) .. "', x='" .. mysql:escape_string(spawnX) .. "', y='" .. mysql:escape_string(spawnY) .. "', z='" .. mysql:escape_string(spawnZ) .. "', rotx='0', roty='0', rotz='0', color1='" .. mysql:escape_string(color1) .. "', color2='" .. mysql:escape_string(color2) .. "', color3='" .. mysql:escape_string(color3) .. "', color4='" .. mysql:escape_string(color4) .. "', faction='-1', owner='" .. mysql:escape_string(dbid) .. "', plate='" .. mysql:escape_string(plate) .. "', currx='" .. mysql:escape_string(spawnX) .. "', curry='" .. mysql:escape_string(spawnY) .. "', currz='" .. mysql:escape_string(spawnZ) .. "', currrx='0', currry='0', currrz='308', locked='" .. mysql:escape_string(locked) .. "',variant1=0,variant2=0, vehicle_shop_id='"..mysql:escape_string(vehLibID).."',odometer='".. mysql:escape_string(odometer).."', currinterior='".. mysql:escape_string(int) .."', currdimension='".. mysql:escape_string(dim) .."'")
			
			if not insertid then
				return false
			end
			
			local vehicleName = ""..vehData.vehyear.." "..vehData.vehbrand.." "..vehData.vehmodel..""
			
			dbExec( exports.mysql:getConn('mta_owl'), "INSERT INTO `vehicle_logs` (`vehID`, `action`, `actor`) VALUES (?, ?, ?) ", insertid, "TIENDA VIP "..vehicleName.." ("..currencyCharacter..""..cash.."/"..doncoins.."GC)" , dbid )
			
			mysql:query_free("UPDATE `accounts` SET `credits`=`credits`-".. tostring(doncoins) .." WHERE `id`=".. tostring(accountID)  .."")
			--exports["donators"]:reloadPlayerDonCoins(thePlayer)
			exports["vehicle_manager"]:sendLibraryCacheToClient(false, true)
			
			local limit = mysql:query_fetch_assoc("SELECT stock FROM vehicles_shop WHERE id = '" .. mysql:escape_string(vehLibID) .. "' LIMIT 1")
			if limit.stock and tonumber(limit.stock) > 0 then
				mysql:query_free("UPDATE vehicles_shop SET stock='stock-1' WHERE id = '"..vehLibID.."'")
			end
			
			exports.global:giveItem(thePlayer, 3, insertid)		
			
			triggerEvent('sendAme', thePlayer, "firma el papeleo para el "..vehicleName..".")
			
			local veh = exports["vehicle_load"]:loadOneVehicle(insertid)
			
			if vehsInDealer[vehDealerID] and vehsInDealer[vehDealerID].customTex then
				local ogTex = vehsInDealer[vehDealerID].customTex[1]
				local newTex = vehsInDealer[vehDealerID].customTex[2]
				if veh and ogTex and newTex then
					exports["item-texture"]:addVehicleTexture(veh, ogTex, newTex)
				end
			end
		else
			exports.hud:sendBottomNotification(thePlayer, "Tienda de Importación", "¿Dónde se ha ido el dinero, amigo?")
		end
	end
end
addEvent("buyImportVehicle", true)
addEventHandler("buyImportVehicle", root, buyImportVehicleFunction)
