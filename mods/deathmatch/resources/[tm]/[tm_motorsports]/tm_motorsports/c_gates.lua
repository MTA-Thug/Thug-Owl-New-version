closedText = [[ 
	Sorry, Hill Top Raceway is currently closed to the public!
	
	For the best drifting and drag racing experience In
	San Andreas, please be sure to come back at a time
	when we are open!
	
	- Hill Top Raceway Team
]]

--local windowBg = dxCreateTexture("images/ticket.png", "argb", false)
loadstring(exports.dgs:dgsImportFunction())()

dragRaceTicketUI = {
	window = {},
	button = {},
	label = {},
}

local buyDragTicket = false

function openBuyDragTicket(thePed)
	local racetrack = getElementsByType("racetrack")[1]
	local racetrackGateStates = getElementData(racetrack, "open")
	
	if buyDragTicket then
		destroyElement(dragRaceTicketUI.window["drag"])
	end
	
	buyDragTicket = true
	
	if isCursorShowing() then
		executeCommandHandler("togglecursor")
	end
	
	showCursor(true)
	
	dragRaceTicketUI.window["drag"] = dgsCreateWindow(0, 0, 325, 250, "Book In to Race", false)
	dgsWindowSetSizable(dragRaceTicketUI.window["drag"], false)
	dgsWindowSetCloseButtonEnabled(dragRaceTicketUI.window["drag"], false)
	dgsCenterElement(dragRaceTicketUI.window["drag"])
	dgsSetProperty(dragRaceTicketUI.window["drag"], "titleHeight", 0)
	dgsSetProperty(dragRaceTicketUI.window["drag"], "color", tocolor(255, 255, 255, 255))
	--dgsSetProperty(dragRaceTicketUI.window["drag"], "image", windowBg)
	dragRaceTicketUI.button["close"] = dgsCreateButton(325-15, 0, 15, 15, "X", false, dragRaceTicketUI.window["drag"])
	addEventHandler("onDgsMouseClickDown", dragRaceTicketUI.button["close"], function()
		dgsCloseWindow(dragRaceTicketUI.window["drag"])
	end, false)
	addEventHandler("onDgsWindowClose",	dragRaceTicketUI.window["drag"], function()		
		if windowFadeTime and tonumber(windowFadeTime) then
			cancelEvent()
		
			dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
			
			setTimer(function()
				destroyElement(dragRaceTicketUI.window["drag"])
				
				buyDragTicket = false
				showCursor(false)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end, windowFadeTime, 1)
		else
			buyDragTicket = false
			showCursor(false)
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end
	end, false)
	
	local y = 15
	local welcomeDragText = [[Welcome to Hill Top Raceway Drag Strip!
	
	Would you like to book in for todays racing? 
	You will be issued a ticket for today only, place it in your vehicle.
	
	Please abide by all rules set by the Raceway or you will be removed.
	Rules:
	1. No Alcohol to be consumed by participating drivers.
	2. No fighting on Hill Top Raceway grounds.
	3. You are responsible for any accident or injuries caused
	to yourself at Hill Top raceway.
	4. Anybody caught trespassing without tickets will be
	removed and prosecuted.
	
	Ticket Cost is %s%s.
	]]
	
	dragRaceTicketUI.label["welcometext"] = dgsCreateLabel(0, y, 325, 15, string.format(welcomeDragText, exports["global"]:getCurrencyCharacter(), exports["global"]:formatMoney(dragTicketPrice)), false, dragRaceTicketUI.window["drag"], tocolor(0, 0, 0), 0.75, 0.75, false, false, false, "center")
	
	dragRaceTicketUI.button["signup"] = dgsCreateButton(325/2-100/2, 250-45, 100, 35, "Sign Up", false, dragRaceTicketUI.window["drag"])
	addEventHandler("onDgsMouseClickDown", dragRaceTicketUI.button["signup"], function()
		triggerServerEvent("buyADragTicketEvent", localPlayer, localPlayer, thePed)
		
		dgsCloseWindow(dragRaceTicketUI.window["drag"])
	end, false)
	
	if racetrackGateStates and not racetrackGateStates.drag then
		dgsSetEnabled(dragRaceTicketUI.button["signup"], false)
		
		dgsSetText(dragRaceTicketUI.label["welcometext"], closedText)
	end

	if windowFadeTime and tonumber(windowFadeTime) then
		dgsSetAlpha(dragRaceTicketUI.window["drag"], 0)
		dgsAlphaTo(dragRaceTicketUI.window["drag"], 1, "OutQuad", windowFadeTime)
	end
end
addEvent("openBuyDragTicketEvent", true)
addEventHandler("openBuyDragTicketEvent", root, openBuyDragTicket)

local buyDragTicket = false

function openBuyDriftTicket(thePed)
	local racetrack = getElementsByType("racetrack")[1]
	local racetrackGateStates = getElementData(racetrack, "open")
	
	if buyDragTicket then
		destroyElement(dragRaceTicketUI.window["drift"])
	end
	
	buyDragTicket = true
	
	if isCursorShowing() then
		executeCommandHandler("togglecursor")
	end
	
	showCursor(true)
	
	dragRaceTicketUI.window["drift"] = dgsCreateWindow(0, 0, 325, 250, "Book In to Race", false)
	dgsWindowSetSizable(dragRaceTicketUI.window["drift"], false)
	dgsWindowSetCloseButtonEnabled(dragRaceTicketUI.window["drift"], false)
	dgsCenterElement(dragRaceTicketUI.window["drift"])
	dgsSetProperty(dragRaceTicketUI.window["drift"], "titleHeight", 0)
	dgsSetProperty(dragRaceTicketUI.window["drift"], "color", tocolor(255, 255, 255, 255))
	--dgsSetProperty(dragRaceTicketUI.window["drift"], "image", windowBg)
	dragRaceTicketUI.button["close"] = dgsCreateButton(325-15, 0, 15, 15, "X", false, dragRaceTicketUI.window["drift"])
	addEventHandler("onDgsMouseClickDown", dragRaceTicketUI.button["close"], function()
		dgsCloseWindow(dragRaceTicketUI.window["drift"])
	end, false)
	addEventHandler("onDgsWindowClose",	dragRaceTicketUI.window["drift"], function()		
		if windowFadeTime and tonumber(windowFadeTime) then
			cancelEvent()
		
			dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
			
			setTimer(function()
				destroyElement(dragRaceTicketUI.window["drift"])
				
				buyDragTicket = false
				showCursor(false)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end, windowFadeTime, 1)
		else
			buyDragTicket = false
			showCursor(false)
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end
	end, false)
	
	local y = 15
	local welcomeDragText = [[Welcome to Hill Top Raceway Drift Track!
	
	Would you like to book in for todays drifting? 
	You will be issued a ticket for today only, place it in your vehicle.
	
	Please abide by all rules set by the Raceway or you will be removed.
	Rules:
	1. No Alcohol to be consumed by participating drivers.
	2. No fighting on Hill Top Raceway grounds.
	3. You are responsible for any accident or injuries caused
	to yourself at Hill Top raceway.
	4. Anybody caught trespassing without tickets will be
	removed and prosecuted.
	
	Ticket Cost is %s%s.
	]]
	
	dragRaceTicketUI.label["welcometext"] = dgsCreateLabel(0, y, 325, 15, string.format(welcomeDragText, exports["global"]:getCurrencyCharacter(), exports["global"]:formatMoney(driftTicketPrice)), false, dragRaceTicketUI.window["drift"], tocolor(0, 0, 0), 0.75, 0.75, false, false, false, "center")
	
	dragRaceTicketUI.button["signup"] = dgsCreateButton(325/2-100/2, 250-45, 100, 35, "Sign Up", false, dragRaceTicketUI.window["drift"])
	addEventHandler("onDgsMouseClickDown", dragRaceTicketUI.button["signup"], function()
		triggerServerEvent("buyADriftTicketEvent", localPlayer, localPlayer, thePed)
		
		dgsCloseWindow(dragRaceTicketUI.window["drift"])
	end, false)
	
	if racetrackGateStates and not racetrackGateStates.drift then
		dgsSetEnabled(dragRaceTicketUI.button["signup"], false)
		
		dgsSetText(dragRaceTicketUI.label["welcometext"], closedText)
	end

	if windowFadeTime and tonumber(windowFadeTime) then
		dgsSetAlpha(dragRaceTicketUI.window["drift"], 0)
		dgsAlphaTo(dragRaceTicketUI.window["drift"], 1, "OutQuad", windowFadeTime)
	end
end
addEvent("openBuyDriftTicketEvent", true)
addEventHandler("openBuyDriftTicketEvent", root, openBuyDriftTicket)

local buyMainTicket = false

function openBuyMainTicket(thePed)
	local racetrack = getElementsByType("racetrack")[1]
	local racetrackGateStates = getElementData(racetrack, "open")
	
	if buyMainTicket then
		destroyElement(dragRaceTicketUI.window["main"])
	end
	
	buyMainTicket = true
	
	if isCursorShowing() then
		executeCommandHandler("togglecursor")
	end
	
	showCursor(true)
	
	dragRaceTicketUI.window["main"] = dgsCreateWindow(0, 0, 325, 250, "Book In to Race", false)
	dgsWindowSetSizable(dragRaceTicketUI.window["main"], false)
	dgsWindowSetCloseButtonEnabled(dragRaceTicketUI.window["main"], false)
	dgsCenterElement(dragRaceTicketUI.window["main"])
	dgsSetProperty(dragRaceTicketUI.window["main"], "titleHeight", 0)
	dgsSetProperty(dragRaceTicketUI.window["main"], "color", tocolor(255, 255, 255, 255))
	--dgsSetProperty(dragRaceTicketUI.window["main"], "image", windowBg)
	dragRaceTicketUI.button["close"] = dgsCreateButton(325-15, 0, 15, 15, "X", false, dragRaceTicketUI.window["main"])
	addEventHandler("onDgsMouseClickDown", dragRaceTicketUI.button["close"], function()
		dgsCloseWindow(dragRaceTicketUI.window["main"])
	end, false)
	addEventHandler("onDgsWindowClose",	dragRaceTicketUI.window["main"], function()		
		if windowFadeTime and tonumber(windowFadeTime) then
			cancelEvent()
		
			dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
			
			setTimer(function()
				destroyElement(dragRaceTicketUI.window["main"])
				
				buyMainTicket = false
				showCursor(false)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end, windowFadeTime, 1)
		else
			buyMainTicket = false
			showCursor(false)
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end
	end, false)
	
	local y = 15
	local welcomeMainText = [[Welcome to Hill Top Raceway!
	
	Please purchase your main entrance ticket(Per person), 
	then purchase your drag/drift ticket inside.
	You will be issued a ticket for today only, keep it on your person.
	
	Please abide by all rules set by the Raceway or you will be removed.
	Rules:
	1. No Alcohol to be consumed by participating drivers.
	2. No fighting on Hill Top Raceway grounds.
	3. You are responsible for any accident or injuries caused
	to yourself at Hill Top raceway.
	4. Anybody caught trespassing without tickets will be
	removed and prosecuted.
	
	Entrance Ticket Cost is %s%s.
	]]
	
	dragRaceTicketUI.label["welcometext"] = dgsCreateLabel(0, y, 325, 15, string.format(welcomeMainText, exports["global"]:getCurrencyCharacter(), exports["global"]:formatMoney(entranceTicketPrice)), false, dragRaceTicketUI.window["main"], tocolor(0, 0, 0), 0.75, 0.75, false, false, false, "center")
	
	dragRaceTicketUI.button["buyticket"] = dgsCreateButton(325/2-100/2, 250-45, 100, 35, "Buy Ticket", false, dragRaceTicketUI.window["main"])
	addEventHandler("onDgsMouseClickDown", dragRaceTicketUI.button["buyticket"], function()
		triggerServerEvent("buyAMainTicketEvent", localPlayer, localPlayer, thePed)
		
		dgsCloseWindow(dragRaceTicketUI.window["main"])
	end, false)
	
	if racetrackGateStates and not racetrackGateStates.main then
		dgsSetEnabled(dragRaceTicketUI.button["buyticket"], false)
		
		dgsSetText(dragRaceTicketUI.label["welcometext"], closedText)
	end

	if windowFadeTime and tonumber(windowFadeTime) then
		dgsSetAlpha(dragRaceTicketUI.window["main"], 0)
		dgsAlphaTo(dragRaceTicketUI.window["main"], 1, "OutQuad", windowFadeTime)
	end
end
addEvent("openBuyMainTicketEvent", true)
addEventHandler("openBuyMainTicketEvent", root, openBuyMainTicket)