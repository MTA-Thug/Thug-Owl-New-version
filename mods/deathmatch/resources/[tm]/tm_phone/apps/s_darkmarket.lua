mysql = exports["mysql"]

function getDarkMarketAds(thePlayer)
	if thePlayer then
		local darkAdvertData = mysql:query("SELECT * FROM cellphones_darkmarket_adverts ORDER BY `timedate` DESC")
		
		local darkAdverts = {}
		
		if (mysql:num_rows(darkAdvertData) > 0) then
			local i = 1
			while true do
				local row = mysql:fetch_assoc(darkAdvertData)
				if not row then break end
				
				if row.type == "guns" then
					adType = "guns"
					--outputDebugString("Got vehicle")
				elseif row.type == "drugs" then
					adType = "drugs"
					--outputDebugString("Got property")
				else
					adType = "other"
					--outputDebugString("Got other")
				end
				
				darkAdverts[i] = {oocusername = row.oocusername, dbid=row.id, adtype=row.type, title=row.title, cost=row.cost, description=row.description, username=row.username, phonenumber=row.phonenumber, character_id=row.character_id, photo=row.photo, timedate=row.timedate}
			
				i = i + 1
			end
			
			triggerClientEvent(thePlayer, "sendBackDarkMarketAds", thePlayer, darkAdverts)
		else
			triggerClientEvent(thePlayer, "sendBackDarkMarketAds", thePlayer, darkAdverts)
		end
	end
end
addEvent("getDarkMarketAds", true)
addEventHandler("getDarkMarketAds", root, getDarkMarketAds)

function deleteDarkAdvert(thePlayer, darkAdvertID)
	if thePlayer and tonumber(darkAdvertID) then
		mysql:query_free("DELETE FROM cellphones_darkmarket_adverts WHERE id = "..tonumber(darkAdvertID))
		mysql:query_free("DELETE FROM cellphones_darkmarket_messages WHERE advertID = "..tonumber(darkAdvertID))
	end
end
addEvent("deleteDarkAdvert", true)
addEventHandler("deleteDarkAdvert", root, deleteDarkAdvert)

--[[function test(thePlayer)
	postAdvert(thePlayer, "testing", "vehicles", 1500, "No description here m8 soz", "", "TM", 111111)
end
addCommandHandler("darkAdvert", test)]]

function postDarkAdvert(thePlayer, darkAdvertTitle, darkAdvertType, darkAdvertCost, darkAdvertDesc, darkAdvertURL, adUsername)
	if thePlayer and tostring(darkAdvertTitle) and tostring(darkAdvertType) then
		local username = getElementData(thePlayer, "account:username")
		
		mysql:query_insert_free("INSERT INTO cellphones_darkmarket_adverts SET timedate='"..getRealTime().timestamp.."', oocusername='"..mysql:escape_string(username).."', title='"..mysql:escape_string(darkAdvertTitle).."', type='"..mysql:escape_string(darkAdvertType).."', description='"..mysql:escape_string(darkAdvertDesc).."', photo='"..mysql:escape_string(darkAdvertURL).."', username='"..mysql:escape_string(adUsername).."', character_id='"..mysql:escape_string(getElementData(thePlayer, "dbid")).."', cost='"..mysql:escape_string(darkAdvertCost).."'")
		
		sendPhoneNotification(false, 19, {title=darkAdvertTitle, category=darkAdvertType})
	end
end
addEvent("postDarkAdvert", true)
addEventHandler("postDarkAdvert", root, postDarkAdvert)

function updateDarkAdvert(thePlayer, darkAdvertID, darkAdvertTitle, darkAdvertType, darkAdvertCost, darkAdvertDesc, darkAdvertURL, adUsername)
	if thePlayer and tonumber(darkAdvertID) and tostring(adUsername) then
		mysql:query_free("UPDATE cellphones_darkmarket_adverts SET username = '"..mysql:escape_string(adUsername).."', title = '"..mysql:escape_string(darkAdvertTitle).."', type = '"..mysql:escape_string(darkAdvertType).."', cost = '"..mysql:escape_string(darkAdvertCost).."', description = '"..mysql:escape_string(darkAdvertDesc).."', photo = '"..mysql:escape_string(darkAdvertURL).."' WHERE id = " .. tonumber(darkAdvertID))
	end
end
addEvent("updateDarkAdvert", true)
addEventHandler("updateDarkAdvert", root, updateDarkAdvert)

function authorizeDarkAdvert(thePlayer, darkAdvertTitle, darkAdvertType, darkAdvertCost, darkAdvertDesc, darkAdvertURL)
	if thePlayer and darkAdvertTitle and darkAdvertType and darkAdvertDesc and darkAdvertURL then
		local titleGood = false
		local typeGood = false
		local descGood = false
		local costGood = false
		local URLGood = false
		
		if string.len(darkAdvertTitle) > 6 and string.len(darkAdvertTitle) < 25 then
			titleGood = true
		else
			titleGood = false
		end
		
		if darkAdvertType == "guns" or darkAdvertType == "drugs" or darkAdvertType == "other" then
			typeGood = true
		else
			typeGood = false
		end
		
		if string.len(darkAdvertDesc) > 16 and string.len(darkAdvertDesc) < 129 then
			descGood = true
		else
			descGood = false
		end
		
		if tonumber(darkAdvertCost) and tonumber(darkAdvertCost) >= 0 then
			costGood = true
		else
			costGood = false
		end
		
		if string.len(darkAdvertURL) > 0 then
			if isURLValid(darkAdvertURL) then
				URLGood = true
			else
				URLGood = false
			end
		else
			URLGood = true
		end
		
		triggerClientEvent(thePlayer, "sendBackDarkMarketAdAuth", thePlayer, titleGood, typeGood, costGood, descGood, URLGood)
	end
end
addEvent("authorizeDarkAdvert", true)
addEventHandler("authorizeDarkAdvert", root, authorizeDarkAdvert)

local salt = "randomsaltkeym8s"

function loginDarkMarket(thePlayer, username, password)
	if thePlayer and username and password then
		local safeusername = mysql:escape_string(username)
		local safepassword = mysql:escape_string(password)
		local cpypassword = password

		password = hash("sha1", (salt .. password))
		safeusername = mysql:escape_string(username)
		safepassword = mysql:escape_string(password)

		local accountCheckQuery = mysql:query("SELECT * FROM `cellphones_darkmarket_accounts` WHERE `username`='" .. username .. "' LIMIT 1")
		
		if (mysql:num_rows(accountCheckQuery) == 0) then
			sendPhoneNotification(thePlayer, 19, {title="Invalid Username", text="You have used an incorrect username."})
			return
		end
		
		local accountData = mysql:fetch_assoc(accountCheckQuery)
		
		if cpypassword == accountData["password"] then
			local id = mysql:query_insert_free("UPDATE cellphones_darkmarket_accounts SET password='" .. safepassword .. "' WHERE username='" .. username.."'")
		elseif (accountData["password"] ~= string.lower(safepassword)) then
			sendPhoneNotification(thePlayer, 19, {title="Invalid Password", text="You have used an incorrect password."})
			return
		end
		
		sendPhoneNotification(thePlayer, 19, {title="Successful Login", text="You have logged in as "..username.."."})
		
		local id = mysql:query_insert_free("UPDATE cellphones_darkmarket_accounts SET lastlogin='" .. getRealTime().timestamp .. "' WHERE username='" .. username.."'")
		
		triggerClientEvent(thePlayer, "phoneAppDarkMarketReceiveLoginE", thePlayer, accountData["username"])
		-- if we got here, we got the correct details, so send back a logged in username and loaded adverts
	end
end
addEvent("loginDarkMarketE", true)
addEventHandler("loginDarkMarketE", root, loginDarkMarket)