function sendPhoneNotification(phoneNumber, app, data)
	if tonumber(phoneNumber) then
		local phoneData = mysql:query("SELECT * FROM cellphones WHERE number='" .. mysql:escape_string(phoneNumber) .. "' LIMIT 1")
		if (phoneData) then
			local phone = mysql:fetch_assoc(phoneData)
			if phone then
				local players = getElementsByType("player")
				local phonePlayer = nil
				for _, v in pairs(players) do
					if exports["item-system"]:hasItem(v, 2, tonumber(phoneNumber)) then
						phonePlayer = v
						break
					end
				end
				
				if phonePlayer then
					if getElementData(phonePlayer, "using:phone") and tonumber(getElementData(phonePlayer, "using:phone")) == tonumber(phoneNumber) then -- player has this phone in his hand
						triggerClientEvent(phonePlayer, "sendPhoneNotificationEvent", phonePlayer, app, phoneNumber, data)
					else -- player does not have the phone in his hand
						-- maybe do some offline storage here? we will see.
					end
				end
			end
		end
	else -- phone number is not a number, so we will just send it to everybody :)
		local players = getElementsByType("player")
		if players then
			for _, p in pairs(players) do
				--if getElementData(p, "using:phone") and getElementData(p, "using:phone") and tonumber(getElementData(p, "using:phone")) == tonumber(phoneNumber) then
				if getElementData(p, "using:phone") and getElementData(p, "using:phone") then
					triggerClientEvent(p, "sendPhoneNotificationEvent", p, app, false, data)
				end
			end
		end
	end
end