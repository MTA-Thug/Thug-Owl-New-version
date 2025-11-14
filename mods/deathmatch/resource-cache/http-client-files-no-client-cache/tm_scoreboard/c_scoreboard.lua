local isThisTheFreeVersionOrThePaidVersionSquireLetUsFindOut = "paid" -- crazy variable name so it can not be guessed and altered from other scripts to bypass.

loadstring(exports.dgs:dgsImportFunction())()
--[[dgsAddStyle("scoreboard", "style/scoreboard", scoreboard)
dgsSetStyle("scoreboard", scoreboard)]]

--[[local smallFont = dgsCreateFont("files/font.otf", 10)
local midFont = dgsCreateFont("files/font.otf", 15)
local bigFont = dgsCreateFont("files/font.otf", 20)]]
local sx,sy = guiGetScreenSize()
local scoreboardOpen = false

scoreboardGUI = {
	image = {},
	button = {},
	scrollpane = {},
	label = {},
	gridlist = {},
	timer = {},
}

function toggleScoreboard(button, press)
	if button == "tab" then
		if (press) then -- Only output when they press it down
			if not getElementData(localPlayer, "loggedin") or getElementData(localPlayer, "loggedin") == 0 then return end
			if getElementData(localPlayer, "exclusiveGUI") then return end
			showScoreboard()
		else
			closeScoreboard()
		end
	elseif button == "mouse2" then
		if scoreboardOpen then
			if (press) then
				showCursor(true)
			else
				showCursor(false)
			end
		end
	end
end
addEventHandler("onClientKey", root, toggleScoreboard)

function showScoreboard()
	if not scoreboardOpen then
		setElementData(localPlayer, "exclusiveGUI", true)
		
		--showCursor(true)
		
		scoreboardOpen = true
		local centerY = (sy/2)-300
		
		--header
		scoreboardGUI.image["header"] = dgsCreateImage(0, centerY, 350, 126, "files/header.png", false, nil, footerHeadColor)
		dgsCenterElement(scoreboardGUI.image["header"], false, true)
		scoreboardGUI.image["logo"] = dgsCreateImage(0, 0, 126, 126, ":account/new-login-panel/logo.png", false, scoreboardGUI.image["header"], tocolor(255, 255, 255,255))
		dgsCenterElement(scoreboardGUI.image["logo"], false, true)
		
		--sub header
		scoreboardGUI.image["subheader"] = dgsCreateImage(0, centerY+126, 350, 35, "files/subheader.png", false, nil, subHeaderColor)
		dgsCenterElement(scoreboardGUI.image["subheader"], false, true)
		
		--main body
		scoreboardGUI.image["body"] = dgsCreateImage(0, centerY+126+35, 350, 363+104+52-35-35-120, "files/body.png", false, nil, bodyColor)
		dgsCenterElement(scoreboardGUI.image["body"], false, true)
		
		--subfooter
		scoreboardGUI.image["subfooter"] = dgsCreateImage(0, centerY+126+363+104+52-35-120, 350, 35, "files/subfooter.png", false, nil, subHeaderColor)
		dgsCenterElement(scoreboardGUI.image["subfooter"], false, true)
			
		scoreboardGUI.label["onlineplayers"] = dgsCreateLabel(10, 5, 50, 35, ""..onlinePlayersText..": "..#g_players.."", false, scoreboardGUI.image["subfooter"], accentTextColor)
		dgsCenterElement(scoreboardGUI.label["onlineplayers"], true, false)
		dgsLabelSetVerticalAlign(scoreboardGUI.label["onlineplayers"], "center")
		dgsSetProperty(scoreboardGUI.label["onlineplayers"],"shadow",{0.5,0.5,tocolor(0,0,0),2})
		--dgsSetFont(scoreboardGUI.label["onlineplayers"], midFont)
		
		if isThisTheFreeVersionOrThePaidVersionSquireLetUsFindOut == "free" then
			creditText = "Free Scoreboard by TMTMTL"
		else
			if isThisTheFreeVersionOrThePaidVersionSquireLetUsFindOut == "paid" and showCredits then
				creditText = "Scoreboard by TMTMTL"
			else
				creditText = ""
			end
		end
		
		scoreboardGUI.label["tmcredits"] = dgsCreateLabel(350-65, 5, 50, 35, creditText, false, scoreboardGUI.image["subfooter"], tocolor(200, 200, 200, 50))
		dgsCenterElement(scoreboardGUI.label["tmcredits"], true, false)
		dgsLabelSetVerticalAlign(scoreboardGUI.label["tmcredits"], "center")
		dgsLabelSetHorizontalAlign(scoreboardGUI.label["tmcredits"], "right")
		--dgsSetFont(scoreboardGUI.label["tmcredits"], "default-bold")
		
		--footer
		scoreboardGUI.image["footer"] = dgsCreateImage(0, centerY+126+363+104+52-120, 350, 50, "files/footer.png", false, nil, footerHeadColor)
		dgsCenterElement(scoreboardGUI.image["footer"], false, true)
		
		showScoreboardPlayers()
	end
end

function showScoreboardPlayers()
	if scoreboardGUI.gridlist["main"] and isElement(scoreboardGUI.gridlist["main"]) then destroyElement(scoreboardGUI.gridlist["main"]) end
	if scoreboardGUI.scrollpane["main"] and isElement(scoreboardGUI.scrollpane["main"]) then destroyElement(scoreboardGUI.scrollpane["main"]) end
	if scoreboardGUI.label["back"] and isElement(scoreboardGUI.label["back"]) then destroyElement(scoreboardGUI.label["back"]) end
	
	scoreboardGUI.gridlist["main"] = dgsCreateGridList(0, 0, 350, 363+104+52-35-35-120, false, scoreboardGUI.image["body"], 0)
	dgsGridListSetSelectedItem(scoreboardGUI.gridlist["main"], -1)
	--column1 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], photoText, 0.17)
	column2 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], idText, 0.15)
	--column3 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], nameText, 0.53)
	column3 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], nameText, 0.685)
	column4 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], pingText, 0.165)
	
	dgsSetProperty(scoreboardGUI.gridlist["main"],"rowShadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetProperty(scoreboardGUI.gridlist["main"],"columnShadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetProperty(scoreboardGUI.gridlist["main"],"rowHeight",52)
	dgsSetProperty(scoreboardGUI.gridlist["main"],"scrollBarState",{nil,false})
	dgsSetProperty(scoreboardGUI.gridlist["main"],"scrollBarThick", 5)
	dgsSetProperty(scoreboardGUI.gridlist["main"],"bgColor",tocolor(0,0,0,0))
	dgsSetProperty(scoreboardGUI.gridlist["main"], "rowColor", {tocolor(playerBgColor[1],playerBgColor[2],playerBgColor[3], 150), tocolor(playerBgColor[1],playerBgColor[2],playerBgColor[3], 255), tocolor(playerBgColor[1],playerBgColor[2],playerBgColor[3], 200)})
	
	for k, v in pairs(g_players) do
		addPlayerToScoreboard(v)
		--[[addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)
		addPlayerToScoreboard(v)]]	
	end
	
	addEventHandler("onDgsGridListSelect", scoreboardGUI.gridlist["main"], function ( current, currentcolumn, previous, previouscolumn )
		if current ~= -1 then
			local itemData = dgsGridListGetItemData(scoreboardGUI.gridlist["main"], current, 1)
			if itemData then
				showScoreboardPlayer(itemData)
			end
		end
	end, false)
	
	scrollBars = dgsGridListGetScrollBar(scoreboardGUI.gridlist["main"])
	if scrollBars and scrollBars[1] then
		dgsSetProperty(scrollBars[1],"cursorColor",{accentTextColor,accentTextColor,accentTextColor})
	end
	
	--subheader stuff
	--[[scoreboardGUI.label["photo"] = dgsCreateLabel(10, 5, 50, 35, photoText, false, scoreboardGUI.image["subheader"], accentTextColor)
	dgsCenterElement(scoreboardGUI.label["photo"], true, false)
	dgsLabelSetVerticalAlign(scoreboardGUI.label["photo"], "center")
	dgsSetFont(scoreboardGUI.label["photo"], midFont)]]
	
	scoreboardGUI.label["id"] = dgsCreateLabel(5, 5, 50, 35, idText, false, scoreboardGUI.image["subheader"], accentTextColor)
	dgsCenterElement(scoreboardGUI.label["id"], true, false)
	dgsLabelSetVerticalAlign(scoreboardGUI.label["id"], "center")
	--dgsSetFont(scoreboardGUI.label["id"], midFont)
	
	scoreboardGUI.label["name"] = dgsCreateLabel(57, 5, 50, 35, nameText, false, scoreboardGUI.image["subheader"], accentTextColor)
	dgsCenterElement(scoreboardGUI.label["name"], true, false)
	dgsLabelSetVerticalAlign(scoreboardGUI.label["name"], "center")
	--dgsSetFont(scoreboardGUI.label["name"], midFont)
	
	scoreboardGUI.label["ping"] = dgsCreateLabel(285, 5, 50, 35, pingText, false, scoreboardGUI.image["subheader"], accentTextColor)
	dgsCenterElement(scoreboardGUI.label["ping"], true, false)
	dgsLabelSetVerticalAlign(scoreboardGUI.label["ping"], "center")
	--dgsSetFont(scoreboardGUI.label["ping"], midFont)
end

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function showScoreboardPlayer(thePlayer)
	if scoreboardGUI.gridlist["main"] and isElement(scoreboardGUI.gridlist["main"]) then destroyElement(scoreboardGUI.gridlist["main"]) end
	--[[if scoreboardGUI.label["photo"] and isElement(scoreboardGUI.label["photo"]) then destroyElement(scoreboardGUI.label["photo"]) end
	if scoreboardGUI.label["id"] and isElement(scoreboardGUI.label["id"]) then destroyElement(scoreboardGUI.label["id"]) end
	if scoreboardGUI.label["name"] and isElement(scoreboardGUI.label["name"]) then destroyElement(scoreboardGUI.label["name"]) end
	if scoreboardGUI.label["ping"] and isElement(scoreboardGUI.label["ping"]) then destroyElement(scoreboardGUI.label["ping"]) end]]
	
	scoreboardGUI.gridlist["main"] = dgsCreateGridList(0, 0, 350, 52, false, scoreboardGUI.image["body"], 0)
	dgsGridListSetSelectedItem(scoreboardGUI.gridlist["main"], -1)
	dgsSetProperty(scoreboardGUI.gridlist["main"],"rowShadow",{0.5,0.5,tocolor(0,0,0),2})
	dgsSetProperty(scoreboardGUI.gridlist["main"],"columnShadow",{0.5,0.5,tocolor(0,0,0),2})
	--column1 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], photoText, 0.17)
	column2 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], idText, 0.15)
	--column3 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], nameText, 0.53)
	column3 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], nameText, 0.685)
	column4 = dgsGridListAddColumn(scoreboardGUI.gridlist["main"], pingText, 0.165)
	dgsSetProperty(scoreboardGUI.gridlist["main"],"rowHeight",52)
	dgsSetProperty(scoreboardGUI.gridlist["main"],"scrollBarState",{false,false})
	dgsSetProperty(scoreboardGUI.gridlist["main"],"scrollBarThick", 5)
	dgsSetProperty(scoreboardGUI.gridlist["main"],"bgColor",tocolor(0,0,0,0))
	dgsSetProperty(scoreboardGUI.gridlist["main"], "rowColor", {tocolor(playerBgColor[1],playerBgColor[2],playerBgColor[3], 150), tocolor(playerBgColor[1],playerBgColor[2],playerBgColor[3], 255), tocolor(playerBgColor[1],playerBgColor[2],playerBgColor[3], 200)})
	
	addPlayerToScoreboard(thePlayer)
	
	scoreboardGUI.scrollpane["main"] = dgsCreateScrollPane(0, 52, 350, 363+104+52-35-35-52-120, false, scoreboardGUI.image["body"])
	dgsCenterElement(scoreboardGUI.scrollpane["main"], false, true)
	--dgsSetProperty(scoreboardGUI.scrollpane["main"],"scrollBarState",{true,false})
	--dgsSetProperty(scoreboardGUI.scrollpane["main"],"scrollBarThick", 5)
	dgsSetProperty(scoreboardGUI.scrollpane["main"], "bgColor", tocolor(playerBgColor[1], playerBgColor[2], playerBgColor[3], 0))
	
	scoreboardGUI.label["playerinfotitle"] = dgsCreateLabel(10, 0, 50, 35, playerInformationText, false, scoreboardGUI.scrollpane["main"], accentTextColor)
	dgsLabelSetVerticalAlign(scoreboardGUI.label["playerinfotitle"], "center")
	--dgsSetFont(scoreboardGUI.label["playerinfotitle"], midFont)
	
	local username = getElementData(thePlayer, "account:username") or getPlayerName(thePlayer)
	if isPlayerUsernameHidden(thePlayer) and not exports["integration"]:isPlayerTrialAdmin(localPlayer) then
		username = "Hidden"
	end
	scoreboardGUI.label["username"] = dgsCreateLabel(10, 30, 50, 35, usernameText..": "..username, false, scoreboardGUI.scrollpane["main"], mainTextColor)
	--dgsSetFont(scoreboardGUI.label["username"], "default-bold")
	
	if getElementData(thePlayer, "loggedin") then
		scoreboardGUI.label["rank"] = dgsCreateLabel(10, 45, 50, 35, rankText..": "..exports.integration:getStaffTitle("admin", exports["integration"]:getAdminLevel(thePlayer)).."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
		--dgsSetFont(scoreboardGUI.label["rank"], "default-bold")
		
		local hoursOnCharacter = tonumber(getElementData(thePlayer, "hoursplayed") or 0)
				
		scoreboardGUI.label["sessionhours"] = dgsCreateLabel(10, 60, 50, 35, hoursCharacterText..": "..hoursOnCharacter.."h", false, scoreboardGUI.scrollpane["main"], mainTextColor)
		--dgsSetFont(scoreboardGUI.label["sessionhours"], "default-bold")
		
		if exports["integration"]:isPlayerTrialAdmin(localPlayer) then
			local startY = 120
			scoreboardGUI.label["playerinfotitle"] = dgsCreateLabel(10, startY-30, 50, 35, adminInformationText, false, scoreboardGUI.scrollpane["main"], accentTextColor)
			dgsLabelSetVerticalAlign(scoreboardGUI.label["playerinfotitle"], "center")
			--dgsSetFont(scoreboardGUI.label["playerinfotitle"], midFont)
			
			scoreboardGUI.label["warnings"] = dgsCreateLabel(10, startY, 50, 35, "Warnings: 0", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			dgsSetFont(scoreboardGUI.label["warnings"], "default-bold")
			startY = startY + 15
			
			scoreboardGUI.label["factions"] = dgsCreateLabel(10, startY, 50, 35, factionsText..": "..getPlayerTeams(thePlayer).."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			--dgsSetFont(scoreboardGUI.label["factions"], "default-bold")
			startY = startY + 15

			--local x, y, z = getElementPosition(thePlayer)
			--scoreboardGUI.label["zone"] = dgsCreateLabel(10, startY, 100, 35, zoneText..": "..getZoneName(x, y, z) or unknownText.."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			--dgsSetFont(scoreboardGUI.label["zone"], "default-bold")
			--startY = startY + 15
			
			local streetname = getElementData(thePlayer, "streetname") or unknownText
			scoreboardGUI.label["street"] = dgsCreateLabel(10, startY, 50, 35, streetText..": "..streetname.."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			--dgsSetFont(scoreboardGUI.label["street"], "default-bold")
			startY = startY + 15
			
			local theVehicle = getPedOccupiedVehicle(thePlayer)
			if theVehicle then
				vehicleName = exports["global"]:getVehicleName(theVehicle).." ("..idText.."# "..getElementData(theVehicle, "dbid")..")"
			else
				vehicleName = noneText
			end
			scoreboardGUI.label["vehicle"] = dgsCreateLabel(10, startY, 50, 35, vehicleText..": "..vehicleName.."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			--dgsSetFont(scoreboardGUI.label["vehicle"], "default-bold")
			startY = startY + 15
			
			scoreboardGUI.label["cashmoney"] = dgsCreateLabel(10, startY, 50, 35, carriedMoneyText..": "..currencyCharacter..""..exports["global"]:formatMoney(getElementData(thePlayer, "money")).."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			--dgsSetFont(scoreboardGUI.label["cashmoney"], "default-bold")
			startY = startY + 15
			
			scoreboardGUI.label["bankmoney"] = dgsCreateLabel(10, startY, 50, 35, bankMoneyText..": "..currencyCharacter..""..exports["global"]:formatMoney(getElementData(thePlayer, "bankmoney")).."", false, scoreboardGUI.scrollpane["main"], mainTextColor)
			--dgsSetFont(scoreboardGUI.label["bankmoney"], "default-bold")
			startY = startY + 15
		end
	end
	
	scoreboardGUI.label["back"] = dgsCreateButton(350-150, 363+104+52-35-35-52-35-120, 150, 35, "← "..backButtonText.."", false, scoreboardGUI.scrollpane["main"], accentTextColor)
	dgsSetProperty(scoreboardGUI.label["back"],"color",{tocolor(playerBgColor[1], playerBgColor[2], playerBgColor[3], 150),tocolor(playerBgColor[1], playerBgColor[2], playerBgColor[3], 255),tocolor(playerBgColor[1], playerBgColor[2], playerBgColor[3], 200)})
	dgsSetProperty(scoreboardGUI.label["back"],"textColor",accentTextColor)
	addEventHandler("onDgsMouseClickDown", scoreboardGUI.label["back"], function()
		showScoreboardPlayers()					
	end, false)
	--dgsSetFont(scoreboardGUI.label["back"], midFont)
end

-- gridlist function
function addPlayerToScoreboard(thePlayer)
	local playerID = getElementData(thePlayer, "playerid")
	
	local row = dgsGridListAddRow(scoreboardGUI.gridlist["main"])
	
	local nametagR, nametagG, nametagB = getPlayerNametagColor(thePlayer)
	
	if not getElementData(thePlayer, "loggedin") then 
		nametagR, nametagG, nametagB = 100, 100, 100
	end
		
	dgsGridListSetItemText(scoreboardGUI.gridlist["main"], row, 1, playerID)
	dgsGridListSetItemText(scoreboardGUI.gridlist["main"], row, 2, tostring(exports["global"]:getPlayerName(thePlayer):gsub("_", " ")))
	dgsGridListSetItemColor(scoreboardGUI.gridlist["main"], row, 2, tocolor(nametagR, nametagG, nametagB, 255 ) )
	dgsGridListSetItemText(scoreboardGUI.gridlist["main"], row, 3, getPlayerPing(thePlayer))
	
	scoreboardGUI.timer["ping_"..playerID] = setTimer(function(player, theRow)
		if scoreboardGUI.gridlist["main"] and isElement(scoreboardGUI.gridlist["main"]) and theRow and isElement(theRow) then
			dgsGridListSetItemText(scoreboardGUI.gridlist["main"], theRow, 3, getPlayerPing(player))
		end
	end, 1000, 0, thePlayer, row)
	
	--dgsGridListSetRowAsSection ( scoreboardGUI.gridlist["main"], row, true, true)
	
	dgsGridListSetItemData(scoreboardGUI.gridlist["main"], row, 1, thePlayer)
end

function closeScoreboard()
	if scoreboardOpen then
		setElementData(localPlayer, "exclusiveGUI", false)
		
		showCursor(false)

		scoreboardOpen = false
		
		for k, v in pairs(scoreboardGUI) do
			for _, s in pairs(v) do
				if s and isElement(s) then
					destroyElement(s)
				elseif s and isTimer(s) then
					killTimer(s)
				end
			end
		end
	end
end

function getPlayerTeams(thePlayer)
	playerFactions = {}
	for k,v in pairs(getElementData(thePlayer, "faction")) do
		table.insert(playerFactions, getFactionNameShort(k))
	end
	return "" .. table.concat(playerFactions, ", ")
end

function getFactionNameShort(factionID)
	local theTeam = exports["factions"]:getFactionFromID(factionID)
	if theTeam then
		local name = getTeamName(theTeam)
		if name then
			name = tostring(name)
			-- join all first letters of words in the name
			local shortName = ""
			for word in string.gmatch(name, "%a+") do
				shortName = shortName .. string.sub(word, 1, 1)
			end
			return shortName
		end
	end
	return false
end

function isVisible()
	if scoreboardOpen then
		return true
	else
		return false
	end
end

-- unused thus far but could be a cool function.
function isPlayerUsernameHidden(thePlayer)
	if exports["donators"]:hasPlayerPerk(thePlayer, 12) then
		return true
	end
	
	return false
end