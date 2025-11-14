local currentNotification = false
local currentNotificationTimer = false
local currentNotificationSound = false

if not dgsEasingFunctionExists("colorChange") then
	dgsAddEasingFunction("colorChange",[[
	--Predefined variable
	-- progress: from 0 to 1 , indicates the progress of the whole animation
	-- setting: a table {propertyName,targetValue,initialValue}
	-- self: the dgs element
	-- propertyTable: property table of the dgs element
		local _b,_g,_r,_a = bitExtract(setting[3],0,8),bitExtract(setting[3],8,8),bitExtract(setting[3],16,8),bitExtract(setting[3],24,8)
		local b,g,r,a = bitExtract(setting[2],0,8),bitExtract(setting[2],8,8),bitExtract(setting[2],16,8),bitExtract(setting[2],24,8)
		return tocolor(_r+(r-_r)*progress,_g+(g-_g)*progress,_b+(b-_b)*progress,_a+(a-_a)*progress)
	]])
end


function createPhoneNotification(app, number, details)
	if phoneShowing then
		if app ~= 7 then -- not messages
			if currentSoundMode == 3 then
				currentNotificationSound = playSound("files/notification.wav")
			end
		else
			if openPhoneNumber and details and details.contact and tonumber(details.contact) == tonumber(openPhoneNumber) then
				--outputDebugString("da fuck, "..details.contact.."")
				return
			end
		end
		
		if number and number ~= currentPhoneNumber then
			return
		end
		
		if currentApp == string.lower(app) then		
			return
		end
		
		if currentNotification then
			if isElement(currentNotification) then
				destroyElement(currentNotification) 
			end
			if currentNotificationTimer and isTimer(currentNotificationTimer) then
				killTimer(currentNotificationTimer)
			end
			currentNotification = false
		end
		
		currentNotification = dgsCreateImage(0, 35, (phoneWidth) - 15, 60, "files/notification.png", false, phoneGUI.image["phoneframe"], tocolor(150, 150, 150, 0))  --Apply it to the dgs image
		addEventHandler("onDgsMouseClickDown", currentNotification, function()
			if source == currentNotification or source == phoneGUI.label["not-applabel"] or source == phoneGUI.label["not-title"] or source == phoneGUI.label["not-text"] or source == phoneGUI.image["not-appicon"] then
				if currentNotification and isElement(currentNotification) then
					destroyElement(currentNotification)

					if app == 7 and details.contact then -- messages
						phoneOpenMessage(details.contact)
					elseif app == 13 then -- marketplace
						phoneAppAdverts()
					elseif app == 17 then -- news
						phoneAppNews()
					end
				end
			end
		end)
		
		phoneGUI.label["not-applabel"] = dgsCreateLabel(25, 5, 150, 15, phoneButtons[app].displayName or "Unknown", false, currentNotification)
		dgsLabelSetHorizontalAlign(phoneGUI.label["not-applabel"], "left")
		dgsSetFont(phoneGUI.label["not-applabel"], phoneFont)
		dgsSetProperty(phoneGUI.label["not-applabel"], "textSize", {0.85, 0.85})
		dgsSetProperty(phoneGUI.label["not-applabel"], "textColor", tocolor(40,40,40, 0))
		
		phoneGUI.label["not-title"] = dgsCreateLabel(5, 25, 150, 15, details.line1, false, currentNotification)
		dgsLabelSetHorizontalAlign(phoneGUI.label["not-applabel"], "left")
		dgsSetFont(phoneGUI.label["not-title"], phoneFont)
		dgsSetProperty(phoneGUI.label["not-title"], "textSize", {0.65, 0.65})
		dgsSetProperty(phoneGUI.label["not-title"], "textColor", tocolor(0, 0, 0, 0))
		
		phoneGUI.label["not-text"] = dgsCreateLabel(5, 40, (phoneWidth) - 15 - 15, 15, details.line2, false, currentNotification)
		dgsLabelSetHorizontalAlign(phoneGUI.label["not-applabel"], "left")
		dgsSetFont(phoneGUI.label["not-text"], phoneFont)
		dgsSetProperty(phoneGUI.label["not-text"], "textSize", {0.75, 0.75})
		dgsSetProperty(phoneGUI.label["not-text"], "textColor", tocolor(0, 0, 0, 0))
		dgsSetProperty(phoneGUI.label["not-text"], "clip", true)
		
		phoneGUI.image["not-appicon"] = dgsCreateImage(5, 5, 15, 15, phoneButtons[app].image, false, currentNotification, tocolor(255, 255, 255, 0))

		dgsCenterElement(currentNotification, false, true)
		dgsAnimTo(currentNotification,"color",tocolor(150, 150, 150,255),"colorChange",1000)
		dgsAnimTo(phoneGUI.label["not-applabel"],"textColor",tocolor(40,40,40,175),"colorChange",1000)
		dgsAnimTo(phoneGUI.image["not-appicon"],"color",tocolor(255,255,255,175),"colorChange",1000)
		dgsAnimTo(phoneGUI.label["not-title"],"textColor",tocolor(0,0,0,175),"colorChange",1000)
		dgsAnimTo(phoneGUI.label["not-text"],"textColor",tocolor(0,0,0,175),"colorChange",1000)
		
		currentNotificationTimer = setTimer(function()
			if currentNotification and isElement(currentNotification) then
				dgsAnimTo(currentNotification,"color",tocolor(150, 150, 150,0),"colorChange",1000)	
				dgsAnimTo(phoneGUI.label["not-applabel"],"textColor",tocolor(40,40,40,0),"colorChange",1000)
				dgsAnimTo(phoneGUI.image["not-appicon"],"color",tocolor(255,255,255,0),"colorChange",1000)
				dgsAnimTo(phoneGUI.label["not-title"],"textColor",tocolor(0,0,0,0),"colorChange",1000)
				dgsAnimTo(phoneGUI.label["not-text"],"textColor",tocolor(0,0,0,0),"colorChange",1000)
			end
		end, 3000, 1)
	end
end

function sendPhoneNotification(app, number, data)
	if data and data.contact then
		contactNumber = data.contact
		
		if loadedContacts and loadedContacts[tostring(contactNumber)] then
			contactName = loadedContacts[tostring(contactNumber)].name
		else
			contactName = contactNumber
		end
	end
	
	
	local notifData = false
	
	if app == 7 then -- messages
		notifData = {line1=contactName, line2=data.text, contact=contactNumber}
	elseif app == 13 then -- marketplace
		-- make sure to add a check that the ad isn't posted by the current user, or they'll see a notif for their own advert
		if currentApps["marketplace"] then
			notifData = {line1=data.title, line2="A new listing has been posted!"}
		end
	elseif app == 3 then -- banking
		notifData = {line1="Pago recibido", line2="Recibiste exitosamente "..currencyText.."5,000."}
	elseif app == 6 then -- phone
		notifData = {line1="Llamada perdida", line2="Tienes una llamada perdida de "..contactName.."."}
	elseif app == 1 then -- settings
		notifData = {line1=(data.line1 or "Tus cambios han sido guardados."), line2=(data.text or data.line2)}
	elseif app == 8 then -- health
		notifData = {line1="Meta de pasos alcanzada!", line2="Acabas de superar tu meta de "..data.amount.." pasos!"}
	elseif app == 17 then -- news
		notifData = {line1=data.title, line2="Click aqui para leer más!"}
	elseif app == 19 then -- dark market
		notifData = {line1=data.title, line2=data.text}
	end
	
	if notifData then
		createPhoneNotification(app, number, notifData)
	end
end
addEvent("sendPhoneNotificationEvent", true)
addEventHandler("sendPhoneNotificationEvent", root, sendPhoneNotification)