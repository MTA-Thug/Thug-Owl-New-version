DGS = exports["dgs"]

function clickGymEquipment(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
    if button == 'left' and state == 'down' then
		if not clickedElement then return end
		if getElementData(localPlayer, "exclusiveGUI") or getElementData(localPlayer, "showinv") == 1 then return end
		
		local px, py, pz = getElementPosition(localPlayer)
		if getElementData(clickedElement, "gymequipment") then
			if getElementData(localPlayer, "gym:using") and getElementData(localPlayer, "gym:using") == clickedElement then
				triggerServerEvent("leaveGymEquipment", localPlayer, localPlayer, clickedElement)
				return
			end
			
			local x, y, z = getElementPosition(clickedElement)
			local distance = getDistanceBetweenPoints3D(x, y, z, px, py, pz)
			if distance <= 2 then	
				ods("Clicked gym stuff")
				
				triggerServerEvent("useGymEquipment", localPlayer, localPlayer, clickedElement)
			end
		end
    end
end
addEventHandler('onClientClick', root, clickGymEquipment)