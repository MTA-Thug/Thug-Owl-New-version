local cooldown = false

function clickDragPed(button, state, absX, absY, wx, wy, wz, element)
	if cooldown then return end
	
	if button == "left" then
		if element and getElementType(element) =="ped" and state=="up" and getElementParent(getElementParent(element)) == getResourceRootElement() then
			local px, py, pz = getElementPosition( localPlayer )
			local ax, ay, az = getElementPosition( element )
			if getDistanceBetweenPoints3D( px, py, pz, ax, ay, az ) < 5 then
				if getElementData(localPlayer, "exclusiveGUI") then
					return false
				end
				
				local theVehicle = getPedOccupiedVehicle(localPlayer)
				--if (theVehicle) then
					local pedtype = getElementData(element, "tm:pedtype")
					
					if theVehicle and pedtype == "dragresults" then
						triggerServerEvent("getMyLatestDragResultsEvent", localPlayer, localPlayer, element)
					elseif pedtype == "dragtickets" then
						triggerEvent("openBuyDragTicketEvent", localPlayer, element)
					elseif pedtype == "maintickets" then
						triggerEvent("openBuyMainTicketEvent", localPlayer, element)
					elseif pedtype == "drifttickets" then
						triggerEvent("openBuyDriftTicketEvent", localPlayer, element)
					end
					
					cooldown = true
						
					setTimer(function()
						cooldown = false
					end, 1000, 1)
				--end
			end
		end
	end
end
addEventHandler("onClientClick", root, clickDragPed)

