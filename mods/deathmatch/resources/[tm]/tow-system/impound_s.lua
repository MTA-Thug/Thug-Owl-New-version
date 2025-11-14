local mysql = exports.mysql

local protectedFactions = {
	[pdID]=true,
	[fdID]=true,
	[govID]=true,
	[towingID]=true,
}

local lanes = {}

local impounderCol = createColPolygon(
	1751.075, -2053.82,
	1763.25, -2053.82,
	1763.25, -2063.2,
	1751.32, -2063.2,
	1751.075, -2053.828125
)
setElementInterior(impounderCol, 0)
setElementDimension(impounderCol, 0)


currentReleasePos = nil
function getReleasePosition()
    currentReleasePos = (currentReleasePos or 0) + 1
    if currentReleasePos > #releasePositions then
        currentReleasePos = 1
    end

    local rp = releasePositions[currentReleasePos]

    return rp[1], rp[2], rp[3], rp[4], rp[5], rp[6], rp[7], rp[8]
end


-- towstats
function insertTowRecord(player, vehicle)
    local plate = 'NULL'
    if exports["vehicle"]:hasVehiclePlates(vehicle) and getElementData(vehicle, "show_plate") ~= 0 then
        plate = '"' .. mysql:escape_string(getVehiclePlateText(vehicle)) .. '"'
    end
	
    mysql:query_free('INSERT INTO towstats (`character`, vehicle, vehicle_plate) VALUES ("' .. mysql:escape_string(getElementData(player, 'dbid')) .. '", "' .. mysql:escape_string(getElementData(vehicle, 'dbid')) .. '", ' .. plate .. ')')
end


local convos = {
	['nobadge'] = {
		"You shouldn't be talking to me.",
		"You're not allowed here.",
	},
	['noveh'] = {
		"Where is the vehicle?",
		"What do you want me to impound?",
		"Bring the car in, please.",
		"Bring it here please."
	},
	['invalid_days'] = {
		"Impound duration can't be more than 7 days.",
		"The impound length is quite insane, don't you think?",
		"What the impound length, pal.",
	},
	['too_long_info'] = {
		"Erm.. additional info is too long, mind shortening it first?",
		"Shorten the additional info, pal.",
		"Can you shorten the additional info, it looks too long.",
	},
	['invalid_lanes'] = {
		"Lane number must be a number, dude..",
		"C'mon, be serious, lane number needs to be a number.",
		"Positive lane number please.",
	},
	['lane_not_free_anymore'] = {
		"Opps, sorry this lane is not free anymore, choose another lane please.",
		"Oh someone just took this lane, take another one please.",
		"Nah, pick another lane please.",
	},
	['one_car_at_once'] = {
		"Opps, something is wrong here, try again please.",
		"One car at once please.",
	},
	['invalid_fine'] = {
		"Fine must be positive and can't be greater than $50,000. Try again.",
	},
	['no_car_to_release'] = {
		"You don't have any vehicle in our impound lot at the moment.",
		"Sorry but I couldn't find any vehicle of yours in the impound lot here.",
		"Nothing of yours here, sorry pal.",
	},
	['select_to_release'] = {
		"Which one would you like to release?",
		"Tell me which vehicle do you want me to release?",
		"Select one please."
	},
	['not_impounding'] = {
		"I'm not gonna impound this...",
		"This is government property, we can't impound it.",
		"Nah, not impounding this vehicle."
	},
}

function getConvoText(convoId)
	if convos[convoId] then
		return convos[convoId][math.random(1, #convos[convoId])]
	else
		return convoId
	end
end

function pedSay(pedName, convoId)
	return exports.global:sendLocalText( source, " [English] "..pedName.." says: "..(getConvoText(convoId)), 255, 255, 255, 10 )
end
addEvent("tow:pedSay", true)
addEventHandler("tow:pedSay", root, pedSay)

function getVehicleWithinBooth(factionId)
	for i, veh in pairs(getElementsWithinColShape(impounderCol, "vehicle")) do
		if getElementData(veh, "faction") ~= factionId and getElementData(veh, "Impounded") == 0 then
			return veh
		end
	end
end

function openImpGui(pedName)
	local iscop = false
	local factionId = nil


	local duty = getElementData(source, "duty") or 0
	if duty > 0 then
		local foundPackage = exports["factions"]:getCurrentFactionDuty(source)
		if foundPackage and tonumber(foundPackage) == pdID or tonumber(foundPackage)==towingID then
			if tonumber(foundPackage) == pdID then
				iscop = true
				factionId = pdID
			else
				factionId = towingID
			end
		else
			return exports.global:sendLocalText( source, " [English] "..pedName.." says: "..getConvoText('nobadge'), 255, 255, 255, 10 )
		end
	else
		if exports["factions"]:isPlayerInFaction(source, pdID) or exports["factions"]:isPlayerInFaction(source, towingID) then
			return outputChatBox("You need to be on duty to use this NPC.", source, 255,0,0)
		end

		return exports.global:sendLocalText( source, " [English] "..pedName.." says: "..getConvoText('nobadge'), 255, 255, 255, 10 )
	end


	local found = getVehicleWithinBooth(factionId)
	if not found then
		return exports.global:sendLocalText( source, " [English] "..pedName.." says: "..getConvoText('noveh'), 255, 255, 255, 10 )
	end
	--jobveh
	local vehid = getElementData(found, "dbid") or -1
	local vjob = getElementData(found, "job") or -1
	if vjob > 0 then
		return exports.global:sendLocalText( source, " [English] "..pedName.." says: You're not allowed to impound this. Take it back to where it belongs.", 255, 255, 255, 10 )
	end

	local faction = getElementData(found, "faction") or 0
	if protectedFactions[faction] then
		return exports.global:sendLocalText( source, " [English] "..pedName.." says: "..getConvoText('not_impounding'), 255, 255, 255, 10 )
	end


	local vehtype = getVehicleType(exports.pool:getElement("vehicle", vehid))
	if vehtype == "BMX" then
		return exports.global:sendLocalText( source, " [English] "..pedName.." says: We're not gonna impound a freaking bicycle!", 255, 255, 255, 10 )
	end

	local laneType = getVehicleLaneType(vehtype)
	if not laneType then
		return exports.global:sendLocalText( source, " [English] "..pedName.." says: We don't impound this type of vehicle!", 255, 255, 255, 10 )
	end

	local freeLane, used, total = getAFreeLane(laneType)--Fernando Updated
	if not freeLane then
		outputChatBox("Impound '"..string.upper(laneType).."' lane capacity: "..used.."/"..total, source, 255, 194, 194)
		return exports.global:sendLocalText( source, " [English] "..pedName.." says: There's no more capacity in the impound for this type of vehicle!", 255, 255, 255, 10 )
	end
	local vehName = exports.global:getVehicleName(found)
	local vehId = getElementData(found, "dbid")
	--exports.global:sendLocalText( source, " [English] "..pedName.." says: Alright, let's see. Hm.. "..vehName..", right?", 255, 255, 255, 10 )
	local first, last = getPlayerNameFirstLast(source)
	local plate = getElementData(found, "show_plate") == 1 and getElementData(found, "plate") or "No plate"
	local vin = getElementData(found, "show_vin") == 1 and getElementData(found, "dbid") or "No VIN"

	local theTeam = exports.pool:getElement("team", factionId)
	local factionRanks = getElementData(theTeam, "ranks")
	
	local rankId = exports["factions"]:getPlayerFactionRank(source, factionId)
	local factionRank = factionRanks[rankId]
	triggerClientEvent(source, "tow:openImpGui", source, pedName, iscop, getElementData(found, "dbid"), first, last, vehName, plate, vin, {freeLane, used, total}, factionRank)

end
addEvent("tow:openImpGui", true)
addEventHandler("tow:openImpGui", root, openImpGui)

function leoStartImpounding(pedName, iscop, vehid, laneNumber, days, fine, first, last, badge, rank, vehName, plate, vin, violations, location, other)

	local factionId = towingID
	if iscop then
		factionId = pdID
	end

	local vehtype = getVehicleType(exports.pool:getElement("vehicle", vehid))
	local laneType = getVehicleLaneType(vehtype)
	local freeLane, used, total = getAFreeLane(laneType)--Fernando Updated
	if not freeLane or freeLane.veh ~= "0" then
		outputChatBox("Impound '"..string.upper(laneType).."' lane capacity: "..used.."/"..total, source, 255, 194, 194)
		exports.global:sendLocalText( source, " [English] "..pedName.." says: "..getConvoText('lane_not_free_anymore'), 255, 255, 255, 10 )
		triggerClientEvent(source, "tow:reEnableImpGui", source)
		return false
	end

	local veh = exports.pool:getElement("vehicle", vehid)
	if getVehicleWithinBooth(factionId) ~= veh then
		triggerClientEvent(source, "tow:reEnableImpGui", source, true)
		exports.global:sendLocalText( source, " [English] "..pedName.." says: "..getConvoText('one_car_at_once'), 255, 255, 255, 10 )
		return false
	end

	--unlock it
	local time = getRealTime()
    exports['anticheat']:changeProtectedElementDataEx(veh, "Impounded", tonumber(time.timestamp), true)
    setVehicleLocked(veh, false)
    exports["anticheat"]:changeProtectedElementDataEx(veh, "enginebroke", 1, false)
    setVehicleEngineState(veh, false)

    -- fix trailing 0's
    local hour = tostring(time.hour)
    local mins = tostring(time.minute)
    if ( time.hour < 10 ) then
        hour = "0" .. hour
    end
    if ( time.minute < 10 ) then
        mins = "0" .. mins
    end
    local datestr = time.monthday .. "/" .. time.month+1 .." " .. hour .. ":" .. mins
    exports.global:giveItem(veh, 39, "Impound Notice ("..datestr.."): By ".. rank .." ".. first .." "..last..", Violations: '"..violations.."', At "..location..""..(tonumber(days)== 0 and " | SEIZED" or (tonumber(days)> 0 and (", For "..days.." day"..((tonumber(days)>1) and "s" or "")..".") or ", Can release any time")))

    --Impound it
    local sql = "UPDATE vehicles SET x='" .. mysql:escape_string(freeLane.x) .. "', y='" .. mysql:escape_string(freeLane.y) .."', z='" .. mysql:escape_string(freeLane.z)
    .. "',   	rotx='" .. mysql:escape_string(freeLane.rx) .. "', roty='" .. mysql:escape_string(freeLane.ry) .. "', rotz='" .. mysql:escape_string(freeLane.rz)
    .. "',     	currx='" .. mysql:escape_string(freeLane.x) .. "', curry='" .. mysql:escape_string(freeLane.y) .. "', currz='" .. mysql:escape_string(freeLane.z)
    .. "',     	currrx='" .. mysql:escape_string(freeLane.rx) .. "', currry='" .. mysql:escape_string(freeLane.ry) .. "', currrz='" .. mysql:escape_string(freeLane.rz)
    .. "',     	interior='" .. mysql:escape_string(freeLane.int) .. "', currinterior='" .. mysql:escape_string(freeLane.int) .. "', dimension='" .. mysql:escape_string(freeLane.dim)
    .. "',     	currdimension='" .. mysql:escape_string(freeLane.dim) .. "', Impounded="..(tonumber(time.timestamp)).." WHERE id='" .. mysql:escape_string(vehid)
    .. "'"
    mysql:query_free(sql)
    setVehicleRespawnPosition(veh, freeLane.x, freeLane.y, freeLane.z, freeLane.rx, freeLane.ry, freeLane.rz)
	exports["anticheat"]:changeProtectedElementDataEx(veh, "respawnposition", {freeLane.x, freeLane.y, freeLane.z, freeLane.rx, freeLane.ry, freeLane.rz}, false)
	exports["anticheat"]:changeProtectedElementDataEx(veh, "interior", freeLane.int)
	exports["anticheat"]:changeProtectedElementDataEx(veh, "dimension", freeLane.dim)
	exports["anticheat"]:changeProtectedElementDataEx(veh, "interior", freeLane.int)
	exports["anticheat"]:changeProtectedElementDataEx(veh, "dimension", freeLane.dim)

	--Remove everyone from vehicles
	local players = getVehicleOccupants ( veh  ) or {}
	for seat, player in pairs(players) do
		removePedFromVehicle(player)
	end

	--Detach it
	if isElementAttached(veh) then
		detachElements(veh)
		setElementCollisionsEnabled(veh, true)
	end


	setElementInterior(veh, freeLane.int)
	setElementDimension(veh, freeLane.dim)

	--Make sure it's unlocked and /handbrake in the lot
	setVehicleLocked(veh, false)
	exports["anticheat"]:changeProtectedElementDataEx(veh, "handbrake", 1, true)
	setElementFrozen(veh, true)

	--Respawn it
	respawnVehicle(veh)

	--Take free slot
	mysql:query_free("UPDATE leo_impound_lot SET veh="..vehid..", faction="..factionId..", "..(tonumber(fine) and ("fine="..fine..",") or "").." release_date="..(tonumber(days)==0 and "NULL" or (tonumber(days)>0 and ("NOW() + INTERVAL "..days.." DAY") or "NOW()")).." WHERE lane="..freeLane.lane.." AND veh=0")

	exports["anticheat"]:changeProtectedElementDataEx(veh, "impounder", factionId, true, true)

	local owner = getElementData(veh, "owner")
	local account = exports.cache:getAccountFromCharacterId(owner) or {id = 0, username="No-one"}
	local characterName = exports.cache:getCharacterNameFromID(owner) or "No-one"

	--Create report

	local dadate = getDateTimeStr()

	local factionShort = TOWING_NAME
	if factionId == pdID then
		factionShort = POLICE_NAME
	end


	local report = ""
	report = report.."Impound Report ("..factionShort..") - "..dadate.."\n"
	report = report.."\nImpounder Information\n"
	report = report.."- First Name: "..string.upper(first).."\n"
	report = report.."- Last Name: "..string.upper(last).."\n"
	report = report.."- Badge: "..string.upper(badge).."\n"
	report = report.."- Rank: "..string.upper(rank).."\n"
	report = report.."\nImpound Information\n"
	report = report.."- VIN: "..vin.."\n"
	report = report.."- Model: "..string.upper(vehName).."\n"
	report = report.."- Owner: "..string.upper(characterName).."\n"
	report = report.."- Location: "..string.upper(location).."\n"
	report = report.."- Violation(s): "..string.upper(violations).."\n"
	report = report.."- Impounded Lane: "..string.upper(laneNumber).."\n"
	if tonumber(days)<0 then
		report = report.."- Can be released any time\n"
	elseif tonumber(days)==0 then
		report = report.."- SEIZED\n"
	else
		report = report.."- Is up for release in: "..string.upper(days).." day"..((tonumber(days)>1) and "s" or "").."\n"
	end
	if fine and tonumber(fine) > 0 then
		report = report.."- Fine: $"..exports.global:formatMoney(tonumber(fine)).."\n"
	end
	if other~="" then
		report = report.."\nReport Details:\n"
		report = report..other.."\n"
	end
	mysql:query_free("INSERT INTO mdc_impounds SET veh="..vehid..", content='"..mysql:escape_string(report).."', reporter='"..mysql:escape_string(first.." "..last).."' ")


	local discordReport = ""
	discordReport = discordReport.."`Impound Report ("..factionShort..") - "..dadate.."`\n"
	discordReport = discordReport.."> Impounder Information\n"
	discordReport = discordReport.."- **First Name**: "..string.upper(first).."\n"
	discordReport = discordReport.."- **Last Name**: "..string.upper(last).."\n"
	discordReport = discordReport.."- **Badge**: "..string.upper(badge).."\n"
	discordReport = discordReport.."- **Rank**: "..string.upper(rank).."\n"
	discordReport = discordReport.."\n> Impound Information\n"
	discordReport = discordReport.."(( Vehicle ID: "..vehid.." ))\n"
	discordReport = discordReport.."- **VIN**: "..vin.."\n"
	discordReport = discordReport.."- **Model**: "..string.upper(vehName).."\n"
	discordReport = discordReport.."- **Owner**: "..string.upper(characterName).."\n"
	discordReport = discordReport.."- **Location**: "..string.upper(location).."\n"
	discordReport = discordReport.."- **Violation(s)**: "..string.upper(violations).."\n"
	discordReport = discordReport.."- **Impounded Lane**: "..string.upper(laneNumber).."\n"
	if tonumber(days)<0 then
		discordReport = discordReport.."- **Can be released any time**\n"
	elseif tonumber(days)==0 then
		discordReport = discordReport.."- **SEIZED**\n"
	else
		discordReport = discordReport.."- **Is up for release in**: "..string.upper(days).." day"..((tonumber(days)>1) and "s" or "").."\n"
	end
	if tonumber(fine) > 0 then
		discordReport = discordReport.."- **Fine**: $"..exports.global:formatMoney(tonumber(fine)).."\n"
	end
	if other~="" then
		discordReport = discordReport.."\n> Report Details\n"
		discordReport = discordReport..other.."\n"
	end
	
	--Notifications
	exports.global:sendLocalDoAction(source, vehName.." is now impounded at lane #"..freeLane.lane.." for "..factionShort..".")

	for k,player in ipairs(exports.pool:getPoolElementsByType("player")) do
		-- factionId now.
		if exports["factions"]:isPlayerInFaction(player, factionId) then
			outputChatBox(getPlayerName(source):gsub("_", " ").." has "..(tonumber(days)== 0 and ("seized a "..vehName.." (#"..vehid..")") or ("impounded a "..vehName.." (#"..vehid..")"..(tonumber(days)==-1 and "" or (" for "..days.." day"..((tonumber(days)>1) and "s" or "")..""))))..". "..((tonumber(fine)~= 0) and ("Fine: $"..exports.global:formatMoney(tonumber(fine))..". ") or "").."Violations: "..violations..".", player, 73, 244, 76)
		end
	end
	local state = "impounded"
	if tonumber(days)==0 then
		state = "seized"
	end
	if owner > 0 and account then
		-- online notification
	end

	--Leave some logs
	local extra_text = ""
	if tonumber(days)>1 then
		extra_text = " FOR "..days.." DAYS"
	end
	local impounder_name = factionShort
	exports.logs:dbLog(source, 25, {  veh }, string.upper(state).." BY "..impounder_name..extra_text)

	--Pay the impounding faction
	local impounder = getElementData(veh, "impounder") or towingID
	local thefaction = exports.pool:getElement("team", impounder)
	local govF = exports.pool:getElement("team", govID)
	local price = impoundServiceFee
	if exports["bank"]:takeBankMoney(govF, price) then
		exports["bank"]:giveBankMoney(thefaction, price)
		exports["bank"]:addBankTransactionLog(-govID, -impounder, price, 16, string.upper(state).." VIN #"..vin.." BY "..impounder_name)
		exports.logs:dbLog(govF, 25 , {thefaction}, "$"..exports.global:formatMoney(price).." - "..string.upper(state).." VIN #"..vin.." BY "..impounder_name)
	else
		exports.hud:sendBottomNotification(source, impName, "Government could not afford to pay for your service.")
	end
	outputChatBox("Report has been sent to the Impound Desk. You can view it from there.", source, 255,194,14)
	--Close GUI
	triggerClientEvent(source, "tow:reEnableImpGui", source, true)
end
addEvent("tow:leoStartImpounding", true)
addEventHandler("tow:leoStartImpounding", root, leoStartImpounding)

function getAFreeLane(laneType)
	local allLanes = laneType == "all"
	
	local nextLane, usedLanes, totalLanes = false, 0, 0

	for k,v in ipairs(getImpoundLanes()) do
		if v.lane_type == laneType or allLanes then
			totalLanes = totalLanes + 1
			if v.veh ~= "0" then
				usedLanes = usedLanes + 1
			else
				nextLane = v
			end
		end
	end
	
	return nextLane, usedLanes, totalLanes
end

function unimpVeh(vehid, message, player, paidPrice)
	local veh = exports.pool:getElement("vehicle", tonumber(vehid))
	if veh then
		local impounder = getElementData(veh, "Impounded") or 0
		if impounder == 0 then
			return false, "Vehicle is currently not impounded."
		end
		local impounder = getElementData(veh, "impounder") or towingID
		if impounder == pdID or impounder == towingID then

			local owner = getElementData(veh, "owner")
			local account = exports.cache:getAccountFromCharacterId(owner)
			local characterName = exports.cache:getCharacterNameFromID(owner) or "No-one"
			local vehName = exports.global:getVehicleName(veh)
			local vin = getElementData(veh, "show_vin") == 1 and getElementData(veh, "dbid") or "No VIN"

			local dcmsg = "RELEASED"
			if message then
				dcmsg = message
			end

			local dadate = getDateTimeStr()

			local factionShort = TOWING_NAME
			if impounder == pdID then
				factionShort = POLICE_NAME
			end

			local discordReport = ""

			local first, last = getPlayerNameFirstLast(player)

			if string.find(dcmsg, "CLAIMED") then
				discordReport = discordReport.."`Impound Ownership Claim ("..factionShort..") - "..dadate.."`\n"
				discordReport = discordReport.."- **Vehicle**: "..vehName.." - VIN: "..vin.." (( ID "..vehid.." ))\n"

				if owner > 0 and account then
					-- notification
					--exports.announcement:makePlayerNotification(account.id, "Impound Notice"," Your "..vehName.." (VIN "..vehid..")".." (owned by "..characterName..") has been claimed by "..exports["factions"]:getFactionName(impounder)..". This means that you no longer own it. It happened because the vehicle was abandoned in the county Impound lot.")
				end
				discordReport = discordReport.."- **Details**: Claimed for "..factionShort.." by: "..first.." "..last.."\n"
			elseif string.find(dcmsg, "RELEASED BY ") then
				discordReport = discordReport.."`Impound Force Release ("..factionShort..") - "..dadate.."`\n"
				discordReport = discordReport.."- **Vehicle**: "..vehName.." - VIN: "..vin.." (( ID "..vehid.." ))\n"


				if owner > 0 and account then
					--notification
					--exports.announcement:makePlayerNotification(account.id, "Impound Notice"," Your "..vehName.." (VIN "..vehid..")".." (owned by "..characterName..") has been released from the Impound (free) by "..exports["factions"]:getFactionName(impounder)..".")
				end
				discordReport = discordReport.."- **Details**: Released (free) by: "..first.." "..last.." - "..factionShort.."\n"
			else
				discordReport = discordReport.."`Impound Release ("..factionShort..") - "..dadate.."`\n"
				discordReport = discordReport.."- **Vehicle**: "..vehName.." - VIN: "..vin.." (( ID "..vehid.." ))\n"

				discordReport = discordReport.."- **Details**: Released by: "..first.." "..last.." (owner)\n"
				discordReport = discordReport.."- **Fee paid**: $"..exports.global:formatMoney(paidPrice).."\n"
			end

			exports.mysql:query_free("UPDATE vehicles SET Impounded=0 WHERE id="..vehid)
			setElementFrozen(veh, false)
            local x, y, z, rx,ry,rz, int, dim = getReleasePosition()
            setElementPosition(veh, x, y, z)
            setElementRotation(veh, rx,ry,rz)
            setElementInterior(veh, int)
            setElementDimension(veh, dim)
            setVehicleLocked(veh, false)
            exports["anticheat"]:changeProtectedElementDataEx(veh, "enginebroke", 0, true)
            setVehicleDamageProof(veh, false)
            setVehicleEngineState(veh, false)
            exports["anticheat"]:changeProtectedElementDataEx(veh, "handbrake", 0, true)
            exports["anticheat"]:changeProtectedElementDataEx(veh, "Impounded", 0, true)
            exports["anticheat"]:changeProtectedElementDataEx(veh, "clamped", 0, true)
			exports["anticheat"]:changeProtectedElementDataEx(veh, "impounder", nil, false, true)

            updateVehPos(veh)
			exports["anticheat"]:changeProtectedElementDataEx(veh, "interior", int)
			exports["anticheat"]:changeProtectedElementDataEx(veh, "dimension", dim)

			--Detach it
			if isElementAttached(veh) then
				detachElements(veh)
				setElementCollisionsEnabled(veh, true)
			end

			setElementInterior(veh, getElementData(veh, "interior"))
			setElementDimension(veh, getElementData(veh, "dimension") or 0)


			--Respawn it
			respawnVehicle(veh)
			setVehicleLocked(veh, false)
			if source then
				--Create report
				local report = ""
				if impounder == 1 then
					report = report..POLICE_NAME.." Impound Report - "..dadate.."\n"
				else
					report = report..TOWING_NAME.." Impound Report - "..dadate.."\n"
				end
				report = report.."\nReleased by "..exports.global:getPlayerName(source)


				exports.mysql:query_free("INSERT INTO mdc_impounds SET veh="..vehid..", content='"..exports.mysql:escape_string(report).."', reporter='"..exports.mysql:escape_string(exports.global:getPlayerName(source)).."' ")

				exports.logs:dbLog(source, govID, {  veh }, dcmsg)
			end
            exports.mysql:query_free("UPDATE leo_impound_lot SET veh=0, release_date=NULL, fine=0, faction=0 WHERE veh="..vehid)
            return true, "You have unimpounded vehicle #" .. vehid .. "."
		else
			return false, "You are not authorized to release vehicle from this impounder."
		end
	else
		return false, "Vehicle not found."
	end
end

-- triggered from MDC Unimpound button
function unimpoundedVeh(vehId)
	local state, reason = unimpVeh(vehId, "RELEASED FROM MDC", client, 0)
	outputChatBox(reason, source)
	triggerEvent( "mdc-system:search", client, vehId, 3 )
	return state
end
addEvent("tow:unimpoundedVeh", true)
addEventHandler("tow:unimpoundedVeh", root, unimpoundedVeh)

-- triggered from Payday
function sendImpoundStats(thePlayer, cmd)
	if thePlayer and cmd then
		if not exports["factions"]:isPlayerFactionLeader(thePlayer, towingID) then return end
	end

	-- at the end of the week
	local stats = {
		["currentlyImpounded"] = 0,
		["impounded"] = 0,
		["released"] = 0,
	}

	if thePlayer and cmd then
		outputChatBox("Impound statistics have been sent to "..TOWING_NAME.." Discord.", thePlayer, 0,255,0)
	end
end
addEvent("tow:sendImpoundStats", true)
addEventHandler("tow:sendImpoundStats", root, sendImpoundStats)

function getImpoundLanes(factionId)
	local imps = {}
	local q = exports.mysql:query("SELECT * FROM leo_impound_lot "..(factionId and ("WHERE faction="..factionId) or "").." ORDER BY lane")
	while q do
		local lane = exports.mysql:fetch_assoc(q)
		if not lane then break end
		table.insert(imps, lane)
	end
	exports.mysql:free_result(q)
	return imps
end

local tempVehs = {}
local removeTempVehs = nil

function removeTempVeh(laneId)

	if isTimer(removeTempVehs) then
		killTimer(removeTempVehs)
	end

	for k, veh in ipairs(tempVehs) do
		local vehid = getElementData(veh, "impound:laneveh")
		if (laneId and vehid == laneId) or not laneId then
			destroyElement(veh)
			table.remove(tempVehs, k)
		end
	end
end

function addTempVeh(model, x, y, z, rx, ry, rz, int, dim, laneid)
	local tv = createVehicle(model, x,y,z, rx,ry,rz)
	setElementInterior(tv, int)
	setElementDimension(tv, dim)
	setElementAlpha(tv, 50)
	setElementFrozen(tv, true)
	setElementCollisionsEnabled(tv, false)
	setVehicleLocked(tv, true)
	setElementData(tv, "impound:laneveh", laneid, false)
	table.insert(tempVehs, tv)

	if isTimer(removeTempVehs) then
		killTimer(removeTempVehs)
	end
	removeTempVehs = setTimer(removeTempVeh, 60 * 60000, 1)
end

function addLane(player, cmd)
	if not exports.integration:isPlayerHeadAdmin(player) then
		return
	end

	local veh = getPedOccupiedVehicle(player)
	if not veh then
		return outputChatBox("You gotta be in a vehicle to add a lane so it uses proper position and rotation.", player, 255,0,0)
	end

	local x, y, z = getElementPosition(veh)
	local rx, ry, rz = getElementRotation(veh)
	local int = getElementInterior(veh)
	local dim = getElementDimension(veh)

	local laneType = getVehicleLaneType(getVehicleType(veh))
	if not laneType then
		return outputChatBox("This vehicle type is not supported.", player, 255,0,0)
	end
	local id = mysql:query_insert_free("INSERT INTO leo_impound_lot SET x="..x..", y="..y..", z="..z..", rx="..rx..", ry="..ry..", rz="..rz..", `int`="..int..", `dim`="..dim..", `faction`="..towingID..", `lane_type`='"..laneType.."'")
	if not id then
		return outputChatBox("Failed to insert into DB table leo_impound_lot", player, 255, 0, 0)
	end

	addTempVeh(getElementModel(veh), x, y, z, rx, ry, rz, int, dim, id)
	outputChatBox("Impound "..laneType.." lane [#"..id.."] added for faction #"..towingID..". Other commands: /dellane and /clearlanes", player, 255, 255, 255)
end
addCommandHandler("addlane", addLane)
addCommandHandler("addbikelane", addLane)

local uSure = {}

function clearLanes(player, cmd)
	if not exports.integration:isPlayerHeadAdmin(player) then
		return
	end

	local totalLanes = getImpoundLanes()
	local impVehs = {}
	for k, lane in ipairs(totalLanes) do

        local vehid = tonumber(lane['veh'])
		if vehid > 0 then
			local theVehicle = exports.pool:getElement("vehicle", vehid)
			if theVehicle then
				table.insert(impVehs, vehid)
			end
		end
	end
	exports.mysql:free_result(q)

	if #impVehs > 0 then
		outputChatBox("The impound is not empty! There are "..(#impVehs).." real vehicles impouned. You need to unimpound them first.", player, 255, 50, 50)
		return outputChatBox("Vehicle IDs: "..table.concat(impVehs, ", "), player, 255, 50, 50)
	end

	if not isTimer(uSure[player]) then
		outputChatBox("Are you sure you wish to delete ALL impound lanes? Type /"..cmd.." again to proceed.", player, 255, 125, 125)
		uSure[player] = setTimer(function()
			uSure[player] = nil
		end, 5000, 1)
		return
	end
	killTimer(uSure[player])
	uSure[player] = nil

	if not (exports.mysql:query_free("DELETE FROM leo_impound_lot") and exports.mysql:query_free("ALTER TABLE leo_impound_lot AUTO_INCREMENT = 1")) then
		return outputChatBox("Error deleting impound lanes.", player, 255, 0, 0)
	end

	outputChatBox("Total of "..(#totalLanes).." impound lanes deleted.", player, 255, 255, 255)
	removeTempVeh()
end
addCommandHandler("clearlanes", clearLanes)

function deleteLane(player, cmd, id)
	
	if not exports.integration:isPlayerHeadAdmin(player) then
		return
	end

	id = tonumber(id)
	if not id then
		return outputChatBox("SYNTAX: /"..cmd.." [impound lane id]", player, 255, 255, 255)
	end

	for k, lane in ipairs(getImpoundLanes()) do
		local laneid = tonumber(lane['lane'])
		if laneid == id then
			local vehid = tonumber(lane['veh'])
			if vehid > 0 then
				local theVehicle = exports.pool:getElement("vehicle", vehid)
				if theVehicle then
					return outputChatBox("The vehicle in this lane (ID #"..vehid..") is still impounded. Unimpound it first.", player, 255, 50, 50)
				end
			end

			if not exports.mysql:query_free("DELETE FROM leo_impound_lot WHERE lane="..id) then
				return outputChatBox("Error deleting impound lane #"..id, player, 255, 0, 0)
			end

			removeTempVeh(id)
			return outputChatBox("Impound lane #"..id.." deleted.", player, 255, 255, 255)
		end
	end

	outputChatBox("No impound lane found with ID #"..id, player, 255, 0, 0)
end
addCommandHandler("dellane", deleteLane)

function getLaneFromVeh(vehid)
	return exports.mysql:query_fetch_assoc("SELECT * FROM leo_impound_lot WHERE veh="..vehid)
end

function openReleaseGUI(pedName)
	local powers = {
		["faction"] = nil,
		["perms"] = {
			["view_reports"] = false,
			["free_release"] = false,
			["claim_ownership"] = false,
		},
	}


	local duty = getElementData(source, "duty") or 0
	if duty > 0 then
		local foundPackage = exports["factions"]:getCurrentFactionDuty(source)
		if foundPackage and tonumber(foundPackage) == pdID or tonumber(foundPackage)==towingID then

			powers["faction"] = foundPackage

			if tonumber(foundPackage) == pdID then
				powers["perms"]["view_reports"] = true

				if exports["factions"]:isPlayerFactionLeader(source, foundPackage) then
					powers["perms"]["free_release"] = true
				end
			elseif tonumber(foundPackage) == towingID then
				
				powers["perms"]["view_reports"] = true
				powers["perms"]["free_release"] = true
				
				if exports["factions"]:isPlayerFactionLeader(source, foundPackage) then
					powers["perms"]["claim_ownership"] = true
				end
			
			elseif tonumber(foundPackage) == govID then
				powers["perms"]["view_reports"] = true
			end
		end
	end

	local vehs = {}
	local empty = true
	for i, veh in pairs(exports.pool:getPoolElementsByType("vehicle")) do

		local oneVeh = {}

		local owner = getElementData(veh, "owner")
		local vfaction = getElementData(veh, "faction")
		local ownsit = owner == getElementData(source, "dbid") or exports["factions"]:isPlayerInFaction(source, vfaction)

		local impounded = getElementData(veh, "Impounded") or 0
		local impounder = getElementData(veh, "impounder")

		if impounded ~= 0 and (ownsit or (powers["perms"]["view_reports"])) then

			oneVeh.vin = getElementData(veh, "dbid")
			oneVeh.model = exports.global:getVehicleName(veh)
			oneVeh.impounder = impounder

			-- day of the month (1-31)
			local thatDay = tonumber(os.date("%d", impounded))
			if thatDay == getRealTime().monthday then
				oneVeh.impounded = 0
			else
				local Diff = getRealTime().timestamp - impounded
				oneVeh.impounded = math.abs(math.ceil(Diff / 86400))
			end

			oneVeh.lane = getLaneFromVeh(oneVeh.vin)
			vehs[oneVeh.vin] = oneVeh
			empty = false
		end
	end

	if not empty then
		local _, used, total = getAFreeLane("all")
		return triggerClientEvent(source, "tow:openReleaseGUI", source, vehs, {used, total}, powers)
	else
		if powers["perms"]["view_reports"] then

			return exports.global:sendLocalText( source, " [English] "..pedName.." says: The impound for "..exports["factions"]:getFactionName(powers["faction"]).." is empty.", 255, 255, 255, 10 )
		else
			return exports.global:sendLocalText( source, " [English] "..pedName.." says: "..(getConvoText("no_car_to_release")), 255, 255, 255, 10 )
		end
	end
end
addEvent("tow:openReleaseGUI", true)
addEventHandler("tow:openReleaseGUI", root, openReleaseGUI)

function unimpoundThisInt(thePlayer, commandName)
	if exports.integration:isPlayerHeadAdmin(thePlayer) then

		local dim = getElementDimension(thePlayer)
		if dim == 0 then
			outputChatBox("You are not in an interior.", thePlayer, 255,0,0)
			return
		end

		local count = 0

		for i, theVehicle in pairs(getElementsByType("vehicle")) do
			local dimv = getElementDimension(theVehicle)
			if dim == dimv then
				if getElementData(theVehicle, "Impounded") ~= 0 then
					local dbid = getElementData(theVehicle, "dbid")
					executeCommandHandler("aunimpound2", thePlayer, dbid)
					count = count + 1
				end
			end
		end
		if count ~= 0 then
			outputChatBox(count.." vehicles unimpounded in dimension #"..dim..".", thePlayer, 0, 255, 0)
		else
			outputChatBox("No vehicles in this interior were unimpounded.", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("aunimpoundint", unimpoundThisInt)

function unimpoundVeh(thePlayer, commandName, vehid)
    if thePlayer then
        if not vehid then
            outputChatBox("SYNTAX: /" .. commandName .. " [Vehicle ID]", thePlayer, 255, 194, 14)
        else
            local veh = exports.pool:getElement("vehicle", tonumber(vehid))
            if not veh then
                outputChatBox("Invalid Vehicle.", thePlayer, 255, 0, 0)
            else
                if getElementData(veh, "Impounded") and getElementData(veh, "Impounded") ~= 0 then
                    if commandName == "aunimpound" or commandName == "aunimpound2" then
                        if exports.integration:isPlayerTrialAdmin(thePlayer)  then

                            -- full release
                            if commandName == "aunimpound" then
                                setElementFrozen(veh, false)
                                local x, y, z, int, dim, rotation = getReleasePosition(getElementData(veh, "impounder"))
                                setElementPosition(veh, x, y, z)
                                setElementRotation(veh, 0, 0, rotation)
                                setElementInterior(veh, int)
                                setElementDimension(veh, dim)
                                setVehicleLocked(veh, true)
                                setVehicleDamageProof(veh, false)
                                setVehicleEngineState(veh, false)
                                exports["anticheat"]:changeProtectedElementDataEx(veh, "handbrake", 0, true)
                                updateVehPos(veh)
                                triggerEvent("parkVehicle", thePlayer, veh)
                            end

							exports["anticheat"]:changeProtectedElementDataEx(veh, "enginebroke", 0, true)
							exports["anticheat"]:changeProtectedElementDataEx(veh, "Impounded", 0)

							local adminTitle = exports.integration:getStaffTitle("admin", exports["integration"]:getAdminLevel(thePlayer))
							local playerName = getPlayerName(thePlayer):gsub("_", " ")
							outputChatBox("You have unimpounded vehicle #" .. vehid .. ".", thePlayer, 0, 255, 0)
							exports.global:sendMessageToAdmins("AdmWarn: " .. adminTitle .. " unimpounded vehicle #" .. vehid .. ".")
							local report = "(( ADMIN UNIMPOUND by "..playerName.." ))\n"
							local realTime = getRealTime()
                            local dadate = string.format("%04d/%02d/%02d", realTime.year + 1900, realTime.month + 1, realTime.monthday )
                            report = report.."Date: "..dadate..""
							exports.mysql:query_free("INSERT INTO mdc_impounds SET veh="..vehid..", content='"..exports.mysql:escape_string(report).."', reporter='"..exports.mysql:escape_string(playerName).."' ")
							exports.mysql:query_free("UPDATE leo_impound_lot SET veh=0, release_date=NULL, fine=0 WHERE veh="..vehid.." LIMIT 1")
							exports.logs:logMessage("[ADMIN-UNIMPOUND] " .. playerName .. " has unimpounded vehicle #" .. vehid .. ".", 9)
                        end
                    end
                else
                    outputChatBox("Vehicle #" .. vehid .. " is not currently impounded.", thePlayer, 255, 0, 0)
                end
            end
        end
    end
end
addCommandHandler("aunimpound", unimpoundVeh)
addCommandHandler("aunimpound2", unimpoundVeh)

function release(pedName, vehid, cost, override, claim, factionId)
	local lane = exports.mysql:query_fetch_assoc("SELECT CASE WHEN release_date IS NULL THEN 'seized' ELSE UNIX_TIMESTAMP(release_date) END AS release_timestamp FROM leo_impound_lot WHERE veh="..vehid.." LIMIT 1")
	local veh = exports.pool:getElement('vehicle', vehid)
	if not veh then
		return outputChatBox("Internal Error. Vehicle (#"..TO_SECONDS..") not found.", source, 255, 0, 0)
	end
	if not lane or lane.release_timestamp == mysql_null() then
		if veh then
			exports['anticheat']:changeProtectedElementDataEx(veh, 'Impounded', 0, true)
		end
		return outputChatBox("Internal Error. Vehicle not found in impound database, please get assistance from admins.", source, 255, 0, 0)
	end


	if not override then

		if lane.release_timestamp == "seized" then
			exports.global:sendLocalText( source, " [English] "..pedName.." says: I'm sorry, that vehicle is seized. I can't release it until further notice, you gotta contact "..POLICE_NAME.." about that.", 255, 255, 255, 10 )
			return false
		end
		local now = tonumber(os.time(os.date('*t')))
		if tonumber(lane.release_timestamp) > now then
			exports.global:sendLocalText( source, " [English] "..pedName.." says: Well, you cannot retrieve this vehicle yet. Check the release date again.", 255, 255, 255, 10 )
			return false
		end

		if not exports.global:takeMoney(source, cost) then
			exports.global:sendLocalText( source, " [English] "..pedName.." says: Can I have $"..exports.global:formatMoney(cost).." please..", 255, 255, 255, 10 )
			return false
		end
	else

		local impounder = tonumber(getElementData(veh, "impounder"))
		if impounder ~= factionId then
			return outputChatBox("You are not allowed to release this vehicle that was impounded by "..exports["factions"]:getFactionName(impounder)..".", source, 255,255,0)
		end

	end

	local factionShort = TOWING_NAME
	if factionId == pdID then
		factionShort = POLICE_NAME
	end

	local dcmsg = "RELEASED"
	if override then
		if claim then
			dcmsg = "CLAIMED BY "..factionShort
		else
			dcmsg = "RELEASED BY "..factionShort
		end
	end

	local state, reason = unimpVeh(vehid, dcmsg, source, cost)
	if state then
		if override then
			if claim then
				exports.global:sendLocalText( source, " [English] "..pedName.." says: Vehicle VIN #"..vehid.." was released and is now registered to '"..exports["factions"]:getFactionName(factionId)..".", 255, 255, 255, 10 )

				local query = mysql:query_free("UPDATE vehicles SET faction='"..factionId.."', owner = -1, lastUsed=NOW() WHERE id='" .. mysql:escape_string(vehid) .. "'")
				if query then
					exports["vehicle_load"]:loadOneVehicle(tonumber(vehid))

					call( getResourceFromName( "item-system" ), "deleteAll", 3, vehid )

					for k,player in ipairs(exports.pool:getPoolElementsByType("player")) do
						if exports["factions"]:isPlayerInFaction(player, factionId) then
							outputChatBox(getPlayerName(source):gsub("_", " ").." has claimed vehicle VIN #"..vehid.." that was impounded for "..exports["factions"]:getFactionName(factionId)..".", player, 73, 244, 76)
						end
					end
				end
			else
				exports.global:sendLocalText( source, " [English] "..pedName.." says: Vehicle with VIN #"..vehid.." was released. It should be outside now.", 255, 255, 255, 10 )
			end
		else

			local thefaction = exports["factions"]:getFactionFromID(govID) -- GOV will now get paid
			if thefaction and not override then
				if exports["bank"]:giveBankMoney(thefaction, cost) then
					exports["bank"]:addBankTransactionLog(getElementData(source,"dbid"), -getElementData(thefaction, "id"), cost, 16, "IMPOUND RELEASE VIN #"..vehid)
					exports.logs:dbLog(source, 25 , {thefaction}, "$"..exports.global:formatMoney(cost).." - IMPOUND RELEASE VIN #"..vehid)
				end
			end

			exports.global:sendLocalText( source, " [English] "..pedName.." says: Your vehicle has been released. It should be outside.", 255, 255, 255, 10 )
			outputChatBox("Your vehicle was parked outside of the "..impName..".", source, 0,255,0)

			exports.logs:dbLog(source, factionId, {  veh }, "UNIMPOUNDED BY OWNER")
		end

		triggerClientEvent(source, "tow:disableVehicleEntryFromGUI", source, vehid)
		-- outputChatBox("(( Remember to /park it elsewhere so it does not respawn here! ))", source, 255, 255, 0)
	else
		exports.global:sendLocalText( source, " [English] "..pedName.." says: Opps, sorry. "..reason, 255, 255, 255, 10 )
	end
end
addEvent("tow:release", true)
addEventHandler("tow:release", root, release)

function showIRforveh(id, modelname, daysago)
	imps = {}
	local q = exports.mysql:query("SELECT * FROM mdc_impounds WHERE veh="..id)
	while q do
		local row = exports.mysql:fetch_assoc(q)
		if not row then break end
		table.insert(imps, row)
	end
	exports.mysql:free_result(q)

	triggerClientEvent(source, "impound:showReports", source, imps, id, modelname, daysago)
end
addEvent("impound:showIRs", true)
addEventHandler("impound:showIRs", root, showIRforveh)

function getDateTimeStr()
	local realTime = getRealTime()
	return string.format("%04d/%02d/%02d", realTime.year + 1900, realTime.month + 1, realTime.monthday ).." "..string.format("%02d:%02d", realTime.hour, realTime.minute)
end

function fixBuggedImpoundedVehicles(thePlayer)
    if not exports.integration:isPlayerHeadAdmin(thePlayer) then return end

	local freed = {}

    local q = exports.mysql:query("SELECT * FROM leo_impound_lot WHERE veh > 0 ORDER BY lane")
    while q do
        local lane = exports.mysql:fetch_assoc(q)
        if not lane then break end

        local vehid = tonumber(lane['veh'])
        local theVehicle = exports.pool:getElement("vehicle", vehid)
        if not theVehicle then
        	local qh1 = dbQuery(mysql:getConn("mta"), "SELECT * FROM vehicles WHERE id=? ORDER BY id ASC", vehid)
		    local result1, num_rows = dbPoll ( qh1, 10000 )


		    if result1 and num_rows > 0 then
		    	for _, row in pairs(result1) do
		    		if tonumber(row['deleted']) == 1 then
						if exports.mysql:query_free("UPDATE leo_impound_lot SET veh=0, release_date=NULL, fine=0 WHERE veh="..vehid.." LIMIT 1") then
			    			table.insert(freed, vehid)
						end
		    		end
		    	end
		    end
        end
    end

    for k, vehid in pairs(freed) do
    	outputChatBox("Vehicle #"..vehid.." removed from impound table.", thePlayer)
    end
    outputChatBox(#freed.." bugged impounded vehicles fixed.", thePlayer, 0,255,0)
end
addCommandHandler("fixbuggedimpound", fixBuggedImpoundedVehicles, false, false)

function disableEntryToTowedVehicles(thePlayer, seat, jacked, door)
    if isElement(thePlayer) and getElementType(thePlayer)=="player" then
        if (getVehicleTowingVehicle(source)) then
            if seat == 0 then
                outputChatBox("You cannot enter a vehicle being towed!", thePlayer, 255, 100, 100)
                cancelEvent()
            end
        end
    end
end
addEventHandler("onVehicleStartEnter", getRootElement(), disableEntryToTowedVehicles)

function updateVehPos(veh)
    local x, y, z = getElementPosition(veh)
    local rx, ry, rz = getVehicleRotation(veh)

    local interior = getElementInterior(veh)
    local dimension = getElementDimension(veh)
    local dbid = getElementData(veh, "dbid")
    mysql:query_free("UPDATE vehicles SET x='" .. mysql:escape_string(x) .. "', y='" .. mysql:escape_string(y) .."', z='" .. mysql:escape_string(z) .. "', rotx='" .. mysql:escape_string(rx) .. "', roty='" .. mysql:escape_string(ry) .. "', rotz='" .. mysql:escape_string(rz) .. "', currx='" .. mysql:escape_string(x) .. "', curry='" .. mysql:escape_string(y) .. "', currz='" .. mysql:escape_string(z) .. "', currrx='" .. mysql:escape_string(rx) .. "', currry='" .. mysql:escape_string(ry) .. "', currrz='" .. mysql:escape_string(rz) .. "', interior='" .. mysql:escape_string(interior) .. "', currinterior='" .. mysql:escape_string(interior) .. "', dimension='" .. mysql:escape_string(dimension) .. "', currdimension='" .. mysql:escape_string(dimension) .. "' WHERE id='" .. mysql:escape_string(dbid) .. "'")
    setVehicleRespawnPosition(veh, x, y, z, rx, ry, rz)
    exports["anticheat"]:changeProtectedElementDataEx(veh, "respawnposition", {x, y, z, rx, ry, rz}, false)
end

function CanTowTruckDriverVehPos(thePlayer, commandName)
    local ret = 0
    if (isElementWithinColShape(thePlayer, impounderCol)) then
        if exports.factions:isPlayerInFaction(thePlayer, 4) then
            ret = 2
        else
            ret = 1
        end
    end
    return ret
end