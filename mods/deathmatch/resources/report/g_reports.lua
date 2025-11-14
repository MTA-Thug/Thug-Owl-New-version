--[[ //Chaos
~=~=~=~=~=~= ORGANIZED REPORTS FOR OWL INFO =~=~=~=~=~=~
Name: The name to show once the report is submitted and in the F2 menu
Staff to send to: The Usergroup ID on the forums that you are sending the report to
Abbreviation: Used in the report identifier for the staff
r, g, b: The color for the report

I used the strings as the values instead of the keys, this way its easier for us to organize.
{NAME, { Staff to send to }, Abbreviation, r, g, b} ]]

reportTypes = {
 	[1] = {"Issue with another player", "admin", "PLY", 214, 6, 6, "Use this type if you are reporting a player about a issue that has occured." },
	[2] = {"Interior Issue", "admin", "INT", 255, 126, 0, "Use this type if you are having a issue with a interior." },
	[3] = {"Item Issue", "admin", "ITM", 255, 126, 0, "Use this type if you need items spawned or anything related to your item invetory." },
	[4] = {"General Question", "supporter", "SUP", 70, 200, 30, "Use this type if you have any questions." },
	[5] = {"Vehicle Related Issues", "vmt", "VEH", 255, 126, 0, "Use this type if you have a issue with a vehicle." },
	[6] = {"Vehicle Build/Import Requests", "vmt", "VCT", 176, 7, 237, "Use this type to contact the VCT." },
	[7] = {"Scripting Question", "scripter", "ScrT", 148, 126, 12, "Use this type if you with to contact the Scripting Team." },
    [8] = {"Vehicle Break In", "admin", "VEH-BI", 255, 126, 0, "Use this type if you wish to report for a vehicle break in."},
    [9] = {"Interior Break In", "admin", "INT-BI", 255, 126, 0, "Use this type if you wish to report for an interior break in."},
	[10] = {"Mapping Issue", "map", "MAP", 0, 150, 190, "Use this type if you have an issue with your custom mapping or need the mapping team." }
}

function getReportTypes( type )
	return type and reportTypes[type] or reportTypes
end

function isPlayerInStaffTeam(thePlayer, staff)
	if exports["integration"]:isPlayerLeadAdmin(thePlayer) then return true end -- if lead+, see all reports
	
	if staff == "admin" then
		if exports["integration"]:isPlayerTrialAdmin(thePlayer) then
			return true
		end
	elseif staff == "vmt" then
		if exports["integration"]:isPlayerTrialVMT(thePlayer) then
			return true
		end
	elseif staff == "fmt" then
		if exports["integration"]:isPlayerTrialFMT(thePlayer) then
			return true
		end
	elseif staff == "scripter" then
		if exports["integration"]:isPlayerTrialScripter(thePlayer) then
			return true
		end
	elseif staff == "map" then
		if exports["integration"]:isPlayerTrialMapper(thePlayer) then
			return true
		end
	elseif staff == "supporter" then
		if exports["integration"]:isPlayerTrialSupporter(thePlayer) then
			return true
		end
	end
	
	return false
end

function getStaffMembers(staff)
	local players = getElementsByType("player")
	local staffCount = 0
	local staffPlayers = {}
	
	for k, v in pairs(players) do
		if staff == "admin" then
			if exports["integration"]:isPlayerTrialAdmin(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		elseif staff == "vmt" then
			if exports["integration"]:isPlayerTrialVMT(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		elseif staff == "fmt" then
			if exports["integration"]:isPlayerTrialFMT(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		elseif staff == "scripter" then
			if exports["integration"]:isPlayerTrialScripter(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		elseif staff == "map" then
			if exports["integration"]:isPlayerTrialMapper(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		elseif staff == "supporter" then
			if exports["integration"]:isPlayerTrialSupporter(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	end
	
	return staffPlayers, staffCount
end

function getReportInfo(row, element)
	if not isElement(element) then
		element = nil
	end

	local staff = reportTypes[tonumber(row)][2]
	local players = getElementsByType("player")
	local staffCount = 0
	local staffPlayers = {}
	
	if staff == "admin" then
		for k, v in pairs(players) do
			if exports["integration"]:isPlayerTrialAdmin(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	elseif staff == "vmt" then
		for k, v in pairs(players) do
			if exports["integration"]:isPlayerTrialVMT(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	elseif staff == "fmt" then
		for k, v in pairs(players) do
			if exports["integration"]:isPlayerTrialFMT(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	elseif staff == "scripter" then
		for k, v in pairs(players) do
			if exports["integration"]:isPlayerTrialScripter(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	elseif staff == "map" then
		for k, v in pairs(players) do
			if exports["integration"]:isPlayerTrialMapper(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	elseif staff == "supporter" then
		for k, v in pairs(players) do
			if exports["integration"]:isPlayerTrialSupporter(v) then
				staffCount = staffCount + 1
				staffPlayers[#staffPlayers+1] = v
			end
		end
	end
	
	if staffCount == 0 then
		return false, "There is currently no required members of staff online. Use Support Center at Discord @ "..exports["global"]:getServerDiscordLink()..""
	end

	local name = reportTypes[row][1]
	local abrv = reportTypes[row][3]
	local red = reportTypes[row][4]
	local green = reportTypes[row][5]
	local blue = reportTypes[row][6]
	

	return staff, false, name, abrv, red, green, blue
end

function showExternalReportBox(thePlayer)
	if not thePlayer then return false end
	return (exports.integration:isPlayerTrialAdmin(thePlayer)) and (getElementData(thePlayer, "report_panel_mod") == "2")
end

function showTopRightReportBox(thePlayer)
	if not thePlayer then return false end
	return (exports.integration:isPlayerTrialAdmin(thePlayer)) and (getElementData(thePlayer, "report_panel_mod") == "1")
end
