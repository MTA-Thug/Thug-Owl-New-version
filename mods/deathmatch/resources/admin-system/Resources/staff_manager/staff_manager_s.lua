function getStaffInfo(username, error)
	local thePlayer = source
	local error1 = error
	
	dbQuery(function(qh, username, error, source)
		local result = dbPoll(qh, 0)
		if result and #result > 0 then
			local changelogs = {}
			local mQuery1 = mysql:query("SELECT (CASE WHEN to_rank>from_rank THEN 1 ELSE 0 END) AS promoted, s.id, s.userid, team, from_rank, to_rank, s.`by` AS `by`, details, DATE_FORMAT(date,'%b %d, %Y %h:%i %p') AS date FROM staff_changelogs s WHERE s.userid="..result[1]["id"].." ORDER BY id DESC")
			
			while true do
				local row = mysql:fetch_assoc(mQuery1)
				if not row then break end
				row.userid = exports.cache:getUsernameFromId(row.userid)
				row.by = exports.cache:getUsernameFromId(row.by)
				table.insert(changelogs, row )
			end
			
			mysql:free_result(mQuery1)
			local staffInfo = {}
			staffInfo.user = result[1]
			staffInfo.changelogs = changelogs
			staffInfo.error = error1
			
			triggerClientEvent(thePlayer, "staff:sendBackStaffManagerData", thePlayer, staffInfo)
		end
	end, {username, error, source}, exports.mysql:getConn("mta_owl"), "SELECT id, username, admin, vct, scripter, mapper, supporter, fmt FROM accounts WHERE username=?", username)
end
addEvent("staff:getStaffInfo", true)
addEventHandler("staff:getStaffInfo", root, getStaffInfo)

function getTeamsData()
	local thePlayer = source
	local users = {}
	dbQuery(
		function(qh, staffTitles, users)
			local result = dbPoll(qh, 0)
			if result then
				for _, row in pairs(result) do
					for i, k in pairs(staffTitles) do
						if not users[i] then users[i] = {} end
						-- fetch report count
						local reportsQuery = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT adminreports FROM account_details WHERE account_id = ?", row.id)
						local reportsResult = dbPoll(reportsQuery, -1)
						row.adminreports = (reportsResult[1] and reportsResult[1].adminreports) or 0
						dbFree(reportsQuery)
						--
						if tonumber(row.admin) > 0 and i == "admin" then
							if not row.rank then row.rank = {} end
							row.rank[i] = tonumber(row.admin)
							table.insert(users[i], row)
						end
						if tonumber(row.supporter) > 0 and i == "supporter" then
							if not row.rank then row.rank = {} end
							row.rank[i] = tonumber(row.supporter)
							table.insert(users[i], row)
						end
						if tonumber(row.vct) > 0 and i == "vmt" then
							if not row.rank then row.rank = {} end
							row.rank[i] = tonumber(row.vct)
							table.insert(users[i], row)
						end
						if tonumber(row.scripter) > 0 and i == "scripter" then
							if not row.rank then row.rank = {} end
							row.rank[i] = tonumber(row.scripter)
							table.insert(users[i], row)
						end
						if tonumber(row.mapper) > 0 and i == "map" then
							if not row.rank then row.rank = {} end
							row.rank[i] = tonumber(row.mapper)
							table.insert(users[i], row)
						end
						if tonumber(row.fmt) > 0 and i == "fmt" then
							if not row.rank then row.rank = {} end
							row.rank[i] = tonumber(row.fmt)
							table.insert(users[i], row)
						end
					end
				end
				triggerClientEvent(thePlayer, "staff:sendBackStaffTeamData", thePlayer, users )
			else
				dbFree(qh)
			end
		end
	, {staffTitles, users}, exports.mysql:getConn("mta_owl"), "SELECT id, username, admin, vct, scripter, supporter, mapper, fmt FROM accounts WHERE admin > 0 OR supporter > 0 OR vct > 0 OR scripter>0 OR mapper>0 OR fmt>0 GROUP BY id ORDER BY admin DESC, vct DESC, scripter DESC, mapper, supporter DESC")
end
addEvent("staff:getTeamsData", true)
addEventHandler("staff:getTeamsData", root, getTeamsData)

function editStaff(userid, ranks, details)
	local error = nil
	if not userid or not tonumber(userid) then
		outputChatBox("Internal Error!", source, 255, 0, 0)
		return false
	else
		userid = tonumber(userid)
	end
	local target = false
	for i, player in pairs(getElementsByType("player")) do
		if getElementData(player, "account:id") == userid then
			target = player
			break
		end
	end
	local thePlayer = source
	
	dbQuery(function(qh, userid, staffTitles, target, userid, ranks, thePlayer)
		local result = dbPoll(qh, 0)
		if result then
			local user = result[1]
			local tail = ''
			local details = "NULL"
			
			if ranks["admin"] and ranks["admin"] ~= tonumber(user.admin) then
				tail = tail.."admin="..ranks["admin"]..","
				mysql:query_free("INSERT INTO staff_changelogs SET userid="..userid..", details="..details..", `by`="..getElementData(thePlayer, "account:id")..", team='admin', from_rank="..user.admin..", to_rank="..ranks["admin"])
				exports.global:sendMessageToAdmins("[STAFF UPDATE] "..exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["admin"] > tonumber(user.admin) and "promoted" or "demoted").." '"..user.username.."' from ".. (staffTitles["admin"][tonumber(user.admin)] or "Player") .." to ".. (staffTitles["admin"][ranks["admin"]] or "Player")..".", true)
				exports.announcement:makePlayerNotification(target or user.id, "Staff Rank Updated", exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["admin"] > tonumber(user.admin) and "promoted" or "demoted").." you from "..(staffTitles["admin"][tonumber(user.admin)] or "Player").." to "..(staffTitles["admin"][ranks["admin"]] or "Player")..". \n" .. (ranks["admin"] > tonumber(user.admin) and "Congratulations!" or "Sorry!"))
			end
			if ranks["supporter"] and ranks["supporter"] ~= tonumber(user.supporter) then
				tail = tail.."supporter="..ranks["supporter"]..","
				mysql:query_free("INSERT INTO staff_changelogs SET userid="..userid..", details="..details..", `by`="..getElementData(thePlayer, "account:id")..", team='supporter', from_rank="..user.supporter..", to_rank="..ranks["supporter"])
				exports.global:sendMessageToAdmins("[STAFF UPDATE] "..exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["supporter"] > tonumber(user.supporter) and "promoted" or "demoted").." '"..user.username.."' from "..(staffTitles["supporter"][tonumber(user.supporter)] or "Player").." to "..(staffTitles["supporter"][ranks["supporter"]] or "Player")..".", true)
				exports.announcement:makePlayerNotification(target or user.id, "Staff Rank Updated", exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["supporter"] > tonumber(user.supporter) and "promoted" or "demoted").." you from "..(staffTitles["supporter"][tonumber(user.supporter)] or "Player").." to "..(staffTitles["supporter"][ranks["supporter"]] or "Player")..". \n" .. (ranks["supporter"] > tonumber(user.supporter) and "Congratulations!" or "Sorry!"))
				
				local staff_levels = getElementData(target, "staff_levels")
				staff_levels.supporter = ranks["supporter"]
			end
			if ranks["vmt"] and ranks["vmt"] ~= tonumber(user.vct) then
				tail = tail.."vct="..ranks["vmt"]..","
				mysql:query_free("INSERT INTO staff_changelogs SET userid="..userid..", details="..details..", `by`="..getElementData(thePlayer, "account:id")..", team='vmt', from_rank="..user.vct..", to_rank="..ranks["vmt"])
				exports.global:sendMessageToAdmins("[STAFF UPDATE] "..exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["vmt"] > tonumber(user.vct) and "promoted" or "demoted").." '"..user.username.."' from "..(staffTitles["vmt"][tonumber(user.vct)] or "Player").." to "..(staffTitles["vmt"][ranks["vmt"]] or "Player")..".", true)
				exports.announcement:makePlayerNotification(target or user.id, "Staff Rank Updated", exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["vmt"] > tonumber(user.vct) and "promoted" or "demoted").." you from "..(staffTitles["vmt"][tonumber(user.vct)] or "Player").." to "..(staffTitles["vmt"][ranks["vmt"]] or "Player")..". \n" .. (ranks["vmt"] > tonumber(user.vct) and "Congratulations!" or "Sorry!"))
			end
			if ranks["scripter"] and ranks["scripter"] ~= tonumber(user.scripter) then
				tail = tail.."scripter="..ranks["scripter"]..","
				mysql:query_free("INSERT INTO staff_changelogs SET userid="..userid..", details="..details..", `by`="..getElementData(thePlayer, "account:id")..", team='scripter', from_rank="..user.scripter..", to_rank="..ranks["scripter"])
				exports.global:sendMessageToAdmins("[STAFF UPDATE] "..exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["scripter"] > tonumber(user.scripter) and "promoted" or "demoted").." '"..user.username.."' from "..(staffTitles["scripter"][tonumber(user.scripter)] or "Player").." to "..(staffTitles["scripter"][ranks["scripter"]] or "Player")..".", true)
				exports.announcement:makePlayerNotification(target or user.id, "Staff Rank Updated", exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["scripter"] > tonumber(user.scripter) and "promoted" or "demoted").." you from "..(staffTitles["scripter"][tonumber(user.scripter)] or "Player").." to "..(staffTitles["scripter"][ranks["scripter"]] or "Player")..". \n" .. (ranks["scripter"] > tonumber(user.scripter) and "Congratulations!" or "Sorry!"))
			end
			if ranks["map"] and ranks["map"] ~= tonumber(user.mapper) then
				tail = tail.."mapper="..ranks["map"]..","
				mysql:query_free("INSERT INTO staff_changelogs SET userid="..userid..", details="..details..", `by`="..getElementData(thePlayer, "account:id")..", team='map', from_rank="..user.mapper..", to_rank="..ranks["map"])
				exports.global:sendMessageToAdmins("[STAFF UPDATE] "..exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["map"] > tonumber(user.mapper) and "promoted" or "demoted").." '"..user.username.."' from "..(staffTitles["map"][tonumber(user.mapper)] or "Player").." to "..(staffTitles["map"][ranks["map"]] or "Player")..".", true)
				exports.announcement:makePlayerNotification(target or user.id, "Staff Rank Updated", exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["map"] > tonumber(user.mapper) and "promoted" or "demoted").." you from "..(staffTitles["map"][tonumber(user.mapper)] or "Player").." to "..(staffTitles["map"][ranks["map"]] or "Player")..". \n" .. (ranks["map"] > tonumber(user.mapper) and "Congratulations!" or "Sorry!"))
			end
			if ranks["fmt"] and ranks["fmt"] ~= tonumber(user.fmt) then
				tail = tail.."fmt="..ranks["fmt"]..","
				mysql:query_free("INSERT INTO staff_changelogs SET userid="..userid..", details="..details..", `by`="..getElementData(thePlayer, "account:id")..", team='fmt', from_rank="..user.fmt..", to_rank="..ranks["fmt"])
				exports.global:sendMessageToAdmins("[STAFF UPDATE] "..exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["fmt"] > tonumber(user.fmt) and "promoted" or "demoted").." '"..user.username.."' from "..(staffTitles["fmt"][tonumber(user.fmt)] or "Player").." to "..(staffTitles["fmt"][ranks["fmt"]] or "Player")..".", true)
				exports.announcement:makePlayerNotification(target or user.id, exports.global:getPlayerFullIdentity(thePlayer, 1, true).." has "..(ranks["fmt"] > tonumber(user.fmt) and "promoted" or "demoted").." you from "..(staffTitles["fmt"][tonumber(user.fmt)] or "Player").." to "..(staffTitles["fmt"][ranks["fmt"]] or "Player")..".", (ranks["fmt"] > tonumber(user.fmt) and "Congratulations!" or "Sorry!"))
			end
			if tail ~= '' then
				tail = string.sub(tail, 1, string.len(tail)-1)
				if not dbExec(mysql:getConn("mta_owl"), dbPrepareString(mysql:getConn("mta_owl"), "UPDATE accounts SET " .. tail .. " WHERE id=" .. userid)) then
					outputChatBox("Internal Error!", thePlayer, 255, 0, 0)
					return false
				end
			end
			
			if target then exports.anticheat:changeProtectedElementDataEx(target, "staff_levels", ranks, true) end
			
			triggerEvent("staff:getStaffInfo", thePlayer, user.username)
		end
	end, {userid, staffTitles, target, userid, ranks, thePlayer}, exports.mysql:getConn("mta_owl"), "SELECT id, username, admin, vct, scripter, supporter, mapper, fmt FROM accounts WHERE id=?", userid)

end
addEvent("staff:editStaff", true)
addEventHandler("staff:editStaff", root, editStaff)