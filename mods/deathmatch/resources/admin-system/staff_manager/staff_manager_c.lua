loadstring(exports.dgs:dgsImportFunction())() --Import functions before
local staffManagerShowing = false
local loadedPlayer = false

local staffUI = {
	window = {},
	button = {},
	label = {},
	tabpanel = {},
	tab = {},
	edit = {},
	timer = {},
	combobox = {},
	gridlist = {},
}

function openStaffManager()
	if exports["integration"]:isPlayerHeadAdmin(localPlayer) and not staffManagerShowing then
		showCursor(true)
		
		staffUI.window["main"] = dgsCreateWindow(0, 0, 380, 480, "Staff Manger - TM:O", false)
		dgsCenterElement(staffUI.window["main"])
		dgsWindowSetSizable(staffUI.window["main"], false)
		addEventHandler("onDgsWindowClose", staffUI.window["main"], function()
			closeStaffManager()
			
			showCursor(false)
		end, false)
		
	    staffUI.tabpanel["main"] = dgsCreateTabPanel(5, 10, 370, 430, false, staffUI.window["main"])
		addEventHandler("onDgsTabSelect", root, function ( new, old )
			triggerServerEvent("staff:getTeamsData", localPlayer)
		end)
		staffUI.tab["manage"] = dgsCreateTab("Manage", staffUI.tabpanel["main"])
		
		local y = 10
		staffUI.label["usernamesearch"] = dgsCreateLabel(10, y, 350, 23, "Please enter exact username", false, staffUI.tab["manage"])
	    dgsLabelSetHorizontalAlign(staffUI.label["usernamesearch"], "center", false)
	    dgsLabelSetVerticalAlign(staffUI.label["usernamesearch"], "center")
		
		y = y + 25
		
		staffUI.label["searchlabel"] = dgsCreateLabel(10, y, 56, 28, "Search:", false, staffUI.tab["manage"])
		dgsSetFont(staffUI.label["searchlabel"], "default-bold")
		dgsLabelSetVerticalAlign(staffUI.label["searchlabel"], "center")
		staffUI.edit["search"] = dgsCreateEdit(84, y, 270, 28, "", false, staffUI.tab["manage"])
		addEventHandler("onDgsTextChange", staffUI.edit["search"], function()
			local text = dgsGetText(source)
			if string.len(text) >= 3 then
				local count = 0
				dgsSetText(staffUI.label["usernamesearch"], "Searching..")
				dgsLabelSetColor(staffUI.label["usernamesearch"], 255,255,255 )

				killTimerIfExisted(staffUI.timer["username"])
				staffUI.timer["username"] = setTimer(function()
					local username = exports.cache:getUsername(text)
					if username then
						dgsSetText(staffUI.label["usernamesearch"], "Found: "..username..". Requesting more info from server..")
						dgsLabelSetColor(staffUI.label["usernamesearch"], 0,255,0 )
						
						killTimerIfExisted(staffUI.timer["username"])
						
						triggerServerEvent("staff:getStaffInfo", localPlayer, username)
					else
						if count > 4 then
							dgsSetText(staffUI.label["usernamesearch"], "Username not found.")
							dgsLabelSetColor(staffUI.label["usernamesearch"], 255,0,0 )
							killTimerIfExisted(staffUI.timer["username"])
						end
					end
					count = count + 1
				end, 500, 6)
			end
		end, false)
		
		y = y + 35
		
		staffUI.label["admintitle"] = dgsCreateLabel(10, y, 350, 22, "Admin:", false, staffUI.tab["manage"])
	    dgsSetFont(staffUI.label["admintitle"], "default-bold")
		y = y + 15
		staffUI.combobox["admin"] = dgsCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		dgsComboBoxAddItem(staffUI.combobox["admin"], "Player")
		for i, rank in ipairs(staffTitles["admin"]) do
			dgsComboBoxAddItem(staffUI.combobox["admin"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["supportertitle"] = dgsCreateLabel(10, y, 350, 22, "Supporter:", false, staffUI.tab["manage"])
	    dgsSetFont(staffUI.label["supportertitle"], "default-bold")
		y = y + 15
		staffUI.combobox["supporter"] = dgsCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		dgsComboBoxAddItem(staffUI.combobox["supporter"], "Player")
		for i, rank in ipairs(staffTitles["supporter"]) do
			dgsComboBoxAddItem(staffUI.combobox["supporter"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["vmttitle"] = dgsCreateLabel(10, y, 350, 22, "VMT:", false, staffUI.tab["manage"])
	    dgsSetFont(staffUI.label["vmttitle"], "default-bold")
		y = y + 15
		staffUI.combobox["vmt"] = dgsCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		dgsComboBoxAddItem(staffUI.combobox["vmt"], "Player")
		for i, rank in ipairs(staffTitles["vmt"]) do
			dgsComboBoxAddItem(staffUI.combobox["vmt"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["fmttitle"] = dgsCreateLabel(10, y, 350, 22, "FMT:", false, staffUI.tab["manage"])
	    dgsSetFont(staffUI.label["fmttitle"], "default-bold")
		y = y + 15
		staffUI.combobox["fmt"] = dgsCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		dgsComboBoxAddItem(staffUI.combobox["fmt"], "Player")
		for i, rank in ipairs(staffTitles["fmt"]) do
			dgsComboBoxAddItem(staffUI.combobox["fmt"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["maptitle"] = dgsCreateLabel(10, y, 350, 22, "Mapper:", false, staffUI.tab["manage"])
	    dgsSetFont(staffUI.label["maptitle"], "default-bold")
		y = y + 15
		staffUI.combobox["map"] = dgsCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		dgsComboBoxAddItem(staffUI.combobox["map"], "Player")
		for i, rank in ipairs(staffTitles["map"]) do
			dgsComboBoxAddItem(staffUI.combobox["map"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["scriptertitle"] = dgsCreateLabel(10, y, 350, 22, "Scripter:", false, staffUI.tab["manage"])
	    dgsSetFont(staffUI.label["scriptertitle"], "default-bold")
		y = y + 15
		staffUI.combobox["scripter"] = dgsCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		dgsComboBoxAddItem(staffUI.combobox["scripter"], "Player")
		for i, rank in ipairs(staffTitles["scripter"]) do
			dgsComboBoxAddItem(staffUI.combobox["scripter"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.button["submitstaff"] = dgsCreateButton(10, y, 350, 30, "Submit", false, staffUI.tab["manage"])
		addEventHandler("onDgsMouseClickDown", staffUI.button["submitstaff"], function()
			if loadedPlayer then
				local admin = dgsComboBoxGetSelectedItem(staffUI.combobox["admin"])-1
				local supporter = dgsComboBoxGetSelectedItem(staffUI.combobox["supporter"])-1
				local vmt = dgsComboBoxGetSelectedItem(staffUI.combobox["vmt"])-1
				local fmt = dgsComboBoxGetSelectedItem(staffUI.combobox["fmt"])-1
				local map = dgsComboBoxGetSelectedItem(staffUI.combobox["map"])-1
				local scripter = dgsComboBoxGetSelectedItem(staffUI.combobox["scripter"])-1
				
				local futurePos = {
					admin = admin,
					supporter = supporter,
					vmt = vmt,
					fmt = fmt,
					map = map,
					scripter = scripter,
				}
				
				triggerServerEvent("staff:editStaff", localPlayer, loadedPlayer.user.id, futurePos)
			end
		end, false)
	
		staffUI.tab["admin"] = dgsCreateTab("Admins", staffUI.tabpanel["main"])
		
		staffUI.gridlist["admin"] = dgsCreateGridList(10, 10, 350, 390, false, staffUI.tab["admin"])
		dgsGridListAddColumn(staffUI.gridlist["admin"], "Rank", 0.3)
		dgsGridListAddColumn(staffUI.gridlist["admin"], "Username", 0.4)
		dgsGridListAddColumn(staffUI.gridlist["admin"], "Report Count", 0.3)
		
		staffUI.tab["supporter"] = dgsCreateTab("Supporters", staffUI.tabpanel["main"])
		
		staffUI.gridlist["supporter"] = dgsCreateGridList(10, 10, 350, 390, false, staffUI.tab["supporter"])
		dgsGridListAddColumn(staffUI.gridlist["supporter"], "Rank", 0.3)
		dgsGridListAddColumn(staffUI.gridlist["supporter"], "Username", 0.4)
		dgsGridListAddColumn(staffUI.gridlist["supporter"], "Report Count", 0.3)
		
		staffUI.tab["fmt"] = dgsCreateTab("FMT", staffUI.tabpanel["main"])
		
		staffUI.gridlist["fmt"] = dgsCreateGridList(10, 10, 350, 390, false, staffUI.tab["fmt"])
		dgsGridListAddColumn(staffUI.gridlist["fmt"], "Rank", 0.3)
		dgsGridListAddColumn(staffUI.gridlist["fmt"], "Username", 0.4)
		dgsGridListAddColumn(staffUI.gridlist["fmt"], "Report Count", 0.3)
		
		staffUI.tab["vmt"] = dgsCreateTab("VMT", staffUI.tabpanel["main"])
		
		staffUI.gridlist["vmt"] = dgsCreateGridList(10, 10, 350, 390, false, staffUI.tab["vmt"])
		dgsGridListAddColumn(staffUI.gridlist["vmt"], "Rank", 0.3)
		dgsGridListAddColumn(staffUI.gridlist["vmt"], "Username", 0.4)
		dgsGridListAddColumn(staffUI.gridlist["vmt"], "Report Count", 0.3)
		
		staffUI.tab["map"] = dgsCreateTab("Mappers", staffUI.tabpanel["main"])
		
		staffUI.gridlist["map"] = dgsCreateGridList(10, 10, 350, 390, false, staffUI.tab["map"])
		dgsGridListAddColumn(staffUI.gridlist["map"], "Rank", 0.3)
		dgsGridListAddColumn(staffUI.gridlist["map"], "Username", 0.4)
		dgsGridListAddColumn(staffUI.gridlist["map"], "Report Count", 0.3)
		
		staffUI.tab["scripter"] = dgsCreateTab("Scripters", staffUI.tabpanel["main"])
		
		staffUI.gridlist["scripter"] = dgsCreateGridList(10, 10, 350, 390, false, staffUI.tab["scripter"])
		dgsGridListAddColumn(staffUI.gridlist["scripter"], "Rank", 0.3)
		dgsGridListAddColumn(staffUI.gridlist["scripter"], "Username", 0.4)
		dgsGridListAddColumn(staffUI.gridlist["scripter"], "Report Count", 0.3)
	end
end
addCommandHandler("staffs", openStaffManager)

function sendBackStaffManagerData(data)
	if not staffUI.window["main"] or not isElement(staffUI.window["main"]) then return end
	
	if dgsGetSelectedTab(staffUI.tabpanel["main"]) == staffUI.tab["manage"] then
		loadedPlayer = data
		
		local user = data.user
		
		dgsComboBoxSetSelectedItem(staffUI.combobox["admin"] , tonumber(user.admin)+1)
		dgsComboBoxSetSelectedItem(staffUI.combobox["supporter"] , tonumber(user.supporter)+1)
		dgsComboBoxSetSelectedItem(staffUI.combobox["vmt"] , tonumber(user.vct)+1)
		dgsComboBoxSetSelectedItem(staffUI.combobox["scripter"] , tonumber(user.scripter)+1)
		dgsComboBoxSetSelectedItem(staffUI.combobox["map"] , tonumber(user.mapper)+1)
		dgsComboBoxSetSelectedItem(staffUI.combobox["fmt"] , tonumber(user.fmt)+1)
	end
end
addEvent("staff:sendBackStaffManagerData", true)
addEventHandler("staff:sendBackStaffManagerData", root, sendBackStaffManagerData)

function sendBackStaffTeamData(data)
	if not staffUI.window["main"] or not isElement(staffUI.window["main"]) then return end
	
	if dgsGetSelectedTab(staffUI.tabpanel["main"]) ~= staffUI.tab["manage"] then
		if data and type(data) == "table" then
			staffTeams = data
			
			for i, team in pairs(staffTeams) do
				dgsGridListClear(staffUI.gridlist[i])
				
				for j, user in ipairs(team) do
					local row = dgsGridListAddRow(staffUI.gridlist[i])
					dgsGridListSetItemText(staffUI.gridlist[i], row, 1, staffTitles[i][user.rank[i]] or "Player", false, false)
					dgsGridListSetItemText(staffUI.gridlist[i], row, 2, user.username, false, false)
					dgsGridListSetItemText(staffUI.gridlist[i], row, 3, user.adminreports, false, true)
				end
			end
		end
	end
end
addEvent("staff:sendBackStaffTeamData", true)
addEventHandler("staff:sendBackStaffTeamData", root, sendBackStaffTeamData)

function closeStaffManager()
	loadedPlayer = false
	if staffUI.window["main"] and isElement(staffUI.window["main"]) then dgsCloseWindow(staffUI.window["main"]) end
end
addEvent("closeStaffManager", true)
addEventHandler("closeStaffManager", root, closeStaffManager)
