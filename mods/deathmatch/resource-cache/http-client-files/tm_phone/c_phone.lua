local typedPin = ""
function phoneAppPIN(pin, startCallingPhoneNumber)		
	setupPhoneApp("pin")
	
	addEventHandler("onClientKey", root, onPinKey)
	onPinKeyEvent = true
	
	phoneGUI.label["phonelabel"] = dgsCreateLabel(10, 35, dxGetTextWidth(pinTitleText, 0.8, phoneBigBoldFont), 10, pinTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["phonelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["phonelabel"], phoneBigBoldFont)
	dgsCenterElement(phoneGUI.label["phonelabel"], false, true)
	
	typedPin = ""
	
	phoneGUI.label["pinnumber"] = dgsCreateLabel(10, 70, 162, 10, typedPin, false, phoneGUI.image["phonewallpaper"], false, 1.2, 1.2)
	dgsCenterElement(phoneGUI.label["pinnumber"], false, true)
	dgsSetProperty(phoneGUI.label["pinnumber"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["pinnumber"], phoneBigBoldFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["pinnumber"], "center")

	local dialButtons = {
		[1] = true,
		[2] = true,
		[3] = true,
		[4] = true,
		[5] = true,
		[6] = true,
		[7] = true,
		[8] = true,
		[9] = true,
		[10] = true,
		[11] = true,
		[12] = true,
	}
	
	for k, v in ipairs(dialButtons) do				
		local startY = 175*scaleRatio
		local butX, butY = calculateButtonPosition(phoneWidth, 20, 20, iconSize, k)

		if k == 10 then
			k = "cancel"
		elseif k == 11 then
			k = 0
		elseif k == 12 then	
			k = "accept"
		end
		
		phoneGUI.image["dialbutton"..k] = dgsCreateButton(butX, startY+butY, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,150), 1, 1, ":tm_phone/files/icons/numbers/"..k..".png", ":tm_phone/files/icons/numbers/"..k..".png", ":tm_phone/files/icons/numbers/"..k..".png", tocolor(255, 255, 255, 150), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		if tonumber(k) then
			addEventHandler("onDgsMouseClickDown", phoneGUI.image["dialbutton"..k], function()
				if source == phoneGUI.image["dialbutton"..k] then
					if tostring(typedPin) and string.len(tostring(typedPin)) < 4 then
						typedPin = typedPin..""..k
						dgsSetText(phoneGUI.label["pinnumber"], typedPin)
					end
				end
			end)
		elseif k == "cancel" then
			addEventHandler("onDgsMouseClickDown", phoneGUI.image["dialbutton"..k], function()
				if source == phoneGUI.image["dialbutton"..k] then
					typedPin = ""
					dgsSetText(phoneGUI.label["pinnumber"], typedPin)
				end
			end)
		elseif k == "accept" then
			addEventHandler("onDgsMouseClickDown", phoneGUI.image["dialbutton"..k], function()
				if source == phoneGUI.image["dialbutton"..k] then	
					if tostring(pin) == tostring(typedPin) then -- correct pin
						if onPinKeyEvent then
							removeEventHandler("onClientKey", root, onPinKey)
						end
						
						phoneAppHome(startCallingPhoneNumber)
					else -- incorrect pin
						typedPin = ""
						dgsSetText(phoneGUI.label["pinnumber"], typedPin)

						phoneGUI.label["pinerror"] = dgsCreateLabel(10, 100, 162, 10, incorrectPinText, false, phoneGUI.image["phonewallpaper"], false, 0.6, 0.6)
						dgsSetProperty(phoneGUI.label["pinerror"], "textColor", tocolor(255, 0, 0, 175))
						dgsSetFont(phoneGUI.label["pinerror"], phoneBigBoldFont)
						dgsLabelSetHorizontalAlign(phoneGUI.label["pinerror"], "center")
						
						phoneIncorrectPinTimer = setTimer ( function()
							destroyElement(phoneGUI.label["pinerror"])
							killTimer(phoneIncorrectPinTimer)
						end, 1500, 1)
					end
				end
			end)
		end
		
		--startX = startX + 65
		--buttonCount = buttonCount + 1
	end
	--DIAL BUTTONS END 
end

function onPinKey(key, press)
	local pressedAKey = false
	
	if press then
		if key == "1" then
			pressedAKey = 1
		elseif key == "2" then
			pressedAKey = 2
		elseif key == "3" then
			pressedAKey = 3
		elseif key == "4" then
			pressedAKey = 4
		elseif key == "5" then
			pressedAKey = 5
		elseif key == "6" then
			pressedAKey = 6
		elseif key == "7" then
			pressedAKey = 7
		elseif key == "8" then
			pressedAKey = 8
		elseif key == "9" then
			pressedAKey = 9
		elseif key == "0" then
			pressedAKey = 0
		elseif key == "backspace" then
			pressedAKey = 10
		elseif key == "enter" or key == "num_enter" then
			pressedAKey = 11
		end
		
		if pressedAKey then
			if currentApp == "pin" then -- if typing pin in on home page
				if pressedAKey == 10 then
					local pinToString = tostring(typedPin)
					
					typedPin = typedPin:sub(1, -2)
				--[[elseif pressedAKey == 11 then -- weird, idk why
					if phoneGUI.image["dialbuttonaccept"] and isElement(phoneGUI.image["dialbuttonaccept"]) then
						dgsSimulateClick(phoneGUI.image["dialbuttonaccept"], "left")
					end]]
				else
					if string.len(tostring(typedPin)) == 4 then
						return
					end
					
					local pinToString = tostring(typedPin)
					
					typedPin = pinToString..""..pressedAKey
				end
				
				dgsSetText(phoneGUI.label["pinnumber"], typedPin)
			elseif currentApp == "phone" then
				if pressedAKey == 10 then
					local numberToString = tostring(phoningNumber)
					
					phoningNumber = phoningNumber:sub(1, -2)
				elseif pressedAKey == 11 then -- weird, idk why
					--[[if phoneGUI.image["dialbuttoncall"] and isElement(phoneGUI.image["dialbuttoncall"]) then
						dgsSimulateClick(phoneGUI.image["dialbuttoncall"], "left")
					end]]
					return
				else
					if string.len(tostring(phoningNumber)) == 6 then
						return
					end
					
					local numberToString = tostring(phoningNumber)
					
					phoningNumber = numberToString..""..pressedAKey
				end
				
				local areaCode = phoneNumberAreaCode
				dgsSetText(phoneGUI.label["phonenumber"], areaCode..""..phoningNumber)
			end
		end
	else
		pressedAKey = false
	end
end

-- close phone on death
addEventHandler("onClientPlayerWasted", localPlayer, function(killer, weapon, bodyPart)
	phoneClose()
end)

--CLOSE PHONE START
function phoneClose(snatched)
	if phoneShowing == true then
		local calledNumber = getElementData(localPlayer, "phonecall:number")
		if calledNumber and tonumber(calledNumber) then
			triggerServerEvent("endPhoneCall", localPlayer, localPlayer, currentPhoneNumber, calledNumber)
		end
		
		--(callEnder, callEnderNumber, otherCallerNumber)

		currentPhoneNumber = nil
		dgsSetInputMode("allow_binds")
		phoneShowing = false
		
		wallpaperID = nil
		wallpaperURL = nil
		ringtoneID = nil
		hideNumber = nil
		loadedNotes = nil
		loadedAdverts = nil
		
		selectedJobTab = 1
		
		if loadedAdvertsPhotos then
			for k, v in pairs(loadedAdvertsPhotos) do
				destroyElement(v)
			end
		end
		loadedAdvertsPhotos = {}
		
		loadedContacts = nil
		phonePower = nil
		currentPin = nil
		
		triggerServerEvent("closedPhone", localPlayer, localPlayer, snatched)
		loadedCustomWallpaper = false
		
		if phoneTimeTimer and isTimer(phoneTimeTimer) then
			killTimer(phoneTimeTimer)
		end
		
		if isCursorShowing() then
			executeCommandHandler("togglecursor")
		end
		
		--phoneGUI.image["phoneframe"] = dgsCreateImage(sx-100, sy-840*scaleRatio+-25, 417*scaleRatio, 840*scaleRatio, "files/phoneframe.png", false, false, tocolor(255,255,255,255))
		
		dgsMoveTo(phoneGUI.image["phoneframe"], sx+100, sy-840*scaleRatio+-25, false, "OutQuad", 400) --Set Animation
		
		setTimer(function()
			if isElement(phoneGUI.image["phoneframe"]) then
				destroyElement(phoneGUI.image["phoneframe"])
			end
			if isElement(phoneGUI.image["phonewallpaper"]) then
				destroyElement(phoneGUI.image["phonewallpaper"])
			end
			
			setElementData(localPlayer, "exclusiveGUI", nil)
			currentApp = nil
		end, 450, 1)
	end
end
addEvent("forceClosePhone", true)
addEventHandler("forceClosePhone", root, phoneClose)
--CLOSE PHONE END

--HOME PAGE START
function phoneAppHome(startCallingPhoneNumber)	
	setupPhoneApp("home")

	local phoneX = 0
	local buttonCount = 1
	local totalButtonCount = 0
	
	phoneGUI.scrollpane["homescroll"] = dgsCreateScrollPane(0, 100*scaleRatio, phoneWidth, 565*scaleRatio, false, phoneGUI.image["phonewallpaper"])	
	dgsSetProperty(phoneGUI.scrollpane["homescroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["homescroll"], false, true)
	
	for i, v in ipairs(phoneButtons) do
		if v.appStore and not currentApps[v.name] then
		
		else
			local startY = 120*scaleRatio
			local butX, butY = calculateButtonPosition(phoneWidth, 20, 20, iconSize, buttonCount)
			
			phoneGUI.image[v.name] = dgsCreateButton(phoneX+butX, butY, iconSize, iconSize, "", false, phoneGUI.scrollpane["homescroll"], tocolor(255,255,255,255), 1, 1, ":tm_phone/"..v.image, ":tm_phone/"..v.image, ":tm_phone/"..v.image, tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 210))
			addEventHandler("onDgsMouseClickDown", phoneGUI.image[v.name], phoneFunctions)
			
			phoneGUI.label[v.displayName] = dgsCreateLabel(phoneX+butX, butY+iconSize, iconSize, 10, v.displayName, false, phoneGUI.scrollpane["homescroll"])
			dgsSetFont(phoneGUI.label[v.displayName], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label[v.displayName], "center")
			
			buttonCount = buttonCount + 1
			totalButtonCount = totalButtonCount + 1
			
			dgsSetProperty(phoneGUI.label[v.displayName], "textColor", tocolor(colorR, colorG, colorB))
		end
	end
	
	if totalButtonCount > 15 then -- so far only added support for 30 apps, soz but I don't see us ever needing any more than that LOL I don't even have that many on my IRL phone
		phoneGUI.image["spacer"] = dgsCreateButton(phoneWidth*2, 0, 0, 1, "", false, phoneGUI.scrollpane["homescroll"])
	end
	
	if startCallingPhoneNumber then
		phoneAppCalling(startCallingPhoneNumber, "phone")
	end
end
--HOME PAGE END

--POWER OFF START
function phoneAppPowerOff()	
	setupPhoneApp("poweroff")
	
	phoneGUI.image["poweron"] = dgsCreateImage(0, 200, iconSize, iconSize, "files/icons/Power.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["poweron"], false, false)
	addEventHandler("onDgsMouseClickDown", phoneGUI.image["poweron"], phoneFunctions)
	
	dgsSetProperty(phoneGUI.image["closephone"],"color",{tocolor(255, 255, 255, 150),tocolor(255, 255, 255,255),tocolor(255, 255, 255,100)})
end
--POWER OFF END

phoningNumber = ""

--PHONE APP START
function phoneAppPhone()
	phoningNumber = ""
	
	local areaCode = phoneNumberAreaCode
	
	setupPhoneApp("phone")
	
	if not onPinKeyEvent then
		addEventHandler("onClientKey", root, onPinKey)
		onPinKeyEvent = true
	end

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 45*scaleRatio, dxGetTextWidth(phoneTitleText, 0.8, phoneBigBoldFont), 10, phoneTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["callhistory"] = dgsCreateButton(phoneWidth-iconSize/2-20*scaleRatio, 28, iconSize/2, iconSize/2, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/callhistory.png", ":tm_phone/files/icons/callhistory.png", ":tm_phone/files/icons/callhistory.png")
	addEventHandler("onDgsMouseClickDown", phoneGUI.image["callhistory"], function()
		if source == phoneGUI.image["callhistory"] then
			removeEventHandler("onClientKey", root, onPinKey) 
			onPinKeyEvent = false
						
			phoneAppCallHistory()
		end
	end)
	
	--[[phoneGUI.image["seperator"] = dgsCreateImage(10, 60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)]]
	
	phoneGUI.label["phonenumber"] = dgsCreateLabel(10, 70, 162, 10, areaCode..""..phoningNumber, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["phonenumber"], "textColor", tocolor(40, 40, 40, 255))
	dgsSetFont(phoneGUI.label["phonenumber"], phoneBigBoldFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["phonenumber"], "center")
	dgsCenterElement(phoneGUI.label["phonenumber"], false, true)
	
	phoneGUI.image["seperator"] = dgsCreateImage(10, 100, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	--DIAL BUTTONS START
	--[[local left = 20
	local startX = 0
	local startY = 0
	local buttonCount = 0]]
	
	local dialButtons = {
		[1] = true,
		[2] = true,
		[3] = true,
		[4] = true,
		[5] = true,
		[6] = true,
		[7] = true,
		[8] = true,
		[9] = true,
		[10] = true,
		[11] = true,
		[12] = true,
	}
	
	local startY = 200*scaleRatio
	
	for k, v in ipairs(dialButtons) do		
		--[[if buttonCount == 3 then
			startY = startY + 70
			startX = 0
			buttonCount = 0
		end]]
		
		local butX, butY = calculateButtonPosition(phoneWidth, 20, 20, iconSize, k)
		
		if k == 10 then
			k = "cancel"
		elseif k == 11 then
			k = 0
		elseif k == 12 then	
			k = "call"
		end
		
		phoneGUI.image["dialbutton"..k] = dgsCreateButton(butX, startY+butY, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/"..k..".png", ":tm_phone/files/icons/numbers/"..k..".png", ":tm_phone/files/icons/numbers/"..k..".png", tocolor(255, 255, 255, 150), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		if tonumber(k) then
			addEventHandler("onDgsMouseClickDown", phoneGUI.image["dialbutton"..k], function()
				if source == phoneGUI.image["dialbutton"..k] then
					if tostring(phoningNumber) and  string.len(tostring(phoningNumber)) < 6 then
						phoningNumber = phoningNumber..""..k
						dgsSetText(phoneGUI.label["phonenumber"], areaCode..""..phoningNumber)
					end
				end
			end)
		elseif k == "cancel" then
			addEventHandler("onDgsMouseClickDown", phoneGUI.image["dialbutton"..k], function()
				if source == phoneGUI.image["dialbutton"..k] then
					phoningNumber = ""
					dgsSetText(phoneGUI.label["phonenumber"], areaCode..""..phoningNumber)
				end
			end)
		elseif k == "call" then
			addEventHandler("onDgsMouseClickDown", phoneGUI.image["dialbutton"..k], function()
				if source == phoneGUI.image["dialbutton"..k] then	
					if onPinKeyEvent then
						removeEventHandler("onClientKey", root, onPinKey) 
						onPinKeyEvent = false
					end
					
					phoneAppCalling(phoningNumber)
				end
			end)
		end
		
		--startX = startX + 65
		--buttonCount = buttonCount + 1
	end
end
--PHONE APP END

--PHONE CALLED START
function phoneAppCalled(caller, number, displayNumber)
	if caller and number and displayNumber then
		local areaCode = phoneNumberAreaCode
		
		setupPhoneApp("called")
		
		callingEnd = ""
		phoneGUI.label["callinglabel"] = dgsCreateLabel(10, 60*scaleRatio, 160, 10, ""..incomingCallText..""..callingEnd.."", false, phoneGUI.image["phonewallpaper"], false, 0.6, 0.6)
		dgsLabelSetHorizontalAlign(phoneGUI.label["callinglabel"], "center")
		dgsSetProperty(phoneGUI.label["callinglabel"], "textColor", pageTitleColor)
		dgsSetFont(phoneGUI.label["callinglabel"], phoneBigBoldFont)
		dgsCenterElement(phoneGUI.label["callinglabel"], false, true)
		
		phoneCallingTextTimer = setTimer ( function()
			if isElement(phoneGUI.label["callinglabel"]) then
				if callingEnd == "..." then
					callingEnd = ""
				else
					callingEnd = callingEnd.."."
				end
				
				dgsSetText(phoneGUI.label["callinglabel"], ""..incomingCallText..""..callingEnd.."")
			else
				if isTimer(phoneCallingTextTimer) then
					killTimer(phoneCallingTextTimer)
				end
			end
		end, 300, 0 )
		
		contactName = nil
		if loadedContacts then
			for k, v in pairs(loadedContacts) do
				if tonumber(k) == tonumber(number) then
					contactName = v.name
				end
			end
		end
		
		if tonumber(displayNumber) then
			if contactName then
				phoneGUI.label["phonecontact"] = dgsCreateLabel(10, 200*scaleRatio, 162, 10, contactName, false, phoneGUI.image["phonewallpaper"], false, 1, 1)
				dgsSetProperty(phoneGUI.label["phonecontact"], "textColor", tocolor(0, 0, 0, 200))
				dgsSetFont(phoneGUI.label["phonecontact"], phoneSmallFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["phonecontact"], "center")
				dgsCenterElement(phoneGUI.label["phonecontact"], false, true)
			end
		end
		
		if tonumber(displayNumber) then
			numberText = areaCode..""..displayNumber
		else
			numberText = displayNumber
		end
		
		phoneGUI.label["phonenumber"] = dgsCreateLabel(10, 230*scaleRatio, 162, 10, numberText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
		dgsSetProperty(phoneGUI.label["phonenumber"], "textColor", tocolor(0, 0, 0, 200))
		dgsSetFont(phoneGUI.label["phonenumber"], phoneBigBoldFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["phonenumber"], "center")
		dgsCenterElement(phoneGUI.label["phonenumber"], false, true)
		
		phoneGUI.image["endcall"] = dgsCreateButton(0, 550*scaleRatio, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		dgsCenterElement(phoneGUI.image["endcall"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["endcall"], function()
			if source == phoneGUI.image["endcall"] then
				local caller = getElementData(localPlayer, "phonecall")
				triggerServerEvent("endPhoneCall", localPlayer, localPlayer, currentPhoneNumber)
			end
		end)
		local butX, butY = dgsGetPosition(phoneGUI.image["endcall"])
		dgsSetPosition(phoneGUI.image["endcall"], butX-iconSize*1.25, butY)
		
		phoneGUI.image["answercall"] = dgsCreateButton(0, 550*scaleRatio, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/call.png", ":tm_phone/files/icons/numbers/call.png", ":tm_phone/files/icons/numbers/call.png", tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		dgsCenterElement(phoneGUI.image["answercall"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["answercall"], function()			
			if source == phoneGUI.image["answercall"] then
				triggerServerEvent("answerPhoneCall", localPlayer, currentPhoneNumber, displayNumber, localPlayer, caller)
			end
		end)
		local butX, butY = dgsGetPosition(phoneGUI.image["answercall"])
		dgsSetPosition(phoneGUI.image["answercall"], butX+iconSize*1.25, butY)
	else
		phoneAppHome()
	end
end
addEvent("showNewCall", true)
addEventHandler("showNewCall", root, phoneAppCalled)
--PHONE CALLED END

--PHONE CALL START
function phoneAppCall(caller, number)
	if caller and number then
		if isTimer(phoneCallOutTimer) then
			killTimer(phoneCallOutTimer)
		end
		if isElement(diallingSound) then
			destroyElement(diallingSound)
		end
				
		local areaCode = phoneNumberAreaCode
	
		setupPhoneApp("phonecall")
		
		local minutes = 0
		local seconds = 0
		local callTime = string.format("%02d:%02d", minutes, seconds)
		
		phoneGUI.label["calllabel"] = dgsCreateLabel(10, 35, 160, 10, callTime, false, phoneGUI.image["phonewallpaper"], false, 0.6, 0.6)
		dgsLabelSetHorizontalAlign(phoneGUI.label["calllabel"], "center")
		dgsSetProperty(phoneGUI.label["calllabel"], "textColor", pageTitleColor)
		dgsSetFont(phoneGUI.label["calllabel"], phoneBigBoldFont)
		dgsCenterElement(phoneGUI.label["calllabel"], false, true)
		
		local minutes = 0
		local seconds = 0
		phoneCallTimer = setTimer ( function()
			if isElement(phoneGUI.label["calllabel"]) then
				if seconds + 1 == 60 then
					minutes = minutes + 1
					seconds = 0
				else
					seconds = seconds + 1
				end
				
				callTime = string.format("%02d:%02d", minutes, seconds)
			
				dgsSetText(phoneGUI.label["calllabel"], callTime)
			else
				if isTimer(phoneCallTimer) then
					killTimer(phoneCallTimer)
				end
			end
		end, 1000, 0 )
		
		if loadedContacts then
			for k, v in pairs(loadedContacts) do
				if k == number then
					contactName = v.name
				end
			end
		end
		
		if contactName then
			phoneGUI.label["phonecontact"] = dgsCreateLabel(10, 130, 162, 10, contactName, false, phoneGUI.image["phonewallpaper"], false, 1, 1)
			dgsSetProperty(phoneGUI.label["phonecontact"], "textColor", tocolor(0, 0, 0, 200))
			dgsSetFont(phoneGUI.label["phonecontact"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["phonecontact"], "center")
			
			dgsCenterElement(phoneGUI.label["phonecontact"], false, true)
		end
		
		if tonumber(number) then
			numberText = areaCode..""..number
		else
			numberText = number
		end
		
		phoneGUI.label["phonenumber"] = dgsCreateLabel(10, 150, 162, 10, numberText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
		dgsSetProperty(phoneGUI.label["phonenumber"], "textColor", tocolor(0, 0, 0, 200))
		dgsSetFont(phoneGUI.label["phonenumber"], phoneBigBoldFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["phonenumber"], "center")
		dgsCenterElement(phoneGUI.label["phonenumber"], false, true)
		
		local loudspeaker = false
		phoneGUI.image["loudspeaker"] = dgsCreateButton(phoneWidth/2 - iconSize/2, 250, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/loudspeakeroff.png", ":tm_phone/files/icons/numbers/loudspeakeron.png", ":tm_phone/files/icons/numbers/loudspeakeron.png", tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		dgsCenterElement(phoneGUI.image["loudspeaker"], true, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["loudspeaker"], function()
			if source == phoneGUI.image["loudspeaker"] then
				if loudspeaker == false then
					triggerServerEvent("loudspeakerPhone", localPlayer, localPlayer, 1)
					loudspeaker = true
					dgsSetProperty(phoneGUI.image["loudspeaker"], "image",{":tm_phone/files/icons/numbers/loudspeakeron.png", ":tm_phone/files/icons/numbers/loudspeakeroff.png", ":tm_phone/files/icons/numbers/loudspeakeroff.png"})
				else
					triggerServerEvent("loudspeakerPhone", localPlayer, localPlayer, 0)
					loudspeaker = false
					dgsSetProperty(phoneGUI.image["loudspeaker"], "image",{":tm_phone/files/icons/numbers/loudspeakeroff.png", ":tm_phone/files/icons/numbers/loudspeakeron.png", ":tm_phone/files/icons/numbers/loudspeakeron.png"})
				end
			end
		end)
		
		phoneGUI.image["endcall"] = dgsCreateButton(20, 350, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		dgsCenterElement(phoneGUI.image["endcall"], true, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["endcall"], function()
			if source == phoneGUI.image["endcall"] then
				local caller = getElementData(localPlayer, "phonecall")
				
				triggerServerEvent("endPhoneCall", localPlayer, localPlayer, currentPhoneNumber, number)
			end
		end)
		dgsCenterElement(phoneGUI.image["endcall"], false, true)
	else
		phoneAppHome()
	end
end
addEvent("phoneCallShow", true)
addEventHandler("phoneCallShow", root, phoneAppCall)
--PHONE CALL END

--PHONE CALLING START
function phoneAppCalling(phoneNumber, app)
	if phoneShowing then
		diallingSound = playSound("files/sounds/calling.mp3", true, false)
		local areaCode = phoneNumberAreaCode
		
		setupPhoneApp("phonecalling")
		
		callingEnd = ""
		phoneGUI.label["callinglabel"] = dgsCreateLabel(10, 35, 160, 10, ""..callingText..""..callingEnd.."", false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
		dgsLabelSetHorizontalAlign(phoneGUI.label["callinglabel"], "center")
		dgsSetProperty(phoneGUI.label["callinglabel"], "textColor", pageTitleColor)
		dgsSetFont(phoneGUI.label["callinglabel"], phoneBigBoldFont)
		dgsCenterElement(phoneGUI.label["callinglabel"], false, true)
		
		phoneCallingTextTimer = setTimer ( function()
			if isElement(phoneGUI.label["callinglabel"]) then
				if callingEnd == "..." then
					callingEnd = ""
				else
					callingEnd = callingEnd.."."
				end
				
				dgsSetText(phoneGUI.label["callinglabel"], ""..callingText..""..callingEnd.."")
			else
				if isElement(diallingSound) then
					destroyElement(diallingSound)
				end
				if isTimer(phoneCallingTextTimer) then
					killTimer(phoneCallingTextTimer)
				end
			end
		end, 300, 0 )
		
		contactName = nil
		
		if hotlineNumbers[tonumber(phoneNumber)] then
			contactName = hotlineNumbers[tonumber(phoneNumber)].name
		else
			if loadedContacts then
				for k, v in pairs(loadedContacts) do
					if k == phoneNumber then
						contactName = v.name
					end
				end
			end
		end
		
		if contactName then
			phoneGUI.label["phonecontact"] = dgsCreateLabel(10, 130, 162, 10, contactName, false, phoneGUI.image["phonewallpaper"], false, 1, 1)
			dgsSetProperty(phoneGUI.label["phonecontact"], "textColor", tocolor(0, 0, 0, 200))
			dgsSetFont(phoneGUI.label["phonecontact"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["phonecontact"], "center")
			dgsCenterElement(phoneGUI.label["phonecontact"], false, true)
		end
		
		phoneCallingTimer = setTimer ( function()
			triggerServerEvent("callANumber", localPlayer, localPlayer, currentPhoneNumber, phoneNumber, app)
		end, 2000, 1 )
		
		phoneCallOutTimer = setTimer ( function()
			local called = getElementData(localPlayer, "phonecall")
			if called then
				triggerServerEvent("endPhoneCall", localPlayer, localPlayer, currentPhoneNumber, phoneNumber)
			else
				if isTimer(phoneCallOutTimer) then
					killTimer(phoneCallOutTimer)
				end
			end
		end, 15000, 1 )
		
		phoneGUI.label["phonenumber"] = dgsCreateLabel(10, 150, 162, 10, areaCode..""..phoneNumber, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
		dgsSetProperty(phoneGUI.label["phonenumber"], "textColor", tocolor(0, 0, 0, 200))
		dgsSetFont(phoneGUI.label["phonenumber"], phoneBigBoldFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["phonenumber"], "center")
		dgsCenterElement(phoneGUI.label["phonenumber"], false, true)
		
		phoneGUI.image["endcall"] = dgsCreateButton(0, 350, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		dgsCenterElement(phoneGUI.image["endcall"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["endcall"], function()
			if source == phoneGUI.image["endcall"] then
				if isTimer(phoneCallOutTimer) then
					killTimer(phoneCallOutTimer)
				end
				
				if isTimer(phoneCallingTimer) then
					killTimer(phoneCallingTimer)
				end
				
				local called = getElementData(localPlayer, "phonecall")
				if getElementData(localPlayer, currentPhoneNumber..":ringing") then
					triggerServerEvent("endPhoneCall", localPlayer, localPlayer, currentPhoneNumber, phoneNumber)
				else
					triggerServerEvent("endPhoneCall", localPlayer, localPlayer, currentPhoneNumber, phoneNumber)
				end
				
				if app == "contacts" then
					phoneAppContacts()
				else
					phoneAppPhone()
				end
				--ADD END CALL STUFF HERE
			end
		end)
	end
end
--PHONE CALLING END 

--CALL HISTORY APP START
function phoneAppCallHistory()
	setupPhoneApp("callhistory")
	
	phoneGUI.label["messageslabel"] = dgsCreateLabel(20*scaleRatio, 70*scaleRatio, dxGetTextWidth(callHistoryTitleText, 0.8, phoneBigBoldFont), 10, callHistoryTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["messageslabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["messageslabel"], phoneBigBoldFont)
	
	phoneGUI.image["deletecallhistory"] = dgsCreateButton(phoneWidth-iconSize/2-20*scaleRatio, 68*scaleRatio, iconSize/2, iconSize/2, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/delete.png", ":tm_phone/files/icons/delete.png", ":tm_phone/files/icons/delete.png")
	addEventHandler("onDgsMouseClickDown", phoneGUI.image["deletecallhistory"], function()
		loadedCallHistory = {}
		triggerServerEvent("phoneWipeCallHistory", localPlayer, localPlayer, currentPhoneNumber)
		phoneAppPhone()
	end, false)
	
	--[[phoneGUI.image["seperator"] = dgsCreateImage(5, 100, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)]]
	
	phoneGUI.gridlist["notesgridlist"] = dgsCreateGridList(0, 120*scaleRatio, phoneWidth, 550*scaleRatio, false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.gridlist["notesgridlist"], phoneFont)
	dgsGridListAddColumn(phoneGUI.gridlist["notesgridlist"], "", 0.8)
	dgsGridListAddColumn(phoneGUI.gridlist["notesgridlist"], "", 0.18)
	dgsSetFont(phoneGUI.gridlist["notesgridlist"], phoneFont)
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"],"leading", 15)
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "bgColor", tocolor(0, 0, 0, 20))
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "rowTextColor", tocolor(255, 255, 255, 150))
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(unpack(phoneAccentColor), 80), tocolor(unpack(phoneAccentColor), 100)})
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "rowHeight", 45)
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["notesgridlist"], "rowTextSize", {0.8, 0.8})
	
	if loadedCallHistory then
		local reversedCallHistory = table.reverse(loadedCallHistory)
		for i, v in ipairs(reversedCallHistory) do
			local row = dgsGridListAddRow(phoneGUI.gridlist["notesgridlist"])
			if v.hiddenNumber and tonumber(v.hiddenNumber) == 1 then
				displayHistoryNumber = hiddenNumberText
			elseif loadedContacts and loadedContacts[tostring(v.number)] then
				displayHistoryNumber = loadedContacts[tostring(v.number)].name
			else
				displayHistoryNumber = v.number
			end
			
			if v.inout and tonumber(v.inout) == 1 then
				inOrOut = inText
			else
				inOrOut = outText
			end
			
			--CHANGE THIS TO V.TIMEDATE
			dgsGridListSetItemText(phoneGUI.gridlist["notesgridlist"], row, 1, ""..inOrOut.." "..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).." - "..displayHistoryNumber.."")
			dgsGridListSetItemData(phoneGUI.gridlist["notesgridlist"], row, 1, v.number)
			
			if displayHistoryNumber ~= hiddenNumberText then
				phoneGUI.image["callhotline"..v.number] = dgsCreateButton(0, 10, iconSize/2.2, iconSize/2.2, "", false, phoneGUI.gridlist["contactsgridlist"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/call.png", ":tm_phone/files/icons/numbers/call.png", ":tm_phone/files/icons/numbers/call.png", tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200))
				dgsAttachToGridList(phoneGUI.image["callhotline"..v.number], phoneGUI.gridlist["notesgridlist"], row, 2)
				
				addEventHandler("onDgsMouseClickDown", phoneGUI.image["callhotline"..v.number], function()
					phoneAppCalling(v.number, "phone")
				end, false)
			end
		end
	end
end
--CALL HISTORY APP END

function reloadCallHistory(phoneNumber, callHistory)
	if tonumber(phoneNumber) == tonumber(currentPhoneNumber) then
		loadedCallHistory = fromJSON(callHistory)
	end
end
addEvent("reloadCallHistory", true)
addEventHandler("reloadCallHistory", root, reloadCallHistory)

--PHONE CALL FAILED START
function phoneCallFailed(phoneNumber, failType, app, calltype)
	if phoneShowing then
		if isTimer(phoneCallingTextTimer) then
			killTimer(phoneCallingTextTimer)
		end
		if isElement(diallingSound) then
			destroyElement(diallingSound)
		end
		
		local areaCode = phoneNumberAreaCode
		
		setupPhoneApp("callfailed")
		
		if failType == "Busy" then
			failText = lineBusyText
			busySound = playSound("files/sounds/busy.mp3", true, false)
		elseif failType == "Call Ended" then
			failText = callEndedText
			busySound = playSound("files/sounds/hangup.mp3", false, false)
		else
			failText = callDisconnectedText
			busySound = playSound("files/sounds/hangup.mp3", false, false)
		end
		
		phoneGUI.label["callinglabel"] = dgsCreateLabel(10, 35, 160, 10, failText, false, phoneGUI.image["phonewallpaper"], false, 0.7, 0.7)
		dgsLabelSetHorizontalAlign(phoneGUI.label["callinglabel"], "center")
		dgsSetProperty(phoneGUI.label["callinglabel"], "textColor", pageTitleColor)
		dgsSetFont(phoneGUI.label["callinglabel"], phoneBigBoldFont)
		dgsCenterElement(phoneGUI.label["callinglabel"], false, true)
		
		if hotlineNumbers[tonumber(phoneNumber)] then
			contactName = hotlineNumbers[tonumber(phoneNumber)].name
		else
			if loadedContacts then
				for k, v in pairs(loadedContacts) do
					if k == phoneNumber then
						contactName = v.name
					end
				end
			end
		end
		
		if contactName then
			phoneGUI.label["phonecontact"] = dgsCreateLabel(10, 130, 162, 10, contactName, false, phoneGUI.image["phonewallpaper"], false, 1, 1)
			dgsSetProperty(phoneGUI.label["phonecontact"], "textColor", tocolor(0, 0, 0, 200))
			dgsSetFont(phoneGUI.label["phonecontact"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["phonecontact"], "center")
			dgsCenterElement(phoneGUI.label["phonecontact"], false, true)
		end
		
		phoneGUI.label["phonenumber"] = dgsCreateLabel(10, 150, 162, 10, areaCode..""..phoneNumber, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
		dgsSetProperty(phoneGUI.label["phonenumber"], "textColor", tocolor(0, 0, 0, 200))
		dgsSetFont(phoneGUI.label["phonenumber"], phoneBigBoldFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["phonenumber"], "center")
		dgsCenterElement(phoneGUI.label["phonenumber"], false, true)
		
		resetPhoneStateTimer = setTimer ( function()
			if app == "contacts" then
				phoneAppContacts()
			else
				phoneAppPhone()
			end
			
			if isElement(busySound) then
				destroyElement(busySound)
			end
		end, 2000, 1 )
		
		triggerServerEvent("phoneInsertCallHistory", localPlayer, localPlayer, currentPhoneNumber, phoneNumber, loadedCallHistory, failType)
		
		-- I don't think we will ever need this again? But I'll keep it here for safe keeping
		
		--[[phoneGUI.image["endcall"] = dgsCreateButton(0, 350, iconSize, iconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", ":tm_phone/files/icons/numbers/endcall.png", tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255))
		dgsCenterElement(phoneGUI.image["endcall"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["endcall"], function()
			if isTimer(resetPhoneStateTimer) then
				killTimer(resetPhoneStateTimer)
			end
			
			if isElement(busySound) then
				destroyElement(busySound)
			end
			
			if app == "contacts" then
				phoneAppContacts()
			elseif app == "phone" then
				phoneAppPhone()
			else
				phoneAppPhone()
			end
		end)]]
	end
end
addEvent("phoneCallFailed", true)
addEventHandler("phoneCallFailed", root, phoneCallFailed)
--PHONE CALL FAILED END