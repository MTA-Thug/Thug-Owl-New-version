function getSmsForNumber(owner)
	local smsData = mysql:query("SELECT * FROM cellphones_sms WHERE owner='" .. mysql:escape_string(owner) .. "'")
	local newSms = {}
	if (mysql:num_rows(smsData) > 0) then
		local i = 1
		while true do
			local row = mysql:fetch_assoc(smsData)
			if not row then break end
			
			local contactNumber = false
			if tonumber(row.sender_number) ~= tonumber(owner) then
				contactNumber = row.sender_number
			else
				contactNumber = row.receiver_number
			end
			
			if not newSms[contactNumber] then newSms[contactNumber] = {} end
			
			newSms[contactNumber][#newSms[contactNumber]+1] = row
		end
	end
	
	return newSms
end

function phoneSaveTextMessage(thePlayer, phoneNumber, otherNumber)
	if thePlayer and tonumber(phoneNumber) and tonumber(otherNumber) then
		if mysql:query_free("DELETE FROM cellphones_sms WHERE (owner = "..tonumber(phoneNumber).." AND receiver_number = "..tonumber(otherNumber)..") OR (owner = "..tonumber(phoneNumber).." AND sender_number = "..tonumber(otherNumber)..")") then
			-- phoneNumber is the number of the phone to delete from
			-- otherNumber is the number of which all texts are being deleted for
			
			triggerClientEvent(thePlayer, "updateTextMessagesEvent", thePlayer, getSmsForNumber(phoneNumber))
		end
	end
end
addEvent("phoneSaveTextMessages", true)
addEventHandler("phoneSaveTextMessages", root, phoneSaveTextMessage)

function phoneSendTextMessageFunction(thePlayer, phoneNumber, textNumber, message)
	if thePlayer and tonumber(phoneNumber) then
		local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(textNumber) .. "' LIMIT 1")
		if (phoneData) then
			local phone = mysql:fetch_assoc(phoneData)
			if phone then
				mysql:query_free("INSERT INTO cellphones_sms (`timedate`, `owner`, `sender_number`, `receiver_number`, `sms`) VALUES ('"..getRealTime().timestamp.."', '".. mysql:escape_string(phoneNumber) .."', '".. mysql:escape_string(phoneNumber) .."', '".. mysql:escape_string(textNumber) .."', '".. mysql:escape_string(message) .."')")
				mysql:query_free("INSERT INTO cellphones_sms (`timedate`, `owner`, `sender_number`, `receiver_number`, `sms`) VALUES ('"..getRealTime().timestamp.."', '".. mysql:escape_string(textNumber) .."', '".. mysql:escape_string(phoneNumber) .."', '".. mysql:escape_string(textNumber) .."', '".. mysql:escape_string(message) .."')")
				
				local phonePower = tonumber(phone.power)

				if getElementData(thePlayer, "using:phone") and tonumber(getElementData(thePlayer, "using:phone")) == tonumber(phoneNumber) then
					triggerClientEvent(thePlayer, "updateTextMessagesEvent", thePlayer, getSmsForNumber(phoneNumber), textNumber)	
				end
				
				triggerEvent('sendAme', thePlayer, sendTextMessageText)
				
				local players = getElementsByType("player")
				local phonePlayer = nil
				for _, v in pairs(players) do
					if exports["item-system"]:hasItem(v, 2, tonumber(textNumber)) then
						phonePlayer = v
						break
					end
				end
				
				if phonePlayer then
					if phonePower ~= 0 then
						if phone.soundmode and tonumber(phone.soundmode) == 3 then
							triggerEvent('sendAme', phonePlayer, receiveTextMessageText)
					
							triggerClientEvent(phonePlayer, "playMessageTone", phonePlayer, tonumber(phone.messagetone))
						elseif phone.soundmode and tonumber(phone.soundmode) == 2 then
							triggerClientEvent(phonePlayer, "playMessageTone", phonePlayer)
						end
					end	
				
					--if phonePlayer and phonePlayer ~= thePlayer then
					if phonePlayer then
						if getElementData(phonePlayer, "using:phone") and tonumber(getElementData(phonePlayer, "using:phone")) == tonumber(textNumber) then
							--outputDebugString("player has phone in hand, reload his messages")
							sendPhoneNotification(textNumber, 7, {contact=phoneNumber, text=message})
							
							triggerClientEvent(phonePlayer, "updateTextMessagesEvent", phonePlayer, getSmsForNumber(textNumber), phoneNumber)
						else
							if phonePower ~= 0 then
								triggerEvent('sendAme', phonePlayer, "recibe un SMS.")
								outputChatBox("[CELULAR][SMS] Número: "..phoneNumber..", Mensaje: "..message.."", phonePlayer, 118, 197, 110)
							end 
							--outputDebugString("player isn't holding his phone, don't need to reload his messages")
						end
					end
				end
			else
				triggerClientEvent(thePlayer, "sendBackNumberErrorEvent", thePlayer)
			end
		end
	end
end
addEvent("phoneSendTextMessage", true)
addEventHandler("phoneSendTextMessage", root, phoneSendTextMessageFunction)

function phoneSendNPCTextMessage(phoneNumber, sentNumber, message)
	if tonumber(phoneNumber) and message then
		local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(phoneNumber) .. "' LIMIT 1")
		if (phoneData) then
			local phone = mysql:fetch_assoc(phoneData)
			if phone then
				mysql:query_free("INSERT INTO cellphones_sms (`timedate`, `owner`, `sender_number`, `receiver_number`, `sms`) VALUES ('"..getRealTime().timestamp.."', '".. mysql:escape_string(phoneNumber) .."', '".. mysql:escape_string(sentNumber) .."', '".. mysql:escape_string(phoneNumber) .."', '".. mysql:escape_string(message) .."')")
				
				local phonePower = tonumber(phone.power)

				local players = getElementsByType("player")
				local phonePlayer = nil
				for _, v in pairs(players) do
					if exports["item-system"]:hasItem(v, 2, tonumber(phoneNumber)) then
						phonePlayer = v
						break
					end
				end
				
				if phonePlayer then
					if phonePower ~= 0 then
						if phone.soundmode and tonumber(phone.soundmode) == 3 then
							triggerEvent('sendAme', phonePlayer, receiveTextMessageText)
					
							triggerClientEvent(phonePlayer, "playMessageTone", phonePlayer, tonumber(phone.messagetone))
						elseif phone.soundmode and tonumber(phone.soundmode) == 2 then
							triggerClientEvent(phonePlayer, "playMessageTone", phonePlayer)
						end
					end	
				
					--if phonePlayer and phonePlayer ~= thePlayer then
					if phonePlayer then
						if getElementData(phonePlayer, "using:phone") and tonumber(getElementData(phonePlayer, "using:phone")) == tonumber(phoneNumber) then
							--outputDebugString("player has phone in hand, reload his messages")
							sendPhoneNotification(phoneNumber, 7, {contact=sentNumber, text=message})
							
							triggerClientEvent(phonePlayer, "updateTextMessagesEvent", phonePlayer, getSmsForNumber(phoneNumber), sentNumber)
						else
							if phonePower ~= 0 then
								triggerEvent('sendAme', phonePlayer, "recibe un SMS.")
								outputChatBox("[CELULAR][SMS] Número: "..sentNumber..", Mensaje: "..message.."", phonePlayer, 118, 197, 110)
							end 
							--outputDebugString("player isn't holding his phone, don't need to reload his messages")
						end
					end
				end
			else
				if thePlayer and isElement(thePlayer) then
					triggerClientEvent(thePlayer, "sendBackNumberErrorEvent", thePlayer)
				end
			end
		end
	end
end
addEvent("phoneSendNPCTextMessageEvent", true)
addEventHandler("phoneSendNPCTextMessageEvent", root, phoneSendNPCTextMessage)