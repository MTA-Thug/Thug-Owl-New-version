ax, ay = nil

local rbsRightClickMenu = {
	window = {},
	button = {},
}

function clickRBSObject(button, state, absX, absY, wx, wy, wz, element)
	if getElementData(localPlayer, "exclusiveGUI") then
		return
	end
	
	if (button=="right") and (state=="down") then
		if element then
			if getElementData(element, "rbs:object") then
				local x, y, z = getElementPosition(element)
				local distance = getDistanceBetweenPoints3D(wx, wy, wz, x, y, z)
				if (distance<=2) then
					ax = absX
					ay = absY
					
					showRBSRightClick(element)
					return
				end
			end
		end
	end
end
addEventHandler("onClientClick", root, clickRBSObject)

function showRBSRightClick(RBSObj)
	isInFaction = false
	factions = {}
	
	for k, v in pairs(factionsWithRBS) do
		if exports["factions"]:isPlayerInFaction(localPlayer, tonumber(v)) or exports[globalOrIntegration]:isPlayerTrialAdmin(localPlayer) then
			isInFaction = true
			factions[v] = true
		end
	end
	
	if isInFaction == false then
		return
	end
	
	showCursor(true)
	if isElement(rbsRightClickMenu.window[1]) then
		destroyElement(rbsRightClickMenu.window[1])
	end
	
	local RBSID = tonumber(getElementData(RBSObj, "rbs:rbsID"))
	
	rbsRightClickMenu.window[1] = DGS:dgsCreateWindow(ax, ay, 150, 60, roadBlocks[RBSID].name, false)
	DGS:dgsWindowSetCloseButtonEnabled(rbsRightClickMenu.window[1], false)
	
	y = 0
	rbsRightClickMenu.button[1] = DGS:dgsCreateButton(0, y, 150, 30, "Eliminar", false, rbsRightClickMenu.window[1])
	addEventHandler("onDgsMouseClickDown", rbsRightClickMenu.button[1], function()
		if source == rbsRightClickMenu.button[1] then
			DGS:dgsCloseWindow(rbsRightClickMenu.window[1])
			
			executeCommandHandler("togglecursor")
			showCursor(false)
			rbsRightClickMenu.window[1] = nil
			
			triggerServerEvent("removeRoadBlockObject", localPlayer, localPlayer, RBSObj)
		end
	end)
	y = y + 30
	
	rbsRightClickMenu.button[2] = DGS:dgsCreateButton(0, y, 150, 30, "Cerrar menu", false, rbsRightClickMenu.window[1])
	addEventHandler("onDgsMouseClickDown", rbsRightClickMenu.button[2], function()
		if source == rbsRightClickMenu.button[2] then
			DGS:dgsCloseWindow(rbsRightClickMenu.window[1])
			
			executeCommandHandler("togglecursor")
			showCursor(false)
			rbsRightClickMenu.window[1] = nil
		end
	end)
	y = y + 30
	
	DGS:dgsSetSize(rbsRightClickMenu.window[1], 150, y+25, false)
end