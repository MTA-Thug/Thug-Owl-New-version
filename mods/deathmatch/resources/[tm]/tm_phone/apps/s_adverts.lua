mysql = exports["mysql"]

function getAdverts(thePlayer)
	if thePlayer then
		local advertData = mysql:query("SELECT * FROM cellphones_adverts ORDER BY `timedate` DESC")
		
		local adverts = {}
		adverts["vehicles"] = {}
		adverts["property"] = {}
		adverts["other"] = {}
		
		if (mysql:num_rows(advertData) > 0) then
			local i = 1
			while true do
				local row = mysql:fetch_assoc(advertData)
				if not row then break end
				
				if row.type == "vehicles" then
					adType = "vehicles"
					--outputDebugString("Got vehicle")
				elseif row.type == "property" then
					adType = "property"
					--outputDebugString("Got property")
				else
					adType = "other"
					--outputDebugString("Got other")
				end
				adverts[adType][tonumber(row.id)] = {oocusername = row.oocusername, dbid=row.id, adtype=row.type, title=row.title, cost=row.cost, description=row.description, username=row.username, phonenumber=row.phonenumber, character_id=row.character_id, photo=row.photo, timedate=row.timedate}
			end
			
			triggerClientEvent(thePlayer, "sendBackAds", thePlayer, adverts)
		else
			triggerClientEvent(thePlayer, "sendBackAds", thePlayer, adverts)
		end
	end
end
addEvent("getAdverts", true)
addEventHandler("getAdverts", root, getAdverts)

function phoneSaveAdUsername(thePlayer, phoneNumber, adUsername)
	if thePlayer and tonumber(phoneNumber) and tostring(adUsername) then
		mysql:query_free("UPDATE cellphones SET adusername = '"..tostring(adUsername).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneSaveAdUsername", true)
addEventHandler("phoneSaveAdUsername", root, phoneSaveAdUsername)

function deleteAdvert(thePlayer, advertID)
	if thePlayer and tonumber(advertID) then
		mysql:query_free("DELETE FROM cellphones_adverts WHERE id = "..tonumber(advertID))
	end
end
addEvent("deleteAdvert", true)
addEventHandler("deleteAdvert", root, deleteAdvert)

--[[function test(thePlayer)
	postAdvert(thePlayer, "testing", "vehicles", 1500, "No description here m8 soz", "", "TM", 111111)
end
addCommandHandler("advert", test)]]

function postAdvert(thePlayer, advertTitle, advertType, advertCost, advertDesc, advertURL, adUsername, phoneNumber)
	if thePlayer and tostring(advertTitle) and tostring(advertType) then
		local username = getElementData(thePlayer, "account:username")
		
		mysql:query_insert_free("INSERT INTO cellphones_adverts SET timedate='"..getRealTime().timestamp.."', oocusername='"..mysql:escape_string(username).."', title='"..mysql:escape_string(advertTitle).."', type='"..mysql:escape_string(advertType).."', description='"..mysql:escape_string(advertDesc).."', photo='"..mysql:escape_string(advertURL).."', username='"..mysql:escape_string(adUsername).."', phonenumber='"..mysql:escape_string(phoneNumber).."', character_id='"..mysql:escape_string(getElementData(thePlayer, "dbid")).."', cost='"..mysql:escape_string(advertCost).."'")
		
		sendPhoneNotification(false, 20, {title=advertTitle, category=advertType})
		
		if outputAdvertText then
			local adText = "["..advertOutputText.."] "..advertTitle.." - "..advertDesc.." - "..advertPriceText.." "..exports["global"]:formatMoney(advertCost).." - "..phoneAdText..".: "..phoneNumber..""
			
			for _, player in ipairs(getElementsByType("player")) do
				if getElementData(player, "loggedin") == 1 then
					outputChatBox(adText, player, 0, 255, 0)
				end
			end
		end
	end
end
addEvent("postAdvert", true)
addEventHandler("postAdvert", root, postAdvert)

function updateAdvert(thePlayer, advertID, advertTitle, advertType, advertCost, advertDesc, advertURL, adUsername, phoneNumber)
	if thePlayer and tonumber(advertID) and tostring(adUsername) then
		mysql:query_free("UPDATE cellphones_adverts SET username = '"..mysql:escape_string(adUsername).."', title = '"..mysql:escape_string(advertTitle).."', type = '"..mysql:escape_string(advertType).."', cost = '"..mysql:escape_string(advertCost).."', description = '"..mysql:escape_string(advertDesc).."', photo = '"..mysql:escape_string(advertURL).."' WHERE id = " .. tonumber(advertID))
	end
end
addEvent("updateAdvert", true)
addEventHandler("updateAdvert", root, updateAdvert)

function authorizeAdvert(thePlayer, advertTitle, advertType, advertCost, advertDesc, advertURL)
	if thePlayer and advertTitle and advertType and advertDesc and advertURL then
		local titleGood = false
		local typeGood = false
		local descGood = false
		local costGood = false
		local URLGood = false
		
		if string.len(advertTitle) > 6 and string.len(advertTitle) < 25 then
			titleGood = true
		else
			titleGood = false
		end
		
		if advertType == "vehicles" or advertType == "property" or advertType == "other" then
			typeGood = true
		else
			typeGood = false
		end
		
		if string.len(advertDesc) > 16 and string.len(advertDesc) < 129 then
			descGood = true
		else
			descGood = false
		end
		
		if tonumber(advertCost) and tonumber(advertCost) >= 0 then
			costGood = true
		else
			costGood = false
		end
		
		if string.len(advertURL) > 0 then
			if isURLValid(advertURL) then
				URLGood = true
			else
				URLGood = false
			end
		else
			URLGood = true
		end
		
		triggerClientEvent(thePlayer, "sendBackAdAuth", thePlayer, titleGood, typeGood, costGood, descGood, URLGood)
	end
end
addEvent("authorizeAdvert", true)
addEventHandler("authorizeAdvert", root, authorizeAdvert)