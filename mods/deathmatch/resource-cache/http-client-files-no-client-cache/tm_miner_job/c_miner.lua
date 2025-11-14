local minerStartBlip = createBlip(809.8349609375, 843.568359375, 9.870265007019, 11, 2, 255, 255, 255, 255)
local minerEndBlip = createBlip(89.580078125, -307.0546875, 1.578125, 11, 2, 255, 255, 255, 255)

function displayMinerJobFunction(firstStartJob)
	if firstStartJob then
		outputChatBox("Usa /minero para ver tus estadísticas de minero.", 255, 255, 255)
		outputChatBox("Visita la cantera de LV para comenzar a trabajar, ¡mira el minimapa para su ubicación!", 255, 255, 255)
	else
		outputChatBox("Recuerda que aún trabajas en la cantera de LV. Quizás deberías registrarte...", 255, 255, 255)
	end
end
addEvent("displayMinerJob", true)
addEventHandler("displayMinerJob", root, displayMinerJobFunction)


-- make the whole quarry into a col shape that triggers/deactivates the onclientrender...

function dxDrawImage3D( x, y, z, width, height, material, color, rotation, ... )
    return dxDrawMaterialLine3D( x, y, z, x + width, y + height, z + tonumber( rotation or 0 ), material, height, color or 0xFFFFFFFF, ... )
end

local hoveringRock = false
local keyPressed = false
local minerRenderActive = false

function drawMining()
	if getPedOccupiedVehicle(localPlayer) then return end
	if not exports["item-system"]:hasItem(localPlayer, pickaxeItemID) then return end
	
	local w, h = guiGetScreenSize ()
	local tx, ty, tz = getWorldFromScreenPosition(w/2, h/2, 7.5)
	local px, py, pz = getCameraMatrix()
	hit, x, y, z, elementHit = processLineOfSight(px, py, pz, tx, ty, tz, false, false, false, true, false, false, false, false, localPlayer, false, false)
	
	if hit then
		if elementHit and getElementParent(getElementParent(elementHit)) == resourceRoot and not getElementData(elementHit, "miner:beingmined") then
			local minerData = getElementData(localPlayer, "miner:working")
			local x, y, distance = getScreenFromWorldPosition(x, y, z)
			local rockWeight = getElementData(elementHit, "miner:weight")
			
			if minerData and minerData.veh and isElement(minerData.veh) and x and y and rockWeight then
				local vx, vy, vz = getElementPosition(minerData.veh)
				local rx, ry, rz = getElementPosition(elementHit)
				
				local gotVeh = false
				if vx and vy and vz and getDistanceBetweenPoints3D(vx, vy, vz, rx, ry, rz) < distanceFromTruckToMine then
					gotVeh = true
				end
				
				if gotVeh then
					dxDrawText("Click para picar! ("..rockWeight.."kg)", x-100/2, y, x-100/2+100/2, y-64/2, tocolor(255, 255, 255, 200), 1, 1, "default-bold", "center")
					dxDrawImage(x-100/2, y-64/2, 100/2, 64/2, "files/miningicon.png", 0, 0, 0, tocolor(255,255,255, 200), false)
					
					hoveringRock = elementHit
				else
					dxDrawText("Ten tu camioneta cerca!", x-100/2, y, x-100/2+100/2, y-64/2, tocolor(255, 255, 255, 200), 1, 1, "default-bold", "center")
					dxDrawImage(x-100/2, y-64/2, 100/2, 64/2, "files/miningicon.png", 0, 0, 0, tocolor(150,150,150, 200), false)
				end
				
				if getKeyState("mouse1") and gotVeh and not keyPressed then
					keyPressed = true
					
					triggerServerEvent("mineARockEvent", localPlayer, localPlayer, hoveringRock)
				elseif not getKeyState("mouse1") then
					keyPressed = false
				end
			else
				hoveringRock = false
			end
		end
	end
end

function onMinerStateChange(theKey, oldValue, newValue)
	if source == localPlayer and theKey == "miner:working" then
		if newValue then
			if not minerRenderActive then
				addEventHandler("onClientRender", root, drawMining)
				minerRenderActive = true
			end
		else
			if minerRenderActive then
				removeEventHandler("onClientRender", root, drawMining)
				minerRenderActive = false
			end
		end
	end
end
addEventHandler("onClientElementDataChange", root, onMinerStateChange)

function onClientMinerResourceStart()
	if getElementData(localPlayer, "miner:working") then
		if not minerRenderActive then
			addEventHandler("onClientRender", root, drawMining)
			minerRenderActive = true
		end
	end
end
addEventHandler("onClientResourceStart", resourceRoot, onClientMinerResourceStart)