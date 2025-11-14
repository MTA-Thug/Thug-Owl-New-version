loadedAdverts = nil
loadedAdvertsPhotos = {}

function phoneAppAdverts()
	setupPhoneApp("adverts")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(advertsTitleText, 0.8, phoneBigBoldFont), 10, advertsTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	--APP START
	if not loadedAdverts then
		phoneGUI.label["fetchingadverts"] = dgsCreateLabel(10, 175, dxGetTextWidth(fetchingAdvertsText, 1, phoneMidFont), 10, fetchingAdvertsText, false, phoneGUI.image["phonewallpaper"])
		dgsSetProperty(phoneGUI.label["fetchingadverts"], "textColor", tocolor(255, 255, 255, 100))
		dgsSetFont(phoneGUI.label["fetchingadverts"], phoneMidFont)
		dgsCenterElement(phoneGUI.label["fetchingadverts"], false, true)
		
		triggerServerEvent("getAdverts", localPlayer, localPlayer)
	else
		phoneGUI.tabpanel["adverts"] = dgsCreateTabPanel(0, 62, phoneWidth, 30, false, phoneGUI.image["phonewallpaper"])
		
		phoneGUI.tab["home"] = dgsCreateTab(""..homeTabText.."", phoneGUI.tabpanel["adverts"])
		dgsSetProperty(phoneGUI.tab["home"], "width", (phoneWidth)/4.75)
		phoneGUI.tab["vehicles"] = dgsCreateTab(""..vehiclesTabText.."", phoneGUI.tabpanel["adverts"])
		dgsSetProperty(phoneGUI.tab["vehicles"], "width", (phoneWidth)/4.75)
		phoneGUI.tab["property"] = dgsCreateTab(""..propertyTabText.."", phoneGUI.tabpanel["adverts"])
		dgsSetProperty(phoneGUI.tab["property"], "width", (phoneWidth)/4.75)
		phoneGUI.tab["other"] = dgsCreateTab(""..otherTabText.."", phoneGUI.tabpanel["adverts"])
		dgsSetProperty(phoneGUI.tab["other"], "width", (phoneWidth)/4.75)
		
		addEventHandler("onDgsTabSelect", phoneGUI.tabpanel["adverts"], function()
			if source == phoneGUI.tab["home"] then
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["vehiclescroll"]) then
					destroyElement(phoneGUI.scrollpane["vehiclescroll"])
				end
				if isElement(phoneGUI.scrollpane["propertyscroll"]) then
					destroyElement(phoneGUI.scrollpane["propertyscroll"])
				end
				if isElement(phoneGUI.scrollpane["otherscroll"]) then
					destroyElement(phoneGUI.scrollpane["otherscroll"])
				end
				
				phoneGUI.scrollpane["homescroll"] = dgsCreateScrollPane(0, 100, phoneWidth, 300, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["homescroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["homescroll"], false, true)
				
				myAdverts = {}
				--HOME TAB START
				if not currentAdvertUsername or string.len(currentAdvertUsername) < 1 then
					dgsSetEnabled(phoneGUI.tab["vehicles"], false)
					dgsSetEnabled(phoneGUI.tab["property"], false)
					dgsSetEnabled(phoneGUI.tab["other"], false)
					
					phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 50, advertFirstTimeText, false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["welcomeadverts"], phoneFont)
					dgsSetProperty(phoneGUI.label["welcomeadverts"], "wordBreak", true)
					
					phoneGUI.edit["usernameedit"] = dgsCreateEdit(5, 85, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.edit["usernameedit"], phoneFont)
					dgsEditSetMaxLength(phoneGUI.edit["usernameedit"], 16)
					
					phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 120, phoneWidth - 10, 50, changeLaterText, false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["welcomeadverts"], phoneFont)
					dgsSetProperty(phoneGUI.label["welcomeadverts"], "wordBreak", true)
					
					phoneGUI.button["saveusername"] = dgsCreateButton(125*scaleRatio, 160, 225*scaleRatio, 50*scaleRatio, saveUsernameText, false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.button["saveusername"], false, true)
					addEventHandler("onDgsMouseClickDown", phoneGUI.button["saveusername"], function()
						if source == phoneGUI.button["saveusername"] then
							local newUsername = dgsGetText(phoneGUI.edit["usernameedit"])
							triggerServerEvent("phoneSaveAdUsername", localPlayer, localPlayer, currentPhoneNumber, newUsername)
							
							currentAdvertUsername = newUsername
							phoneAppAdverts()
						end
					end)
				else
					phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, ""..welcomeBackText.." "..currentAdvertUsername..".", false, phoneGUI.scrollpane["homescroll"])
					dgsSetFont(phoneGUI.label["welcomeadverts"], phoneSmallFont)
					dgsLabelSetHorizontalAlign(phoneGUI.label["welcomeadverts"], "center")
					
					local characterID = getElementData(localPlayer, "dbid")
					for k, v in pairs(loadedAdverts) do
						for _, i in pairs(v) do
							if tostring(i.username) == tostring(currentAdvertUsername) then
								myAdverts[#myAdverts+1] = i
							end
						end
					end
					
					phoneGUI.button["postadvert"] = dgsCreateButton(125*scaleRatio, 38, 225*scaleRatio, 50*scaleRatio, postAdvertTitleText, false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.button["postadvert"], false, true)
					addEventHandler("onDgsMouseClickDown", phoneGUI.button["postadvert"], function()
						if source == phoneGUI.button["postadvert"] then
							phoneAppPostAdvert()
						end
					end)
					
					phoneGUI.label["currentadvertcount"] = dgsCreateLabel(0, 75, phoneWidth - 10, 15, ""..youCurrentlyHaveText.." "..#myAdverts.." "..activeListingsText.."", false, phoneGUI.scrollpane["homescroll"])
					dgsCenterElement(phoneGUI.label["currentadvertcount"], false, true)
					dgsLabelSetHorizontalAlign(phoneGUI.label["currentadvertcount"], "center")
					dgsSetFont(phoneGUI.label["currentadvertcount"], phoneSmallFont)
					
					local adSide = false
					local adStart = 160
					for k, v in pairs(myAdverts) do							
						phoneGUI.rndrect["ad"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true)  --Create Rounded Rectangle with 50 pixels radius 
						phoneGUI.image["ad"..k] = dgsCreateImage(10, adStart - 15, 180, 100, phoneGUI.rndrect["ad"..k], false, phoneGUI.scrollpane["homescroll"])  --Apply it to the dgs image
						addEventHandler("onDgsMouseClickDown", root, function()
							if source == phoneGUI.image["ad"..k] or source == phoneGUI.image["ad"..k.."photo"] then
								phoneAppAdvertsView(k)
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
						
						local x, y = dgsGetPosition(phoneGUI.image["ad"..k])
						phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(x, adStart+85, 100, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["homescroll"])
						dgsSetFont(phoneGUI.label["adlabel"..k.."date"], phoneSmallFont)
						
						local adPhoto = getAdvertPhoto(v)
						phoneGUI.image["ad"..k.."photo"] = dgsCreateImage(0, 4, 172, 93, adPhoto, false, phoneGUI.image["ad"..k])  --Apply it to the dgs image
						dgsCenterElement(phoneGUI.image["ad"..k.."photo"], false, true)
						
						adStart = adStart + 170
						
						phoneGUI.image["seperator"] = dgsCreateImage(10, adStart-60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["homescroll"], tocolor(255,255,255,100))
						dgsCenterElement(phoneGUI.image["seperator"], false, true)
					end
				end
			elseif source == phoneGUI.tab["vehicles"] then
				--VEHICLE TAB START
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["vehiclescroll"]) then
					destroyElement(phoneGUI.scrollpane["vehiclescroll"])
				end
				if isElement(phoneGUI.scrollpane["propertyscroll"]) then
					destroyElement(phoneGUI.scrollpane["propertyscroll"])
				end
				if isElement(phoneGUI.scrollpane["otherscroll"]) then
					destroyElement(phoneGUI.scrollpane["otherscroll"])
				end
				
				phoneGUI.scrollpane["vehiclescroll"] = dgsCreateScrollPane(0, 100, phoneWidth, 300, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["vehiclescroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["vehiclescroll"], false, true)
				
				phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, vehicleAdvertsTitleText, false, phoneGUI.scrollpane["vehiclescroll"])
				dgsSetFont(phoneGUI.label["welcomeadverts"], phoneFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["welcomeadverts"], "center")
				
				--[[phoneGUI.label["currentadvertscount"] = dgsCreateLabel(5, 30, phoneWidth - 10, 15, "There are currently "..#loadedAdverts["vehicles"].." active listings.", false, phoneGUI.scrollpane["vehiclescroll"])
				dgsSetFont(phoneGUI.label["currentadvertscount"], phoneFont)]]
				
				local adSide = false
				local adStart = 90
				for k, v in pairs(loadedAdverts["vehicles"]) do
					phoneGUI.rndrect["ad"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true)  --Create Rounded Rectangle with 50 pixels radius 
					phoneGUI.image["ad"..k] = dgsCreateImage(10, adStart - 15, 180, 100, phoneGUI.rndrect["ad"..k], false, phoneGUI.scrollpane["vehiclescroll"])  --Apply it to the dgs image
					addEventHandler("onDgsMouseClickDown", root, function()
						if source == phoneGUI.image["ad"..k] or source == phoneGUI.image["ad"..k.."photo"] then
							phoneAppAdvertsView(k, "vehicles")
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
					
					local x, y = dgsGetPosition(phoneGUI.image["ad"..k])
					phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(x, adStart+85, 100, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["vehiclescroll"])
					dgsSetFont(phoneGUI.label["adlabel"..k.."date"], phoneSmallFont)
					
					local adPhoto = getAdvertPhoto(v)
					phoneGUI.image["ad"..k.."photo"] = dgsCreateImage(0, 4, 172, 93, adPhoto, false, phoneGUI.image["ad"..k])  --Apply it to the dgs image
					dgsCenterElement(phoneGUI.image["ad"..k.."photo"], false, true)
					
					adStart = adStart + 170
					
					phoneGUI.image["seperator"] = dgsCreateImage(10, adStart-60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["vehiclescroll"], tocolor(255,255,255,100))
					dgsCenterElement(phoneGUI.image["seperator"], false, true)
				end
				--VEHICLE TAB END
			elseif source == phoneGUI.tab["property"] then
				--PROPERTY TAB START
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["vehiclescroll"]) then
					destroyElement(phoneGUI.scrollpane["vehiclescroll"])
				end
				if isElement(phoneGUI.scrollpane["propertyscroll"]) then
					destroyElement(phoneGUI.scrollpane["propertyscroll"])
				end
				if isElement(phoneGUI.scrollpane["otherscroll"]) then
					destroyElement(phoneGUI.scrollpane["otherscroll"])
				end
				
				phoneGUI.scrollpane["propertyscroll"] = dgsCreateScrollPane(0, 100, phoneWidth, 300, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["propertyscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["propertyscroll"], false, true)
				
				phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, propertyAdvertsTitleText, false, phoneGUI.scrollpane["propertyscroll"])
				dgsSetFont(phoneGUI.label["welcomeadverts"], phoneFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["welcomeadverts"], "center")
				
				--[[phoneGUI.label["currentadvertscount"] = dgsCreateLabel(5, 30, phoneWidth - 10, 15, "There are currently "..#loadedAdverts["property"].." active listings.", false, phoneGUI.scrollpane["propertyscroll"])
				dgsSetFont(phoneGUI.label["currentadvertscount"], phoneFont)]]
				
				local adSide = false
				local adStart = 90
				for k, v in pairs(loadedAdverts["property"]) do
					phoneGUI.rndrect["ad"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true)  --Create Rounded Rectangle with 50 pixels radius 
					phoneGUI.image["ad"..k] = dgsCreateImage(10, adStart - 15, 180, 100, phoneGUI.rndrect["ad"..k], false, phoneGUI.scrollpane["propertyscroll"])  --Apply it to the dgs image
					addEventHandler("onDgsMouseClickDown", root, function()
						if source == phoneGUI.image["ad"..k] or source == phoneGUI.image["ad"..k.."photo"] then
							phoneAppAdvertsView(k, "property")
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
					
					local x, y = dgsGetPosition(phoneGUI.image["ad"..k])
					phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(x, adStart+85, 100, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["propertyscroll"])
					dgsSetFont(phoneGUI.label["adlabel"..k.."date"], phoneSmallFont)
					
					local adPhoto = getAdvertPhoto(v)
					phoneGUI.image["ad"..k.."photo"] = dgsCreateImage(0, 4, 172, 93, adPhoto, false, phoneGUI.image["ad"..k])  --Apply it to the dgs image
					dgsCenterElement(phoneGUI.image["ad"..k.."photo"], false, true)
					
					adStart = adStart + 170
					
					phoneGUI.image["seperator"] = dgsCreateImage(10, adStart-60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["propertyscroll"], tocolor(255,255,255,100))
					dgsCenterElement(phoneGUI.image["seperator"], false, true)
				end
				--PROPERTY TAB END
			elseif source == phoneGUI.tab["other"] then
				--OTHER TAB START
				if isElement(phoneGUI.scrollpane["homescroll"]) then
					destroyElement(phoneGUI.scrollpane["homescroll"])
				end
				if isElement(phoneGUI.scrollpane["vehiclescroll"]) then
					destroyElement(phoneGUI.scrollpane["vehiclescroll"])
				end
				if isElement(phoneGUI.scrollpane["propertyscroll"]) then
					destroyElement(phoneGUI.scrollpane["propertyscroll"])
				end
				if isElement(phoneGUI.scrollpane["otherscroll"]) then
					destroyElement(phoneGUI.scrollpane["otherscroll"])
				end
				
				phoneGUI.scrollpane["otherscroll"] = dgsCreateScrollPane(0, 100, phoneWidth, 300, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["otherscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["otherscroll"], false, true)
				
				phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, otherAdvertsTitleText, false, phoneGUI.scrollpane["otherscroll"])
				dgsSetFont(phoneGUI.label["welcomeadverts"], phoneFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["welcomeadverts"], "center")
				
				--[[phoneGUI.label["currentadvertscount"] = dgsCreateLabel(5, 30, phoneWidth - 10, 15, "There are currently "..#loadedAdverts["other"].." active listings.", false, phoneGUI.scrollpane["otherscroll"])
				dgsSetFont(phoneGUI.label["currentadvertscount"], phoneFont)]]
				
				local adSide = false
				local adStart = 90
				for k, v in pairs(loadedAdverts["other"]) do
					phoneGUI.rndrect["ad"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true)  --Create Rounded Rectangle with 50 pixels radius 
					phoneGUI.image["ad"..k] = dgsCreateImage(10, adStart - 15, 180, 100, phoneGUI.rndrect["ad"..k], false, phoneGUI.scrollpane["otherscroll"])  --Apply it to the dgs image
					addEventHandler("onDgsMouseClickDown", root, function()
						if source == phoneGUI.image["ad"..k] or source == phoneGUI.image["ad"..k.."photo"] then
							phoneAppAdvertsView(k, "other")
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
					
					local x, y = dgsGetPosition(phoneGUI.image["ad"..k])
					phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(x, adStart+85, 100, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["otherscroll"])
					dgsSetFont(phoneGUI.label["adlabel"..k.."date"], phoneSmallFont)
					
					local adPhoto = getAdvertPhoto(v)
					phoneGUI.image["ad"..k.."photo"] = dgsCreateImage(0, 4, 172, 93, adPhoto, false, phoneGUI.image["ad"..k])  --Apply it to the dgs image
					dgsCenterElement(phoneGUI.image["ad"..k.."photo"], false, true)
					
					adStart = adStart + 170
					
					phoneGUI.image["seperator"] = dgsCreateImage(10, adStart-60, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["otherscroll"], tocolor(255,255,255,100))
					dgsCenterElement(phoneGUI.image["seperator"], false, true)
				end
				--OTHER TAB END
			end
		end)
		dgsSetSelectedTab(phoneGUI.tabpanel["adverts"], phoneGUI.tab["vehicles"])
		dgsSetSelectedTab(phoneGUI.tabpanel["adverts"], phoneGUI.tab["home"])
	end
	-- HOME TAB end
	
	--APP END
end

function phoneAppAdvertsView(advertID, advertType)
	if not advertType then
		viewLoadedAdverts = myAdverts or {}
	else
		viewLoadedAdverts = loadedAdverts[advertType] or {}
	end
	
	setupPhoneApp("viewadvert")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(viewAdvertTitleText, 0.8, phoneBigBoldFont), 10, viewAdvertTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 80*scaleRatio, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	--HEADER END
	
	--APP START
	phoneGUI.scrollpane["adscroll"] = dgsCreateScrollPane(0, 100*scaleRatio, phoneWidth, scaleRatio*575, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["adscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["adscroll"], false, true)
	
	phoneGUI.rndrect["ad"..advertID] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100), false, true)  --Create Rounded Rectangle with 50 pixels radius 
	phoneGUI.image["ad"..advertID] = dgsCreateImage(10, 10, 180, 100, phoneGUI.rndrect["ad"..advertID], false, phoneGUI.scrollpane["adscroll"])  --Apply it to the dgs image
	dgsCenterElement(phoneGUI.image["ad"..advertID], false, true)
	
	phoneGUI.image["advertimg"] = dgsCreateImage(0, 4, 172, 93, getAdvertPhoto(viewLoadedAdverts[advertID] or {}), false, phoneGUI.image["ad"..advertID], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["advertimg"], false, true)
	
	phoneGUI.label["adverttitle"] = dgsCreateLabel(5, 15+93+5, phoneWidth - 10, 30, viewLoadedAdverts[advertID].title, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adverttitle"], phoneMidFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adverttitle"], "center")
	dgsCenterElement(phoneGUI.label["adverttitle"], false, true)
	
	phoneGUI.label["price"] = dgsCreateLabel(5, 15+93+30, phoneWidth - 10, 15, ""..currencyText..""..exports["global"]:formatMoney(viewLoadedAdverts[advertID].cost), false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["price"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["price"], "center")
	dgsCenterElement(phoneGUI.label["price"], false, true)
	dgsSetProperty(phoneGUI.label["price"], "wordBreak", true)
	
	phoneGUI.label["advertdesc"] = dgsCreateLabel(5, 15+93+30+15, phoneWidth - 10, 90, viewLoadedAdverts[advertID].description, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["advertdesc"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["advertdesc"], "center")
	dgsCenterElement(phoneGUI.label["advertdesc"], false, true)
	dgsSetProperty(phoneGUI.label["advertdesc"], "wordBreak", true)
	
	phoneGUI.label["adphonetitle"] = dgsCreateLabel(10, 15+93+30+15+95, phoneWidth - 20, 15, phoneAdText, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adphonetitle"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adphonetitle"], "left")
	
	phoneGUI.label["adphonenumber"] = dgsCreateLabel(30, 15+93+30+15+110+3, 100, 15, viewLoadedAdverts[advertID].phonenumber, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adphonenumber"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adphonenumber"], "left")
	
	phoneGUI.label["adpostertitle"] = dgsCreateLabel(0, 15+93+30+15+95, phoneWidth-5, 15, postedByText, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adpostertitle"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adpostertitle"], "right")
	
	phoneGUI.label["adposter"] = dgsCreateLabel(115, 15+93+30+15+110+3, 100, 15, viewLoadedAdverts[advertID].username, false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["adposter"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["adposter"], "right")
	
	phoneGUI.label["posteddate"] = dgsCreateLabel(5, 15+93+30+15+110+3+20, phoneWidth - 10, 30, ""..postedDateText.." \n"..os.date("%x", viewLoadedAdverts[advertID].timedate).." "..os.date("%X", viewLoadedAdverts[advertID].timedate).."", false, phoneGUI.scrollpane["adscroll"])
	dgsSetFont(phoneGUI.label["posteddate"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["posteddate"], "center")
	dgsCenterElement(phoneGUI.label["posteddate"], false, true)
	dgsSetProperty(phoneGUI.label["posteddate"], "wordBreak", true)
	
	phoneGUI.image["callad"..viewLoadedAdverts[advertID].phonenumber] = dgsCreateButton(5, 15+93+30+15+110, iconSize/2.2, iconSize/2.2, "", false, phoneGUI.scrollpane["adscroll"], tocolor(255,255,255,255), 1, 1, ":tm_phone/files/icons/numbers/call.png", ":tm_phone/files/icons/numbers/call.png", ":tm_phone/files/icons/numbers/call.png", tocolor(255, 255, 255, 200), tocolor(255, 255, 255, 255), tocolor(255, 255, 255, 200))
	addEventHandler("onDgsMouseClickDown", phoneGUI.image["callad"..viewLoadedAdverts[advertID].phonenumber], function()
		if source == phoneGUI.image["callad"..viewLoadedAdverts[advertID].phonenumber] then
			phoneAppCalling(viewLoadedAdverts[advertID].phonenumber, "phone")
		end
	end)
	
	local yAmount = 0
	if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) then
		phoneGUI.label["posterooc"] = dgsCreateLabel(5, 10+150+30+15+110+3+20, phoneWidth - 10, 30, oocUsernameText.."\n"..viewLoadedAdverts[advertID].oocusername.."", false, phoneGUI.scrollpane["adscroll"])
		dgsSetFont(phoneGUI.label["posterooc"], phoneFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["posterooc"], "center")
		dgsCenterElement(phoneGUI.label["posterooc"], false, true)
		dgsSetProperty(phoneGUI.label["posterooc"], "wordBreak", true)
		
		yAmount = yAmount + 35
	end
	
	if tostring(viewLoadedAdverts[advertID].phonenumber) == tostring(currentPhoneNumber) then
		phoneGUI.image["editadvert"] = dgsCreateButton(phoneWidth-iconSize/2.5-5*scaleRatio, 25, iconSize/2.5, iconSize/2.5, "", false, phoneGUI.image["phonewallpaper"], tocolor(0,0,0,255), 1, 1, ":tm_phone/files/icons/edit.png", ":tm_phone/files/icons/edit.png", ":tm_phone/files/icons/edit.png")
		addEventHandler("onDgsMouseClickDown", phoneGUI.image["editadvert"], function()
			phoneAppEditAdvert(advertType, advertID)
		end, false)
	end
	
	if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) or (tostring(viewLoadedAdverts[advertID].username) == tostring(currentAdvertUsername)) then
		phoneGUI.button["deleteadvert"] = dgsCreateButton(125*scaleRatio, 10+150+30+15+110+40+yAmount, 225*scaleRatio, 50*scaleRatio, deleteAdvertText, false, phoneGUI.scrollpane["adscroll"])
		dgsCenterElement(phoneGUI.button["deleteadvert"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["deleteadvert"], function()
			triggerServerEvent("deleteAdvert", localPlayer, localPlayer, viewLoadedAdverts[advertID].dbid)
			loadedAdverts = nil
			phoneAppAdverts()
		end, false)
	end
	
	--APP END
	
	--FOOTER START
	phoneGUI.image["seperator"] = dgsCreateImage(0, 675*scaleRatio, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
end

function phoneAppPostAdvert()
	setupPhoneApp("postadvert")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(postAdvertTitleText, 0.8, phoneBigBoldFont), 10, postAdvertTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	--APP START
	phoneGUI.scrollpane["postadscroll"] = dgsCreateScrollPane(0, 80*scaleRatio, phoneWidth, scaleRatio*575, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["postadscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["postadscroll"], false, true)
	
	if myAdverts and #myAdverts == 3 then
		phoneGUI.label["welcomeadverts"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, maxAdvertsText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["welcomeadverts"], phoneFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["welcomeadverts"], "center")
		dgsSetProperty(phoneGUI.label["welcomeadverts"], "wordBreak", true)
	else
		phoneGUI.label["adverttitle"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, advertTitleText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["adverttitle"], phoneFont)
		dgsSetProperty(phoneGUI.label["adverttitle"], "wordBreak", true)
		
		phoneGUI.edit["adverttitleedit"] = dgsCreateEdit(5, 25, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.edit["adverttitleedit"], phoneFont)
		if phoneGUI.edit["adverttitleedit"] then
			dgsEditSetMaxLength(phoneGUI.edit["adverttitleedit"], 24)
		end
		
		phoneGUI.label["advertcost"] = dgsCreateLabel(5, 65, phoneWidth, 15, advertPriceText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["advertcost"], phoneFont)
		dgsSetProperty(phoneGUI.label["advertcost"], "wordBreak", true)
		
		phoneGUI.edit["advertcostedit"] = dgsCreateEdit(5, 80, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.edit["advertcostedit"], phoneFont)
		dgsEditSetMaxLength(phoneGUI.edit["advertcostedit"], 16)
		dgsEditSetTextFilter(phoneGUI.edit["advertcostedit"], "%D")
		
		phoneGUI.label["advertdesc"] = dgsCreateLabel(5, 120, phoneWidth - 10, 15, advertDescText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["advertdesc"], phoneFont)
		dgsSetProperty(phoneGUI.label["advertdesc"], "wordBreak", true)
		
		phoneGUI.memo["advertdescmemo"] = dgsCreateMemo(5, 135, phoneWidth - 10, 175, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsMemoSetMaxLength(phoneGUI.memo["advertdescmemo"], 100)
		dgsMemoSetReadOnly(phoneGUI.memo["advertdescmemo"], false)
		dgsSetFont(phoneGUI.memo["advertdescmemo"], phoneFont)
		dgsMemoSetWordWrapState(phoneGUI.memo["advertdescmemo"], 2)
		dgsMemoSetScrollBarState(phoneGUI.memo["advertdescmemo"], false, false)
		dgsSetProperty(phoneGUI.memo["advertdescmemo"], "wordBreak", true)
		dgsSetProperty(phoneGUI.memo["advertdescmemo"], "clip", true)
		dgsSetProperty(phoneGUI.memo["advertdescmemo"],"caretOffset", 0)
		
		phoneGUI.label["advertphoto"] = dgsCreateLabel(5, 320, phoneWidth, 15, advertPhotoText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["advertphoto"], phoneFont)
		dgsSetProperty(phoneGUI.label["advertphoto"], "wordBreak", true)
		
		phoneGUI.edit["advertphotoedit"] = dgsCreateEdit(5, 335, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.edit["advertphotoedit"], phoneFont)
		
		phoneGUI.label["adverttype"] = dgsCreateLabel(5, 375, phoneWidth - 10, 15, advertTypeText, false, phoneGUI.scrollpane["postadscroll"])
		dgsSetFont(phoneGUI.label["adverttype"], phoneFont)
		dgsSetProperty(phoneGUI.label["adverttype"], "wordBreak", true)
		
		phoneGUI.gridlist["adverttypelist"] = dgsCreateGridList(5, 390, phoneWidth - 10, 90, false, phoneGUI.scrollpane["postadscroll"])
		dgsGridListAddColumn(phoneGUI.gridlist["adverttypelist"], "", 1)
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"],"leading", 0)
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "columnHeight", 0)
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "scrollBarThick", 0)
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "bgColor", tocolor(0, 0, 0, 20))
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowTextColor", tocolor(255, 255, 255, 150))
		--dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(249,139,6, 80), tocolor(249,139,6, 100)})
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowHeight", 30)
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowTextPosOffset", {2, 0})
		dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowTextSize", {0.8, 0.8})
		
		local vehicleRow = dgsGridListAddRow(phoneGUI.gridlist["adverttypelist"])
		dgsGridListSetItemText(phoneGUI.gridlist["adverttypelist"], vehicleRow, 1, vehiclesTabText)
		local propertyRow = dgsGridListAddRow(phoneGUI.gridlist["adverttypelist"])
		dgsGridListSetItemText(phoneGUI.gridlist["adverttypelist"], propertyRow, 1, propertyTabText)
		local otherRow = dgsGridListAddRow(phoneGUI.gridlist["adverttypelist"])
		dgsGridListSetItemText(phoneGUI.gridlist["adverttypelist"], otherRow, 1, otherTabText)
		
		phoneGUI.button["checkadvert"] = dgsCreateButton(125*scaleRatio, 490, 225*scaleRatio, 50*scaleRatio, checkAdvertText, false, phoneGUI.scrollpane["postadscroll"])
		dgsCenterElement(phoneGUI.button["checkadvert"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["checkadvert"], function()
			if source == phoneGUI.button["checkadvert"] then
				local advertTitle = dgsGetText(phoneGUI.edit["adverttitleedit"])
				
				local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["adverttypelist"])
				if selectedType == 1 then
					advertType = "vehicles"
				elseif selectedType == 2 then
					advertType = "property"
				elseif selectedType == 3 then
					advertType = "other"
				else
					advertType = "error"
				end
				
				local advertCost = dgsGetText(phoneGUI.edit["advertcostedit"])
				local advertDesc = dgsGetText(phoneGUI.memo["advertdescmemo"])
				local advertURL = dgsGetText(phoneGUI.edit["advertphotoedit"])
				
				triggerServerEvent("authorizeAdvert", localPlayer, localPlayer, advertTitle, advertType, advertCost, advertDesc, advertURL)
			end
		end)
		
		phoneGUI.button["postadvert"] = dgsCreateButton(125*scaleRatio, 535, 225*scaleRatio, 50*scaleRatio, postAdvertText, false, phoneGUI.scrollpane["postadscroll"])
		dgsCenterElement(phoneGUI.button["postadvert"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["postadvert"], function()
			if source == phoneGUI.button["postadvert"] then
				local advertTitle = dgsGetText(phoneGUI.edit["adverttitleedit"])
				
				local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["adverttypelist"])
				if selectedType == 1 then
					advertType = "vehicles"
				elseif selectedType == 2 then
					advertType = "property"
				elseif selectedType == 3 then
					advertType = "other"
				else
					advertType = "error"
				end
				
				local advertCost = dgsGetText(phoneGUI.edit["advertcostedit"])
				local advertDesc = dgsGetText(phoneGUI.memo["advertdescmemo"])
				local advertURL = dgsGetText(phoneGUI.edit["advertphotoedit"])
				
				triggerServerEvent("postAdvert", localPlayer, localPlayer, advertTitle, advertType, advertCost, advertDesc, advertURL, currentAdvertUsername, currentPhoneNumber)
				
				loadedAdverts = nil
				phoneAppAdverts()
			end
		end)
		dgsSetEnabled(phoneGUI.button["postadvert"], false)
	end
	--APP END
end

function phoneAppEditAdvert(advertType, advertID)
	if not advertType then
		viewLoadedAdverts = myAdverts
	else
		viewLoadedAdverts = loadedAdverts[advertType]
	end
	setupPhoneApp("editadvert")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(editAdvertTitleText, 0.8, phoneBigBoldFont), 10, editAdvertTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 60, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	--APP START
	phoneGUI.scrollpane["editadscroll"] = dgsCreateScrollPane(0, 80*scaleRatio, phoneWidth, scaleRatio*575, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["editadscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["editadscroll"], false, true)
	
	phoneGUI.label["adverttitle"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, advertTitleText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["adverttitle"], phoneFont)
	dgsSetProperty(phoneGUI.label["adverttitle"], "wordBreak", true)
	
	phoneGUI.edit["adverttitleedit"] = dgsCreateEdit(5, 25, phoneWidth - 10, 30, viewLoadedAdverts[advertID].title, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.edit["adverttitleedit"], phoneFont)
	if phoneGUI.edit["adverttitleedit"] then
		dgsEditSetMaxLength(phoneGUI.edit["adverttitleedit"], 24)
	end
	
	phoneGUI.label["advertcost"] = dgsCreateLabel(5, 65, phoneWidth, 15, advertPriceText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["advertcost"], phoneFont)
	dgsSetProperty(phoneGUI.label["advertcost"], "wordBreak", true)
	
	phoneGUI.edit["advertcostedit"] = dgsCreateEdit(5, 80, phoneWidth - 10, 30, viewLoadedAdverts[advertID].cost, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.edit["advertcostedit"], phoneFont)
	dgsEditSetMaxLength(phoneGUI.edit["advertcostedit"], 16)
	dgsEditSetTextFilter(phoneGUI.edit["advertcostedit"], "%D")
	
	phoneGUI.label["advertdesc"] = dgsCreateLabel(5, 120, phoneWidth - 10, 15, advertDescText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["advertdesc"], phoneFont)
	dgsSetProperty(phoneGUI.label["advertdesc"], "wordBreak", true)
	
	phoneGUI.memo["advertdescmemo"] = dgsCreateMemo(5, 135, phoneWidth - 10, 175, viewLoadedAdverts[advertID].description, false, phoneGUI.scrollpane["editadscroll"])
	dgsMemoSetMaxLength(phoneGUI.memo["advertdescmemo"], 256)
	dgsMemoSetReadOnly(phoneGUI.memo["advertdescmemo"], false)
	dgsSetFont(phoneGUI.memo["advertdescmemo"], phoneFont)
	dgsMemoSetWordWrapState(phoneGUI.memo["advertdescmemo"], 2)
	dgsMemoSetScrollBarState(phoneGUI.memo["advertdescmemo"], false, false)
	dgsSetProperty(phoneGUI.memo["advertdescmemo"], "wordBreak", true)
	dgsSetProperty(phoneGUI.memo["advertdescmemo"], "clip", true)
	
	phoneGUI.label["advertphoto"] = dgsCreateLabel(5, 320, phoneWidth, 15, advertPhotoText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["advertphoto"], phoneFont)
	dgsSetProperty(phoneGUI.label["advertphoto"], "wordBreak", true)
	
	phoneGUI.edit["advertphotoedit"] = dgsCreateEdit(5, 335, phoneWidth - 10, 30, viewLoadedAdverts[advertID].photo, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.edit["advertphotoedit"], phoneFont)
	
	phoneGUI.label["adverttype"] = dgsCreateLabel(5, 375, phoneWidth - 10, 15, advertTypeText, false, phoneGUI.scrollpane["editadscroll"])
	dgsSetFont(phoneGUI.label["adverttype"], phoneFont)
	dgsSetProperty(phoneGUI.label["adverttype"], "wordBreak", true)
	
	phoneGUI.gridlist["adverttypelist"] = dgsCreateGridList(5, 390, phoneWidth - 10, 90, false, phoneGUI.scrollpane["editadscroll"])
	dgsGridListAddColumn(phoneGUI.gridlist["adverttypelist"], "", 1)
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"],"leading", 0)
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "bgColor", tocolor(0, 0, 0, 20))
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowTextColor", tocolor(255, 255, 255, 150))
	--dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(249,139,6, 80), tocolor(249,139,6, 100)})
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowHeight", 30)
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["adverttypelist"], "rowTextSize", {0.8, 0.8})
	
	local vehicleRow = dgsGridListAddRow(phoneGUI.gridlist["adverttypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["adverttypelist"], vehicleRow, 1, vehiclesTabText)
	local propertyRow = dgsGridListAddRow(phoneGUI.gridlist["adverttypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["adverttypelist"], propertyRow, 1, propertyTabText)
	local otherRow = dgsGridListAddRow(phoneGUI.gridlist["adverttypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["adverttypelist"], otherRow, 1, otherTabText)
	
	if viewLoadedAdverts[advertID].adtype == "vehicles" then
		dgsGridListSetSelectedItem(phoneGUI.gridlist["adverttypelist"], 1)
	elseif viewLoadedAdverts[advertID].adtype == "property" then
		dgsGridListSetSelectedItem(phoneGUI.gridlist["adverttypelist"], 2)
	else
		dgsGridListSetSelectedItem(phoneGUI.gridlist["adverttypelist"], 3)
	end
	
	phoneGUI.button["checkadvert"] = dgsCreateButton(125*scaleRatio, 490, 225*scaleRatio, 50*scaleRatio, checkAdvertText, false, phoneGUI.scrollpane["editadscroll"])
	dgsCenterElement(phoneGUI.button["checkadvert"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["checkadvert"], function()
		if source == phoneGUI.button["checkadvert"] then
			local advertTitle = dgsGetText(phoneGUI.edit["adverttitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["adverttypelist"])
			if selectedType == -1 then
				advertType = "other"
			elseif selectedType == 1 then
				advertType = "vehicles"
			elseif selectedType == 2 then
				advertType = "property"
			elseif selectedType == 3 then
				advertType = "other"
			end
			
			local advertCost = dgsGetText(phoneGUI.edit["advertcostedit"])
			local advertDesc = dgsGetText(phoneGUI.memo["advertdescmemo"])
			local advertURL = dgsGetText(phoneGUI.edit["advertphotoedit"])
			
			triggerServerEvent("authorizeAdvert", localPlayer, localPlayer, advertTitle, advertType, advertCost, advertDesc, advertURL)
		end
	end)
	
	phoneGUI.button["postadvert"] = dgsCreateButton(125*scaleRatio, 535, 225*scaleRatio, 50*scaleRatio, postAdvertText, false, phoneGUI.scrollpane["editadscroll"])
	dgsCenterElement(phoneGUI.button["postadvert"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["postadvert"], function()
		if source == phoneGUI.button["postadvert"] then
			local advertTitle = dgsGetText(phoneGUI.edit["adverttitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["adverttypelist"])
			if selectedType == 1 then
				advertType = "vehicles"
			elseif selectedType == 2 then
				advertType = "property"
			elseif selectedType == 3 then
				advertType = "other"
			else
				advertType = "error"
			end
			
			local advertCost = dgsGetText(phoneGUI.edit["advertcostedit"])
			local advertDesc = dgsGetText(phoneGUI.memo["advertdescmemo"])
			local advertURL = dgsGetText(phoneGUI.edit["advertphotoedit"])
			
			triggerServerEvent("updateAdvert", localPlayer, localPlayer, viewLoadedAdverts[advertID].dbid, advertTitle, advertType, advertCost, advertDesc, advertURL, currentAdvertUsername, currentPhoneNumber)
			
			loadedAdverts = nil
			phoneAppAdverts()
		end
	end)
	dgsSetEnabled(phoneGUI.button["postadvert"], false)
	--APP END

	phoneGUI.image["seperator"] = dgsCreateImage(0, 400, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
end

function sendBackAdAuth(titleGood, typeGood, costGood, descGood, URLGood)
	if titleGood and typeGood and costGood and descGood and URLGood then
		if isElement(phoneGUI.button["postadvert"]) then
			dgsSetEnabled(phoneGUI.button["postadvert"], true)
		end
	else
		if not URLGood then
			setTimer ( function()
				if isElement(phoneGUI.label["advertphoto"]) then
					dgsSetText(phoneGUI.label["advertphoto"], advertPhotoText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["advertphoto"], advertPhotoText.." "..errorNotifText)
		end
		
		if not titleGood then
			setTimer ( function()
				if isElement(phoneGUI.label["adverttitle"]) then
					dgsSetText(phoneGUI.label["adverttitle"], advertTitleText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["adverttitle"], advertTitleText.." "..errorNotifText)
		end
		
		if not costGood then
			setTimer ( function()
				if isElement(phoneGUI.label["advertcost"]) then
					dgsSetText(phoneGUI.label["advertcost"], advertPriceText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["advertcost"], advertPriceText.." "..errorNotifText)
		end
		
		if not typeGood then
			setTimer ( function()
				if isElement(phoneGUI.label["adverttype"]) then
					dgsSetText(phoneGUI.label["adverttype"], advertTypeText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["adverttype"], advertTypeText.." "..errorNotifText)
		end
		
		if not descGood then
			setTimer ( function()
				if isElement(phoneGUI.label["advertdesc"]) then
					dgsSetText(phoneGUI.label["advertdesc"], advertDescText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["advertdesc"], advertDescText.." "..errorNotifText)
		end
	end
end
addEvent("sendBackAdAuth", true)
addEventHandler("sendBackAdAuth", root, sendBackAdAuth)

function sendBackAds(adverts)
	if adverts then
		loadedAdverts = adverts
		phoneAppAdverts()
	end
end
addEvent("sendBackAds", true)
addEventHandler("sendBackAds", root, sendBackAds)

function getAdvertPhoto(advert)
	if advert and advert.photo and isURLValid(advert.photo) then
		if loadedAdvertsPhotos[advert.dbid] then
			return loadedAdvertsPhotos[advert.dbid]
		else
			local texture = dgsCreateRemoteImage(advert.photo)
			if texture then
				loadedAdvertsPhotos[advert.dbid] = texture
				
				return texture
			else
				return ":tm_phone/apps/adverts/noimage.png"
			end
		end
	else
		return ":tm_phone/apps/adverts/noimage.png"
	end
end