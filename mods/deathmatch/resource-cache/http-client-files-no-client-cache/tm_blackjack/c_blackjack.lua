function clickedBlackjackChair(button, state, absX, absY, wx, wy, wz, chair)
	if ( button == "left" and state == "down" ) then
		if getElementData(localPlayer, "exclusiveGUI") then return end
		if getPedOccupiedVehicle(localPlayer) then return end
		if getElementAlpha(localPlayer) ~= 255 then return end

		if chair and getElementModel(chair) == 2125 then	
			if getElementAttachedTo(localPlayer) then return end
			
			local gameID = getElementData(chair, "bj:id")
			local chairID = getElementData(chair, "bj:chair")
			
			local occupied = getAttachedElements(chair)
			if occupied and #occupied > 0 then
				ods("La silla está ocupada, GID: "..gameID.." / CID: "..chairID.."")
				return
			end
			
			local gameLevel = getElementData(chair, "blackjack:level")
			if exports["global"]:hasMoney(localPlayer, blackjackTableLevels[gameLevel]["betIncrements"][1]) then
			
			else
				outputChatBox("[BJ] No tienes dinero para siquiera la apuesta más baja!", 255, 0, 0)
				return
			end
			
			--ods("Clicked BJ Chair - GID: "..gameID.." / CID: "..chairID..", all good to sit.")
			triggerServerEvent("joinBlackjackGameEv", localPlayer, localPlayer, chair)
		elseif chair and chair == localPlayer and getElementAttachedTo(localPlayer) then
			local realChair = getElementAttachedTo(localPlayer)
			if realChair then
				--ods("Get up from chair")
				triggerServerEvent("leaveBlackjackGameEv", localPlayer, localPlayer, realChair)
				satOnChair = false
			end
		end
	end
end
addEventHandler("onClientClick", root, clickedBlackjackChair)

addEvent("blackjack:playSoundSFX", true)
addEventHandler("blackjack:playSoundSFX",root,function(block,bank,id)
	playSFX(block,bank,id)
end)