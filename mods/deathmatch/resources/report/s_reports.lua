mysql = exports.mysql
reports = { }
reportsToAward = 30
gcToAward = 75

local getPlayerName_ = getPlayerName
getPlayerName = function( ... )
	if not (...) or not isElement((...)) then
		return "Unknown"
	else
		s = getPlayerName_( ... )
		return s and s:gsub( "_", " " ) or s
	end
end

MTAoutputChatBox = outputChatBox
local function outputChatBox( text, visibleTo, r, g, b, colorCoded )
	if showExternalReportBox(visibleTo) then
		showToAdminPanel(text, visibleTo, r,g,b)
		outputConsole ( text, visibleTo)
	else
		--showToAdminPanel(text, visibleTo, r,g,b)
		if string.len(text) > 128 then -- MTA Chatbox size limit
			MTAoutputChatBox( string.sub(text, 1, 127), visibleTo, r, g, b, colorCoded  )
			outputChatBox( string.sub(text, 128), visibleTo, r, g, b, colorCoded  )
		else
			MTAoutputChatBox( text, visibleTo, r, g, b, colorCoded  )
		end
	end
end

function resourceStart(res)
	reports = exports.data:loadReports() or {}
end
addEventHandler("onResourceStart", getResourceRootElement(), resourceStart)

function resourceStop(res)
	exports.data:saveReports(reports)
end
addEventHandler("onResourceStop", getResourceRootElement(), resourceStop)

function getAdminCount()
	local online, duty, lead, leadduty = 0, 0, 0, 0
	for key, value in ipairs(getElementsByType("player")) do
		if (isElement(value)) then
			local level = exports["integration"]:getAdminLevel(value) or 0
			if level >= 1 then
				online = online + 1

				local aod = getElementData( value, "duty_admin" ) or 0
				if aod == 1 then
					duty = duty + 1
				end

				if level >= 4 then
					lead = lead + 1
					if aod == 1 then
						leadduty = leadduty + 1
					end
				end
			end
		end
	end
	return online, duty, lead, leadduty
end

function updateReportCount()
	local open = {}
	local handled = {}

	unanswered = {}
	local byadmin = {}
	local alreadyTold = {}

	for k, player in pairs(getElementsByType("player")) do
		unanswered[player] = { }
		byadmin[player] = { }
		open[player] = 0
		handled[player] = 0
		
		if exports.integration:isPlayerStaff(player) and getElementData(player, "loggedin") == 1 then
			local alreadyTold = {}
			
			for key, value in pairs(reports) do
				local staff, _, n, abrv = getReportInfo(value[7])
				
				if staff then
					if isPlayerInStaffTeam(player, staff) or value[5] == player and not alreadyTold[key] then
						open[player] = open[player] + 1
						alreadyTold[key] = true
						if value[5] then
							handled[player] = handled[player] + 1
							if not byadmin[player][value[5]] then
								byadmin[player][value[5]] = { key }
							else
								table.insert(byadmin[player][value[5]], key)
							end
						else
							table.insert(unanswered[player], abrv..""..tostring(key))
						end
					end
				end
			end
		end
	end

	-- admstr
	local online, duty, lead, leadduty, gm, gmduty = getAdminCount()

	for key, value in pairs(getElementsByType("player")) do
		if exports.integration:isPlayerStaff(value) then
			if exports.integration:isPlayerTrialAdmin(value) then
				--str = ":: "..gmduty.."/"..gm.." SUP :: " .. duty .."/".. online .." admins"
				str = ":: " .. duty .."/".. online .." admins"
			else
				str = ""
			end
			triggerClientEvent( value, "updateReportsCount", value, open[value], handled[value], unanswered[value], byadmin[value][value], str)
		end
	end
end

addEventHandler( "onElementDataChange", root,
	function(n)
		if getElementType(source) == "player" and (n == "staff_levels" or n == "duty_admin") then
			sortReports(false)
			
			updateReportCount()
		end
	end
)

function maximeReportsReminder()
	for key, value in ipairs(getElementsByType("player")) do
		local level = exports["integration"]:getAdminLevel(value) or 0
		local aod = getElementData( value, "duty_admin" ) or 0
		
		if (exports.integration:isPlayerTrialAdmin(value) and aod == 1) then
			showUnansweredReports(value)
		end
	end
end
setTimer(maximeReportsReminder, 5*60*1000 , 0) -- every 5 mins.

function sortReports(showMessage)
	-- reports[slot] = { }
	-- reports[slot][1] = source -- Reporter
	-- reports[slot][2] = reportedPlayer -- Reported Player
	-- reports[slot][3] = reportedReason -- Reported Reason
	-- reports[slot][4] = timestring -- Time reported at
	-- reports[slot][5] = nil -- Admin dealing with the report
	-- reports[slot][6] = alertTimer -- Alert timer of the report
	-- reports[slot][7] = reportType -- Type report
	-- reports[slot][8] = slot -- Report ID/Slot, used in rolling queue function / Maxime
	local sortedReports = {}
	local adminNotice = ""
	local gmNotice = ""
	local unsortedReports = reports

	for key , report in pairs(reports) do
		table.insert(sortedReports, report)
	end

	reports = sortedReports

	for key , report in pairs(reports) do
		if report[8] ~= key then
			adminNotice = adminNotice.."#"..report[8]..", "
			gmNotice = gmNotice.."#"..report[8]..", "
			if showMessage then
				outputChatBox("Su reporte ID#"..report[8].." Se ha trasladado a ID#"..key.." Gracias a los reportes que teníamos al frente se solucionaron.", report[1], 255, 195, 15)
			end
			exports.anticheat:setEld( report[1], "reportNum", report, 'one' )
			report[8] = key
		end
	end

	if showMessage then
		if adminNotice ~= "" then
			adminNotice = string.sub(adminNotice, 1, (string.len(adminNotice) - 2))
			local admins = exports.global:getAdmins()
			for key, value in ipairs(admins) do
				local adminduty = getElementData(value, "duty_admin")
				if (adminduty==1) then
					outputChatBox(" Reportes con ID "..adminNotice.." Se han desplazado hacia arriba.", value, 255, 195, 15)
				end
			end
		end
	end

end

function showCKList(thePlayer)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		outputChatBox("~~~~~~~~~ Solicitudes de CK ~~~~~~~~~", thePlayer, 255, 194, 15)

		local ckcount = 0
		local players = exports.pool:getPoolElementsByType("player")
		for key, value in ipairs(players) do
			local logged = getElementData(value, "loggedin")
			if (logged==1) then
				local requested = getElementData(value, "ckstatus")
				local reason = getElementData(value, "ckreason")
				local pname = getPlayerName(value):gsub("_", " ")
				local playerID = getElementData(value, "playerid")
				if requested=="requested" then
					ckcount = 1
					outputChatBox("Solicitud de CK de '" .. pname .. "' ("..playerID..") por la razón '" .. reason .. "'.", thePlayer, 255, 195, 15)
				end
			end
		end

		if ckcount == 0 then
			outputChatBox("None.", thePlayer, 255, 194, 15)
		else
			outputChatBox("Usa /cka [id] o /ckd [id] para responder a la(s) solicitud(es).", thePlayer, 255, 194, 15)
		end
	end
end
addCommandHandler("cks", showCKList)

function reportInfo(thePlayer, commandName, id)
	if exports.integration:isPlayerStaff(thePlayer) then
		if not (id) then
			outputChatBox("SYNTAX: " .. commandName .. " [ID]", thePlayer, 255, 194, 15)
		else
			id = tonumber(id)
			if reports[id] then
				local reporter = reports[id][1]
				local reported = reports[id][2]
				local reason = reports[id][3]
				local timestring = reports[id][4]
				local admin = reports[id][5]
				local staff, _, n, abrv, r, g, b = getReportInfo(reports[id][7])

				local playerID = getElementData(reporter, "playerid") or "Unknown"
				local reportedID = getElementData(reported, "playerid") or "Unknown"


				if staff then
					outputChatBox(" ["..abrv.." #" .. id .."] (" .. playerID .. ") " .. tostring(getPlayerName(reporter)) .. " reporte (" .. reportedID .. ") " .. tostring(getPlayerName(reported)) .. " en " .. timestring .. ".", thePlayer, r, g, b)
					outputChatBox("Razon: " .. reason, thePlayer, 70, 200, 30)
					--outputDebugString(getElementData(thePlayer, "report_panel_mod")) -- shit
					local handler = ""
					if (isElement(admin)) then
						local adminName = getElementData(admin, "account:username")
						outputChatBox(" [#" .. id .."] Este reporte está siendo gestionado por " .. getPlayerName(admin) .. " ("..adminName..").", thePlayer, 70, 200, 30)
					else
						--outputChatBox("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~", thePlayer, 255, 221, 117)
						--outputChatBox("   Type /ar " .. id .. " to accept this report. Type /togautocheck to turn on/off auto-check when accepting reports.", thePlayer, 255, 194, 15)
					end
				end


			else
				outputChatBox("Invalid Report ID.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("reportinfo", reportInfo, false, false)
addCommandHandler("reporteinfo", reportInfo, false, false)
addCommandHandler("ri", reportInfo, false, false)

function changeReportType(thePlayer, commandName, id, rID)
	if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
		if not (id) or not (rID) then
			outputChatBox("SYNTAX: " .. commandName .. " [Report ID] [Report Type ID]", thePlayer, 255, 194, 15)
			outputChatBox("SYNTAX: TIPOS DE REPORTES:", thePlayer, 255, 194, 15)
			for ha, lol in ipairs(reportTypes) do
				outputChatBox("#"..ha.." - "..lol[1], thePlayer, 255, 194, 15)
			end
		else
			id = tonumber(id)
			reportID = tonumber(rID)
			if reportID > #reportTypes or reportID < 1 then
				outputChatBox("Error: No se encontró un tipo de reporte con esa ID.", thePlayer, 255, 0, 0)
				return
			end
			if reports[id] then
				local reporter = reports[id][1]
				local reported = reports[id][2]
				local reason = reports[id][3]
				local timestring = reports[id][4]
				local oldReportType = reports[id][7]

				if oldReportType == reportID then
					outputChatBox("Error: El reporte ya era de ese tipo.", thePlayer, 255, 0, 0)
					return
				end

				local ostaff, _, oname, oabrv = getReportInfo(oldReportType)
				reports[id][7] = reportID
				local staff, _, name, abrv, r, g, b = getReportInfo(reportID)

				if not staff then
					outputChatBox("No hay miembros del personal auxiliar de ese tipo en línea.", thePlayer, 255, 0, 0)
					reports[id][7] = oldReportType
					return
				end
				
				updateReportCount()
				local playerID = getElementData(reporter, "playerid")
				local reportedID = getElementData(reported, "playerid")
				local adminUser = getElementData(thePlayer, "account:username")

				local players = exports.pool:getPoolElementsByType("player")
				local admins = exports.global:getAdmins()

				outputChatBox("Tu reporte ha sido cambiado de '"..oname.."'' a '"..name.."' por "..adminUser, reporter, 255, 126, 0)
	
				for key, value in pairs(admins) do
					local aDuty = getElementData(value, "duty_admin")
					if aDuty == 1 then
						outputChatBox("Reporte #"..id.." - Tipo cambiado de '"..oname.. "'' a '"..name.."'", value, 255, 126, 0)
					end
				end
				
				return
			else
				outputChatBox("Invalid Report ID.", thePlayer, 255, 0, 0)
			end
		end
	end
end
addCommandHandler("changereport", changeReportType, false, false)
addCommandHandler("cambiarreporte", changeReportType, false, false)
addCommandHandler("cr", changeReportType, false, false)
addCommandHandler("cp", changeReportType, false, false )

function playerQuit()
	if getElementData(source, 'reportNum') then
		exports.anticheat:setEld( source, "reportNum", nil, 'one' )
	end

	local originalReportID = getElementData(source, "adminreport")
	local update = false
	local alreadyTold = { }

	if originalReportID then
		-- find the actual report id
		local report = nil
		for i = 1, originalReportID do
			if reports[i] and reports[i][1] and reports[i][1] == source then
				report = i
				break
			end
		end
		if report and reports[report] then
			local theAdmin = reports[report][5]
			local staff, _, name, abrv, r, g, b = getReportInfo(reports[report][7])

			if (isElement(theAdmin)) then
				outputChatBox(" ["..abrv.." #" .. report .."] Jugador " .. getPlayerName(source) .. " a salido.", theAdmin, 255, 126, 0)--200, 240, 120)
				outputChatBox("Se te ha acreditado por gestionar este reporte.", theAdmin, 255, 126, 0)
				updateStaffReportCount( theAdmin, reports[report] )
			else
				if staff then -- Check if the aux players are online
					for key, value in pairs(getElementsByType("players")) do
						if getElementData(value, "loggedin") == 1 then
							if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
								local adminduty = getElementData(value, "duty_admin")
								if adminduty == 1 then
									outputChatBox(" ["..abrv.." #" .. report .."] Jugador " .. getPlayerName(source) .. " a salido.", value, 255, 126, 0)
									alreadyTold[value] = true
								end
							end
						end
					end
				end
			end

			local alertTimer = reports[report][6]

			if isTimer(alertTimer) then
				killTimer(alertTimer)
			end

			if reports[report] then
				reports[report] = nil -- Destroy any reports made by the player
			end
			update = true
		else
			outputDebugString('report/onPlayerQuit: ' .. getPlayerName(source) .. ' tiene un reporte indefinido pendiente')
		end
	end

	local alreadyTold = { }
	-- check for reports assigned to him, unassigned if necessary
	for i = 1, #reports do
		if reports[i] and reports[i][5] == source then
			reports[i][5] = nil
			local staff, _, name, abrv, r, g, b = getReportInfo(reports[i][7])
			if staff then -- Check if the aux players are online
				for key, value in pairs(getElementsByType("players")) do
					if getElementData(value, "loggedin") == 1 then
						if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
							local adminduty = getElementData(value, "duty_admin")
							if adminduty == 1 then
								local adminName = getElementData(source, "account:username")
								outputChatBox(" ["..abrv.." #" .. i .."] El reporte está sin asignar. (" .. adminName .. " salió del juego)", value, 255, 126, 0)--200, 240, 120)
								alreadyTold[value] = true
								update = true
							end
						end
					end
				end
			else
				update = true
			end
		elseif reports[i] and reports[i][2] == source then
			local staff, _, name, abrv, r, g, b = getReportInfo(reports[i][7])
			if staff then -- Check if the aux players are online
				for key, value in pairs(getElementsByType("players")) do
					if getElementData(value, "loggedin") == 1 then
						if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
							local adminduty = getElementData(value, "duty_admin")
							if adminduty == 1 then
								outputChatBox(" ["..abrv.." #" .. i .."] Jugador reportado " .. getPlayerName(source) .. " salió del juego.", value, 255, 126, 0)--200, 240, 120)
								update = true
								alreadyTold[value] = true
							end
						end
					end
				end
			else
				update = true
			end
			local reporter = reports[i][1]
			if reporter ~= source then
				local adminName = getElementData(source, "account:username")
				outputChatBox("Tu reporte "..abrv.."#" .. i .. " ha sido cerrado (" .. adminName .. " salio del juego)", reporter, 255, 126, 0)--200, 240, 120)
				exports.anticheat:changeProtectedElementDataEx(reporter, "adminreport", false, true)
				exports.anticheat:changeProtectedElementDataEx(reporter, "reportadmin", false, false)
				exports.anticheat:setEld( reporter, "reportNum", nil, 'one' )
				if reports[i][5] then
					updateStaffReportCount(reports[i][5], reports[i])
					outputChatBox(" ["..abrv.." #" .. report .."] Jugador " .. adminName .. " salio del juego", reports[i][5], 255, 126, 0)
					outputChatBox("Se te ha acreditado por manejar este reporte.", reports[i][5], 255, 126, 0)
				end
			else
				exports.anticheat:setEld( source, "reportNum", nil, 'one' )
			end

			local alertTimer = reports[i][6]
			if isTimer(alertTimer) then
				killTimer(alertTimer)
			end

			reports[i] = nil -- Destroy any reports made by the player
		end
	end

	if exports.integration:isPlayerStaff(source) then -- Check if a Aux staff member went offline and there is noone left to handle the report.
		for i = 1, #reports do
			if reports[i] then
				local staff, _ = getReportInfo(reports[i][7], source)
				if not staff then
					outputChatBox(_, reports[i][1], 255, 0, 0)
					outputChatBox("Tu reporte ha sido cerrado automáticamente.", reports[i][1], 255, 0, 0)
					reports[i] = nil
					update = true
					exports.anticheat:changeProtectedElementDataEx(reporter, "adminreport", false, true)
					exports.anticheat:changeProtectedElementDataEx(reporter, "reportadmin", false, false)
					exports.anticheat:setEld( reporter, "reportNum", nil, 'one' )
				end
			end
		end
	end

	local requested = getElementData(source, "ckstatus") -- Clear any Self-CK requests the player may have.
	if (requested=="requested") then
		for key, value in ipairs(exports.global:getAdmins()) do
			triggerClientEvent( value, "subtractOneFromCKCount", value )
		end
		setElementData(source, "ckstatus", 0)
		setElementData(source, "ckreason", 0)
	end

	if update then
		sortReports(true)
		updateReportCount()
	end
end
addEventHandler("onPlayerQuit", root, playerQuit)
addEventHandler("accounts:characters:change", root, playerQuit)
addEventHandler("admin:cked", root, playerQuit)

function playerConnect()
	if exports.integration:isPlayerTrialAdmin(source) then
		local players = exports.pool:getPoolElementsByType("player")
		for key, value in ipairs(players) do
			local logged = getElementData(value, "loggedin")
			if (logged==1) then
				local requested = getElementData(value, "ckstatus")
				if requested=="requested" then
					triggerClientEvent( source, "addOneToCKCountFromSpawn", source )
				end
			end
		end
	end
end
addEventHandler("accounts:characters:spawn", root, playerConnect)


function handleReport(reportedPlayer, reportedReason, reportType)
	local staff, errors, name, abrv, r, g, b = getReportInfo(reportType)
	if not staff then
		outputChatBox(errors, source, 255, 0, 0)
		return
	end

	if getElementData(reportedPlayer, "loggedin") ~= 1 then
		outputChatBox("El jugador que estás reportando no ha iniciado sesión.", source, 255, 0, 0)
		return
	end
	if getElementData(source, "loggedin") ~= 1 then
		outputChatBox("No has iniciado sesión.", source, 255, 0, 0)
		return
	end
	-- Find a free report slot
	local slot = nil

	sortReports(false)

	for i = 1, getMaxPlayers() do
		if not reports[i] then
			slot = i
			break
		end
	end

	local timestring = ("%02d:%02d"):format(getTime())


	--local alertTimer = setTimer(alertPendingReport, 123500, 2, slot)
	--local alertTimer = setTimer(alertPendingReport, 123500, 0, slot)

	-- Store report information
	reports[slot] = { }
	reports[slot][1] = source -- Reporter
	reports[slot][2] = reportedPlayer -- Reported Player
	reports[slot][3] = reportedReason -- Reported Reason
	reports[slot][4] = timestring -- Time reported at
	reports[slot][5] = nil -- Admin dealing with the report
	reports[slot][6] = alertTimer -- Alert timer of the report
	reports[slot][7] = reportType -- Report Type, table row for new report types / Chaos
	reports[slot][8] = slot -- Report ID/Slot, used in rolling queue function / Maxime

	local playerID = getElementData(source, "playerid")
	local reportedID = getElementData(reportedPlayer, "playerid")
	exports.anticheat:setEld( source, "reportNum", reports[slot], 'one' )

	exports.anticheat:changeProtectedElementDataEx(source, "adminreport", slot, true)
	exports.anticheat:changeProtectedElementDataEx(source, "reportadmin", false)
	local count = 0
	local skipadmin = false
	local playergotit = false
	local alreadyCalled	= { }

	local players = getElementsByType("player")
	for key, value in pairs(players) do
		if isPlayerInStaffTeam(value, staff) then
			local adminduty = getElementData(value, "duty_admin")

			if (adminduty==1) and not alreadyCalled[value] then
				triggerClientEvent(value, 'report:new-report', value, source, reportedPlayer, reportedReason, reportType)
				outputChatBox(" ["..abrv.." #" .. slot .."] (" .. playerID .. ") " .. tostring(getPlayerName(source)) .. " reportado (" .. reportedID .. ") " .. tostring(getPlayerName(reportedPlayer)) .. " en " .. timestring .. ".", value, r, g, b)--200, 240, 120)
				outputChatBox("Reason: " .. reportedReason, value, 200, 240, 120)
				alreadyCalled[value] = true
			end
			
			if getElementData(value, "hiddenadmin") ~= 1 then
				count = count + 1
			end
		end
	end

	if not playergotit then
		outputChatBox("Gracias por enviar tu "..name.." reporte. (Reporte ID: #" .. tostring(slot) .. ").", source, 200, 240, 120)
		outputChatBox("Reportaste (" .. reportedID .. ") " .. tostring(getPlayerName(reportedPlayer)) .. ". Razon: ", source, 237, 145, 33 )
		outputChatBox(reportedReason, source, 200, 240, 120)
		
		outputChatBox("Un miembro del personal responderá a tu reporte lo antes posible. Actualmente hay " .. count .. " admins" .. ( count == 1 and "" or "s" ) .. " disponibles", source, 200, 240, 120)
		outputChatBox("Puedes cerrar este reporte en cualquier momento escribiendo /er.", source, 200, 240, 120)
		playergotit = true
	end
	
	updateReportCount()
end

addEvent("clientSendReport", true)
addEventHandler("clientSendReport", root, handleReport)

function alertPendingReport(id)
	if (reports[id]) then
		local reportingPlayer = reports[id][1]
		local reportedPlayer = reports[id][2]
		local reportedReason = reports[id][3]
		local timestring = reports[id][4]
		local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])
		local playerID = getElementData(reportingPlayer, "playerid")
		local reportedID = getElementData(reportedPlayer, "playerid")
		local alreadyTold = { }

		if staff then
			for key, value in ipairs(getElementsByType("player")) do
				if getElementData(value, "loggedin") == 1 and isPlayerInStaffTeam(value, staff) then
					if not alreadyTold[value] then
						local adminduty = getElementData(value, "duty_admin")
						if (adminduty==1) then
							outputChatBox(" [#" .. id .. "] todavía no ha sido respondido: (" .. playerID .. ") " .. tostring(getPlayerName(reportingPlayer)) .. " reportado (" .. reportedID .. ") " .. tostring(getPlayerName(reportedPlayer)) .. " en " .. timestring .. ".", value, 200, 240, 120)
						end
					end
				end
			end
		end
	end
end

function falseReport(thePlayer, commandName, id)
	if exports.integration:isPlayerStaff(thePlayer) then
		if not (id) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Reporte ID]", thePlayer, 255, 194, 14)
		else
			local id = tonumber(id)
			if not (reports[id]) then
				outputChatBox("Invalido reporte ID.", thePlayer, 255, 0, 0)
			else
				local reportHandler = reports[id][5]

				if (reportHandler) then

					outputChatBox("Reporte #" .. id .. " ya está siendo gestionado por " .. getPlayerName(reportHandler) .. " ("..getElementData(reportHandler,"account:username")..")", thePlayer, 255, 0, 0)
				else
					local reportingPlayer = reports[id][1]
					local reportedPlayer = reports[id][2]

					local reason = reports[id][3]
					local alertTimer = reports[id][6]
					local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])

					local found = false
					if isPlayerInStaffTeam(thePlayer, staff) then
						found = true
					end
					
					if not found and not exports.integration:isPlayerLeadAdmin(thePlayer) then
						outputChatBox("No puedes falsificar un reporte que no tenga relación con tu división de personal.", thePlayer, 255, 0, 0)
						return
					end

					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

					local adminUsername = getElementData(thePlayer, "account:username")

					if isTimer(alertTimer) then
						killTimer(alertTimer)
					end

					reports[id] = nil
					local alreadyTold = { }

					local timestring = ("%02d:%02d"):format(getTime())
					exports.anticheat:changeProtectedElementDataEx(reportingPlayer, "adminreport", false, true)
					exports.anticheat:changeProtectedElementDataEx(reportingPlayer, "reportadmin", true, true)
					exports.anticheat:setEld( reportingPlayer, "reportNum", nil, 'one' )
					
					for key, value in pairs(getElementsByType("player")) do
						if getElementData(value, "loggedin") == 1 then
							if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
								local adminduty = getElementData(value, "duty_admin")
								
								if (adminduty==1) then
									outputChatBox(" [#" .. id .. "] - "..adminTitle.." ".. getPlayerName(thePlayer) .. " ("..adminUsername..") ha marcado el reporte #" .. id .. " como falso. -", value, r, g, b)--200, 240, 120)
									alreadyTold[value] = true
								end
							end
						end
					end

					outputChatBox("[" .. timestring .. "] Tu reporte (#" .. id .. ") fue marcado como falso por "..adminTitle.." ".. getPlayerName(thePlayer) .. " ("..adminUsername..").", reportingPlayer, r, g, b)--200, 240, 120)
					triggerClientEvent ( reportingPlayer, "playNudgeSound", reportingPlayer, "tu reporte fue marcado como falso por "..adminTitle.." "..adminUsername, "advertencia")
					--local accountID = getElementData(thePlayer, "account:id")
					--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, {reportingPlayer, reportedPlayer}, getPlayerName(thePlayer) .. " maked a report as false. Report: " .. reason )
					sortReports(true)
					updateReportCount()
				end
			end
		end
	end
end
addCommandHandler("falsereport", falseReport, false, false)
addCommandHandler("reportefalso", falseReport, false, false)
addCommandHandler("fr", falseReport, false, false)

function arBind()
	if exports.integration:isPlayerTrialAdmin(client) then
		exports.global:sendMessageToAdmins("AdmWarn: ".. getPlayerName(client) .. " ha aceptado el reporte vinculado a las teclas.")
	end
end
addEvent("arBind", true)
addEventHandler("arBind", root, arBind)

function acceptReport(thePlayer, commandName, id)
	if exports.integration:isPlayerStaff(thePlayer) then
		if not (id) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Reporte ID]", thePlayer, 255, 194, 14)
		else
			local id = tonumber(id)
			if not (reports[id]) then
				outputChatBox("Invalid report ID.", thePlayer, 255, 0, 0)
			else
				local reportHandler = reports[id][5]

				if (reportHandler) then
					outputChatBox("Reporte #" .. id .. " ya está siendo gestionado por " .. getPlayerName(reportHandler) .. ".", thePlayer, 255, 0, 0)
				else

					local reportingPlayer = reports[id][1]
					local reportedPlayer = reports[id][2]

					if reportingPlayer == thePlayer and not exports.integration:isPlayerScripter(thePlayer) then
						outputChatBox("No puedes aceptar tu propio reporte.",thePlayer, 255,0,0)
						return false
					--[[
					elseif reportedPlayer == thePlayer and not exports.integration:isPlayerLeadAdmin(thePlayer) then
						outputChatBox("You better let someone else to handler this report because it's against you.",thePlayer, 255,0,0)
						return false
						]] -- Disabled because staff report is not going to be handled in game anyway / MAXIME / 2015.1.26
					end

					local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])
					local found = false
					if isPlayerInStaffTeam(theplayer, staff) then
						found = true
					end
					if not found and not exports.integration:isPlayerLeadAdmin(thePlayer) then
						outputChatBox("No puedes aceptar un reporte que no tenga que ver con tu división de personal. Transfírelo primero con /cambiarreporte.", thePlayer, 255, 0, 0)
						return
					end


					local reason = reports[id][3]
					local alertTimer = reports[id][6]
					local alreadyTold = { }

					if isTimer(alertTimer) then
						killTimer(alertTimer)
					end

					reports[id][5] = thePlayer -- Admin dealing with this report

					exports.anticheat:changeProtectedElementDataEx(reportingPlayer, "reportadmin", thePlayer, false)

					local timestring = ("%02d:%02d"):format(getTime())
					local playerID = getElementData(reportingPlayer, "playerid")

					local adminName = getElementData(thePlayer,"account:username")
					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)


					if staff then
						for key, value in pairs(getElementsByType("player")) do
							if getElementData(value, "loggedin") == 1 then
								if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
									local adminduty = getElementData(value, "duty_admin")
									
									if (adminduty==1) then
										outputChatBox(" ["..abrv.." #" .. id .. "] - "..adminTitle.." "..getPlayerName(thePlayer) .. " ("..adminName..") ha aceptado el reporte #" .. id .. " -", value, r, g, b)--200, 240, 120)
										alreadyTold[value] = true
									end
								end
							end
						end
					end

					local reportedID = getElementData(reportedPlayer, "playerid") or "Unknown"
					outputChatBox(adminTitle.." " .. getPlayerName(thePlayer) .. " ("..adminName..") ha aceptado tu reporte (#" .. id .. ") at "..timestring..", Por favor, espera a que él/ella se comunique contigo.", reportingPlayer, 255,126, 0)--200, 240, 120)
					outputChatBox("Estabas reportando (" .. reportedID .. ") " .. tostring(getPlayerName(reportedPlayer)) .. ". Razon: ", reportingPlayer, 255, 126, 0)
					outputChatBox(reason, reportingPlayer, 255, 126, 0)

					triggerClientEvent ( reportingPlayer, "playNudgeSound", reportingPlayer, adminTitle .. " " .. adminName .. " ¡ha aceptado tu reporte!", "info")

					outputChatBox("Aceptaste el reporte #" .. id .. ". Contacta al jugador ID #" .. playerID .. " (" .. getPlayerName(reportingPlayer) .. ").", thePlayer, r, g, b)--200, 240, 120)

					setElementData(thePlayer, "targetPMer", reportingPlayer, false)
					if getElementData(thePlayer, "auto_check") ~= "0" then
						triggerEvent("checkCommandEntered", thePlayer, thePlayer, commandName, getPlayerName(reportedPlayer))
					end
					--setElementData(reportingPlayer, "targetPMed", thePlayer, false)

					--local accountID = getElementData(thePlayer, "account:id")
					--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, {reportingPlayer, reportedPlayer}, getPlayerName(thePlayer) .. " accepted a report. Report: " .. reason )
					sortReports(false)
					updateReportCount()
				end
			end
		end
	end
end
addCommandHandler("acceptreport", acceptReport, false, false)
addCommandHandler("aceptarreporte", acceptReport, false, false)
addCommandHandler("ar", acceptReport, false, false)

function acceptAdminReport(thePlayer, commandName, id, ...)
	local adminName = table.concat({...}, " ")
	if (exports.integration:isPlayerLeadAdmin(thePlayer)) then
		if not (...) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Reporte ID] [Adminname]", thePlayer, 255, 194, 14)
		else
			local targetAdmin, username = exports.global:findPlayerByPartialNick(thePlayer, adminName)
			if targetAdmin then
				local id = tonumber(id)
				if not (reports[id]) then
					outputChatBox("Invalid report ID.", thePlayer, 255, 0, 0)
				else
					local reportHandler = reports[id][5]

					if (reportHandler) then
						outputChatBox("Reporte #" .. id .. " ya está siendo gestionado por " .. getPlayerName(reportHandler) .. ".", thePlayer, 255, 0, 0)
					else
						local reportingPlayer = reports[id][1]
						local reportedPlayer = reports[id][2]
						local reason = reports[id][3]
						local alertTimer = reports[id][6]
						local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])
						if isTimer(alertTimer) then
							killTimer(alertTimer)
						end

						reports[id][5] = targetAdmin -- Admin dealing with this report

						exports.anticheat:changeProtectedElementDataEx(reportingPlayer, "reportadmin", targetAdmin, false)

						local timestring = ("%02d:%02d"):format(getTime())
						local playerID = getElementData(reportingPlayer, "playerid")
						local adminTitle = exports.global:getPlayerAdminTitle(targetAdmin)

						outputChatBox("[" .. timestring .. "] "..adminTitle.." " .. getPlayerName(targetAdmin) .. " ha aceptado tu reporte (#" .. id .. "), Porfavor espera a que se pongan en contacto contigo.", reportingPlayer, 200, 240, 120)
						outputChatBox("Un administrador principal asignó el reporte #" .. id .. " a ti. Por favor, procede a contactar al jugador. ( (" .. playerID .. ") " .. getPlayerName(reportingPlayer) .. ").", targetAdmin, 200, 240, 120)
						local alreadyTold = { }

						if staff then
							for key, value in ipairs(getElementsByType("player")) do
								if getElementData(value, "loggedin") == 1 then
									if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
										local adminduty = getElementData(value, "duty_admin")
										if (adminduty==1) then
											outputChatBox(" ["..abrv.." #" .. id .. "] - " .. getPlayerName(theAdmin) .. " ha aceptado el reporte #" .. id .. " (Asignado) -", value, r, g, b)--200, 240, 120)
											alreadyTold[value] = true
										end
									end
								end
							end
						end

						--local accountID = getElementData(thePlayer, "account:id")
						--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, {reportingPlayer, reportedPlayer}, getPlayerName(thePlayer) .. " was assigned a report. Report: " .. reason )
						sortReports(false)
						updateReportCount()
					end
				end
			end
		end
	end
end
addCommandHandler("ara", acceptAdminReport, false, false)


function transferReport(thePlayer, commandName, id, ...)
	local adminName = table.concat({...}, " ")
	if (exports.integration:isPlayerLeadAdmin(thePlayer)) then
		if not (...) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Reporte ID] [Adminname]", thePlayer, 200, 240, 120)
		else
			local targetAdmin, username = exports.global:findPlayerByPartialNick(thePlayer, adminName)
			if targetAdmin then
				local id = tonumber(id)
				if not (reports[id]) then
					outputChatBox("Invalid report ID.", thePlayer, 255, 0, 0)
				elseif (reports[id][5] ~= thePlayer) and not (exports.integration:isPlayerAdmin(thePlayer)) then
					outputChatBox("Este no es tu reporte, amigo.", thePlayer, 255, 0, 0)
				else
					local reportingPlayer = reports[id][1]
					local reportedPlayer = reports[id][2]
					local report = reports[id][3]
					local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])
					reports[id][5] = targetAdmin -- Admin dealing with this report

					local alreadyTold ={ }
					local timestring = ("%02d:%02d"):format(getTime())
					local playerID = getElementData(reportingPlayer, "playerid")

					outputChatBox("[" .. timestring .. "] " .. getPlayerName(thePlayer) .. " entregó tu reporte a ".. getPlayerName(targetAdmin) .." (#" .. id .. "), Por favor, espera a que él/ella se comunique contigo.", reportingPlayer, 200, 240, 120)
					outputChatBox(getPlayerName(thePlayer) .. " entregó el reporte #" .. id .. " a ti. Por favor, procede a contactar al jugador. ( (" .. playerID .. ") " .. getPlayerName(reportingPlayer) .. ").", targetAdmin, 200, 240, 120)

					if staff then
						for key, value in pairs(getElementsByType("player")) do
							if getElementData(value, "loggedin") == 1 then
								if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
									local adminduty = getElementData(value, "duty_admin")
									if (adminduty==1) then
										outputChatBox(" [#" .. id .. "] - " .. getPlayerName(thePlayer) .. " entregó el reporte #" .. id .. " a  ".. getPlayerName(targetAdmin) , value, r, g, b)--200, 240, 120)
										alreadyTold[value] = true
									end
								end
							end
						end
					end

					--local accountID = getElementData(thePlayer, "account:id")
					--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, {reportingPlayer, reportedPlayer}, getPlayerName(thePlayer) .. " had a report transfered to them. Report: " .. reason )
					sortReports(false)
					updateReportCount()
				end
			end
		end
	end
end
addCommandHandler("transferreport", transferReport, false, false)
addCommandHandler("transferirreporte", transferReport, false, false)
addCommandHandler("tr", transferReport, false, false)

function closeReport(thePlayer, commandName, id)
	if exports.integration:isPlayerStaff(thePlayer) then
		if not (id) then
			closeAllReports(thePlayer)
			--outputChatBox("SYNTAX: " .. commandName .. " [ID]", thePlayer, 255, 194, 14)
		else
			id = tonumber(id)
			if (reports[id]==nil) then
				outputChatBox("Invalid Report ID.", thePlayer, 255, 0, 0)
			elseif (reports[id][5] ~= thePlayer) then
				outputChatBox("Este no es tu reporte, amigo.", thePlayer, 255, 0, 0)
			else
				local reporter = reports[id][1]
				local reported = reports[id][2]
				local reason = reports[id][3]
				local alertTimer = reports[id][6]
				local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])
				local alreadyTold = { }

				if isTimer(alertTimer) then
					killTimer(alertTimer)
				end
				
				local tmp = reports[id]
				reports[id] = nil

				local adminName = getElementData(thePlayer,"account:username")
				local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

				if (isElement(reporter)) then
					exports.anticheat:changeProtectedElementDataEx(reporter, "adminreport", false, true)
					exports.anticheat:changeProtectedElementDataEx(reporter, "reportadmin", false, false)
					exports.anticheat:setEld( reporter, "reportNum", nil, 'one' )
					outputChatBox(adminTitle.." "..getPlayerName(thePlayer) .. " ("..adminName..") ha cerrado tu reporte.", reporter, r, g, b)
					--triggerClientEvent(reporter, "feedback:form", thePlayer) -- Staff feedback / Maxime / 2015.1.29
				end

				if staff then
					for key, value in ipairs(getElementsByType("player")) do
						if getElementData(value, "loggedin") == 1 then
							if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
								local adminduty = getElementData(value, "duty_admin")
								if (adminduty==1) then
									outputChatBox(" ["..abrv.." #" .. id .. "] - "..adminTitle.." " .. getPlayerName(thePlayer) .. " ("..adminName..") ha cerrado el reporte. #" .. id .. ". -", value, r, g, b)--200, 240, 120)
									alreadyTold[value] = true
								end
							end
						end
					end
				end

				--local accountID = getElementData(thePlayer, "account:id")
				--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, {reporter, reported}, getPlayerName(thePlayer) .. " closed a report. Report: " .. reason )

				sortReports(true)
				updateReportCount()
				updateStaffReportCount( thePlayer, tmp )
			end
		end
	end
end
addCommandHandler("closereport", closeReport, false, false)
addCommandHandler("cerrarreporte", closeReport, false, false)
addCommandHandler("cr", closeReport, false, false)

function closeAllReports(thePlayer)
	if exports.integration:isPlayerStaff(thePlayer) then
		--outputChatBox("~~~~~~~~~ Unanswered Reports ~~~~~~~~~", thePlayer, 0, 255, 15)
		--reports = sortReportsByTime(reports)
		local count = 0
		for i = 1, getMaxPlayers() do
			local report = reports[i]
			if report then
				local admin = report[5]
				if isElement(admin) and admin == thePlayer then
					closeReport(thePlayer, "cr" , i)
					count = count + 1
				end
			end
		end

		if count == 0 then
			outputChatBox(" Ninguno fue cerrado.", thePlayer, 255, 126, 0)--255, 194, 15)
		else
			outputChatBox(" Has cerrado "..count.." tus reportes.", thePlayer, 255, 126, 0)--255, 194, 15)
		end
	end
end
addCommandHandler("closeallreports", closeAllReports, false, false)
addCommandHandler("cerrarlosreportes", closeAllReports, false, false)
addCommandHandler("car", closeAllReports, false, false)

function dropReport(thePlayer, commandName, id)
	if exports.integration:isPlayerStaff(thePlayer) then
		if not (id) then
			outputChatBox("SYNTAX: " .. commandName .. " [ID]", thePlayer, 255, 195, 14)
		else
			id = tonumber(id)
			if (reports[id] == nil) then
				outputChatBox("Invalid Report ID.", thePlayer, 255, 0, 0)
			else
				if (reports[id][5] ~= thePlayer) then
					outputChatBox("No estás gestionando este reporte.", thePlayer, 255, 0, 0)
				else
					--local alertTimer = setTimer(alertPendingReport, 123500, 2, id)

					local reportingPlayer = reports[id][1]
					local reportedPlayer = reports[id][2]
					local reason = reports[id][3]
					reports[id][5] = nil
					reports[id][6] = alertTimer
					local staff, _, name, abrv, r, g, b = getReportInfo(reports[id][7])
					
					local adminName = getElementData(thePlayer,"account:username")
					local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
					local alreadyTold = { }

					local reporter = reports[id][1]
					if (isElement(reporter)) then
						exports.anticheat:changeProtectedElementDataEx(reporter, "adminreport", id, true)
						exports.anticheat:changeProtectedElementDataEx(reporter, "reportadmin", false, false)
						outputChatBox(adminTitle.." "..getPlayerName(thePlayer) .. " ("..adminName..") ha liberado tu reporte. Por favor, espera hasta que otro miembro del personal acepte tu reporte.", reporter, r, g, b)
					end

					if staff then
						for key, value in ipairs(getElementsByType("player")) do
							if getElementData(value, "loggedin") == 1 then
								if isPlayerInStaffTeam(value, staff) and not alreadyTold[value] then
									local adminduty = getElementData(value, "duty_admin")
									if (adminduty==1) then
										outputChatBox(" ["..abrv.." #" .. id .. "] - "..adminTitle.." "..getPlayerName(thePlayer) .. " ("..adminName..") ha dejado el reporte. #" .. id .. ". -", value, r, g, b)--200, 240, 120)
										alreadyTold[value] = true
									end
								end
							end
						end
					end
					--local accountID = getElementData(thePlayer, "account:id")
					--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, {reportingPlayer, reportedPlayer}, getPlayerName(thePlayer) .. " dropped a report. Report: " .. reason )
					sortReports(false)
					updateReportCount()
				end
			end
		end
	end
end
addCommandHandler("dropreport", dropReport, false, false)
addCommandHandler("dejarreporte", dropReport, false, false)
addCommandHandler("dr", dropReport, false, false)

function endReport(thePlayer, commandName)
	local adminreport = getElementData(thePlayer, "adminreport")

	local report = false
	for i=1, getMaxPlayers() do
		if reports[i] and (reports[i][1] == thePlayer) then
			report = i
			break
		end
	end

	if getElementData(thePlayer, 'reportNum') then
		exports.anticheat:setEld( thePlayer, "reportNum", nil, 'one' )
	end

	if not adminreport or not report then
		outputChatBox("No tienes reportes pendientes. Presiona F1 para crear uno.", thePlayer, 255, 0, 0)
		exports.anticheat:changeProtectedElementDataEx(thePlayer, "adminreport", false, true)
		exports.anticheat:changeProtectedElementDataEx(thePlayer, "reportadmin", false, false)
	else
		local timestring = ("%02d:%02d"):format(getTime())
		local reportedPlayer = reports[report][2]
		--local reason = reports[report][3]
		local reportHandler = reports[report][5]
		local alertTimer = reports[report][6]

		if isTimer(alertTimer) then
			killTimer(alertTimer)
		end

		local tmp = reports[report]
		reports[report] = nil
		exports.anticheat:changeProtectedElementDataEx(thePlayer, "adminreport", false, true)
		exports.anticheat:changeProtectedElementDataEx(thePlayer, "reportadmin", false, false)

		outputChatBox("[" .. timestring .. "] Ha cerrado su reporte ID  #"..report, thePlayer, 200, 240, 120)
		local otherAccountID = nil
		if (isElement(reportHandler)) then
			outputChatBox(getPlayerName(thePlayer) .. " ha cerrado su reporte (#" .. report .. ").", reportHandler, 255, 126, 0)--200, 240, 120)
			otherAccountID = getElementData(reportHandler, "account:id")
			updateStaffReportCount( reportHandler, tmp )
			--triggerClientEvent(thePlayer, "feedback:form", reportHandler) -- Staff feedback / Maxime / 2015.1.29
		end

		--local accountID = getElementData(thePlayer, "account:id")
		--local affected = { }
		-- table.insert(affected, reportedPlayer)
		-- if isElement(reportHandler) then
			-- table.insert(affected, reportHandler)
			-- table.insert(affected, "ac"..tostring(otherAccountID))
		-- end
		--exports.logs:dbLog({"ac"..tostring(accountID), thePlayer }, 38, affected, getPlayerName(thePlayer) .. " accepted a report. Report: " .. reason )
		sortReports(true)
		updateReportCount()
	end
end
addCommandHandler("endreport", endReport, false, false)
addCommandHandler("finalizarreporte", endReport, false, false)
addCommandHandler("er", endReport, false, false)

local serverColour = exports["global"]:getServerColour()
-- Output unanswered reports for staff.
function showUnansweredReports(thePlayer)
	if exports.integration:isPlayerStaff(thePlayer) then
		if not serverColour then
			serverColour = exports["global"]:getServerColour()
		end
		
		if showTopRightReportBox(thePlayer) then
			--setElementData(thePlayer, "report:topRight", 1, true)
			--setElementData(thePlayer, "report:topRight", 3, true)
		else
			outputChatBox("~~~~~~~~~ Reportes Sin respuesta ~~~~~~~~~", thePlayer, serverColour[1], serverColour[2], serverColour[3])
			--reports = sortReportsByTime(reports)
			local count = 0
			local seenReport = { }
			for i = 1, #reports do
				local report = reports[i]
				if report then
					local reporter = report[1]
					local reported = report[2]
					local timestring = report[4]
					local admin = report[5]
					local staff, _, name, abrv, r, g, b = getReportInfo(report[7])

					local handler = ""
					if (isElement(admin)) then
						--handler = tostring(getPlayerName(admin))
					else
						handler = "Ninguno."
						if staff then
							if isPlayerInStaffTeam(thePlayer, staff) and not seenReport[i] then
								outputChatBox("Reporte "..abrv.."#" .. tostring(i) .. ": '" .. tostring(getPlayerName(reporter)) .. "' reportando '" .. tostring(getPlayerName(reported)) .. "' en " .. timestring .. ".", thePlayer, r, g, b)
								count = count + 1
								seenReport[i] = true
							end
						end
					end
				end
			end

			if count == 0 then
				outputChatBox("Ninguno.", thePlayer, 255, 194, 15)
			else
				outputChatBox("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~", thePlayer, 0, 255, 15)
				outputChatBox("Tipo /ri [id] para obtener más información sobre el reporte.", thePlayer, 255, 194, 15)
			end
		end
	end
end
addCommandHandler("ur", showUnansweredReports, false, false)

function showReports(thePlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		if showTopRightReportBox(thePlayer) then
			--setElementData(thePlayer, "report:topRight", 3, true)
		else
			outputChatBox("~~~~~~~~~ Reportes ~~~~~~~~~", thePlayer, 255, 194, 15)
			--reports = sortReportsByTime(reports)
			local count = 0
			for i = 1, #reports do
				local report = reports[i]
				if report then
					local reporter = report[1]
					local reported = report[2]
					local timestring = report[4]
					local admin = report[5]
					local staff, _, name, abrv, r, g, b = getReportInfo(report[7])
					local seenReport = { }
					local handler = ""

					if (isElement(admin)) then
						local adminName = getElementData(admin, "account:username")
						handler = tostring(getPlayerName(admin)).." ("..adminName..")"
					else
						handler = "Ninguno"
					end
					
					if staff then
						if isPlayerInStaffTeam(thePlayer, staff) and not seenReport[i] then
							outputChatBox("Reporte "..abrv.."#" .. tostring(i) .. ": '" .. tostring(getPlayerName(reporter)) .. "' reportando '" .. tostring(getPlayerName(reported)) .. "' a " .. timestring .. ". Gestionando: " .. handler .. "", thePlayer, r, g, b)
							count = count + 1
							seenReport[i] = true
						end
					end
				end
			end

			if count == 0 then
				outputChatBox("Ninguno.", thePlayer, 255, 194, 15)
			else
				--outputChatBox("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~", thePlayer, 255, 221, 117)
				--outputChatBox("Type /ri [id] to obtain more information about the report.", thePlayer, 255, 194, 15)
			end
		end
	end
end
addCommandHandler("reports", showReports, false, false)
addCommandHandler("reportes", showReports, false, false)

function getSavedReports(thePlayer)
	local adminreports_saved = getElementData(thePlayer, "adminreports_saved") or 0
	outputChatBox("Has guardado "..adminreports_saved.." reportes. "..reportsToAward-adminreports_saved.." ¡Más que una recompensa!", thePlayer, 255, 126, 0)
end
addCommandHandler("getsavedreports", getSavedReports)

function setSavedReports(thePlayer, cmd, reports)
	if getElementData(thePlayer, "account:id") ~= 1 then
		return false
	end
	if reports and tonumber(reports) and tonumber(reports) >=0 then
		reports = tonumber(reports)
	else
		reports = 0
	end
	exports.anticheat:changeProtectedElementDataEx(thePlayer, "adminreports_saved", reports , false)
	outputChatBox(" Ha establecido el recuento de reportes guardados en "..reports..".", thePlayer, 255, 126, 0)
end
addCommandHandler("setsavedreports", setSavedReports)

function grabReporter(requester)
	for _, report in pairs(reports) do
		if report and getPlayerName(report[5]) == requester then
			return report[1]
		end
	end
end
