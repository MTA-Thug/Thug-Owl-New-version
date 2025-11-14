--loadstring(exports.gui:guiImportFunction())() --Import functions before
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
		
		staffUI.window["main"] = guiCreateWindow(0, 0, 380, 480, "Staff Manger - TM:O", false)
		guiCenterElement(staffUI.window["main"])
		guiWindowSetSizable(staffUI.window["main"], false)
		addEventHandler("onguiWindowClose", staffUI.window["main"], function()
			closeStaffManager()
			
			showCursor(false)
		end, false)
		
	    staffUI.tabpanel["main"] = guiCreateTabPanel(5, 10, 370, 430, false, staffUI.window["main"])
		addEventHandler("onguiTabSelect", root, function ( new, old )
			triggerServerEvent("staff:getTeamsData", localPlayer)
		end)
		staffUI.tab["manage"] = guiCreateTab("Manage", staffUI.tabpanel["main"])
		
		local y = 10
		staffUI.label["usernamesearch"] = guiCreateLabel(10, y, 350, 23, "Please enter exact username", false, staffUI.tab["manage"])
	    guiLabelSetHorizontalAlign(staffUI.label["usernamesearch"], "center", false)
	    guiLabelSetVerticalAlign(staffUI.label["usernamesearch"], "center")
		
		y = y + 25
		
		staffUI.label["searchlabel"] = guiCreateLabel(10, y, 56, 28, "Search:", false, staffUI.tab["manage"])
		guiSetFont(staffUI.label["searchlabel"], "default-bold")
		guiLabelSetVerticalAlign(staffUI.label["searchlabel"], "center")
		staffUI.edit["search"] = guiCreateEdit(84, y, 270, 28, "", false, staffUI.tab["manage"])
		addEventHandler("onguiTextChange", staffUI.edit["search"], function()
			local text = guiGetText(source)
			if string.len(text) >= 3 then
				local count = 0
				guiSetText(staffUI.label["usernamesearch"], "Searching..")
				guiLabelSetColor(staffUI.label["usernamesearch"], 255,255,255 )

				killTimerIfExisted(staffUI.timer["username"])
				staffUI.timer["username"] = setTimer(function()
					local username = exports.cache:getUsername(text)
					if username then
						guiSetText(staffUI.label["usernamesearch"], "Found: "..username..". Requesting more info from server..")
						guiLabelSetColor(staffUI.label["usernamesearch"], 0,255,0 )
						
						killTimerIfExisted(staffUI.timer["username"])
						
						triggerServerEvent("staff:getStaffInfo", localPlayer, username)
					else
						if count > 4 then
							guiSetText(staffUI.label["usernamesearch"], "Username not found.")
							guiLabelSetColor(staffUI.label["usernamesearch"], 255,0,0 )
							killTimerIfExisted(staffUI.timer["username"])
						end
					end
					count = count + 1
				end, 500, 6)
			end
		end, false)
		
		y = y + 35
		
		staffUI.label["admintitle"] = guiCreateLabel(10, y, 350, 22, "Admin:", false, staffUI.tab["manage"])
	    guiSetFont(staffUI.label["admintitle"], "default-bold")
		y = y + 15
		staffUI.combobox["admin"] = guiCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		guiComboBoxAddItem(staffUI.combobox["admin"], "Player")
		for i, rank in ipairs(staffTitles["admin"]) do
			guiComboBoxAddItem(staffUI.combobox["admin"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["supportertitle"] = guiCreateLabel(10, y, 350, 22, "Supporter:", false, staffUI.tab["manage"])
	    guiSetFont(staffUI.label["supportertitle"], "default-bold")
		y = y + 15
		staffUI.combobox["supporter"] = guiCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		guiComboBoxAddItem(staffUI.combobox["supporter"], "Player")
		for i, rank in ipairs(staffTitles["supporter"]) do
			guiComboBoxAddItem(staffUI.combobox["supporter"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["vmttitle"] = guiCreateLabel(10, y, 350, 22, "VMT:", false, staffUI.tab["manage"])
	    guiSetFont(staffUI.label["vmttitle"], "default-bold")
		y = y + 15
		staffUI.combobox["vmt"] = guiCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		guiComboBoxAddItem(staffUI.combobox["vmt"], "Player")
		for i, rank in ipairs(staffTitles["vmt"]) do
			guiComboBoxAddItem(staffUI.combobox["vmt"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["fmttitle"] = guiCreateLabel(10, y, 350, 22, "FMT:", false, staffUI.tab["manage"])
	    guiSetFont(staffUI.label["fmttitle"], "default-bold")
		y = y + 15
		staffUI.combobox["fmt"] = guiCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		guiComboBoxAddItem(staffUI.combobox["fmt"], "Player")
		for i, rank in ipairs(staffTitles["fmt"]) do
			guiComboBoxAddItem(staffUI.combobox["fmt"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["maptitle"] = guiCreateLabel(10, y, 350, 22, "Mapper:", false, staffUI.tab["manage"])
	    guiSetFont(staffUI.label["maptitle"], "default-bold")
		y = y + 15
		staffUI.combobox["map"] = guiCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		guiComboBoxAddItem(staffUI.combobox["map"], "Player")
		for i, rank in ipairs(staffTitles["map"]) do
			guiComboBoxAddItem(staffUI.combobox["map"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.label["scriptertitle"] = guiCreateLabel(10, y, 350, 22, "Scripter:", false, staffUI.tab["manage"])
	    guiSetFont(staffUI.label["scriptertitle"], "default-bold")
		y = y + 15
		staffUI.combobox["scripter"] = guiCreateComboBox(10, y, 350, 25, "", false, staffUI.tab["manage"])
		local count = 0
		guiComboBoxAddItem(staffUI.combobox["scripter"], "Player")
		for i, rank in ipairs(staffTitles["scripter"]) do
			guiComboBoxAddItem(staffUI.combobox["scripter"], rank)
			count = count + 1
		end
		
		y = y + 35
		
		staffUI.button["submitstaff"] = guiCreateButton(10, y, 350, 30, "Submit", false, staffUI.tab["manage"])
		addEventHandler("onguiMouseClickDown", staffUI.button["submitstaff"], function()
			if loadedPlayer then
				local admin = guiComboBoxGetSelectedItem(staffUI.combobox["admin"])-1
				local supporter = guiComboBoxGetSelectedItem(staffUI.combobox["supporter"])-1
				local vmt = guiComboBoxGetSelectedItem(staffUI.combobox["vmt"])-1
				local fmt = guiComboBoxGetSelectedItem(staffUI.combobox["fmt"])-1
				local map = guiComboBoxGetSelectedItem(staffUI.combobox["map"])-1
				local scripter = guiComboBoxGetSelectedItem(staffUI.combobox["scripter"])-1
				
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
	
		staffUI.tab["admin"] = guiCreateTab("Admins", staffUI.tabpanel["main"])
		
		staffUI.gridlist["admin"] = guiCreateGridList(10, 10, 350, 390, false, staffUI.tab["admin"])
		guiGridListAddColumn(staffUI.gridlist["admin"], "Rank", 0.3)
		guiGridListAddColumn(staffUI.gridlist["admin"], "Username", 0.4)
		guiGridListAddColumn(staffUI.gridlist["admin"], "Report Count", 0.3)
		
		staffUI.tab["supporter"] = guiCreateTab("Supporters", staffUI.tabpanel["main"])
		
		staffUI.gridlist["supporter"] = guiCreateGridList(10, 10, 350, 390, false, staffUI.tab["supporter"])
		guiGridListAddColumn(staffUI.gridlist["supporter"], "Rank", 0.3)
		guiGridListAddColumn(staffUI.gridlist["supporter"], "Username", 0.4)
		guiGridListAddColumn(staffUI.gridlist["supporter"], "Report Count", 0.3)
		
		staffUI.tab["fmt"] = guiCreateTab("FMT", staffUI.tabpanel["main"])
		
		staffUI.gridlist["fmt"] = guiCreateGridList(10, 10, 350, 390, false, staffUI.tab["fmt"])
		guiGridListAddColumn(staffUI.gridlist["fmt"], "Rank", 0.3)
		guiGridListAddColumn(staffUI.gridlist["fmt"], "Username", 0.4)
		guiGridListAddColumn(staffUI.gridlist["fmt"], "Report Count", 0.3)
		
		staffUI.tab["vmt"] = guiCreateTab("VMT", staffUI.tabpanel["main"])
		
		staffUI.gridlist["vmt"] = guiCreateGridList(10, 10, 350, 390, false, staffUI.tab["vmt"])
		guiGridListAddColumn(staffUI.gridlist["vmt"], "Rank", 0.3)
		guiGridListAddColumn(staffUI.gridlist["vmt"], "Username", 0.4)
		guiGridListAddColumn(staffUI.gridlist["vmt"], "Report Count", 0.3)
		
		staffUI.tab["map"] = guiCreateTab("Mappers", staffUI.tabpanel["main"])
		
		staffUI.gridlist["map"] = guiCreateGridList(10, 10, 350, 390, false, staffUI.tab["map"])
		guiGridListAddColumn(staffUI.gridlist["map"], "Rank", 0.3)
		guiGridListAddColumn(staffUI.gridlist["map"], "Username", 0.4)
		guiGridListAddColumn(staffUI.gridlist["map"], "Report Count", 0.3)
		
		staffUI.tab["scripter"] = guiCreateTab("Scripters", staffUI.tabpanel["main"])
		
		staffUI.gridlist["scripter"] = guiCreateGridList(10, 10, 350, 390, false, staffUI.tab["scripter"])
		guiGridListAddColumn(staffUI.gridlist["scripter"], "Rank", 0.3)
		guiGridListAddColumn(staffUI.gridlist["scripter"], "Username", 0.4)
		guiGridListAddColumn(staffUI.gridlist["scripter"], "Report Count", 0.3)
	end
end
addCommandHandler("staffs", openStaffManager)

function sendBackStaffManagerData(data)
	if not staffUI.window["main"] or not isElement(staffUI.window["main"]) then return end
	
	if guiGetSelectedTab(staffUI.tabpanel["main"]) == staffUI.tab["manage"] then
		loadedPlayer = data
		
		local user = data.user
		
		guiComboBoxSetSelectedItem(staffUI.combobox["admin"] , tonumber(user.admin)+1)
		guiComboBoxSetSelectedItem(staffUI.combobox["supporter"] , tonumber(user.supporter)+1)
		guiComboBoxSetSelectedItem(staffUI.combobox["vmt"] , tonumber(user.vct)+1)
		guiComboBoxSetSelectedItem(staffUI.combobox["scripter"] , tonumber(user.scripter)+1)
		guiComboBoxSetSelectedItem(staffUI.combobox["map"] , tonumber(user.mapper)+1)
		guiComboBoxSetSelectedItem(staffUI.combobox["fmt"] , tonumber(user.fmt)+1)
	end
end
addEvent("staff:sendBackStaffManagerData", true)
addEventHandler("staff:sendBackStaffManagerData", root, sendBackStaffManagerData)

function sendBackStaffTeamData(data)
	if not staffUI.window["main"] or not isElement(staffUI.window["main"]) then return end
	
	if guiGetSelectedTab(staffUI.tabpanel["main"]) ~= staffUI.tab["manage"] then
		if data and type(data) == "table" then
			staffTeams = data
			
			for i, team in pairs(staffTeams) do
				guiGridListClear(staffUI.gridlist[i])
				
				for j, user in ipairs(team) do
					local row = guiGridListAddRow(staffUI.gridlist[i])
					guiGridListSetItemText(staffUI.gridlist[i], row, 1, staffTitles[i][user.rank[i]] or "Player", false, false)
					guiGridListSetItemText(staffUI.gridlist[i], row, 2, user.username, false, false)
					guiGridListSetItemText(staffUI.gridlist[i], row, 3, user.adminreports, false, true)
				end
			end
		end
	end
end
addEvent("staff:sendBackStaffTeamData", true)
addEventHandler("staff:sendBackStaffTeamData", root, sendBackStaffTeamData)

function closeStaffManager()
	loadedPlayer = false
	if staffUI.window["main"] and isElement(staffUI.window["main"]) then guiCloseWindow(staffUI.window["main"]) end
end
addEvent("closeStaffManager", true)
addEventHandler("closeStaffManager", root, closeStaffManager)
