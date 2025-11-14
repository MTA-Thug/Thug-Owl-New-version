function getMyLatestDragResults(thePlayer, thePed)
	if thePlayer then
		local theVehicle = getPedOccupiedVehicle(thePlayer)
		
		if theVehicle then
			if dragTickets[theVehicle] then
				--iprint(dragTickets[theVehicle])
				
				outputChatBox(getElementData(thePed, "name").." says: Here's your latest results!", thePlayer, 255, 255, 255)
				
				exports["item-system"]:giveItem(thePlayer, dragRacingResultsItemID, toJSON(dragTickets[theVehicle]))
				
				dragTickets[theVehicle] = nil
			else
				outputChatBox(getElementData(thePed, "name").." says: Sorry, ain't got nothin' for you.", thePlayer, 255, 255, 255)
			end
		end
	end
end
addEvent("getMyLatestDragResultsEvent", true)
addEventHandler("getMyLatestDragResultsEvent", root, getMyLatestDragResults)