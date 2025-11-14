local fuelDummy

function replaceModels()		
	jetwashGunTXD = engineLoadTXD("files/pumpgun.txd")
	engineImportTXD(jetwashGunTXD, fuelPumpGunID)

	jetwashGunDFF = engineLoadDFF("files/pumpgun.dff", fuelPumpGunID)
	engineReplaceModel(jetwashGunDFF, fuelPumpGunID)
	
	jetwashGunTXD = engineLoadTXD("files/pump.txd")
	engineImportTXD(jetwashGunTXD, 3465)
	
	jetwashGunDFF = engineLoadDFF("files/pump.dff", 3465)
	engineReplaceModel(jetwashGunDFF, 3465)
	
	jetwashGunTXD = engineLoadTXD("files/pumpdiesel.txd")
	engineImportTXD(jetwashGunTXD, 1686)
	
	jetwashGunDFF = engineLoadDFF("files/pumpdiesel.dff", 1686)
	engineReplaceModel(jetwashGunDFF, 1686)
	
	jetwashGunCOL = engineLoadCOL("files/pumpdiesel.col", 1686)
	engineReplaceCOL(jetwashGunCOL, 1686)
	
	jetwashGunTXD = engineLoadTXD("files/pumpelectric.txd")
	engineImportTXD(jetwashGunTXD, 1244)
	
	jetwashGunDFF = engineLoadDFF("files/pumpelectric.dff", 1244)
	engineReplaceModel(jetwashGunDFF, 1244)
	
	jetwashGunCOL = engineLoadCOL("files/pumpelectric.col", 1244)
	engineReplaceCOL(jetwashGunCOL, 1244)
	
	jetwashGunCOL = engineLoadCOL("files/pumpgun.col", fuelPumpGunID)
	engineReplaceCOL(jetwashGunCOL, fuelPumpGunID)
	
	if not fuelDummy then
		local elementTable = getElementsByType ( "fuel" )
		if #elementTable > 0 then
			fuelDummy = elementTable[1]
		else
			return
		end
	end
end
addEventHandler("onClientResourceStart", resourceRoot, replaceModels)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function clickPump(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
    if button == 'right' and state == 'down' and clickedElement then
        if getElementData(clickedElement, "pump:fuelpump") then
			if getElementData(clickedElement, "pump:fuelpump") == true then
				local objID = getElementModel(clickedElement)
				local charger = false
				local newfuelPumpTitleText = false
				if objID and objID == 1244 then
					charger = true
					newfuelPumpTitleText = "Cargador Electrico"
				end
					
				if getPedOccupiedVehicle(localPlayer) then
					exports.hud:sendBottomNotification(localPlayer, newfuelPumpTitleText or fuelPumpTitleText, outOfVehicleText)
					return
				end
				
				local pumpType = getElementData(clickedElement, "type")
				local px, py, pz = getElementPosition(localPlayer)
				local tx, ty, tz = getElementPosition(clickedElement)
				local distance = getDistanceBetweenPoints3D(px, py, pz, tx, ty, tz)
				if distance <= 2 then
					if not fuelDummy then
						local elementTable = getElementsByType ( "fuel" )
						if #elementTable > 0 then
							fuelDummy = elementTable[1]
						else
							return
						end
					end
					
					if not charger and getElementData(fuelDummy, "status") == 0 then
						outputChatBox("¡Las bombas de combustible están actualmente apagadas!", 255, 0, 0)
						return
					end
					
					local rightclick = exports.rightclick
					
					currentFuelPrice = getElementData(fuelDummy, "price") or 3	
					
					local row = {}
					local rcMenu = rightclick:create(newfuelPumpTitleText or fuelPumpTitleText)
					if charger then
						row.plate = rightclick:addRow("Precio: "..currencyCharacter..""..currentFuelPrice.."/kw", true)
					else
						row.plate = rightclick:addRow("Precio: "..currencyCharacter..""..currentFuelPrice.."/litro", true)
					end

					if not getElementData(localPlayer, "player:fuelpump") then
						row.takepumpcash = rightclick:addRow(charger and tostring(takePumpCashText):gsub("Bomba Combustible", "Cargador Electrico") or takePumpCashText, false, false, "fuel")
						addEventHandler("onClientGUIClick", row.takepumpcash, function()					
							triggerServerEvent("takeFuelPump", localPlayer, localPlayer, clickedElement)
							
							if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
							pumpSound = playSound("files/takepump.mp3", false)
						end, false)
						row.takepumpcard = rightclick:addRow(charger and tostring(takePumpCardText):gsub("Bomba Combustible", "Cargador Electrico") or takePumpCardText, false, false, "fuel")
						addEventHandler("onClientGUIClick", row.takepumpcard, function()
							local x, y, z = getElementPosition(localPlayer)
							local zoneName = getZoneName(x, y, z)
							triggerEvent("fuel:requestATMInterfacePIN", clickedElement, localPlayer, zoneName, clickedElement)
						end, false)
					elseif getElementData(localPlayer, "player:fuelpump") == clickedElement then
						row.placepumpback = rightclick:addRow(charger and tostring(placeBackText):gsub("Pump", "Charger") or placeBackText, false, false, "fuel")
						addEventHandler("onClientGUIClick", row.placepumpback, function()
							triggerServerEvent("putBackFuelPump", localPlayer, localPlayer, clickedElement) 
														
							usingCard = false
							
							stopPumping()
							
							if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
							pumpSound = playSound("files/takepump.mp3", false)
						end, false)
					else
						row.cancel = rightclick:addRow(cancelText, false, false, "fuel")
						addEventHandler("onClientGUIClick", row.cancel, function()
							
						end, false)
					end
				end
			end
        end
    end
end
addEventHandler('onClientClick', root, clickPump)