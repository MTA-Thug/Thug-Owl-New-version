function tellTransfersPersonalPhone(cardInfo)
	local dbid = getElementData(client, "dbid")
	if cardInfo then
		dbid = cardInfo
	end
	tellPhoneTransfers(client, dbid, "recievePersonalPhoneTransfer")
end
addEvent("tellTransfersPersonalPhone", true)
addEventHandler("tellTransfersPersonalPhone", root, tellTransfersPersonalPhone)

function tellTransfersBusinessPhone(name)
	local dbid = exports.factions:getFactionIDFromName(name)
	--local dbid = tonumber(getElementData(getPlayerTeam(client), "id")) or 0
	if dbid > 0 then
		tellPhoneTransfers(client, -dbid, "recieveBusinessPhoneTransfer")
	end
end
addEvent("tellTransfersBusinessPhone", true)
addEventHandler("tellTransfersBusinessPhone", root, tellTransfersBusinessPhone)

function tellPhoneTransfers(source, dbid, event)
	local where = ""
	if type(dbid) == "table" then
		where = "( ( `from` = (SELECT `card_owner` FROM `atm_cards` WHERE `card_number` = '" .. dbid[2] .. "' LIMIT 1) ) OR (`to` = (SELECT `card_owner` FROM `atm_cards` WHERE `card_number` = '" .. dbid[2] .. "' LIMIT 1) ) )"
	else
		where = "( `from` = " .. dbid .. " OR `to` = " .. dbid .. " )"
	end
	
	if tonumber(dbid) and dbid < 0 then
		where = where .. " AND type != 6" -- skip paydays for factions 
	else
		where = where .. " AND type != 4 AND type != 5" -- skip stuff that's not paid from bank money
	end
	
	-- `w.time` - INTERVAL 1 hour as 'newtime'
	-- hour correction
	
	local query = mysql:query("SELECT w.*, c.charactername as characterfrom, c2.charactername as characterto,w.`time` as 'newtime' FROM wiretransfers w LEFT JOIN characters c ON c.id = `from` LEFT JOIN characters c2 ON c2.id = `to` WHERE "..where.." ORDER BY id DESC LIMIT 40;")
	if query then
		local continue = true
		while continue do
			row = mysql:fetch_assoc(query)
			if not row then break end
			
			local id = tonumber(row["id"])
			local amount = tonumber(row["amount"])
			local time = row["newtime"]
			local type = tonumber(row["type"])
			local reason = row["reason"]
			if reason == mysql_null() then
				reason = ""
			end
			
			local from, to = "-", "-"
			if row["characterfrom"] ~= mysql_null() then
				from = row["characterfrom"]:gsub("_", " ")
				if row["from_card"] ~= mysql_null() then
					from = from.." ("..row["from_card"]..")"
				end
			elseif tonumber(row["from"]) then
				num = tonumber(row["from"]) 
				if num < 0 then
					local theTeam = exports.pool:getElement("team", -num)
					from = theTeam and getTeamName(exports.pool:getElement("team", -num)) or "-"
				elseif num == 0 and ( type == 6 or type == 7 ) then
					from = "Government"
				end
			end
			if row["characterto"] ~= mysql_null() then
				to = row["characterto"]:gsub("_", " ")
				if row["to_card"] ~= mysql_null() then
					to = to.." ("..row["to_card"]..")"
				end
			elseif tonumber(row["to"]) and tonumber(row["to"]) < 0 then
				local theTeam = exports.pool:getElement("team", -tonumber(row["to"]))
				if theTeam then
					to = getTeamName(theTeam)
				end
			end
				
			if amount > 0 then
				if tonumber(dbid) then  -- Not ATM
					if tostring(row["from"]) == tostring(dbid) then
						amount = -amount
					end
				elseif tostring(row["from_card"]) == tostring(dbid[2]) or tostring(row["from"]) == tostring(dbid[4])  then
					amount = -amount
				end 
			end
			
			local details = "-"
			if row["details"] ~= mysql_null() then
				details = row["details"]
			end
			
			local bankmoney = false
			if event == "recieveBusinessPhoneTransfer" then
				local team = exports["factions"]:getFactionFromID(tostring(dbid):gsub("-", ""))
				bankmoney = getElementData(team, "money")
			end
			
			triggerClientEvent(source, event, source, id, amount, time, type, from, to, reason, details, dbid, bankmoney)
		end
		mysql:free_result(query)
	else
		outputDebugString("Mysql error @ s_bank_system.lua\tellTransfers", 2)
	end
end

function transferPhoneMoneyToPersonal(amount, targetBankAccNo, reason)
	local state = tonumber(getElementData(client, "loggedin")) or 0
	if (state == 0) then
		return false
	end

	if not reason then
		reason = ""
	end

	local faction = getTeamFromName(targetBankAccNo:gsub("_", " "))
	
	if getElementData(client, "bankmoney") and tonumber(getElementData(client, "bankmoney")) <= tonumber(amount) then
		triggerClientEvent(client, "sendBackTransferTextEvent", client, "* Account has insufficient funds. *")
		return
	end

	if faction then -- found a faction, so we send it to them
		outputDebugString("it's a faction")
		
		local factionData = mysql:query("SELECT * FROM factions WHERE name='"..mysql:escape_string(targetBankAccNo).."' LIMIT 1")
		if (factionData) then
			local row = mysql:fetch_assoc(factionData)
			if row and row.bankbalance then
				if mysql:query_free("UPDATE factions SET bankbalance = bankbalance + '"..tonumber(amount).."' WHERE id = " .. tonumber(row.id)) then
					setElementData(client, "bankmoney", tonumber(getElementData(client, "bankmoney")) - tonumber(amount))
					setElementData(faction, "money", tonumber(getElementData(faction, "money")) + tonumber(amount))
					
					exports["bank"]:addBankTransactionLog(getElementData(client, "dbid"), "-"..row.id, amount, 2,  reason, "-", "", targetBankAccNo)
					
					triggerClientEvent(client, "sendBackTransferTextEvent", client, "* This transfer was successful. *")
					return
				end
			end
		end
	else		
		local bankData = mysql:query("SELECT * FROM atm_cards WHERE card_number='"..mysql:escape_string(targetBankAccNo).."' LIMIT 1")
		if (bankData) then
			local row = mysql:fetch_assoc(bankData)
			if row and row.card_owner then
				if tonumber(row.card_owner) == tonumber(getElementData(client, "dbid")) then
					triggerClientEvent(client, "sendBackTransferTextEvent", client, "* You can not transfer money to yourself. *")
					return
				end
				
				local charData = mysql:query("SELECT * FROM characters WHERE id='"..mysql:escape_string(row.card_owner).."' LIMIT 1")
				if (charData) then
					local row = mysql:fetch_assoc(charData)
					if row and row.bankmoney then
						if mysql:query_free("UPDATE characters SET bankmoney = bankmoney + '"..tonumber(amount).."' WHERE id = " .. tonumber(row.id)) then
							setElementData(client, "bankmoney", tonumber(getElementData(client, "bankmoney")) - tonumber(amount))
							
							for k, v in pairs(getElementsByType("player")) do
								if getElementData(v, "dbid") and tonumber(getElementData(v, "dbid")) == tonumber(row.id) then
									setElementData(v, "bankmoney", tonumber(getElementData(v, "bankmoney")) + tonumber(amount))
								end
							end
							
							exports["bank"]:addBankTransactionLog(getElementData(client, "dbid"), row.id, amount, 2,  reason, "-")
							
							triggerClientEvent(client, "sendBackTransferTextEvent", client, "* This transfer was successful. *")
							return
						end
					end
				end
			end
		end
		
		triggerClientEvent(client, "sendBackTransferTextEvent", client, "* This transfer was unsuccessful. *")
	end
end
addEvent("bank:transferPhoneMoneyToPersonal", true)
addEventHandler("bank:transferPhoneMoneyToPersonal", root, transferPhoneMoneyToPersonal)