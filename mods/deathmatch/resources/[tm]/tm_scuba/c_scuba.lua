local screenWidth, screenHeight = guiGetScreenSize()

function scubaFunctions()
	local x, y, z = getElementPosition(localPlayer)
	
	if isElementInWater(localPlayer) then
		if getElementData(localPlayer, "scubagear") then
			setPedOxygenLevel(localPlayer, 1000)
		end
		
		if z < -1 then
			if not getElementData(localPlayer, "scubagear") then
				dxDrawRectangle(0, 0, screenWidth, screenHeight, tocolor(132, 153, 147, 200))
			end
			
			if getElementData(localPlayer, "scubagear") then
				if getKeyState("lctrl") then
					setElementFrozen(localPlayer, true)
					toggleControl("fire", false)
				elseif not getKeyState("lctrl") then
					setElementFrozen(localPlayer, false)
					toggleControl("fire", true)
				end
			end
		end
	end
	
	if getElementData(localPlayer, "scubagear") then
		dxDrawImage(0, 0, screenWidth, screenHeight, "files/goggles.png")
	end
end
addEventHandler("onClientRender", root, scubaFunctions)