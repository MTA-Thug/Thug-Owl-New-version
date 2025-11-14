function requestPhoneDetails(thePlayer, phoneNumber, metadata, startCallingPhoneNumber)
	if thePlayer and tonumber(phoneNumber) then
		local pNumber = tonumber(phoneNumber)
		local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(pNumber) .. "' LIMIT 1")
		
		setElementData(thePlayer, "using:phone", tonumber(phoneNumber), true)
		
		if (phoneData) then
			local row = mysql:fetch_assoc(phoneData)
			if row then -- phone exists
				local pin = false
				if row.pin then
					pin = tonumber(row.pin)
				end
				
				local newSms = getSmsForNumber(phoneNumber)
				
				row.messages = newSms
				
				triggerClientEvent(thePlayer, "createPhoneGUI", thePlayer, row, startCallingPhoneNumber)
			else -- doesn't exist, make a new 1
				mysql:query_free("INSERT INTO cellphones (`number`) VALUES ('".. mysql:escape_string(phoneNumber) .."')")
				local pNumber = tonumber(phoneNumber)
				local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(pNumber) .. "' LIMIT 1")
				
				if (phoneData) then
					local row = mysql:fetch_assoc(phoneData)
					
					if row then
						triggerClientEvent(thePlayer, "createPhoneGUI", thePlayer, row)
					end
				end
			end
			
			if metadata then
				if metadata.item_name then
					phoneNames[thePlayer] = metadata.item_name
					local text = pullPhoneOutText2
					text = text:format(metadata.item_name)
					
					triggerEvent('sendAme', thePlayer, text)
				else
					triggerEvent('sendAme', thePlayer, pullPhoneOutText)
				end
			end
		end
	end
end
addEvent("requestPhoneDetails", true)
addEventHandler("requestPhoneDetails", root, requestPhoneDetails)

function deletePhoneDetails(thePlayer, phoneNumber)
	if thePlayer and tonumber(phoneNumber) then
		local deletePhone = mysql:query_free("DELETE FROM cellphones WHERE number = "..tonumber(phoneNumber))
		if deletePhone then
			local deleteSms = mysql:query_free("DELETE FROM cellphones_sms WHERE owner = "..tonumber(phoneNumber))
			local deleteAds = mysql:query_free("DELETE FROM cellphones_adverts WHERE phonenumber = "..tonumber(phoneNumber))
		end
	end
end
addEvent("deletePhoneDetails", true)
addEventHandler("deletePhoneDetails", root, deletePhoneDetails)


function closedPhone(thePlayer, snatched)
	if thePlayer then
		setElementData(thePlayer, "using:phone", nil, true)
		if not snatched then
			if phoneNames[thePlayer] then
				local text = putsPhoneAwayText2
				text = text:format(phoneNames[thePlayer])
				triggerEvent('sendAme', thePlayer, text)
			else
				triggerEvent('sendAme', thePlayer, putsPhoneAwayText)
			end
		end
	end
end
addEvent("closedPhone", true)
addEventHandler("closedPhone", root, closedPhone)

function loudspeakerPhone(thePlayer, state)
	if thePlayer then
		setElementData(thePlayer, "phone:loudspeaker", tonumber(state), true)
	end
end
addEvent("loudspeakerPhone", true)
addEventHandler("loudspeakerPhone", root, loudspeakerPhone)

function phonePowerState(thePlayer, phoneNumber, powerState)
	if thePlayer and tonumber(phoneNumber) and tonumber(powerState) then
		mysql:query_free("UPDATE cellphones SET power = '"..tonumber(powerState).."' WHERE number = " .. tonumber(phoneNumber))
		if powerState == 1 then
			triggerEvent('sendAme', thePlayer, turnPhoneOnText)
		else
			triggerEvent('sendAme', thePlayer, turnPhoneOffText)
		end
	end
end
addEvent("phonePowerState", true)
addEventHandler("phonePowerState", root, phonePowerState)

function phoneSaveWallpaper(thePlayer, phoneNumber, wallpaperID)
	if thePlayer and tonumber(phoneNumber) and tonumber(wallpaperID) then
		mysql:query_free("UPDATE cellphones SET customwallpaper = '', customcolor = '', wallpaper = '"..tonumber(wallpaperID).."' WHERE number = " .. tonumber(phoneNumber))
	end
end
addEvent("phoneSaveWallpaper", true)
addEventHandler("phoneSaveWallpaper", root, phoneSaveWallpaper)

function phoneSetPin(thePlayer, phoneNumber, pin)
	if thePlayer and tonumber(phoneNumber) and tonumber(pin) then
		mysql:query_free("UPDATE cellphones SET pin = '"..tonumber(pin).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneSetPin", true)
addEventHandler("phoneSetPin", root, phoneSetPin)

function phoneRemovePin(thePlayer, phoneNumber)
	if thePlayer and tonumber(phoneNumber) then
		mysql:query_free("UPDATE cellphones SET pin = 'NULL' WHERE number = "..tonumber(phoneNumber))
	end
end
addEvent("phoneRemovePin", true)
addEventHandler("phoneRemovePin", root, phoneRemovePin)

function phoneSaveRingtone(thePlayer, phoneNumber, ringtoneID)
	if thePlayer and tonumber(phoneNumber) and tonumber(ringtoneID) then
		mysql:query_free("UPDATE cellphones SET ringtone = '"..tonumber(ringtoneID).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneSaveRingtone", true)
addEventHandler("phoneSaveRingtone", root, phoneSaveRingtone)

function phoneSaveMessageTone(thePlayer, phoneNumber, messageToneID)
	if thePlayer and tonumber(phoneNumber) and tonumber(messageToneID) then
		mysql:query_free("UPDATE cellphones SET messagetone = '"..tonumber(messageToneID).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneSaveMessageTone", true)
addEventHandler("phoneSaveMessageTone", root, phoneSaveMessageTone)

function phoneSetCase(thePlayer, phoneNumber, caseID)
	if thePlayer and tonumber(phoneNumber) and tonumber(caseID) then
		if exports["global"]:takeMoney(thePlayer, caseCost) then
			mysql:query_free("UPDATE cellphones SET casecolor = '"..tonumber(caseID).."' WHERE number = " .. tonumber(phoneNumber))
		else
			outputChatBox("No puedes permitirte comprar esta funda para tu teléfono.", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("phoneSetCase", true)
addEventHandler("phoneSetCase", root, phoneSetCase)

function phoneHideNumberState(thePlayer, phoneNumber, numberState)
	if thePlayer and tonumber(phoneNumber) then
		if numberState == true then
			hiddenNumber = 0
		else
			hiddenNumber = 1
		end
		
		mysql:query_free("UPDATE cellphones SET hidenumber = '"..tonumber(hiddenNumber).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneHideNumberState", true)
addEventHandler("phoneHideNumberState", root, phoneHideNumberState)

function phoneSetSoundModeState(thePlayer, phoneNumber, numberState)
	if thePlayer and tonumber(phoneNumber) then
		mysql:query_free("UPDATE cellphones SET soundmode = '"..tonumber(numberState).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneSetSoundModeState", true)
addEventHandler("phoneSetSoundModeState", root, phoneSetSoundModeState)

function phoneUpdateApps(thePlayer, phoneNumber, apps)
	if thePlayer and tonumber(phoneNumber) and apps then
		local appsJSON = toJSON(apps)
		
		mysql:query_free("UPDATE cellphones SET apps = '".. mysql:escape_string(appsJSON) .."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneUpdateAppsEvent", true)
addEventHandler("phoneUpdateAppsEvent", root, phoneUpdateApps)

function phoneUpdateContacts(thePlayer, phoneNumber, contacts)
	if thePlayer and tonumber(phoneNumber) and contacts then
		local contactsJSON = toJSON(contacts)
		
		mysql:query_free("UPDATE cellphones SET contacts = '".. mysql:escape_string(contactsJSON) .."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneUpdateContacts", true)
addEventHandler("phoneUpdateContacts", root, phoneUpdateContacts)

function phoneUpdateNotes(thePlayer, phoneNumber, notes)
	if thePlayer and tonumber(phoneNumber) and notes then
		local reversed = table.reverse(notes)
		local notesJSON = toJSON(reversed)
		
		mysql:query_free("UPDATE cellphones SET notes = '".. mysql:escape_string(notesJSON) .."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneUpdateNotes", true)
addEventHandler("phoneUpdateNotes", root, phoneUpdateNotes)

function callANumber(thePlayer, callerNumber, phonedNumber, app)
	if thePlayer and tonumber(callerNumber) and tonumber(phonedNumber) then
		triggerEvent('sendAme', thePlayer, startCallingText)
		if hotlineNumbers[tonumber(phonedNumber)] then	-- is it a faction hotline or something?
			setElementData(thePlayer, "phonecalling", true, true)
			
			exports[""..anticheatRes..""]:changeProtectedElementDataEx(thePlayer, "calling", phonedNumber, false)
			
			triggerClientEvent(thePlayer, "phoneCallShow", thePlayer, thePlayer, phonedNumber)
			routeHotlineCall(thePlayer, tonumber(phonedNumber), tonumber(callerNumber), true, "")
			return
		else -- no, call a player
			local players = getElementsByType("player")
			local phonePlayer = nil
			for _, v in pairs(players) do
				if exports["item-system"]:hasItem(v, 2, tonumber(phonedNumber)) then
					phonePlayer = v
					break
				end
			end
			
			if phonePlayer then
				if getElementData(phonePlayer, "phonecall") or phonePlayer == thePlayer then
					triggerClientEvent(thePlayer, "phoneCallFailed", thePlayer, phonedNumber, "Busy", app)
					return
				end
				
				local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(callerNumber) .. "' LIMIT 1")
				local phonedData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(phonedNumber) .. "' LIMIT 1")
		
				if (phoneData) and (phonedData) then
					local phone1 = mysql:fetch_assoc(phoneData)
					local phone2 = mysql:fetch_assoc(phonedData)
					
					if phone1 and phone2 then
						local phonePower = tonumber(phone2.power)
						local phoneRingtone = tonumber(phone2.ringtone)
						if phonePower == 0 then
							--outputDebugString("Phone is off")
							triggerClientEvent(thePlayer, "phoneCallFailed", thePlayer, phonedNumber, false, app)
							return
						end
						
						local hiddenNumber = tonumber(phone1.hidenumber)
						if hiddenNumber == 1 then
							displaycallerNumber = hiddenNumberText
						else
							displaycallerNumber = callerNumber
						end
						
						if calledphoneRingTone ~= 2 then
							if phone2.soundmode and tonumber(phone2.soundmode) == 3 then
								triggerEvent('sendAme', phonePlayer, startRingingText)
								
								for _,nearbyPlayer in ipairs(exports.global:getNearbyElements(phonePlayer, "player"), 50) do
									--outputDebugString("Ringtone for "..getPlayerName(nearbyPlayer)..".")
									triggerClientEvent(nearbyPlayer, "startRinging", phonePlayer, 1, phoneRingtone)
								end
							elseif phone2.soundmode and tonumber(phone2.soundmode) == 2 then
								triggerClientEvent(phonePlayer, "startRinging", phonePlayer, 1)
							end
						end
						
						setElementData(phonePlayer, phonedNumber..":calling", {caller=thePlayer, number=callerNumber, displayNumber=displaycallerNumber}, true)
						
						if getElementData(phonePlayer, "using:phone") and getElementData(phonePlayer, "using:phone") == tonumber(phonedNumber) then
							triggerClientEvent(phonePlayer, "showNewCall", phonePlayer, thePlayer, callerNumber, displaycallerNumber)
							--outputChatBox(phonePlayer "Test.")
						else
							triggerEvent("requestPhoneDetails", phonePlayer, phonePlayer, tostring(phonedNumber))	
						--	outputChatBox(phonePlayer "Test.")
						end
						
						setElementData(thePlayer, "phonecall", phonePlayer, true)
						setElementData(thePlayer, "phonecall:number", phonedNumber, true)
						setElementData(phonePlayer, "phonecall", thePlayer, true)
						setElementData(phonePlayer, "phonecall:number", callerNumber, true)
						
						local text = phoneIsCallingText
						local callerText = tostring(callerNumber)
						local callerContactName = getContactNameFromNumber(tonumber(phonedNumber), tonumber(callerNumber))
						
						--[[if callerContactName then
							callerText = callerContactName
						else
							callerText = theNumberCallingText..callerText
						end
						text = text:format(callerText, tostring(phonedNumber))
						outputChatBox(text, phonePlayer, 0, 255, 0)]]
					else
						--outputDebugString("Phone doesn't exist in db")
						triggerClientEvent(thePlayer, "phoneCallFailed", thePlayer, phonedNumber, false, app)
						--triggerClientEvent(thePlayer, "phoneCallFailed", thePlayer, phonedNumber, "Neexistuje", app)
					end
				end
			else
				--triggerClientEvent("phoneCallFailed", thePlayer, phonedNumber, false, app)
				triggerClientEvent(thePlayer, "phoneCallFailed", thePlayer, phonedNumber, "No Connection", app)
				return
			end
		end
	end
end
addEvent("callANumber", true)
addEventHandler("callANumber", root, callANumber)

function answerPhoneCall(calledNumber, callNumber, theAnswerer, theCaller)
	if theAnswerer then
		triggerEvent('sendAme', theAnswerer, answerCallText)
		triggerClientEvent(theAnswerer, "phoneCallShow", theAnswerer, theCaller, callNumber)
		setElementData(theAnswerer, calledNumber..":calling", nil, true)
		
		setElementData(theAnswerer, "phonecalling", true, true)
		
		for _,nearbyPlayer in pairs(exports.global:getNearbyElements(theAnswerer, "player"), 10) do
			triggerClientEvent(nearbyPlayer, "stopRinging", theAnswerer)
		end
	end
	if theCaller then
		triggerEvent('sendAme', theCaller, answerCallText)
		
		setElementData(theCaller, "phonecalling", true, true)
		
		triggerClientEvent(theCaller, "phoneCallShow", theCaller, theAnswerer, calledNumber)
	end
end
addEvent("answerPhoneCall", true)
addEventHandler("answerPhoneCall", root, answerPhoneCall)

function endPhoneCall(callEnder, callEnderNumber, otherCallerNumber)
	if isElement(callEnder) and callEnderNumber and otherCallerNumber then		
		setElementData(callEnder, "phonecalling", false, true)
			
		triggerEvent('sendAme', callEnder, endCallText)
		
		triggerClientEvent(callEnder, "phoneCallFailed", callEnder, otherCallerNumber, false, "phone")
		setElementData(callEnder, "phonecall", nil, true)
		setElementData(callEnder, "phonecall:number", nil, true)
		setElementData(callEnder, "calling", nil, true)
		setElementData(callEnder, callEnderNumber..":calling", nil, true)
		setElementData(callEnder, otherCallerNumber..":calling", nil, true)
		
		loudspeakerPhone(callEnder, 0)
		
		if hotlineNumbers[tonumber(otherCallerNumber)] then
			--outputDebugString("It's a hotline")
			return
		end

		--outputDebugString("It's a player")
		local players = getElementsByType("player")
		local otherCaller = nil
		for _, v in pairs(players) do
			if exports["item-system"]:hasItem(v, 2, tonumber(otherCallerNumber)) then
				otherCaller = v
				break
			end
		end
		
		if otherCaller then
			setElementData(otherCaller, "phonecalling", false, true)
			
			-- triggerEvent('sendAme', otherCaller, endCallText)
			
			if getElementData(otherCaller, "using:phone") and tonumber(getElementData(otherCaller, "using:phone")) == tonumber(otherCallerNumber) then
				triggerClientEvent(otherCaller, "phoneCallFailed", otherCaller, callEnderNumber, false, "phone")
			end
			
			setElementData(otherCaller, otherCallerNumber..":calling", nil, true)
			setElementData(otherCaller, callEnderNumber..":calling", nil, true)
			setElementData(otherCaller, "phonecall", nil, true)
			setElementData(otherCaller, "phonecall:number", nil, true)
			setElementData(otherCaller, "calling", nil, true)
			setElementData(otherCaller, "phonecalling", false, true)
			
			loudspeakerPhone(otherCaller, 0)
						
			for _,nearbyPlayer in pairs(exports.global:getNearbyElements(otherCaller, "player"), 10) do
				triggerClientEvent(nearbyPlayer, "stopRinging", otherCaller)
				triggerClientEvent(nearbyPlayer, "stopRinging", callEnder)
			end
		end
	end
end
addEvent("endPhoneCall", true)
addEventHandler("endPhoneCall", root, endPhoneCall)

function outputPhoneCallText(playerWhoTalked, thePlayer, elementName, message)
	-- Nando: apply language system
	local languageslot = getElementData(playerWhoTalked, "languages.current") or 1
	local language = getElementData(playerWhoTalked, "languages.lang" .. languageslot)
	local languagename = call(getResourceFromName("language-system"), "getLanguageName", language)
	
	local loudspeaker = getElementData(thePlayer, "phone:loudspeaker")
	if loudspeaker and tonumber(loudspeaker) == 1 then
		for _, nearbyPlayer in pairs(exports.global:getNearbyElements(thePlayer, "player"), loudspeakerDistance) do
			if nearbyPlayer ~= thePlayer then
				message = call(getResourceFromName("language-system"), "applyLanguage", playerWhoTalked, nearbyPlayer, message, language)
			end
			outputChatBox(""..pTalkText.." "..loudSpeakerText.." [" .. languagename .. "] "..elementName..": "..message.."", nearbyPlayer, 255, 255, 255)
		end
	else
		if playerWhoTalked ~= thePlayer then
			message = call(getResourceFromName("language-system"), "applyLanguage", playerWhoTalked, thePlayer, message, language)
		end
		outputChatBox(""..pTalkText.." [" .. languagename .. "] "..elementName..": "..message.."", thePlayer, 255, 255, 255)
	end
end

function outputPhoneCallActionText(playerWhoTalked, thePlayer, message, r, g, b)
	-- Nando: apply language system
	local languageslot = getElementData(playerWhoTalked, "languages.current") or 1
	local language = getElementData(playerWhoTalked, "languages.lang" .. languageslot)
	local languagename = call(getResourceFromName("language-system"), "getLanguageName", language)
	
	local loudspeaker = getElementData(thePlayer, "phone:loudspeaker")
	if loudspeaker and tonumber(loudspeaker) == 1 then
		for _, nearbyPlayer in pairs(exports.global:getNearbyElements(thePlayer, "player"), loudspeakerDistance) do
			if nearbyPlayer ~= thePlayer then
				message = call(getResourceFromName("language-system"), "applyLanguage", playerWhoTalked, nearbyPlayer, message, language)
			end
			outputChatBox("★ "..pTalkText.." "..loudSpeakerText.." "..message.."", nearbyPlayer, r, g, b)
		end
	else
		if playerWhoTalked ~= thePlayer then
			message = call(getResourceFromName("language-system"), "applyLanguage", playerWhoTalked, thePlayer, message, language)
		end
		outputChatBox("★ "..pTalkText.." "..message.."", thePlayer, r, g, b)
	end
end

function playerQuitCancelCall()
	local phonedPlayer = getElementData(source, "phonecall")
	if phonedPlayer then
		triggerClientEvent(phonedPlayer, "phoneCallFailed", phonedPlayer, "", false, "phone")
		
		triggerEvent('sendAme', caller, endCallText)
	end
end
addEventHandler("onPlayerQuit", root, playerQuitCancelCall)

function phoneInsertCallHistory(theCaller, callerNumber, calledNumber, failType)
	if theCaller and tonumber(callerNumber) then
		local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(callerNumber) .. "' LIMIT 1")
		if (phoneData) then
			local phone = mysql:fetch_assoc(phoneData)
			if phone then
				-- IS IT A HOTLINE?
				if hotlineNumbers[tonumber(calledNumber)] then
					local loadedCallHistory = fromJSON(phone.callhistory)
					if loadedCallHistory then
						local newTotal = tonumber(#loadedCallHistory) + 1
						
						loadedCallHistory[newTotal] = {}
						loadedCallHistory[newTotal].number = calledNumber
						loadedCallHistory[newTotal].hiddennumber = 0
						loadedCallHistory[newTotal].timedate = getRealTime().timestamp
						loadedCallHistory[newTotal].inout = 0
						
						mysql:query_free("UPDATE cellphones SET callhistory = '".. mysql:escape_string(toJSON(loadedCallHistory)) .."' WHERE number = " .. tonumber(callerNumber))
						
						triggerClientEvent(theCaller, "reloadCallHistory", theCaller, callerNumber, toJSON(loadedCallHistory))
					else
						loadedCallHistory = {}
						loadedCallHistory[1] = {}
						loadedCallHistory[1] = {}
						loadedCallHistory[1].number = calledNumber
						loadedCallHistory[1].hiddennumber = 0
						loadedCallHistory[1].timedate = getRealTime().timestamp
						loadedCallHistory[1].inout = 0
						
						mysql:query_free("UPDATE cellphones SET callhistory = '".. mysql:escape_string(toJSON(loadedCallHistory)) .."' WHERE number = " .. tonumber(callerNumber))
						
						triggerClientEvent(theCaller, "reloadCallHistory", theCaller, callerNumber, toJSON(loadedCallHistory))
					end
				else -- no, it's a player.
					local loadedCallHistory = fromJSON(phone.callhistory)
					if loadedCallHistory then
						local newTotal = tonumber(#loadedCallHistory) + 1
						
						loadedCallHistory[newTotal] = {}
						loadedCallHistory[newTotal].number = calledNumber
						loadedCallHistory[newTotal].hiddennumber = 0
						loadedCallHistory[newTotal].timedate = getRealTime().timestamp
						loadedCallHistory[newTotal].inout = 0
						
						mysql:query_free("UPDATE cellphones SET callhistory = '".. mysql:escape_string(toJSON(loadedCallHistory)) .."' WHERE number = " .. tonumber(callerNumber))
						
						triggerClientEvent(theCaller, "reloadCallHistory", theCaller, callerNumber, toJSON(loadedCallHistory))
					else
						loadedCallHistory = {}
						loadedCallHistory[1] = {}
						loadedCallHistory[1] = {}
						loadedCallHistory[1].number = calledNumber
						loadedCallHistory[1].hiddennumber = 0
						loadedCallHistory[1].timedate = getRealTime().timestamp
						loadedCallHistory[1].inout = 0
						
						mysql:query_free("UPDATE cellphones SET callhistory = '"..mysql:escape_string(toJSON(loadedCallHistory)) .."' WHERE number = " .. tonumber(callerNumber))
						
						triggerClientEvent(theCaller, "reloadCallHistory", theCaller, callerNumber, toJSON(loadedCallHistory))
					end

					-- NOW LETS DO IT FOR THE OTHER PLAYER		

					local phoneData2 = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(calledNumber) .. "' LIMIT 1")
					if (phoneData2) then
						local phone2 = mysql:fetch_assoc(phoneData2)
						if phone2 then
							local loadedCallHistory2 = fromJSON(phone2.callhistory)
							if loadedCallHistory2 then
								local newTotal = tonumber(#loadedCallHistory2) + 1
								
								loadedCallHistory2[newTotal] = {}
								loadedCallHistory2[newTotal].number = callerNumber
								loadedCallHistory2[newTotal].hiddennumber = 0
								loadedCallHistory2[newTotal].timedate = getRealTime().timestamp
								loadedCallHistory2[newTotal].inout = 1
								
								mysql:query_free("UPDATE cellphones SET callhistory = '".. mysql:escape_string(toJSON(loadedCallHistory2)) .."' WHERE number = " .. tonumber(calledNumber))
							else
								loadedCallHistory2 = {}
								loadedCallHistory2[1] = {}
								loadedCallHistory2[1] = {}
								loadedCallHistory2[1].number = callerNumber
								loadedCallHistory2[1].hiddennumber = 0
								loadedCallHistory2[1].timedate = getRealTime().timestamp
								loadedCallHistory2[1].inout = 1
								
								mysql:query_free("UPDATE cellphones SET callhistory = '".. mysql:escape_string(toJSON(loadedCallHistory2)) .."' WHERE number = " .. tonumber(calledNumber))
							end
						end
					end
					
					local players = getElementsByType("player")
					local phoneReceiver = nil
					for _, v in pairs(players) do
						if exports["item-system"]:hasItem(v, 2, tonumber(calledNumber)) then
							phoneReceiver = v
							break
						end
					end
					
					-- return to this later
					--sendPhoneNotification(calledNumber, 6 {contact=callerNumber})
					
					if phoneReceiver then										
						if getElementData(phoneReceiver, "using:phone") and tonumber(getElementData(phoneReceiver, "using:phone")) == tonumber(calledNumber) then
							if loadedCallHistory2 then
								triggerClientEvent(phoneReceiver, "reloadCallHistory", phoneReceiver, calledNumber, toJSON(loadedCallHistory2))
							end
						end
					end
				end
			end
		end
	end
end
addEvent("phoneInsertCallHistory", true)
addEventHandler("phoneInsertCallHistory", root, phoneInsertCallHistory)

function phoneWipeCallHistory(thePlayer, playerNumber)
	if thePlayer and tonumber(playerNumber) then
		local loadedCallHistory = {}
		mysql:query_free("UPDATE cellphones SET callhistory = '".. toJSON(loadedCallHistory) .."' WHERE number = " .. tonumber(playerNumber))
	end
end
addEvent("phoneWipeCallHistory", true)
addEventHandler("phoneWipeCallHistory", root, phoneWipeCallHistory)

function authorizeWallpaper(thePlayer, newURL, redColor, blueColor, greenColor)
	if thePlayer and newURL and redColor and blueColor and greenColor then
		local urlGood = false
		local redColorGood = false
		local blueColorGood = false
		local greenColorGood = false
	
		if string.len(newURL) > 0 then
			if isURLValid(newURL) then
				urlGood = true
			else
				urlGood = false
			end
		else
			urlGood = false
		end
		
		if tonumber(redColor) then
			if tonumber(redColor) > -1 and tonumber(redColor) < 256 then
				redColorGood = true
			else
				redColorGood = false
			end
		else
			redColorGood = false
		end
		
		if tonumber(blueColor) then
			if tonumber(blueColor) > -1 and tonumber(blueColor) < 256 then
				blueColorGood = true
			else
				blueColorGood = false
			end
		else
			blueColorGood = false
		end
		
		if tonumber(greenColor) then
			if tonumber(greenColor) > -1 and tonumber(greenColor) < 256 then
				greenColorGood = true
			else
				greenColorGood = false
			end
		else
			greenColorGood = false
		end
		
		triggerClientEvent(thePlayer, "sendBackWallpaperAuth", thePlayer, urlGood, redColorGood, blueColorGood, greenColorGood)
	end
end
addEvent("authorizeWallpaper", true)
addEventHandler("authorizeWallpaper", root, authorizeWallpaper)

function phoneUploadNewWallpaper(thePlayer, playerNumber, newURL, redColor, blueColor, greenColor)
	if thePlayer and tonumber(playerNumber) then
		local textColor = {
			["red"] = redColor,
			["green"] = redColor,
			["blue"] = redColor,
		}
		
		mysql:query_free("UPDATE cellphones SET wallpaper = '"..tonumber(customWallpaperID).."', customwallpaper = '".. mysql:escape_string(newURL) .."', customcolor = '"..toJSON(textColor).."' WHERE number = " .. tonumber(playerNumber))
	end
end
addEvent("phoneUploadNewWallpaper", true)
addEventHandler("phoneUploadNewWallpaper", root, phoneUploadNewWallpaper)

function getRandomPhoneNumber()
	itemValue = false
	local attempts = 0
	while true do
		-- generate a larger phone number if we're totally out of numbers and/or too lazy to perform more than 20+ checks.
		attempts = attempts + 1
		itemValue = math.random(311111, attempts < 20 and 899999 or 8999999)

		local mysqlQ = mysql:query("SELECT `number` FROM `cellphones` WHERE `number` = '" .. itemValue .. "'")
		if mysql:num_rows(mysqlQ) == 0 then
			mysql:free_result(mysqlQ)
			break
		end
		mysql:free_result(mysqlQ)
	end
	
	return itemValue
end