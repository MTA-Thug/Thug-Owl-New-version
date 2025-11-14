mysql = exports["mysql"]

function getNews(thePlayer)
	if thePlayer then
		local newsData = mysql:query("SELECT * FROM cellphones_news ORDER BY `timedate` DESC")
		
		local news = {}
		news["crimes"] = {}
		news["events"] = {}
		news["other"] = {}
		news["all"] = {}
		
		if (mysql:num_rows(newsData) > 0) then
			local i = 1
			while true do
				local row = mysql:fetch_assoc(newsData)
				if not row then break end
				
				if row.type == "crimes" then
					newsType = "crimes"
					--outputDebugString("Got vehicle")
				elseif row.type == "events" then
					newsType = "events"
					--outputDebugString("Got property")
				else
					newsType = "other"
					--outputDebugString("Got other")
				end
				news["all"][tonumber(row.id)] = {oocusername = row.oocusername, dbid=row.id, newstype=row.type, title=row.title, description=row.description, username=row.username, character_id=row.character_id, photo=row.photo, timedate=row.timedate}
				news[newsType][tonumber(row.id)] = {oocusername = row.oocusername, dbid=row.id, newstype=row.type, title=row.title, description=row.description, username=row.username, character_id=row.character_id, photo=row.photo, timedate=row.timedate}
			end
			
			triggerClientEvent(thePlayer, "sendBackNews", thePlayer, news)
		else
			triggerClientEvent(thePlayer, "sendBackNews", thePlayer, news)
		end
	end
end
addEvent("getNews", true)
addEventHandler("getNews", root, getNews)

function deleteNews(thePlayer, newsID)
	if thePlayer and tonumber(newsID) then
		mysql:query_free("DELETE FROM cellphones_news WHERE id = "..tonumber(newsID))
	end
end
addEvent("deleteNews", true)
addEventHandler("deleteNews", root, deleteNews)

--[[function test(thePlayer)
	postNews(thePlayer, "A man was killed!", "crimes", "No description here m8 soz", "", "TM")
end
addCommandHandler("news", test)]]

function postNews(thePlayer, newsTitle, newsType, newsDesc, newsURL, newsUsername)
	if thePlayer and tostring(newsTitle) and tostring(newsType) then
		local username = getElementData(thePlayer, "account:username")
		
		local id = mysql:query_insert_free("INSERT INTO cellphones_news SET oocusername='"..mysql:escape_string(username).."', title='"..mysql:escape_string(newsTitle).."', type='"..mysql:escape_string(newsType).."', description='"..mysql:escape_string(newsDesc).."', photo='"..mysql:escape_string(newsURL).."', username='"..mysql:escape_string(newsUsername).."', character_id='"..mysql:escape_string(getElementData(thePlayer, "dbid")).."'")
		
		sendPhoneNotification(false, 18, {title=newsTitle, dbid = id, category=newsType})
		
		if outputNewsText then
			local newsText = "["..newsOutputText.."] A new article: ["..newsTitle.."] has been published by "..newsUsername.."."
			
			for _, player in ipairs(getElementsByType("player")) do
				if getElementData(player, "loggedin") == 1 then
					outputChatBox(newsText, player, 0, 255, 0)
				end
			end
		end
	end
end
addEvent("postNews", true)
addEventHandler("postNews", root, postNews)

function authorizeNews(thePlayer, newsTitle, newsType, newsDesc, newsURL)
	if thePlayer and newsTitle and newsType and newsDesc and newsURL then
		local titleGood = false
		local typeGood = false
		local descGood = false
		local costGood = false
		local URLGood = false
		
		if string.len(newsTitle) > 6 and string.len(newsTitle) < 25 then
			titleGood = true
		else
			titleGood = false
		end
		
		if newsType == "crimes" or newsType == "events" or newsType == "other" then
			typeGood = true
		else
			typeGood = false
		end
		
		if string.len(newsDesc) > 16 and string.len(newsDesc) < 129 then
			descGood = true
		else
			descGood = false
		end
		
		if string.len(newsURL) > 0 then
			if isURLValid(newsURL) then
				URLGood = true
			else
				URLGood = false
			end
		else
			URLGood = true
		end
		
		triggerClientEvent(thePlayer, "sendBackNewsAuth", thePlayer, titleGood, typeGood, descGood, URLGood)
	end
end
addEvent("authorizeNews", true)
addEventHandler("authorizeNews", root, authorizeNews)

function updateNews(thePlayer, newsID, newsTitle, newsType, newsDesc, newsURL, newsUsername, phoneNumber)
	if thePlayer and tonumber(newsID) and tostring(newsUsername) then
		mysql:query_free("UPDATE cellphones_news SET username = '"..mysql:escape_string(newsUsername).."', title = '"..mysql:escape_string(newsTitle).."', type = '"..mysql:escape_string(newsType).."', description = '"..mysql:escape_string(newsDesc).."', photo = '"..mysql:escape_string(newsURL).."' WHERE id = " .. tonumber(newsID))
	end
end
addEvent("updateNews", true)
addEventHandler("updateNews", root, updateNews)

function phoneSaveNewsUsername(thePlayer, phoneNumber, newsUsername)
	if thePlayer and tonumber(phoneNumber) and tostring(newsUsername) then
		mysql:query_free("UPDATE cellphones SET newsusername = '"..tostring(newsUsername).."' WHERE number = " .. tonumber(phoneNumber) )
	end
end
addEvent("phoneSaveNewsUsername", true)
addEventHandler("phoneSaveNewsUsername", root, phoneSaveNewsUsername)

function givePhoneNewsAccess(thePlayer, cmd, number, state)
	if exports[""..integrationOrGlobal..""]:isPlayerAdmin(thePlayer) then
		if not number or not tonumber(number) then
			outputChatBox("SYNTAX: /"..cmd.." [Number] [State / 0-1] (0=No Access, 1=Access)", thePlayer, 255, 0, 0)
			return
		end
		
		if not state or state and not (tonumber(state) == 0 or tonumber(state) == 1) then
			outputChatBox("SYNTAX: /"..cmd.." [Number] [State / 0-1] (0=No Access, 1=Access)", thePlayer, 255, 0, 0)
			return
		end
		
		local result = exports.mysql:query("SELECT * FROM cellphones WHERE `number` = '".. exports.mysql:escape_string(number) .."'")
		if exports.mysql:num_rows(result) == 0 then
			exports.mysql:free_result(result)
			
			outputChatBox("Invalid phone number.", thePlayer, 255, 0, 0)
			outputChatBox("SYNTAX: /"..cmd.." [Number] [State / 0-1] (0=No Access, 1=Access)", thePlayer, 255, 0, 0)
			return
		end
		
		if result then
			mysql:query_free("UPDATE cellphones SET newsaccess = '"..tonumber(state).."' WHERE number = " .. tonumber(number))
			
			outputChatBox("Updated Cellphone # "..number.."'s News Access.", thePlayer, 0, 255, 0)
		end
	end
end
addCommandHandler("givenewsaccess", givePhoneNewsAccess)