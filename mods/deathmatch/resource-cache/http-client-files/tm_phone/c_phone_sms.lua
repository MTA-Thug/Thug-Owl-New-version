--NEW MESSAGE APP START
function phoneAppNewMessage(forceNumber)
	if not loadedMessages then
		loadedMessages = {}
	end
	
	setupPhoneApp("newmessage")

	phoneGUI.label["messageslabel"] = dgsCreateLabel(20*scaleRatio, 35, dxGetTextWidth(newMessageText, 0.8, phoneBigBoldFont), 10, newMessageText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["messageslabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["messageslabel"], phoneBigBoldFont)
	
	phoneGUI.label["numberlabel"] = dgsCreateLabel(5, 70, dxGetTextWidth(phoneNumberMessageText, 0.825, phoneSmallFont), 10, phoneNumberMessageText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetFont(phoneGUI.label["numberlabel"], phoneSmallFont)
	dgsSetProperty(phoneGUI.label["numberlabel"], "textColor", tocolor(0, 0, 0, 175))
	phoneGUI.label["numbererror"] = dgsCreateLabel(80, 70, 50, 10, "", false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["numbererror"], "textColor", tocolor(255, 0, 0, 175))
	dgsSetFont(phoneGUI.label["numbererror"], phoneFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(12, 60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	phoneGUI.edit["numberedit"] = dgsCreateEdit(0, 85, phoneWidth, 30, "", false, phoneGUI.image["phonewallpaper"])
	dgsEditSetMaxLength(phoneGUI.edit["numberedit"], 6)
	dgsEditSetTextFilter(phoneGUI.edit["numberedit"], "%D")
	
	phoneGUI.image["seperator"] = dgsCreateImage(12, 125, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	if forceNumber then
		dgsSetText(phoneGUI.edit["numberedit"], tonumber(forceNumber))
	end
	
	phoneGUI.image["seperator"] = dgsCreateImage(12, 360, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	phoneGUI.edit["messageedit"] = dgsCreateMemo(0, 370, phoneWidth, 40, "", false, phoneGUI.image["phonewallpaper"])
	--dgsSetProperty(phoneGUI.edit["messageedit"], "textColor", tocolor(0, 0, 0, 150))
	dgsSetFont(phoneGUI.edit["messageedit"], phoneFont)
	dgsMemoSetWordWrapState(phoneGUI.edit["messageedit"], 2)
	
	phoneGUI.image["sendmessage"] = dgsCreateButton(phoneWidth-homeIconSize-5*scaleRatio, 420, homeIconSize, homeIconSize, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/send.png", ":tm_phone/files/icons/send.png", ":tm_phone/files/icons/send.png")
	addEventHandler("onDgsMouseClickDown", phoneGUI.image["sendmessage"], function()
		if source == phoneGUI.image["sendmessage"] then
			local text = dgsGetText(phoneGUI.edit["messageedit"])
			if string.len(text) == 0 then return end
			
			local newNumber = dgsGetText(phoneGUI.edit["numberedit"])
			if tonumber(newNumber) and string.len(newNumber) > 5 then
				triggerServerEvent("phoneSendTextMessage", localPlayer, localPlayer, currentPhoneNumber, newNumber, text)
			else
				dgsSetText(phoneGUI.label["numbererror"], "(Invalid)")
				
				setTimer(function()
					if isElement(phoneGUI.label["numbererror"]) then
						dgsSetText(phoneGUI.label["numbererror"], "")
					end
				end, 3000, 1)
			end
		end
	end)
end
--NEW MESSAGE APP END 

function sendBackNumberError()
	if phoneGUI.label["numbererror"] and isElement(phoneGUI.label["numbererror"]) then
		dgsSetText(phoneGUI.label["numbererror"], "(Invalid)")
					
		setTimer(function()
			if phoneGUI.label["numbererror"] and isElement(phoneGUI.label["numbererror"]) then
				dgsSetText(phoneGUI.label["numbererror"], "")
			end
		end, 3000, 1)
	end
end
addEvent("sendBackNumberErrorEvent", true)
addEventHandler("sendBackNumberErrorEvent", root, sendBackNumberError)

local sortfnc = [[
	local arg = {...}
	local a = arg[1]
	local b = arg[2]
	local column = dgsElementData[self].sortColumn
	local texta,textb = a[column][1],b[column][1]
	return textb < texta
]] 

--MESSAGES APP START
function phoneAppMessages()
	setupPhoneApp("messages")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 90*scaleRatio, dxGetTextWidth(messagesTitleText, 0.8, phoneBigBoldFont), 10, messagesTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["createmessage"] = dgsCreateButton(phoneWidth-iconSize/2-20*scaleRatio, 88*scaleRatio, iconSize/2, iconSize/2, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/edit.png", ":tm_phone/files/icons/edit.png", ":tm_phone/files/icons/edit.png")
	addEventHandler("onDgsMouseClickDown", phoneGUI.image["createmessage"], function()
		if source == phoneGUI.image["createmessage"] then
			phoneAppNewMessage()
		end
	end)
	dgsSetProperty(phoneGUI.image["createmessage"],"color",{tocolor(0, 0, 0, 255),tocolor(249,139,6,150),tocolor(249,139,6, 100)})
	
	phoneGUI.gridlist["messagesgridlist"] = dgsCreateGridList(0, 130*scaleRatio, phoneWidth, 525*scaleRatio, false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.gridlist["messagesgridlist"], phoneFont)
	dgsGridListAddColumn(phoneGUI.gridlist["messagesgridlist"], "", 0.9)
	dgsGridListAddColumn(phoneGUI.gridlist["messagesgridlist"], "", 0.1)
	dgsGridListAddColumn(phoneGUI.gridlist["messagesgridlist"], "", 0)
	dgsSetFont(phoneGUI.gridlist["messagesgridlist"], phoneFont)
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"],"leading", 15)
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "bgColor", tocolor(0, 0, 0, 20))
	--dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "rowTextColor", tocolor(0, 0, 0, 150))
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(249,139,6, 80), tocolor(249,139,6, 100)})
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "rowHeight", 45)
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["messagesgridlist"], "rowTextSize", {0.8, 0.8})
	
	dgsGridListSetSortFunction(phoneGUI.gridlist["messagesgridlist"],sortfnc) -- set and load the sorting function
	dgsGridListSetSortColumn(phoneGUI.gridlist["messagesgridlist"], 3)

	if loadedMessages and type(loadedMessages) == "table" then
		for i, v in pairs(loadedMessages) do
			local row = dgsGridListAddRow(phoneGUI.gridlist["messagesgridlist"])
			
			if loadedContacts and loadedContacts[tostring(i)] then
				dgsGridListSetItemText(phoneGUI.gridlist["messagesgridlist"], row, 1, loadedContacts[tostring(i)].name.." - "..v[#v].sms)
			else
				dgsGridListSetItemText(phoneGUI.gridlist["messagesgridlist"], row, 1, i.." - "..v[#v].sms)
			end		
			dgsGridListSetItemData(phoneGUI.gridlist["messagesgridlist"], row, 1, i)
			dgsGridListSetItemText(phoneGUI.gridlist["messagesgridlist"], row, 3, tonumber(v[#v].id))
		end
		
		addEventHandler( "onDgsGridListSelect", phoneGUI.gridlist["messagesgridlist"], function(current, currentcolumn, previous, previouscolumn)
			if current ~= -1 then
				local textNumber = dgsGridListGetItemData(phoneGUI.gridlist["messagesgridlist"], current, 1)
				phoneOpenMessage(textNumber)
			end
		end, false)
	end
end
--MESSAGES APP END

--OPEN MESSAGE START
function phoneOpenMessage(phoneNumber)	
	--if currentApp == "messages" or currentApp == "openmessage" or currentApp == "newmessage" or currentApp == "contacts" then		
		setupPhoneApp("openmessage")
		
		openPhoneNumber = phoneNumber
		
		if loadedContacts and loadedContacts[tostring(phoneNumber)] then
			contactName = loadedContacts[tostring(phoneNumber)].name
		else
			contactName = phoneNumber
		end
		
		phoneGUI.label["messageslabel"] = dgsCreateLabel(20*scaleRatio, 65*scaleRatio, dxGetTextWidth(contactName, 0.8, phoneBigBoldFont), 10, contactName, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
		dgsSetProperty(phoneGUI.label["messageslabel"], "textColor", pageTitleColor)
		dgsSetFont(phoneGUI.label["messageslabel"], phoneBigBoldFont)
		
		phoneGUI.image["deletemessages"] = dgsCreateButton(phoneWidth-iconSize/2-20*scaleRatio, 48*scaleRatio, iconSize/2, iconSize/2, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/delete.png", ":tm_phone/files/icons/delete.png", ":tm_phone/files/icons/delete.png")
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["deletemessages"], function()
			if source == phoneGUI.image["deletemessages"] then
				loadedMessages[tonumber(phoneNumber)] = nil
				triggerServerEvent("phoneSaveTextMessages", localPlayer, localPlayer, currentPhoneNumber, phoneNumber)
				phoneAppMessages()
			end
		end)
		dgsSetProperty(phoneGUI.image["deletemessages"],"color",{tocolor(0, 0, 0, 255),tocolor(249,139,6,150),tocolor(249,139,6, 100)})
		
		phoneGUI.image["seperator"] = dgsCreateImage(0, 100*scaleRatio, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
		dgsCenterElement(phoneGUI.image["seperator"], false, true)
		
		phoneGUI.scrollpane["messagescroll"] = dgsCreateScrollPane(0, 105*scaleRatio, phoneWidth, 515*scaleRatio, false, phoneGUI.image["phonewallpaper"])
		dgsSetProperty(phoneGUI.scrollpane["messagescroll"], "scrollBarThick", 0)
		dgsCenterElement(phoneGUI.scrollpane["messagescroll"], false, true)
		
		local contactMessages = loadedMessages[tostring(phoneNumber)]
		local currentY = 15*scaleRatio
		
		if contactMessages then
			for k, v in pairs(contactMessages) do			
				local bgHeight = 0
				
				if tonumber(contactMessages[k].receiver_number) == tonumber(currentPhoneNumber) then -- received
					phoneGUI.image["msg"..k.."bg"] = dgsCreateImage(phoneWidth-(phoneWidth-(35*scaleRatio)), 0+currentY, phoneWidth-(30*scaleRatio), bgHeight, "files/wallpapers/messagebg.png", false, phoneGUI.scrollpane["messagescroll"], tocolor(190,190,190,255))
					dgsSetProperty(phoneGUI.image["msg"..k.."bg"], "changeOrder", false)
					
					phoneGUI.image["msg"..k.."point"] = dgsCreateImage(5*scaleRatio, -15*scaleRatio, 16*scaleRatio, 16*scaleRatio, "files/wallpapers/messagepoint.png", false, phoneGUI.image["msg"..k.."bg"], tocolor(190,190,190,255))
					dgsSetProperty(phoneGUI.image["msg"..k.."point"], "changeOrder", false)
					
					phoneGUI.label["msg"..k] = dgsCreateLabel(0, 3*scaleRatio, phoneWidth-(40*scaleRatio), bgHeight, tostring(contactMessages[k].sms), false, phoneGUI.image["msg"..k.."bg"], false, 0.8, 0.8)
					dgsCenterElement(phoneGUI.label["msg"..k], false, true)
					
					dgsSetFont(phoneGUI.label["msg"..k], phoneFont)
					dgsSetProperty(phoneGUI.label["msg"..k], "textColor", tocolor(0, 0, 0))
					dgsSetProperty(phoneGUI.label["msg"..k], "clip", false)
					dgsLabelSetHorizontalAlign(phoneGUI.label["msg"..k], "left")
					dgsSetProperty(phoneGUI.label["msg"..k], "wordBreak", true)
					
					local textWidth, textHeight = dgsLabelGetTextSize(phoneGUI.label["msg"..k])
					bgHeight = bgHeight + (textHeight + 6*scaleRatio)
					
					dgsSetSize(phoneGUI.image["msg"..k.."bg"], phoneWidth-(40*scaleRatio), textHeight + 6*scaleRatio)
					
					phoneGUI.label["msglabel"] = dgsCreateLabel(phoneWidth-(40*scaleRatio)-50, 0+bgHeight, 50, 10, receivedMessageText, false, phoneGUI.image["msg"..k.."bg"], false, 0.7, 0.7)
					dgsSetProperty(phoneGUI.label["msglabel"], "textColor", tocolor(0, 0, 0, 255))
					dgsSetFont(phoneGUI.label["msglabel"], phoneFont)
					dgsLabelSetHorizontalAlign(phoneGUI.label["msglabel"], "right")
					
					phoneGUI.label["msglabeldate"] = dgsCreateLabel(0, 0+bgHeight, 50, 10, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.image["msg"..k.."bg"], false, 0.7, 0.7)
					dgsSetProperty(phoneGUI.label["msglabeldate"], "textColor", tocolor(0, 0, 0, 255))
					dgsSetFont(phoneGUI.label["msglabeldate"], phoneFont)
				else -- sent					
					phoneGUI.image["msg"..k.."bg"] = dgsCreateImage(5*scaleRatio, 0+currentY, phoneWidth-(30*scaleRatio), bgHeight, "files/wallpapers/messagebg.png", false, phoneGUI.scrollpane["messagescroll"], tocolor(220,220,220,255))
					dgsSetProperty(phoneGUI.image["msg"..k.."bg"], "changeOrder", false)
					
					phoneGUI.image["msg"..k.."point"] = dgsCreateImage(5*scaleRatio, -15*scaleRatio, 16*scaleRatio, 16*scaleRatio, "files/wallpapers/messagepoint.png", false, phoneGUI.image["msg"..k.."bg"], tocolor(220,220,220,255))
					dgsSetProperty(phoneGUI.image["msg"..k.."point"], "changeOrder", false)
					
					phoneGUI.label["msg"..k] = dgsCreateLabel(0, 3*scaleRatio, phoneWidth-(40*scaleRatio), bgHeight, tostring(contactMessages[k].sms), false, phoneGUI.image["msg"..k.."bg"], false, 0.8, 0.8)
					dgsCenterElement(phoneGUI.label["msg"..k], false, true)
					
					dgsSetFont(phoneGUI.label["msg"..k], phoneFont)
					dgsSetProperty(phoneGUI.label["msg"..k], "textColor", tocolor(0, 0, 0))
					dgsSetProperty(phoneGUI.label["msg"..k], "clip", false)
					dgsLabelSetHorizontalAlign(phoneGUI.label["msg"..k], "left")
					dgsSetProperty(phoneGUI.label["msg"..k], "wordBreak", true)
					
					local textWidth, textHeight = dgsLabelGetTextSize(phoneGUI.label["msg"..k])
					bgHeight = bgHeight + (textHeight + 6*scaleRatio)
					
					dgsSetSize(phoneGUI.image["msg"..k.."bg"], phoneWidth-(40*scaleRatio), textHeight + 6*scaleRatio)
					
					phoneGUI.label["msglabel"] = dgsCreateLabel(0, 0+bgHeight, 50, 10, sentMessageText, false, phoneGUI.image["msg"..k.."bg"], false, 0.7, 0.7)
					dgsSetProperty(phoneGUI.label["msglabel"], "textColor", tocolor(0, 0, 0, 255))
					dgsSetFont(phoneGUI.label["msglabel"], phoneFont)
					
					phoneGUI.label["msglabeldate"] = dgsCreateLabel(phoneWidth-(40*scaleRatio)-50, 0+bgHeight, 50, 10, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.image["msg"..k.."bg"], false, 0.7, 0.7)
					dgsSetProperty(phoneGUI.label["msglabeldate"], "textColor", tocolor(0, 0, 0, 255))
					dgsSetFont(phoneGUI.label["msglabeldate"], phoneFont)
					dgsLabelSetHorizontalAlign(phoneGUI.label["msglabeldate"], "right")
				end
				
				currentY = currentY + (bgHeight + 35*scaleRatio)
			end
			
			phoneGUI.image["seperator"] = dgsCreateImage(0, 625*scaleRatio, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
			dgsCenterElement(phoneGUI.image["seperator"], false, true)
			
			if not noReplyNumbers[tonumber(phoneNumber)] then
				phoneGUI.edit["messageedit"] = dgsCreateMemo(5*scaleRatio, 630*scaleRatio, phoneWidth-10*scaleRatio, 40*scaleRatio, "", false, phoneGUI.image["phonewallpaper"])
				--dgsSetProperty(phoneGUI.edit["messageedit"], "textColor", tocolor(0, 0, 0, 150))
				dgsSetFont(phoneGUI.edit["messageedit"], phoneFont)
				dgsMemoSetWordWrapState(phoneGUI.edit["messageedit"],2)
				
				phoneGUI.image["sendmessage"] = dgsCreateButton(phoneWidth-homeIconSize-5*scaleRatio, 675*scaleRatio, homeIconSize/1.25, homeIconSize/1.25, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/send.png", ":tm_phone/files/icons/send.png", ":tm_phone/files/icons/send.png")
				addEventHandler("onDgsMouseClickDown", phoneGUI.image["sendmessage"], function()
					local text = dgsGetText(phoneGUI.edit["messageedit"])
					if string.len(text) == 0 then return end
					
					triggerServerEvent("phoneSendTextMessage", localPlayer, localPlayer, currentPhoneNumber, phoneNumber, text, loadedMessages)
					phoneOpenMessage(phoneNumber)
				end, false)
			else
				noReplyText = "You are unable to\nreply to this number."
				phoneGUI.label["noreplylabel"] = dgsCreateLabel(0, 630*scaleRatio, phoneWidth, 60*scaleRatio, noReplyText, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.label["noreplylabel"], "textColor", tocolor(30, 30, 30))
				dgsSetProperty(phoneGUI.label["noreplylabel"], "wordBreak", true)
				dgsSetProperty(phoneGUI.label["noreplylabel"], "clip", true)
				dgsCenterElement(phoneGUI.label["noreplylabel"], false, true)
				dgsLabelSetHorizontalAlign(phoneGUI.label["noreplylabel"], "center")
			end
		end
		
		setTimer(function()
			dgsScrollPaneSetVerticalScrollPosition(phoneGUI.scrollpane["messagescroll"], 100)
		end, 50, 1)
	--end
end

function updateTextMessages(newMessages, forceNumber)
	loadedMessages = newMessages
	
	if currentApp == "messages" then
		phoneAppMessages()
	elseif currentApp == "openmessage" then
		if tonumber(openPhoneNumber) == tonumber(forceNumber) then
			phoneOpenMessage(forceNumber)
		end
	elseif currentApp == "newmessage" then
		phoneOpenMessage(forceNumber)
	end
end
addEvent("updateTextMessagesEvent", true)
addEventHandler("updateTextMessagesEvent", root, updateTextMessages)
--OPEN MESSAGE END

function gotMessagesFromNumber(theNumber)
	local gotMessages = false
	
	if loadedMessages and loadedMessages[tostring(theNumber)] then
		for k, v in pairs(loadedMessages[tostring(theNumber)]) do
			if tonumber(v.sender_number) == tonumber(theNumber) or tonumber(v.receiver_number) == tonumber(theNumber) then
				gotMessages = true
				break
			end
		end
	end
	
	return gotMessages
end
