local windowBg = dxCreateTexture("images/ticket.png", "argb", false)
ticketFont = dxCreateFont("fonts/merchant-copy.ttf", 15, false, "cleartype")

loadstring(exports.dgs:dgsImportFunction())()

dragTicketUI = {
	window = {},
	button = {},
	label = {},
}

local showDragTicket = false

function openDragTicket(info)
	if showDragTicket then
		return
	end
	
	showDragTicket = true
	
	if isCursorShowing() then
		executeCommandHandler("togglecursor")
	end
	
	showCursor(true)
	
	dragTicketUI.window["main"] = dgsCreateWindow(0, 0, 252, 356, "Drag Racing Ticket", false)
	dgsWindowSetSizable(dragTicketUI.window["main"], false)
	dgsCenterElement(dragTicketUI.window["main"])
	dgsSetProperty(dragTicketUI.window["main"], "titleHeight", 0)
	dgsSetProperty(dragTicketUI.window["main"], "color", tocolor(255, 255, 255, 255))
	dgsSetProperty(dragTicketUI.window["main"], "image", windowBg)
	addEventHandler("onDgsWindowClose",	dragTicketUI.window["main"], function()		
		if windowFadeTime and tonumber(windowFadeTime) then
			cancelEvent()
		
			dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
			
			setTimer(function()
				destroyElement(dragTicketUI.window["main"])
				
				showDragTicket = false
				showCursor(false)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end, windowFadeTime, 1)
		else
			showDragTicket = false
			showCursor(false)
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end
	end, false)
	
	local resultsTable = fromJSON(info)
	
	dragTicketUI.label["title"] = dgsCreateLabel(15, 25, 222, 15, "Dragway\nResults", false, dragTicketUI.window["main"], tocolor(0, 0, 0), 1, 1, false, false, false, "center")
	dgsSetProperty(dragTicketUI.label["title"], "font", ticketFont)
	
	dragTicketUI.label["title"] = dgsCreateLabel(15, 90, 222, 15, "Have fun and stay safe!", false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "center")
	dgsSetProperty(dragTicketUI.label["title"], "font", ticketFont)
	
	local y = 130
	dragTicketUI.label["date"] = dgsCreateLabel(15, y, 222, 15, "DATE ... ".. string.upper(resultsTable.theDate), false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["date"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["time"] = dgsCreateLabel(15, y, 222, 15, "TIME ... ".. string.upper(resultsTable.theTime), false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["time"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["vehicle"] = dgsCreateLabel(15, y, 222, 15, "VEHICLE ... ".. string.upper(resultsTable.vehicleName), false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["vehicle"], "font", ticketFont)
	
	y = y + 40
	
	dragTicketUI.label["timeslip"] = dgsCreateLabel(15, y, 222, 15, "TIMESLIP", false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "center")
	dgsSetProperty(dragTicketUI.label["timeslip"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["lane"] = dgsCreateLabel(15, y, 222, 15, "LANE ... ".. string.upper(resultsTable.lane), false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["lane"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["rt"] = dgsCreateLabel(15, y, 222, 15, "R/T ... ".. resultsTable.reactionTime, false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["rt"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["60ft"] = dgsCreateLabel(15, y, 222, 15, "60' ... ".. resultsTable.sixtyFootTime, false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["60ft"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["mph"] = dgsCreateLabel(15, y, 222, 15, "MPH ... ".. resultsTable.lineSpeed, false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["mph"], "font", ticketFont)
	
	y = y + 20
	
	dragTicketUI.label["et"] = dgsCreateLabel(15, y, 222, 15, "ET ... ".. resultsTable.raceTime, false, dragTicketUI.window["main"], tocolor(0, 0, 0), 0.5, 0.5, false, false, false, "left")
	dgsSetProperty(dragTicketUI.label["et"], "font", ticketFont)

	if windowFadeTime and tonumber(windowFadeTime) then
		dgsSetAlpha(dragTicketUI.window["main"], 0)
		dgsAlphaTo(dragTicketUI.window["main"], 1, "OutQuad", windowFadeTime)
	end
end
addEvent("openDragTicketEvent", true)
addEventHandler("openDragTicketEvent", root, openDragTicket)