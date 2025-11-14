loadedDarkMarketAdverts = nil
loadedDarkMarketAdvertsPhotos = {}

function phoneAppDarkMarketReceiveLogin(username)
	currentDarkAdvertUsername = username
	
	phoneAppDarkMarket()
end
addEvent("phoneAppDarkMarketReceiveLoginE", true)
addEventHandler("phoneAppDarkMarketReceiveLoginE", root, phoneAppDarkMarketReceiveLogin)

function phoneAppDarkMarket()
	setupPhoneApp("darkadverts")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(darkMarketTitleText, 0.8, phoneBigBoldFont), 10, darkMarketTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	--APP START
	if not loadedDarkMarketAdverts then
		phoneGUI.label["fetchingdarkadverts"] = dgsCreateLabel(10, 175, dxGetTextWidth(fetchingAdvertsText, 1, phoneMidFont), 10, fetchingAdvertsText, false, phoneGUI.image["phonewallpaper"])
		dgsSetProperty(phoneGUI.label["fetchingdarkadverts"], "textColor", tocolor(255, 255, 255, 100))
		dgsSetFont(phoneGUI.label["fetchingdarkadverts"], phoneMidFont)
		dgsCenterElement(phoneGUI.label["fetchingdarkadverts"], false, true)
		
		triggerServerEvent("getDarkMarketAds", localPlayer, localPlayer)
	else
		phoneGUI.tabpanel["darkadverts"] = dgsCreateTabPanel(0, 62, phoneWidth, 30, false, phoneGUI.image["phonewallpaper"])
		
		phoneGUI.tab["darkhome"] = dgsCreateTab(""..homeTabText.."", phoneGUI.tabpanel["darkadverts"])
		dgsSetProperty(phoneGUI.tab["darkhome"], "width", (phoneWidth)/2.1)
		phoneGUI.tab["listings"] = dgsCreateTab(""..listingsTabText.."", phoneGUI.tabpanel["darkadverts"])
		dgsSetProperty(phoneGUI.tab["listings"], "width", (phoneWidth)/2.1)
		-- disabled for now
		--[[phoneGUI.tab["messages"] = dgsCreateTab(""..messagesTabText.."", phoneGUI.tabpanel["darkadverts"])
		dgsSetProperty(phoneGUI.tab["messages"], "width", (phoneWidth)/3.4)]]
		
		addEventHandler("onDgsTabSelect", root, function()
			if source == phoneGUI.tab["darkhome"] then
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["listingsscroll"]) then
					destroyElement(phoneGUI.scrollpane["listingsscroll"])
				end
				--[[if isElement(phoneGUI.scrollpane["messagesscroll"]) then
					destroyElement(phoneGUI.scrollpane["messagesscroll"])
				end]]
				
				phoneGUI.scrollpane["homescroll"] = dgsCreateScrollPane(0, 100, phoneWidth, 300, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["homescroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["homescroll"], false, true)
				
				myAdverts = {}
				--HOME TAB START
				if not currentDarkAdvertUsername or string.len(currentDarkAdvertUsername) < 1 then
					dgsSetEnabled(phoneGUI.tab["listings"], false)
					--dgsSetEnabled(phoneGUI.tab["messages"], false)
					
					phoneGUI.label["welcomedarkadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 50, darkMarketLoginInfoText, false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["welcomedarkadverts"], phoneFont)
					dgsSetProperty(phoneGUI.label["welcomedarkadverts"], "wordBreak", true)
					
					phoneGUI.label["darkadvertsloginuser"] = dgsCreateLabel(5, 65, phoneWidth - 10, 15, darkMarketUsernameText, false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["darkadvertsloginuser"], phoneFont)
					dgsSetProperty(phoneGUI.label["darkadvertsloginuser"], "wordBreak", true)
					
					phoneGUI.edit["usernameedit"] = dgsCreateEdit(5, 85, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.edit["usernameedit"], phoneFont)
					dgsEditSetMaxLength(phoneGUI.edit["usernameedit"], 16)
					
					phoneGUI.label["darkadvertsloginpass"] = dgsCreateLabel(5, 115, phoneWidth - 10, 15, darkMarketPasswordText, false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["darkadvertsloginpass"], phoneFont)
					dgsSetProperty(phoneGUI.label["darkadvertsloginpass"], "wordBreak", true)
					
					phoneGUI.edit["passwordedit"] = dgsCreateEdit(5, 135, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.edit["passwordedit"], phoneFont)
					dgsEditSetMaxLength(phoneGUI.edit["passwordedit"], 16)
					dgsEditSetMasked(phoneGUI.edit["passwordedit"], true)
					
					phoneGUI.button["darkmarketlogin"] = dgsCreateButton(125*scaleRatio, 170, 225*scaleRatio, 50*scaleRatio, darkMarketLoginText, false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.button["darkmarketlogin"], false, true)
					addEventHandler("onDgsMouseClickDown", phoneGUI.button["darkmarketlogin"], function()
						if source == phoneGUI.button["darkmarketlogin"] then
							triggerServerEvent("loginDarkMarketE", localPlayer, localPlayer, dgsGetText(phoneGUI.edit["usernameedit"]), dgsGetText(phoneGUI.edit["passwordedit"]))
						end
					end)
					
					phoneGUI.label["welcomedarkadverts"] = dgsCreateLabel(5, 210, phoneWidth - 10, 35, darkMarketRegisterInfoText, false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["welcomedarkadverts"], phoneFont)
					dgsSetProperty(phoneGUI.label["welcomedarkadverts"], "wordBreak", true)
					
					phoneGUI.button["darkmarketregister"] = dgsCreateButton(125*scaleRatio, 250, 225*scaleRatio, 50*scaleRatio, darkMarketRegisterText, false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.button["darkmarketregister"], false, true)
					addEventHandler("onDgsMouseClickDown", phoneGUI.button["darkmarketregister"], function()
						if source == phoneGUI.button["darkmarketregister"] then
							phoneAppDarkMarketRegister()
						end
					end)
					
					if phoneGUI.combobox["selectcategory"] and isElement(phoneGUI.combobox["selectcategory"]) then
						dgsSetVisible(phoneGUI.combobox["selectcategory"], false)
					end
				else
					phoneGUI.label["welcomedarkadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, ""..welcomeBackText.." "..currentDarkAdvertUsername..".", false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["welcomedarkadverts"], phoneSmallFont)
					dgsLabelSetHorizontalAlign(phoneGUI.label["welcomedarkadverts"], "center")
					
					local characterID = getElementData(localPlayer, "dbid")
					for k, v in pairs(loadedDarkMarketAdverts) do
						if tostring(v.username) == tostring(currentDarkAdvertUsername) then
							myAdverts[#myAdverts+1] = v
						end
					end
					
					phoneGUI.button["postdarkadvert"] = dgsCreateButton(125*scaleRatio, 38, 225*scaleRatio, 50*scaleRatio, darkMarketPostText, false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.button["postdarkadvert"], false, true)
					addEventHandler("onDgsMouseClickDown", phoneGUI.button["postdarkadvert"], function()
						if source == phoneGUI.button["postdarkadvert"] then
							phoneAppPostDarkAdvert()
						end
					end)
					
					phoneGUI.label["currentdarkadvertcount"] = dgsCreateLabel(0, 75, phoneWidth - 10, 15, ""..youCurrentlyHaveText.." "..#myAdverts.." "..activeListingsText.."", false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.label["currentdarkadvertcount"], false, true)
					dgsLabelSetHorizontalAlign(phoneGUI.label["currentdarkadvertcount"], "center")
					dgsSetFont(phoneGUI.label["currentdarkadvertcount"], phoneSmallFont)
					
					local adSide = false
					local darkAdStart = 160
					for k, v in ipairs(loadedDarkMarketAdverts) do
						if v.username == currentDarkAdvertUsername then
							phoneGUI.rndrect["ad"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true, tocolor(unpack(phoneAccentColor)), 0.05, 0.05)  --Create Rounded Rectangle with 50 pixels radius 
							phoneGUI.image["ad"..k] = dgsCreateImage(10, darkAdStart - 15, 180, 100, phoneGUI.rndrect["ad"..k], false, phoneGUI.scrollpane["homescroll"])  --Apply it to the dgs image
							addEventHandler("onDgsMouseClickDown", root, function()
								if source == phoneGUI.image["ad"..k] or source == phoneGUI.image["ad"..k.."photo"] then
									phoneAppDarkMarketView(k)
								end
							end)
							dgsCenterElement(phoneGUI.image["ad"..k], false, true)
							
							phoneGUI.label["adlabel"..k] = dgsCreateLabel(0, -35, 150, 15, v.title, false, phoneGUI.image["ad"..k])
							dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k], "center")
							dgsSetProperty(phoneGUI.label["adlabel"..k], "textSize", {0.85, 0.85})
							dgsSetProperty(phoneGUI.label["adlabel"..k], "wordBreak", true)
							dgsCenterElement(phoneGUI.label["adlabel"..k], false, true)
							
							phoneGUI.label["adlabel"..k.."cost"] = dgsCreateLabel(0, -20, 150, 15, ""..currencyText..""..exports["global"]:formatMoney(v.cost), false, phoneGUI.image["ad"..k])
							dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."cost"], "center")
							dgsSetProperty(phoneGUI.label["adlabel"..k.."cost"], "textSize", {0.75, 0.75})
							dgsSetProperty(phoneGUI.label["adlabel"..k.."cost"], "wordBreak", true)
							dgsCenterElement(phoneGUI.label["adlabel"..k.."cost"], false, true)
							
							phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(20, darkAdStart+85, 100, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["homescroll"])
							dgsSetFont(phoneGUI.label["adlabel"..k.."date"], phoneSmallFont)
							
							local darkAdPhoto = getDarkMarketPhoto(v)
							phoneGUI.image["ad"..k.."photo"] = dgsCreateImage(0, 4, 172, 93, darkAdPhoto, false, phoneGUI.image["ad"..k])  --Apply it to the dgs image
							dgsCenterElement(phoneGUI.image["ad"..k.."photo"], false, true)
							
							darkAdStart = darkAdStart + 170
							
							phoneGUI.image["seperator"] = dgsCreateImage(10, darkAdStart-60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["homescroll"], tocolor(255,255,255,100))
							dgsCenterElement(phoneGUI.image["seperator"], false, true)
						end
					end
					
					if phoneGUI.combobox["selectcategory"] and isElement(phoneGUI.combobox["selectcategory"]) then
						dgsSetVisible(phoneGUI.combobox["selectcategory"], false)
					end
				end
			elseif source == phoneGUI.tab["listings"] then
				--VEHICLE TAB START
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["listingsscroll"]) then
					destroyElement(phoneGUI.scrollpane["listingsscroll"])
				end
				--[[if isElement(phoneGUI.scrollpane["messagesscroll"]) then
					destroyElement(phoneGUI.scrollpane["messagesscroll"])
				end]]
				
				if phoneGUI.combobox["selectcategory"] and isElement(phoneGUI.combobox["selectcategory"]) then
					dgsSetVisible(phoneGUI.combobox["selectcategory"], true)
				else
					phoneGUI.combobox["selectcategory"] = dgsCreateComboBox(125*scaleRatio, 100, 300*scaleRatio, 50*scaleRatio, selectCategoryText, false, phoneGUI.image["phonewallpaper"])
					dgsCenterElement(phoneGUI.combobox["selectcategory"], false, true)
					dgsSetProperty(phoneGUI.combobox["selectcategory"],"textSize",{0.6,0.6})
					dgsSetProperty(phoneGUI.combobox["selectcategory"],"itemTextSize",{0.5,0.5})
					dgsComboBoxAddItem(phoneGUI.combobox["selectcategory"], allCategoryText)
					dgsComboBoxAddItem(phoneGUI.combobox["selectcategory"], gunsCategoryText)
					dgsComboBoxAddItem(phoneGUI.combobox["selectcategory"], drugsCategoryText)
					dgsComboBoxAddItem(phoneGUI.combobox["selectcategory"], otherCategoryText)
				end
				
				dgsComboBoxSetSelectedItem(phoneGUI.combobox["selectcategory"], -1)
				
				addEventHandler("onDgsComboBoxSelect", phoneGUI.combobox["selectcategory"], function(current,previous)
					if current == 1 then
						loadDarkMarketAdverts()
					elseif current == 2 then
						loadDarkMarketAdverts("guns")
					elseif current == 3 then
						loadDarkMarketAdverts("drugs")
					elseif current == 4 then
						loadDarkMarketAdverts("other")
					end
				end, false)
			--[[elseif source == phoneGUI.tab["messages"] then
				--PROPERTY TAB START
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["listingsscroll"]) then
					destroyElement(phoneGUI.scrollpane["listingsscroll"])
				end
				if isElement(phoneGUI.scrollpane["messagesscroll"]) then
					destroyElement(phoneGUI.scrollpane["messagesscroll"])
				end
				
				phoneGUI.scrollpane["messagesscroll"] = dgsCreateScrollPane(0, 100, phoneWidth, 300, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["messagesscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["messagesscroll"], false, true)

				if phoneGUI.combobox["selectcategory"] and isElement(phoneGUI.combobox["selectcategory"]) then
					dgsSetVisible(phoneGUI.combobox["selectcategory"], false)
				end]]
			end
		end)
		dgsSetSelectedTab(phoneGUI.tabpanel["darkadverts"], phoneGUI.tab["listings"])
		dgsSetSelectedTab(phoneGUI.tabpanel["darkadverts"], phoneGUI.tab["darkhome"])
	end
	-- HOME TAB end
	
	--APP END
end

function loadDarkMarketAdverts(category)
	if phoneGUI.scrollpane["listingsscroll"] and isElement(phoneGUI.scrollpane["listingsscroll"]) then destroyElement(phoneGUI.scrollpane["listingsscroll"]) phoneGUI.scrollpane["listingsscroll"] = nil end
	
	phoneGUI.scrollpane["listingsscroll"] = dgsCreateScrollPane(0, 135, phoneWidth, 265, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["listingsscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["listingsscroll"], false, true)
	
	local adSide = false
	local darkAdStart = 50
	for k, v in ipairs(loadedDarkMarketAdverts) do
		if category and v.adtype ~= category then
			-- do nothing
		else
			phoneGUI.rndrect["ad"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true, tocolor(unpack(phoneAccentColor)), 0.05, 0.05)  --Create Rounded Rectangle with 50 pixels radius 
			phoneGUI.image["ad"..k] = dgsCreateImage(10, darkAdStart - 15, 180, 100, phoneGUI.rndrect["ad"..k], false, phoneGUI.scrollpane["listingsscroll"])  --Apply it to the dgs image
			addEventHandler("onDgsMouseClickDown", root, function()
				if source == phoneGUI.image["ad"..k] or source == phoneGUI.image["ad"..k.."photo"] then
					phoneAppDarkMarketView(k, "all")
				end
			end)
			dgsCenterElement(phoneGUI.image["ad"..k], false, true)
			
			phoneGUI.label["adlabel"..k] = dgsCreateLabel(0, -35, 150, 15, v.title, false, phoneGUI.image["ad"..k])
			dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k], "center")
			dgsSetProperty(phoneGUI.label["adlabel"..k], "textSize", {0.85, 0.85})
			dgsSetProperty(phoneGUI.label["adlabel"..k], "wordBreak", true)
			dgsCenterElement(phoneGUI.label["adlabel"..k], false, true)
			
			phoneGUI.label["adlabel"..k.."cost"] = dgsCreateLabel(0, -20, 150, 15, ""..currencyText..""..exports["global"]:formatMoney(v.cost), false, phoneGUI.image["ad"..k])
			dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."cost"], "center")
			dgsSetProperty(phoneGUI.label["adlabel"..k.."cost"], "textSize", {0.75, 0.75})
			dgsSetProperty(phoneGUI.label["adlabel"..k.."cost"], "wordBreak", true)
			dgsCenterElement(phoneGUI.label["adlabel"..k.."cost"], false, true)
			
			phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(20, darkAdStart+85, 100, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["listingsscroll"])
			dgsSetFont(phoneGUI.label["adlabel"..k.."date"], phoneSmallFont)
			
			local darkAdPhoto = getDarkMarketPhoto(v)
			phoneGUI.image["ad"..k.."photo"] = dgsCreateImage(0, 4, 172, 93, darkAdPhoto, false, phoneGUI.image["ad"..k])  --Apply it to the dgs image
			dgsCenterElement(phoneGUI.image["ad"..k.."photo"], false, true)
			
			darkAdStart = darkAdStart + 170
			
			phoneGUI.image["seperator"] = dgsCreateImage(10, darkAdStart-60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["listingsscroll"], tocolor(255,255,255,100))
			dgsCenterElement(phoneGUI.image["seperator"], false, true)
		end
	end
	--VEHICLE TAB END
end

function phoneAppDarkMarketView(advertID)
	viewloadedDarkMarketAdverts = loadedDarkMarketAdverts
	
	setupPhoneApp("viewdarkadvert")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(viewAdvertTitleText, 0.8, phoneBigBoldFont), 10, viewAdvertTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 60, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	--HEADER END
	
	--APP START
	phoneGUI.scrollpane["adscroll"] = dgsCreateScrollPane(0, 62, phoneWidth, 332, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["adscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["adscroll"], false, true)
	
	phoneGUI.rndrect["ad"..advertID] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true, tocolor(unpack(phoneAccentColor)), 0.05, 0.05)  --Create Rounded Rectangle with 50 pixels radius 
	phoneGUI.image["ad"..advertID] = dgsCreateImage(10, 10, 180, 100, phoneGUI.rndrect["ad"..advertID], false, phoneGUI.scrollpane["adscroll"])  --Apply it to the dgs image
	dgsCenterElement(phoneGUI.image["ad"..advertID], false, true)
	
	phoneGUI.image["darkadvertimg"] = dgsCreateImage(0, 4, 172, 93, getDarkMarketPhoto(viewloadedDarkMarketAdverts[advertID] or {}), false, phoneGUI.image["ad"..advertID], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["darkadvertimg"], false, true)
	
	phoneGUI.label["darkadverttitle"] = dgsCreateLabel(5, 15+93+5, phoneWidth - 10, 30, viewloadedDarkMarketAdverts[advertID].title, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["darkadverttitle"], phoneMidFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["darkadverttitle"], "center")
	dgsCenterElement(phoneGUI.label["darkadverttitle"], false, true)
	
	phoneGUI.label["price"] = dgsCreateLabel(5, 15+93+30, phoneWidth - 10, 15, ""..currencyText..""..exports["global"]:formatMoney(viewloadedDarkMarketAdverts[advertID].cost), false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["price"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["price"], "center")
	dgsCenterElement(phoneGUI.label["price"], false, true)
	dgsSetProperty(phoneGUI.label["price"], "wordBreak", true)
	
	phoneGUI.label["darkadvertdesc"] = dgsCreateLabel(5, 15+93+30+15, phoneWidth - 10, 90, viewloadedDarkMarketAdverts[advertID].description, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["darkadvertdesc"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["darkadvertdesc"], "center")
	dgsCenterElement(phoneGUI.label["darkadvertdesc"], false, true)
	dgsSetProperty(phoneGUI.label["darkadvertdesc"], "wordBreak", true)
	
	phoneGUI.label["adpostertitle"] = dgsCreateLabel(0, 15+93+30+15+95, phoneWidth-5, 15, postedByText, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adpostertitle"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adpostertitle"], "right")
	
	phoneGUI.label["adposter"] = dgsCreateLabel(115, 15+93+30+15+110+3, 100, 15, viewloadedDarkMarketAdverts[advertID].username, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adposter"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adposter"], "right")
	
	phoneGUI.label["posteddate"] = dgsCreateLabel(5, 15+93+30+15+110+3+20, phoneWidth - 10, 30, ""..postedDateText.." \n"..os.date("%x", viewloadedDarkMarketAdverts[advertID].timedate).." "..os.date("%X", viewloadedDarkMarketAdverts[advertID].timedate).."", false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["posteddate"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["posteddate"], "center")
	dgsCenterElement(phoneGUI.label["posteddate"], false, true)
	dgsSetProperty(phoneGUI.label["posteddate"], "wordBreak", true)
	
	local yAmount = 0
	if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) then
		phoneGUI.label["posterooc"] = dgsCreateLabel(5, 10+150+30+15+110+3+20, phoneWidth - 10, 30, oocUsernameText.."\n"..viewloadedDarkMarketAdverts[advertID].oocusername.."", false, phoneGUI.scrollpane["adscroll"])
		dgsSetFont(phoneGUI.label["posterooc"], phoneFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["posterooc"], "center")
		dgsCenterElement(phoneGUI.label["posterooc"], false, true)
		dgsSetProperty(phoneGUI.label["posterooc"], "wordBreak", true)
		
		yAmount = yAmount + 35
	end
	
	if viewloadedDarkMarketAdverts[advertID].username == currentDarkAdvertUsername then
		phoneGUI.image["editdarkadvert"] = dgsCreateButton(phoneWidth-iconSize/2-20*scaleRatio, 28, iconSize/2, iconSize/2, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/edit.png", ":tm_phone/files/icons/edit.png", ":tm_phone/files/icons/edit.png")
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["editdarkadvert"], function()
			phoneAppEditDarkMarketAdvert(darkAdvertType, advertID)
		end, false)
	end
	
	if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) or viewloadedDarkMarketAdverts[advertID].username == currentDarkAdvertUsername then
		phoneGUI.button["deleteadvert"] = dgsCreateButton(125*scaleRatio, 10+150+30+15+110+40+yAmount, 225*scaleRatio, 50*scaleRatio, darkDeleteListingText, false, phoneGUI.scrollpane["adscroll"])
		dgsCenterElement(phoneGUI.button["deleteadvert"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["deleteadvert"], function()
			triggerServerEvent("deleteDarkAdvert", localPlayer, localPlayer, viewloadedDarkMarketAdverts[advertID].dbid)
			loadedDarkMarketAdverts = nil
			phoneAppDarkMarket()
		end, false)
	end
	
	--APP END
	
	--FOOTER START
	phoneGUI.image["seperator"] = dgsCreateImage(0, 400, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
end

function phoneAppPostDarkAdvert()
	setupPhoneApp("postdarkadvert")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(postAdvertTitleText, 0.8, phoneBigBoldFont), 10, postAdvertTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	--APP START
	phoneGUI.scrollpane["postadscroll"] = dgsCreateScrollPane(0, 62, phoneWidth, 340, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["postadscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["postadscroll"], false, true)
	
	if myAdverts and #myAdverts == 3 then
		phoneGUI.label["welcomedarkadverts"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, maxAdvertsText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["welcomedarkadverts"], phoneFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["welcomedarkadverts"], "center")
		dgsSetProperty(phoneGUI.label["welcomedarkadverts"], "wordBreak", true)
	else
		phoneGUI.label["darkadverttitle"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, advertTitleText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["darkadverttitle"], phoneFont)
		dgsSetProperty(phoneGUI.label["darkadverttitle"], "wordBreak", true)
		
		phoneGUI.edit["darkadverttitleedit"] = dgsCreateEdit(5, 25, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.edit["darkadverttitleedit"], phoneFont)
		if phoneGUI.edit["darkadverttitleedit"] then
			dgsEditSetMaxLength(phoneGUI.edit["darkadverttitleedit"], 24)
		end
		
		phoneGUI.label["darkadvertcost"] = dgsCreateLabel(5, 65, phoneWidth, 15, advertPriceText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["darkadvertcost"], phoneFont)
		dgsSetProperty(phoneGUI.label["darkadvertcost"], "wordBreak", true)
		
		phoneGUI.edit["darkadvertcostedit"] = dgsCreateEdit(5, 80, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.edit["darkadvertcostedit"], phoneFont)
		
		phoneGUI.label["darkadvertdesc"] = dgsCreateLabel(5, 120, phoneWidth - 10, 15, advertDescText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["darkadvertdesc"], phoneFont)
		dgsSetProperty(phoneGUI.label["darkadvertdesc"], "wordBreak", true)
		
		phoneGUI.memo["darkadvertdescmemo"] = dgsCreateMemo(5, 135, phoneWidth - 10, 175, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsMemoSetMaxLength(phoneGUI.memo["darkadvertdescmemo"], 100)
		dgsMemoSetReadOnly(phoneGUI.memo["darkadvertdescmemo"], false)
		dgsSetFont(phoneGUI.memo["darkadvertdescmemo"], phoneFont)
		dgsMemoSetWordWrapState(phoneGUI.memo["darkadvertdescmemo"], 2)
		dgsMemoSetScrollBarState(phoneGUI.memo["darkadvertdescmemo"], false, false)
		dgsSetProperty(phoneGUI.memo["darkadvertdescmemo"], "wordBreak", true)
		dgsSetProperty(phoneGUI.memo["darkadvertdescmemo"], "clip", true)
		dgsSetProperty(phoneGUI.memo["darkadvertdescmemo"],"caretOffset", 0)
		
		phoneGUI.label["darkadvertphoto"] = dgsCreateLabel(5, 320, phoneWidth, 15, advertPhotoText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["darkadvertphoto"], phoneFont)
		dgsSetProperty(phoneGUI.label["darkadvertphoto"], "wordBreak", true)
		
		phoneGUI.edit["darkadvertphotoedit"] = dgsCreateEdit(5, 335, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.edit["darkadvertphotoedit"], phoneFont)
		
		phoneGUI.label["darkadverttype"] = dgsCreateLabel(5, 375, phoneWidth - 10, 15, advertTypeText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["darkadverttype"], phoneFont)
		dgsSetProperty(phoneGUI.label["darkadverttype"], "wordBreak", true)
		
		phoneGUI.gridlist["darkadverttypelist"] = dgsCreateGridList(5, 390, phoneWidth - 10, 90, false, phoneGUI.scrollpane["postadscroll"])
		dgsGridListAddColumn(phoneGUI.gridlist["darkadverttypelist"], "", 1)
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"],"leading", 0)
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "columnHeight", 0)
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "scrollBarThick", 0)
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "bgColor", tocolor(0, 0, 0, 20))
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextColor", tocolor(255, 255, 255, 150))
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(249,139,6, 80), tocolor(249,139,6, 100)})
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowHeight", 30)
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextPosOffset", {2, 0})
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextSize", {0.8, 0.8})
		dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextColor", tocolor(0, 0, 0, 150))
		
		local gunsRow = dgsGridListAddRow(phoneGUI.gridlist["darkadverttypelist"])
		dgsGridListSetItemText(phoneGUI.gridlist["darkadverttypelist"], gunsRow, 1, gunsCategoryText)
		local drugsRow = dgsGridListAddRow(phoneGUI.gridlist["darkadverttypelist"])
		dgsGridListSetItemText(phoneGUI.gridlist["darkadverttypelist"], drugsRow, 1, drugsCategoryText)
		local otherRow = dgsGridListAddRow(phoneGUI.gridlist["darkadverttypelist"])
		dgsGridListSetItemText(phoneGUI.gridlist["darkadverttypelist"], otherRow, 1, otherCategoryText)
		
		phoneGUI.button["checkadvert"] = dgsCreateButton(125*scaleRatio, 490, 225*scaleRatio, 50*scaleRatio, checkAdvertText, false, phoneGUI.scrollpane["postadscroll"])
		dgsCenterElement(phoneGUI.button["checkadvert"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["checkadvert"], function()
			if source == phoneGUI.button["checkadvert"] then
				local advertTitle = dgsGetText(phoneGUI.edit["darkadverttitleedit"])
				
				local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["darkadverttypelist"])
				if selectedType == 1 then
					darkAdvertType = "guns"
				elseif selectedType == 2 then
					darkAdvertType = "drugs"
				elseif selectedType == 3 then
					darkAdvertType = "other"
				else
					darkAdvertType = "error"
				end
				
				local advertCost = dgsGetText(phoneGUI.edit["darkadvertcostedit"])
				local advertDesc = dgsGetText(phoneGUI.memo["darkadvertdescmemo"])
				local advertURL = dgsGetText(phoneGUI.edit["darkadvertphotoedit"])
				
				triggerServerEvent("authorizeDarkAdvert", localPlayer, localPlayer, advertTitle, darkAdvertType, advertCost, advertDesc, advertURL)
			end
		end)
		
		phoneGUI.button["postdarkadvert"] = dgsCreateButton(125*scaleRatio, 535, 225*scaleRatio, 50*scaleRatio, postAdvertText, false, phoneGUI.scrollpane["postadscroll"])
		dgsCenterElement(phoneGUI.button["postdarkadvert"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["postdarkadvert"], function()
			if source == phoneGUI.button["postdarkadvert"] then
				local advertTitle = dgsGetText(phoneGUI.edit["darkadverttitleedit"])
				
				local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["darkadverttypelist"])
				if selectedType == 1 then
					darkAdvertType = "guns"
				elseif selectedType == 2 then
					darkAdvertType = "drugs"
				elseif selectedType == 3 then
					darkAdvertType = "other"
				else
					darkAdvertType = "error"
				end
				
				local advertCost = dgsGetText(phoneGUI.edit["darkadvertcostedit"])
				local advertDesc = dgsGetText(phoneGUI.memo["darkadvertdescmemo"])
				local advertURL = dgsGetText(phoneGUI.edit["darkadvertphotoedit"])
				
				triggerServerEvent("postDarkAdvert", localPlayer, localPlayer, advertTitle, darkAdvertType, advertCost, advertDesc, advertURL, currentDarkAdvertUsername, currentPhoneNumber)
				
				loadedDarkMarketAdverts = nil
				phoneAppDarkMarket()
			end
		end)
		dgsSetEnabled(phoneGUI.button["postdarkadvert"], false)
	end
	--APP END
end

function phoneAppEditDarkMarketAdvert(darkAdvertType, advertID)
	viewloadedDarkMarketAdverts = loadedDarkMarketAdverts
	
	setupPhoneApp("editdarkadvert")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(editAdvertTitleText, 0.8, phoneBigBoldFont), 10, editAdvertTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 60, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	--APP START
	phoneGUI.scrollpane["editadscroll"] = dgsCreateScrollPane(0, 62, phoneWidth, 328, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["editadscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["editadscroll"], false, true)
	
	phoneGUI.label["darkadverttitle"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, advertTitleText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["darkadverttitle"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadverttitle"], "wordBreak", true)
	
	phoneGUI.edit["darkadverttitleedit"] = dgsCreateEdit(5, 25, phoneWidth - 10, 30, viewloadedDarkMarketAdverts[advertID].title, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.edit["darkadverttitleedit"], phoneFont)
	if phoneGUI.edit["darkadverttitleedit"] then
		dgsEditSetMaxLength(phoneGUI.edit["darkadverttitleedit"], 24)
	end
	
	phoneGUI.label["darkadvertcost"] = dgsCreateLabel(5, 65, phoneWidth, 15, advertPriceText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["darkadvertcost"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadvertcost"], "wordBreak", true)
	
	phoneGUI.edit["darkadvertcostedit"] = dgsCreateEdit(5, 80, phoneWidth - 10, 30, viewloadedDarkMarketAdverts[advertID].cost, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.edit["darkadvertcostedit"], phoneFont)
	dgsEditSetMaxLength(phoneGUI.edit["darkadvertcostedit"], 16)
	
	phoneGUI.label["darkadvertdesc"] = dgsCreateLabel(5, 120, phoneWidth - 10, 15, advertDescText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["darkadvertdesc"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadvertdesc"], "wordBreak", true)
	
	phoneGUI.memo["darkadvertdescmemo"] = dgsCreateMemo(5, 135, phoneWidth - 10, 175, viewloadedDarkMarketAdverts[advertID].description, false, phoneGUI.scrollpane["editadscroll"])
	dgsMemoSetMaxLength(phoneGUI.memo["darkadvertdescmemo"], 256)
	dgsMemoSetReadOnly(phoneGUI.memo["darkadvertdescmemo"], false)
	dgsSetFont(phoneGUI.memo["darkadvertdescmemo"], phoneFont)
	dgsMemoSetWordWrapState(phoneGUI.memo["darkadvertdescmemo"], 2)
	dgsMemoSetScrollBarState(phoneGUI.memo["darkadvertdescmemo"], false, false)
	dgsSetProperty(phoneGUI.memo["darkadvertdescmemo"], "wordBreak", true)
	dgsSetProperty(phoneGUI.memo["darkadvertdescmemo"], "clip", true)
	
	phoneGUI.label["darkadvertphoto"] = dgsCreateLabel(5, 320, phoneWidth, 15, advertPhotoText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["darkadvertphoto"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadvertphoto"], "wordBreak", true)
	
	phoneGUI.edit["darkadvertphotoedit"] = dgsCreateEdit(5, 335, phoneWidth - 10, 30, viewloadedDarkMarketAdverts[advertID].photo, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.edit["darkadvertphotoedit"], phoneFont)
	
	phoneGUI.label["darkadverttype"] = dgsCreateLabel(5, 375, phoneWidth - 10, 15, advertTypeText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["darkadverttype"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadverttype"], "wordBreak", true)
	
	phoneGUI.gridlist["darkadverttypelist"] = dgsCreateGridList(5, 390, phoneWidth - 10, 90, false, phoneGUI.scrollpane["editadscroll"])
	dgsGridListAddColumn(phoneGUI.gridlist["darkadverttypelist"], "", 1)
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"],"leading", 0)
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "bgColor", tocolor(0, 0, 0, 20))
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextColor", tocolor(255, 255, 255, 150))
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(249,139,6, 80), tocolor(249,139,6, 100)})
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowHeight", 30)
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextSize", {0.8, 0.8})
	dgsSetProperty(phoneGUI.gridlist["darkadverttypelist"], "rowTextColor", tocolor(0, 0, 0, 150))
	
	local gunsRow = dgsGridListAddRow(phoneGUI.gridlist["darkadverttypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["darkadverttypelist"], gunsRow, 1, gunsCategoryText)
	local drugsRow = dgsGridListAddRow(phoneGUI.gridlist["darkadverttypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["darkadverttypelist"], drugsRow, 1, drugsCategoryText)
	local otherRow = dgsGridListAddRow(phoneGUI.gridlist["darkadverttypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["darkadverttypelist"], otherRow, 1, otherCategoryText)
	
	if viewloadedDarkMarketAdverts[advertID].adtype == "guns" then
		dgsGridListSetSelectedItem(phoneGUI.gridlist["darkadverttypelist"], 1)
	elseif viewloadedDarkMarketAdverts[advertID].adtype == "drugs" then
		dgsGridListSetSelectedItem(phoneGUI.gridlist["darkadverttypelist"], 2)
	else
		dgsGridListSetSelectedItem(phoneGUI.gridlist["darkadverttypelist"], 3)
	end
	
	phoneGUI.button["checkadvert"] = dgsCreateButton(125*scaleRatio, 490, 225*scaleRatio, 50*scaleRatio, checkAdvertText, false, phoneGUI.scrollpane["editadscroll"])
	dgsCenterElement(phoneGUI.button["checkadvert"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["checkadvert"], function()
		if source == phoneGUI.button["checkadvert"] then
			local advertTitle = dgsGetText(phoneGUI.edit["darkadverttitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["darkadverttypelist"])
			if selectedType == -1 then
				darkAdvertType = "other"
			elseif selectedType == 1 then
				darkAdvertType = "guns"
			elseif selectedType == 2 then
				darkAdvertType = "drugs"
			elseif selectedType == 3 then
				darkAdvertType = "other"
			end
			
			local advertCost = dgsGetText(phoneGUI.edit["darkadvertcostedit"])
			local advertDesc = dgsGetText(phoneGUI.memo["darkadvertdescmemo"])
			local advertURL = dgsGetText(phoneGUI.edit["darkadvertphotoedit"])
			
			triggerServerEvent("authorizeDarkAdvert", localPlayer, localPlayer, advertTitle, darkAdvertType, advertCost, advertDesc, advertURL)
		end
	end)
	
	phoneGUI.button["postdarkadvert"] = dgsCreateButton(125*scaleRatio, 535, 225*scaleRatio, 50*scaleRatio, postAdvertText, false, phoneGUI.scrollpane["editadscroll"])
	dgsCenterElement(phoneGUI.button["postdarkadvert"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["postdarkadvert"], function()
		if source == phoneGUI.button["postdarkadvert"] then
			local advertTitle = dgsGetText(phoneGUI.edit["darkadverttitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["darkadverttypelist"])
			if selectedType == 1 then
				darkAdvertType = "guns"
			elseif selectedType == 2 then
				darkAdvertType = "drugs"
			elseif selectedType == 3 then
				darkAdvertType = "other"
			else
				darkAdvertType = "error"
			end
			
			local advertCost = dgsGetText(phoneGUI.edit["darkadvertcostedit"])
			local advertDesc = dgsGetText(phoneGUI.memo["darkadvertdescmemo"])
			local advertURL = dgsGetText(phoneGUI.edit["darkadvertphotoedit"])
			
			triggerServerEvent("updateDarkAdvert", localPlayer, localPlayer, viewloadedDarkMarketAdverts[advertID].dbid, advertTitle, darkAdvertType, advertCost, advertDesc, advertURL, currentDarkAdvertUsername, currentPhoneNumber)
			
			loadedDarkMarketAdverts = nil
			phoneAppDarkMarket()
		end
	end)
	dgsSetEnabled(phoneGUI.button["postdarkadvert"], false)
	--APP END

	phoneGUI.image["seperator"] = dgsCreateImage(0, 400, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
end

function phoneAppDarkMarketRegister()
	setupPhoneApp("darkregister")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(darkRegisterTitleText, 0.8, phoneBigBoldFont), 10, darkRegisterTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 60, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	phoneGUI.label["welcomedarkadverts"] = dgsCreateLabel(5, 75, phoneWidth - 10, 50, darkMarketRegisterInfoPageText, false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.label["welcomedarkadverts"], phoneFont)
	dgsSetProperty(phoneGUI.label["welcomedarkadverts"], "wordBreak", true)
	
	phoneGUI.label["darkadvertsloginuser"] = dgsCreateLabel(5, 75+65, phoneWidth - 10, 15, darkMarketUsernameText, false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.label["darkadvertsloginuser"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadvertsloginuser"], "wordBreak", true)
	
	phoneGUI.edit["usernameedit"] = dgsCreateEdit(5, 75+85, phoneWidth - 10, 30, "", false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.edit["usernameedit"], phoneFont)
	dgsEditSetMaxLength(phoneGUI.edit["usernameedit"], 16)
	
	phoneGUI.label["darkadvertsloginpass"] = dgsCreateLabel(5, 75+115, phoneWidth - 10, 15, darkMarketPasswordText, false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.label["darkadvertsloginpass"], phoneFont)
	dgsSetProperty(phoneGUI.label["darkadvertsloginpass"], "wordBreak", true)
	
	phoneGUI.edit["passwordedit"] = dgsCreateEdit(5, 75+135, phoneWidth - 10, 30, "", false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.edit["passwordedit"], phoneFont)
	dgsEditSetMaxLength(phoneGUI.edit["passwordedit"], 16)
	dgsEditSetMasked(phoneGUI.edit["passwordedit"], true)
	
	phoneGUI.button["darkmarketlogin"] = dgsCreateButton(125*scaleRatio, 75+170, 225*scaleRatio, 50*scaleRatio, darkMarketRegisterText, false, phoneGUI.image["phonewallpaper"])
	dgsCenterElement(phoneGUI.button["darkmarketlogin"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["darkmarketlogin"], function()
		if source == phoneGUI.button["darkmarketlogin"] then
			triggerServerEvent("loginDarkMarketE", localPlayer, localPlayer, dgsGetText(phoneGUI.edit["usernameedit"]), dgsGetText(phoneGUI.edit["passwordedit"]))
		end
	end)
end

function sendBackDarkMarketAdAuth(titleGood, typeGood, costGood, descGood, URLGood)
	if titleGood and typeGood and costGood and descGood and URLGood then
		if isElement(phoneGUI.button["postdarkadvert"]) then
			dgsSetEnabled(phoneGUI.button["postdarkadvert"], true)
		end
	else
		if not URLGood then
			setTimer ( function()
				if isElement(phoneGUI.label["darkadvertphoto"]) then
					dgsSetText(phoneGUI.label["darkadvertphoto"], advertPhotoText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["darkadvertphoto"], advertPhotoText.." "..errorNotifText)
		end
		
		if not titleGood then
			setTimer ( function()
				if isElement(phoneGUI.label["darkadverttitle"]) then
					dgsSetText(phoneGUI.label["darkadverttitle"], advertTitleText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["darkadverttitle"], advertTitleText.." "..errorNotifText)
		end
		
		if not costGood then
			setTimer ( function()
				if isElement(phoneGUI.label["darkadvertcost"]) then
					dgsSetText(phoneGUI.label["darkadvertcost"], advertPriceText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["darkadvertcost"], advertPriceText.." "..errorNotifText)
		end
		
		if not typeGood then
			setTimer ( function()
				if isElement(phoneGUI.label["darkadverttype"]) then
					dgsSetText(phoneGUI.label["darkadverttype"], advertTypeText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["darkadverttype"], advertTypeText.." "..errorNotifText)
		end
		
		if not descGood then
			setTimer ( function()
				if isElement(phoneGUI.label["darkadvertdesc"]) then
					dgsSetText(phoneGUI.label["darkadvertdesc"], advertDescText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["darkadvertdesc"], advertDescText.." "..errorNotifText)
		end
	end
end
addEvent("sendBackDarkMarketAdAuth", true)
addEventHandler("sendBackDarkMarketAdAuth", root, sendBackDarkMarketAdAuth)

function sendBackDarkMarketAds(darkadverts)
	if darkadverts then
		loadedDarkMarketAdverts = darkadverts
		phoneAppDarkMarket()
	end
end
addEvent("sendBackDarkMarketAds", true)
addEventHandler("sendBackDarkMarketAds", root, sendBackDarkMarketAds)

function getDarkMarketPhoto(advert)
	if advert and advert.photo and isURLValid(advert.photo) then
		if loadedDarkMarketAdvertsPhotos[advert.dbid] then
			return loadedDarkMarketAdvertsPhotos[advert.dbid]
		else
			local texture = dgsCreateRemoteImage(advert.photo)
			if texture then
				loadedDarkMarketAdvertsPhotos[advert.dbid] = texture
				
				return texture
			else
				return ":tm_phone/apps/darkadverts/noimage.png"
			end
		end
	else
		return ":tm_phone/apps/darkadverts/noimage.png"
	end
end

function getAdvertFromID(advertID)
	local advert = false
	for k, v in pairs(loadedDarkMarketAdverts) do
		if tonumber(v.id) == tonumber(advertID) then
			advert = v 
			break
		end
	end
	
	return advert
end