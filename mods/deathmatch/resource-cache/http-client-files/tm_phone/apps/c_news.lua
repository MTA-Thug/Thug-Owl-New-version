loadedNews = nil

function phoneAppNews()
	setupPhoneApp("news")
	
	local logoWidth, logoHeight = ((400/2)*scaleRatio), ((233/2)*scaleRatio)
	
	phoneGUI.image["newsicon"] = dgsCreateImage(0, 40*scaleRatio, logoWidth, logoHeight, "files/icons/newslogo.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["newsicon"], false, true)
	
	--APP START
	if not loadedNews then
		phoneGUI.label["fetchingnews"] = dgsCreateLabel(10, logoHeight+100*scaleRatio, dxGetTextWidth("Cargando noticias...", 1, phoneMidFont), 10, "Cargando noticias...", false, phoneGUI.image["phonewallpaper"])
		dgsSetProperty(phoneGUI.label["fetchingnews"], "textColor", tocolor(0, 0, 0, 150))
		dgsSetFont(phoneGUI.label["fetchingnews"], phoneMidFont)
		dgsCenterElement(phoneGUI.label["fetchingnews"], false, true)
		
		triggerServerEvent("getNews", localPlayer, localPlayer)
	else
		local y = 60*scaleRatio+logoHeight
		
		phoneGUI.tabpanel["news"] = dgsCreateTabPanel(0, y, phoneWidth, 40*scaleRatio, false, phoneGUI.image["phonewallpaper"])
		
		y = y + 40*scaleRatio
		
		phoneGUI.tab["homenews"] = dgsCreateTab(""..homeTabText.."", phoneGUI.tabpanel["news"])
		dgsSetProperty(phoneGUI.tab["homenews"], "width", (phoneWidth)/4.75)
		dgsSetProperty(phoneGUI.tab["homenews"],"tabColor", {tocolor(40, 40, 40),tocolor(33, 39, 93, 200),tocolor(33, 39, 93)})
		phoneGUI.tab["crimes"] = dgsCreateTab(""..crimesTabText.."", phoneGUI.tabpanel["news"])
		dgsSetProperty(phoneGUI.tab["crimes"], "width", (phoneWidth)/4.75)
		dgsSetProperty(phoneGUI.tab["crimes"],"tabColor", {tocolor(40, 40, 40),tocolor(33, 39, 93, 200),tocolor(33, 39, 93)})
		phoneGUI.tab["events"] = dgsCreateTab(""..eventsTabText.."", phoneGUI.tabpanel["news"])
		dgsSetProperty(phoneGUI.tab["events"], "width", (phoneWidth)/4.75)
		dgsSetProperty(phoneGUI.tab["events"],"tabColor", {tocolor(40, 40, 40),tocolor(33, 39, 93, 200),tocolor(33, 39, 93)})
		phoneGUI.tab["othernews"] = dgsCreateTab(""..otherTabText.."", phoneGUI.tabpanel["news"])
		dgsSetProperty(phoneGUI.tab["othernews"], "width", (phoneWidth)/4.75)
		dgsSetProperty(phoneGUI.tab["othernews"],"tabColor", {tocolor(40, 40, 40),tocolor(33, 39, 93, 200),tocolor(33, 39, 93)})
				
		addEventHandler("onDgsTabSelect", root, function()
			if source == phoneGUI.tab["homenews"] then
				if isElement(phoneGUI.scrollpane["homenewscroll"]) then
					destroyElement(phoneGUI.scrollpane["homenewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["crimesnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["crimesnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["eventsnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["eventsnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["othernewscroll"]) then
					destroyElement(phoneGUI.scrollpane["othernewscroll"])
				end
				
				phoneGUI.scrollpane["homenewscroll"] = dgsCreateScrollPane(0, y, (phoneWidth), 480*scaleRatio, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["homenewscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["homenewscroll"], false, true)
				
				--HOME TAB START
				if not currentNewsUsername or string.len(currentNewsUsername) < 1 then
					dgsSetEnabled(phoneGUI.tab["crimes"], false)
					dgsSetEnabled(phoneGUI.tab["events"], false)
					dgsSetEnabled(phoneGUI.tab["othernews"], false)
					
					phoneGUI.label["welcomenews"] = dgsCreateLabel(5, 15, phoneWidth - 10, 50, newsFirstTimeText, false, phoneGUI.scrollpane["homenewscroll"])
					dgsSetFont(phoneGUI.label["welcomenews"], phoneFont)
					dgsSetProperty(phoneGUI.label["welcomenews"], "wordBreak", true)
					dgsSetProperty(phoneGUI.label["welcomenews"], "textColor", tocolor(0, 0, 0, 150))
					
					phoneGUI.edit["usernamenewsedit"] = dgsCreateEdit(5, 85, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["homenewscroll"])
					dgsSetProperty(phoneGUI.edit["usernamenewsedit"], "bgColor", tocolor(0, 0, 0, 20))
					dgsSetProperty(phoneGUI.edit["usernamenewsedit"], "textColor", tocolor(0, 0, 0, 150))
					dgsSetFont(phoneGUI.edit["usernamenewsedit"], phoneFont)
					dgsEditSetMaxLength(phoneGUI.edit["usernamenewsedit"], 16)
					
					phoneGUI.label["welcomenews"] = dgsCreateLabel(5, 120, phoneWidth - 10, 50, changeLaterText, false, phoneGUI.scrollpane["homenewscroll"])
					dgsSetProperty(phoneGUI.label["welcomenews"], "textColor", tocolor(0, 0, 0, 150))
					dgsSetFont(phoneGUI.label["welcomenews"], phoneFont)
					dgsSetProperty(phoneGUI.label["welcomenews"], "wordBreak", true)
					
					phoneGUI.button["savenewsusername"] = dgsCreateButton(125*scaleRatio, 160, 225*scaleRatio, 50*scaleRatio, saveUsernameText, false, phoneGUI.scrollpane["homenewscroll"])
					dgsSetProperty(phoneGUI.button["savenewsusername"], "textColor", tocolor(255, 255, 255))
					dgsCenterElement(phoneGUI.button["savenewsusername"], false, true)
					dgsSetProperty(phoneGUI.button["savenewsusername"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
					addEventHandler("onDgsMouseClickDown", phoneGUI.button["savenewsusername"], function()
						if source == phoneGUI.button["savenewsusername"] then
							local newUsername = dgsGetText(phoneGUI.edit["usernamenewsedit"])
							triggerServerEvent("phoneSaveNewsUsername", localPlayer, localPlayer, currentPhoneNumber, newUsername)
							
							currentNewsUsername = newUsername
							phoneAppNews()
						end
					end)
				else
					phoneGUI.label["welcomenews"] = dgsCreateLabel(5, 10, (phoneWidth) - 10, 15, ""..welcomeBackText.." "..currentNewsUsername..".", false, phoneGUI.scrollpane["homenewscroll"])
					dgsSetProperty(phoneGUI.label["welcomenews"], "textColor", tocolor(0, 0, 0, 150))
					dgsSetFont(phoneGUI.label["welcomenews"], phoneFont)
					dgsLabelSetHorizontalAlign(phoneGUI.label["welcomenews"], "center")
					
					local adStart = 110*scaleRatio
					if phoneHasNewsAcess > 0 then
						phoneGUI.button["postnews"] = dgsCreateButton(125*scaleRatio, 38, 225*scaleRatio, 30, "Post News", false, phoneGUI.scrollpane["homenewscroll"])
						dgsCenterElement(phoneGUI.button["postnews"], false, true)
						dgsSetProperty(phoneGUI.button["postnews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
						addEventHandler("onDgsMouseClickDown", phoneGUI.button["postnews"], function()
							phoneAppPostNews()
						end, false)
						
						adStart = 180*scaleRatio
						
						phoneGUI.label["latestnews"] = dgsCreateLabel(5, 75, (phoneWidth) - 10, 15, ""..latestNewsText.."", false, phoneGUI.scrollpane["homenewscroll"])
						dgsSetProperty(phoneGUI.label["latestnews"], "textColor", tocolor(0, 0, 0, 150))
						dgsSetFont(phoneGUI.label["latestnews"], phoneFont)
						dgsLabelSetHorizontalAlign(phoneGUI.label["latestnews"], "left")
					else
						phoneGUI.label["latestnews"] = dgsCreateLabel(5, 35, (phoneWidth) - 10, 15, ""..latestNewsText.."", false, phoneGUI.scrollpane["homenewscroll"])
						dgsSetProperty(phoneGUI.label["latestnews"], "textColor", tocolor(0, 0, 0, 150))
						dgsSetFont(phoneGUI.label["latestnews"], phoneFont)
						dgsLabelSetHorizontalAlign(phoneGUI.label["latestnews"], "left")
					end
					
					if loadedNews["all"] then
						for k, v in pairs(loadedNews["all"]) do							
							phoneGUI.rndrect["news"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100))  --Create Rounded Rectangle with 50 pixels radius 
							phoneGUI.image["news"..k] = dgsCreateImage(10, adStart - 15, 200, 100, phoneGUI.rndrect["news"..k], false, phoneGUI.scrollpane["homenewscroll"])  --Apply it to the dgs image
							addEventHandler("onDgsMouseClickDown", root, function()
								if source == phoneGUI.image["news"..k] or source == phoneGUI.label["adlabel"..k] or source == phoneGUI.label["adlabel"..k.."date"] or source == phoneGUI.image["news"..k.."photo"] or source == phoneGUI.label["adlabel"..k.."click"] then
									phoneAppNewsView(k)
								end
							end)
							dgsCenterElement(phoneGUI.image["news"..k], false, true)
							
							phoneGUI.label["adlabel"..k] = dgsCreateLabel(0, 2, 170, 15, v.title, false, phoneGUI.image["news"..k])
							dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k], "center")
							dgsSetProperty(phoneGUI.label["adlabel"..k], "textSize", {0.85, 0.85})
							dgsSetProperty(phoneGUI.label["adlabel"..k], "wordBreak", true)
							dgsCenterElement(phoneGUI.label["adlabel"..k], false, true)
							
							phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(0, adStart + 87, 200, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["homenewscroll"])
							dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."date"], "left")
							dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textSize", {0.65, 0.65})
							dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "wordBreak", true)
							dgsCenterElement(phoneGUI.label["adlabel"..k.."date"], false, true)
							dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textColor", tocolor(0, 0, 0, 150))
							
							local newsPhoto = getNewsPhoto(v)
							phoneGUI.image["news"..k.."photo"] = dgsCreateImage(0, 20, 172*0.6, 93*0.6, newsPhoto, false, phoneGUI.image["news"..k])  --Apply it to the dgs image
							dgsCenterElement(phoneGUI.image["news"..k.."photo"], false, true)
							
							phoneGUI.label["adlabel"..k.."click"] = dgsCreateLabel(0, 80, 195, 15, "Click to Read More...", false, phoneGUI.image["news"..k])
							dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."click"], "right")
							dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "textSize", {0.65, 0.65})
							dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "wordBreak", true)
							dgsCenterElement(phoneGUI.label["adlabel"..k.."click"], false, true)
							
							adStart = adStart + 130
						end
					end
				end
			elseif source == phoneGUI.tab["crimes"] then
				if isElement(phoneGUI.scrollpane["homenewscroll"]) then
					destroyElement(phoneGUI.scrollpane["homenewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["crimesnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["crimesnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["eventsnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["eventsnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["othernewscroll"]) then
					destroyElement(phoneGUI.scrollpane["othernewscroll"])
				end
				
				local y = 100*scaleRatio+logoHeight
				
				phoneGUI.scrollpane["crimesnewscroll"] = dgsCreateScrollPane(0, y, (phoneWidth), 480*scaleRatio, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["crimesnewscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["crimesnewscroll"], false, true)
				
				phoneGUI.label["welcomenews"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, "Crime News:", false, phoneGUI.scrollpane["crimesnewscroll"])
				dgsSetFont(phoneGUI.label["welcomenews"], phoneFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["welcomenews"], "center")
				dgsSetProperty(phoneGUI.label["welcomenews"], "textColor", tocolor(0, 0, 0, 150))
				
				local adStart = 110*scaleRatio
				if loadedNews["crimes"] then
					for k, v in pairs(loadedNews["all"]) do							
						phoneGUI.rndrect["news"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100))  --Create Rounded Rectangle with 50 pixels radius 
						phoneGUI.image["news"..k] = dgsCreateImage(10, adStart - 15, 200, 100, phoneGUI.rndrect["news"..k], false, phoneGUI.scrollpane["crimesnewscroll"])  --Apply it to the dgs image
						addEventHandler("onDgsMouseClickDown", root, function()
							if source == phoneGUI.image["news"..k] or source == phoneGUI.label["adlabel"..k] or source == phoneGUI.label["adlabel"..k.."date"] or source == phoneGUI.image["news"..k.."photo"] or source == phoneGUI.label["adlabel"..k.."click"] then
								phoneAppNewsView(k)
							end
						end)
						dgsCenterElement(phoneGUI.image["news"..k], false, true)
						
						phoneGUI.label["adlabel"..k] = dgsCreateLabel(0, 2, 170, 15, v.title, false, phoneGUI.image["news"..k])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k], "center")
						dgsSetProperty(phoneGUI.label["adlabel"..k], "textSize", {0.85, 0.85})
						dgsSetProperty(phoneGUI.label["adlabel"..k], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k], false, true)
						
						phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(0, adStart + 87, 200, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["crimesnewscroll"])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."date"], "left")
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textSize", {0.65, 0.65})
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k.."date"], false, true)
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textColor", tocolor(0, 0, 0, 150))
						
						local newsPhoto = getNewsPhoto(v)
						phoneGUI.image["news"..k.."photo"] = dgsCreateImage(0, 20, 172*0.6, 93*0.6, newsPhoto, false, phoneGUI.image["news"..k])  --Apply it to the dgs image
						dgsCenterElement(phoneGUI.image["news"..k.."photo"], false, true)
						
						phoneGUI.label["adlabel"..k.."click"] = dgsCreateLabel(0, 80, 195, 15, "Click to Read More...", false, phoneGUI.image["news"..k])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."click"], "right")
						dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "textSize", {0.65, 0.65})
						dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k.."click"], false, true)
						
						adStart = adStart + 130
					end
				end
			elseif source == phoneGUI.tab["events"] then
				if isElement(phoneGUI.scrollpane["homenewscroll"]) then
					destroyElement(phoneGUI.scrollpane["homenewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["crimesnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["crimesnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["eventsnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["eventsnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["othernewscroll"]) then
					destroyElement(phoneGUI.scrollpane["othernewscroll"])
				end
				
				local y = 100*scaleRatio+logoHeight
				
				phoneGUI.scrollpane["eventsnewscroll"] = dgsCreateScrollPane(0, y, (phoneWidth), 480*scaleRatio, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["eventsnewscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["eventsnewscroll"], false, true)
				
				phoneGUI.label["welcomenews"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, "Event News:", false, phoneGUI.scrollpane["eventsnewscroll"])
				dgsSetFont(phoneGUI.label["welcomenews"], phoneFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["welcomenews"], "center")
				dgsSetProperty(phoneGUI.label["welcomenews"], "textColor", tocolor(0, 0, 0, 150))
				
				local adStart = 110*scaleRatio
				if loadedNews["events"] then
					for k, v in pairs(loadedNews["events"]) do							
						phoneGUI.rndrect["news"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100))  --Create Rounded Rectangle with 50 pixels radius 
						phoneGUI.image["news"..k] = dgsCreateImage(10, adStart - 15, 200, 100, phoneGUI.rndrect["news"..k], false, phoneGUI.scrollpane["eventsnewscroll"])  --Apply it to the dgs image
						addEventHandler("onDgsMouseClickDown", root, function()
							if source == phoneGUI.image["news"..k] or source == phoneGUI.label["adlabel"..k] or source == phoneGUI.label["adlabel"..k.."date"] or source == phoneGUI.image["news"..k.."photo"] or source == phoneGUI.label["adlabel"..k.."click"] then
								phoneAppNewsView(k)
							end
						end)
						dgsCenterElement(phoneGUI.image["news"..k], false, true)
						
						phoneGUI.label["adlabel"..k] = dgsCreateLabel(0, 2, 170, 15, v.title, false, phoneGUI.image["news"..k])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k], "center")
						dgsSetProperty(phoneGUI.label["adlabel"..k], "textSize", {0.85, 0.85})
						dgsSetProperty(phoneGUI.label["adlabel"..k], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k], false, true)
						
						phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(0, adStart + 87, 200, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["eventsnewscroll"])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."date"], "left")
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textSize", {0.65, 0.65})
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k.."date"], false, true)
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textColor", tocolor(0, 0, 0, 150))
						
						local newsPhoto = getNewsPhoto(v)
						phoneGUI.image["news"..k.."photo"] = dgsCreateImage(0, 20, 172*0.6, 93*0.6, newsPhoto, false, phoneGUI.image["news"..k])  --Apply it to the dgs image
						dgsCenterElement(phoneGUI.image["news"..k.."photo"], false, true)
						
						phoneGUI.label["adlabel"..k.."click"] = dgsCreateLabel(0, 80, 195, 15, "Click to Read More...", false, phoneGUI.image["news"..k])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."click"], "right")
						dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "textSize", {0.65, 0.65})
						dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k.."click"], false, true)
						
						adStart = adStart + 130
					end
				end
			elseif source == phoneGUI.tab["othernews"] then
				if isElement(phoneGUI.scrollpane["homenewscroll"]) then
					destroyElement(phoneGUI.scrollpane["homenewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["crimesnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["crimesnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["eventsnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["eventsnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["othernewscroll"]) then
					destroyElement(phoneGUI.scrollpane["othernewscroll"])
				end
				
				local y = 100*scaleRatio+logoHeight
				
				phoneGUI.scrollpane["othernewscroll"] = dgsCreateScrollPane(0, y, (phoneWidth), 480*scaleRatio, false, phoneGUI.image["phonewallpaper"])
				dgsSetProperty(phoneGUI.scrollpane["othernewscroll"], "scrollBarThick", 0)
				dgsCenterElement(phoneGUI.scrollpane["othernewscroll"], false, true)
				
				phoneGUI.label["welcomenews"] = dgsCreateLabel(5, 15, phoneWidth - 10, 15, "Other News:", false, phoneGUI.scrollpane["othernewscroll"])
				dgsSetFont(phoneGUI.label["welcomenews"], phoneFont)
				dgsLabelSetHorizontalAlign(phoneGUI.label["welcomenews"], "center")
				dgsSetProperty(phoneGUI.label["welcomenews"], "textColor", tocolor(0, 0, 0, 150))
				
				local adStart = 110*scaleRatio
				if loadedNews["events"] then
					for k, v in pairs(loadedNews["events"]) do							
						phoneGUI.rndrect["news"..k] = dgsCreateRoundRect(5, false, tocolor(0,0,0,100))  --Create Rounded Rectangle with 50 pixels radius 
						phoneGUI.image["news"..k] = dgsCreateImage(10, adStart - 15, 200, 100, phoneGUI.rndrect["news"..k], false, phoneGUI.scrollpane["othernewscroll"])  --Apply it to the dgs image
						addEventHandler("onDgsMouseClickDown", root, function()
							if source == phoneGUI.image["news"..k] or source == phoneGUI.label["adlabel"..k] or source == phoneGUI.label["adlabel"..k.."date"] or source == phoneGUI.image["news"..k.."photo"] or source == phoneGUI.label["adlabel"..k.."click"] then
								phoneAppNewsView(k)
							end
						end)
						dgsCenterElement(phoneGUI.image["news"..k], false, true)
						
						phoneGUI.label["adlabel"..k] = dgsCreateLabel(0, 2, 170, 15, v.title, false, phoneGUI.image["news"..k])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k], "center")
						dgsSetProperty(phoneGUI.label["adlabel"..k], "textSize", {0.85, 0.85})
						dgsSetProperty(phoneGUI.label["adlabel"..k], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k], false, true)
						
						phoneGUI.label["adlabel"..k.."date"] = dgsCreateLabel(0, adStart + 87, 200, 15, ""..os.date("%x", v.timedate).." "..os.date("%X", v.timedate).."", false, phoneGUI.scrollpane["othernewscroll"])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."date"], "left")
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textSize", {0.65, 0.65})
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k.."date"], false, true)
						dgsSetProperty(phoneGUI.label["adlabel"..k.."date"], "textColor", tocolor(0, 0, 0, 150))
						
						local newsPhoto = getNewsPhoto(v)
						phoneGUI.image["news"..k.."photo"] = dgsCreateImage(0, 20, 172*0.6, 93*0.6, newsPhoto, false, phoneGUI.image["news"..k])  --Apply it to the dgs image
						dgsCenterElement(phoneGUI.image["news"..k.."photo"], false, true)
						
						phoneGUI.label["adlabel"..k.."click"] = dgsCreateLabel(0, 80, 195, 15, "Click to Read More...", false, phoneGUI.image["news"..k])
						dgsLabelSetHorizontalAlign(phoneGUI.label["adlabel"..k.."click"], "right")
						dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "textSize", {0.65, 0.65})
						dgsSetProperty(phoneGUI.label["adlabel"..k.."click"], "wordBreak", true)
						dgsCenterElement(phoneGUI.label["adlabel"..k.."click"], false, true)
						
						adStart = adStart + 130
					end
				end
			else
				if isElement(phoneGUI.scrollpane["homenewscroll"]) then
					destroyElement(phoneGUI.scrollpane["homenewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["crimesnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["crimesnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["eventsnewscroll"]) then
					destroyElement(phoneGUI.scrollpane["eventsnewscroll"])
				end
				
				if isElement(phoneGUI.scrollpane["othernewscroll"]) then
					destroyElement(phoneGUI.scrollpane["othernewscroll"])
				end
			end
		end)
		
		dgsSetSelectedTab(phoneGUI.tabpanel["news"], phoneGUI.tab["crimes"])
		dgsSetSelectedTab(phoneGUI.tabpanel["news"], phoneGUI.tab["homenews"])
	end	
end

function phoneAppNewsView(newsID, newsType)
	if not newsType then
		viewLoadedNews = loadedNews["all"]
	else
		viewLoadedNews = loadedNews[newsType]
	end
	
	setupPhoneApp("viewnews")
	
	phoneGUI.label["noteslabel"] = dgsCreateLabel(10, 40*scaleRatio, dxGetTextWidth(newsArticleText, 1, phoneMidFont), 10, newsArticleText, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.label["noteslabel"], "textColor", tocolor(0, 0, 0, 175))
	dgsSetFont(phoneGUI.label["noteslabel"], phoneMidFont)
	dgsCenterElement(phoneGUI.label["noteslabel"], false, true)
	
	phoneGUI.image["seperator"] = dgsCreateImage(5, 70*scaleRatio, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	--HEADER END
	
	--APP START
	phoneGUI.scrollpane["adscroll"] = dgsCreateScrollPane(0, 75*scaleRatio, (phoneWidth), 600*scaleRatio, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["adscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["adscroll"], false, true)
	
	local startY = 10
	phoneGUI.image["newsimg"] = dgsCreateImage(0, startY, 172, 93, getNewsPhoto(viewLoadedNews[newsID]), false, phoneGUI.scrollpane["adscroll"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["newsimg"], false, true)
	startY = startY + 110
	
	phoneGUI.label["newstitle"] = dgsCreateLabel(5, startY, (phoneWidth) - 10, 30, viewLoadedNews[newsID].title, false, phoneGUI.scrollpane["adscroll"])
	dgsSetProperty(phoneGUI.label["newstitle"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["newstitle"], phoneMidFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["newstitle"], "center")
	dgsCenterElement(phoneGUI.label["newstitle"], false, true)
	dgsSetProperty(phoneGUI.label["newstitle"], "wordBreak", true)
	startY = startY + 40
	
	phoneGUI.label["posteddate"] = dgsCreateLabel(5, startY, (phoneWidth) - 10, 30, ""..postedDateText.." \n"..os.date("%x", viewLoadedNews[newsID].timedate).." "..os.date("%X", viewLoadedNews[newsID].timedate).."", false, phoneGUI.scrollpane["adscroll"])
	dgsSetProperty(phoneGUI.label["posteddate"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["posteddate"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["posteddate"], "center")
	dgsCenterElement(phoneGUI.label["posteddate"], false, true)
	dgsSetProperty(phoneGUI.label["posteddate"], "wordBreak", true)
	startY = startY + 40
	
	phoneGUI.label["postedby"] = dgsCreateLabel(5, startY, (phoneWidth) - 10, 30, ""..postedByText.." \n"..viewLoadedNews[newsID].username.."", false, phoneGUI.scrollpane["adscroll"])
	dgsSetProperty(phoneGUI.label["postedby"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["postedby"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["postedby"], "center")
	dgsCenterElement(phoneGUI.label["postedby"], false, true)
	dgsSetProperty(phoneGUI.label["postedby"], "wordBreak", true)
	startY = startY + 40
	
	phoneGUI.image["seperator"] = dgsCreateImage(5, startY, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.scrollpane["adscroll"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	startY = startY + 20
	
	phoneGUI.label["newsdesc"] = dgsCreateLabel(5, startY, (phoneWidth) - 10, 190, viewLoadedNews[newsID].description, false, phoneGUI.scrollpane["adscroll"])
	dgsSetProperty(phoneGUI.label["newsdesc"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["newsdesc"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["newsdesc"], "left")
	dgsCenterElement(phoneGUI.label["newsdesc"], false, true)
	dgsSetProperty(phoneGUI.label["newsdesc"], "wordBreak", true)
	startY = startY + 200
	
	local yAmount = 0
	--[[if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) then
		phoneGUI.label["posteddate"] = dgsCreateLabel(5, 10+100+30+15+110+3+20+35, (phoneWidth) - 10, 30, oocUsernameText.."\n"..viewLoadedNews[newsID].oocusername.."", false, phoneGUI.scrollpane["adscroll"])
		dgsSetProperty(phoneGUI.label["posteddate"], "textColor", tocolor(0, 0, 0))
		dgsSetFont(phoneGUI.label["posteddate"], phoneFont)
		dgsLabelSetHorizontalAlign(phoneGUI.label["posteddate"], "center")
		dgsCenterElement(phoneGUI.label["posteddate"], false, true)
		dgsSetProperty(phoneGUI.label["posteddate"], "wordBreak", true)
		
		yAmount = yAmount + 35
	end]]
	
	if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) or (tostring(viewLoadedNews[newsID].username) == tostring(currentNewsUsername)) then
		phoneGUI.button["editnews"] = dgsCreateButton(10, startY+yAmount, 225*scaleRatio, 50*scaleRatio, editNewsText, false, phoneGUI.scrollpane["adscroll"])
		dgsSetProperty(phoneGUI.button["editnews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
		dgsCenterElement(phoneGUI.button["editnews"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["editnews"], function()
			if source == phoneGUI.button["editnews"] then
				phoneAppEditNews(newsType, newsID)
			end
		end)
		
		yAmount = yAmount + 35
	end
	
	if exports[integrationOrGlobal]:isPlayerAdmin(localPlayer) or (tostring(viewLoadedNews[newsID].username) == tostring(currentNewsUsername)) then
		phoneGUI.button["deletenews"] = dgsCreateButton(10, startY+yAmount, 225*scaleRatio, 50*scaleRatio, deleteNewsText, false, phoneGUI.scrollpane["adscroll"])
		dgsSetProperty(phoneGUI.button["deletenews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
		dgsCenterElement(phoneGUI.button["deletenews"], false, true)
		addEventHandler("onDgsMouseClickDown", phoneGUI.button["deletenews"], function()
			if source == phoneGUI.button["deletenews"] then
				triggerServerEvent("deleteNews", localPlayer, localPlayer, viewLoadedNews[newsID].dbid)
				loadedNews = nil
				phoneAppNews()
			end
		end)
		
		yAmount = yAmount + 35
	end
	--APP END
	
	--FOOTER START
	phoneGUI.image["seperator"] = dgsCreateImage(0, 677*scaleRatio, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
end

function phoneAppPostNews()
	setupPhoneApp("postnews")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(postNewsTitleText, 0.8, phoneBigBoldFont), 10, postNewsTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	--APP START
	phoneGUI.scrollpane["postnewscroll"] = dgsCreateScrollPane(0, 62, phoneWidth, 340, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["postnewscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["postnewscroll"], false, true)
	
	phoneGUI.label["newstitle"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, newsTitleText, false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetFont(phoneGUI.label["newstitle"], phoneFont)
	dgsSetProperty(phoneGUI.label["newstitle"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newstitle"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.edit["newstitleedit"] = dgsCreateEdit(5, 35, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetFont(phoneGUI.edit["newstitleedit"], phoneFont)
	if phoneGUI.edit["newstitleedit"] then
		dgsEditSetMaxLength(phoneGUI.edit["newstitleedit"], 24)
	end
	
	phoneGUI.label["newsdesc"] = dgsCreateLabel(5, 80, phoneWidth - 10, 15, newsDescText, false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetFont(phoneGUI.label["newsdesc"], phoneFont)
	dgsSetProperty(phoneGUI.label["newsdesc"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newsdesc"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.memo["newsdescmemo"] = dgsCreateMemo(5, 105, phoneWidth - 10, 175, "", false, phoneGUI.scrollpane["postnewscroll"])
	dgsMemoSetMaxLength(phoneGUI.memo["newsdescmemo"], 100)
	dgsMemoSetReadOnly(phoneGUI.memo["newsdescmemo"], false)
	dgsSetFont(phoneGUI.memo["newsdescmemo"], phoneFont)
	dgsMemoSetWordWrapState(phoneGUI.memo["newsdescmemo"], 2)
	dgsMemoSetScrollBarState(phoneGUI.memo["newsdescmemo"], false, false)
	dgsSetProperty(phoneGUI.memo["newsdescmemo"], "wordBreak", true)
	dgsSetProperty(phoneGUI.memo["newsdescmemo"], "clip", true)
	dgsSetProperty(phoneGUI.memo["newsdescmemo"],"caretOffset", 0)
	
	phoneGUI.label["newsphoto"] = dgsCreateLabel(5, 300, phoneWidth, 15, newsPhotoText, false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetFont(phoneGUI.label["newsphoto"], phoneFont)
	dgsSetProperty(phoneGUI.label["newsphoto"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newsphoto"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.edit["newsphotoedit"] = dgsCreateEdit(5, 325, phoneWidth - 10, 30, "", false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetFont(phoneGUI.edit["newsphotoedit"], phoneFont)
	
	phoneGUI.label["newstype"] = dgsCreateLabel(5, 365, phoneWidth - 10, 15, newsTypeText, false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetFont(phoneGUI.label["newstype"], phoneFont)
	dgsSetProperty(phoneGUI.label["newstype"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newstype"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.gridlist["newstypelist"] = dgsCreateGridList(5, 390, phoneWidth - 10, 90, false, phoneGUI.scrollpane["postnewscroll"])
	dgsGridListAddColumn(phoneGUI.gridlist["newstypelist"], "", 1)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"],"leading", 0)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "bgColor", tocolor(0, 0, 0, 20))
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowTextColor", tocolor(0, 0, 0, 150))
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(33, 39, 93, 150), tocolor(33, 39, 93, 200)})
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowHeight", 30)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowTextSize", {0.8, 0.8})
	
	local crimesRow = dgsGridListAddRow(phoneGUI.gridlist["newstypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["newstypelist"], crimesRow, 1, crimesTabText)
	local eventsRow = dgsGridListAddRow(phoneGUI.gridlist["newstypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["newstypelist"], eventsRow, 1, eventsTabText)
	local otherRow = dgsGridListAddRow(phoneGUI.gridlist["newstypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["newstypelist"], otherRow, 1, otherTabText)
	
	phoneGUI.button["checknews"] = dgsCreateButton(125*scaleRatio, 510, 225*scaleRatio, 40, checkNewsText, false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetProperty(phoneGUI.button["checknews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
	dgsCenterElement(phoneGUI.button["checknews"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["checknews"], function()
		if source == phoneGUI.button["checknews"] then
			local newsTitle = dgsGetText(phoneGUI.edit["newstitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["newstypelist"])
			if selectedType == 1 then
				newsType = "crimes"
			elseif selectedType == 2 then
				newsType = "events"
			elseif selectedType == 3 then
				newsType = "other"
			else
				newsType = "error"
			end
			
			local newsDesc = dgsGetText(phoneGUI.memo["newsdescmemo"])
			local newsURL = dgsGetText(phoneGUI.edit["newsphotoedit"])
			
			triggerServerEvent("authorizeNews", localPlayer, localPlayer, newsTitle, newsType, newsDesc, newsURL)
		end
	end)
	
	phoneGUI.button["postnews"] = dgsCreateButton(125*scaleRatio, 555, 225*scaleRatio, 40, postNewsText, false, phoneGUI.scrollpane["postnewscroll"])
	dgsSetProperty(phoneGUI.button["postnews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
	dgsCenterElement(phoneGUI.button["postnews"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["postnews"], function()
		if source == phoneGUI.button["postnews"] then
			local newsTitle = dgsGetText(phoneGUI.edit["newstitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["newstypelist"])
			if selectedType == 1 then
				newsType = "crimes"
			elseif selectedType == 2 then
				newsType = "events"
			elseif selectedType == 3 then
				newsType = "other"
			else
				newsType = "error"
			end
			
			local newsDesc = dgsGetText(phoneGUI.memo["newsdescmemo"])
			local newsURL = dgsGetText(phoneGUI.edit["newsphotoedit"])
			
			triggerServerEvent("postNews", localPlayer, localPlayer, newsTitle, newsType, newsDesc, newsURL, currentNewsUsername)
			
			loadedNews = nil
			phoneAppNews()
		end
	end)
	dgsSetEnabled(phoneGUI.button["postnews"], false)
end

function sendBackNews(news)
	if news then
		loadedNews = news
		phoneAppNews()
	end
end
addEvent("sendBackNews", true)
addEventHandler("sendBackNews", root, sendBackNews)

function getNewsPhoto(news)
	if news and news.photo and isURLValid(news.photo) then
		local texture = dgsCreateRemoteImage(news.photo)
		if texture then
			return texture
		else
			return ":tm_phone/apps/news/noimage.png"
		end
	else
		return ":tm_phone/apps/news/noimage.png"
	end
end


function sendBackNewsAuth(titleGood, typeGood, descGood, URLGood)
	if titleGood and typeGood and descGood and URLGood then
		if isElement(phoneGUI.button["postnews"]) then
			dgsSetEnabled(phoneGUI.button["postnews"], true)
		end
	else
		if not URLGood then
			setTimer ( function()
				if isElement(phoneGUI.label["newsphoto"]) then
					dgsSetText(phoneGUI.label["newsphoto"], newsPhotoText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["newsphoto"], newsPhotoText.." "..errorNotifText)
		end
		
		if not titleGood then
			setTimer ( function()
				if isElement(phoneGUI.label["newstitle"]) then
					dgsSetText(phoneGUI.label["newstitle"], newsTitleText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["newstitle"], newsTitleText.." "..errorNotifText)
		end
		
		if not typeGood then
			setTimer ( function()
				if isElement(phoneGUI.label["newstype"]) then
					dgsSetText(phoneGUI.label["newstype"], newsTypeText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["newstype"], newsTypeText.." "..errorNotifText)
		end
		
		if not descGood then
			setTimer ( function()
				if isElement(phoneGUI.label["newsdesc"]) then
					dgsSetText(phoneGUI.label["newsdesc"], newsDescText)
				end
			end, 3500, 1)
			dgsSetText(phoneGUI.label["newsdesc"], newsDescText.." "..errorNotifText)
		end
	end
end
addEvent("sendBackNewsAuth", true)
addEventHandler("sendBackNewsAuth", root, sendBackNewsAuth)

function phoneAppEditNews(newsType, newsID)
	if not newsType then
		viewLoadedNews = loadedNews["all"]
	else
		viewLoadedNews = loadedNews[newsType]
	end
	
	setupPhoneApp("editnews")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth(editNewsTitleText, 0.8, phoneBigBoldFont), 10, editNewsTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 60, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	--APP START
	phoneGUI.scrollpane["editnewsscroll"] = dgsCreateScrollPane(0, 62, phoneWidth, 328, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["editnewsscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["editnewsscroll"], false, true)
	
	phoneGUI.label["newstitle"] = dgsCreateLabel(5, 10, phoneWidth - 10, 15, newsTitleText, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetFont(phoneGUI.label["newstitle"], phoneFont)
	dgsSetProperty(phoneGUI.label["newstitle"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newstitle"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.edit["newstitleedit"] = dgsCreateEdit(5, 25, phoneWidth - 10, 30, viewLoadedNews[newsID].title, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetFont(phoneGUI.edit["newstitleedit"], phoneFont)
	if phoneGUI.edit["newstitleedit"] then
		dgsEditSetMaxLength(phoneGUI.edit["newstitleedit"], 24)
	end
	
	phoneGUI.label["newsdesc"] = dgsCreateLabel(5, 60, phoneWidth - 10, 15, newsDescText, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetFont(phoneGUI.label["newsdesc"], phoneFont)
	dgsSetProperty(phoneGUI.label["newsdesc"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newsdesc"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.memo["newsdescmemo"] = dgsCreateMemo(5, 75, phoneWidth - 10, 175, viewLoadedNews[newsID].description, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsMemoSetMaxLength(phoneGUI.memo["newsdescmemo"], 256)
	dgsMemoSetReadOnly(phoneGUI.memo["newsdescmemo"], false)
	dgsSetFont(phoneGUI.memo["newsdescmemo"], phoneFont)
	dgsMemoSetWordWrapState(phoneGUI.memo["newsdescmemo"], 2)
	dgsMemoSetScrollBarState(phoneGUI.memo["newsdescmemo"], false, false)
	dgsSetProperty(phoneGUI.memo["newsdescmemo"], "wordBreak", true)
	dgsSetProperty(phoneGUI.memo["newsdescmemo"], "clip", true)
	
	phoneGUI.label["newsphoto"] = dgsCreateLabel(5, 260, phoneWidth, 15, newsPhotoText, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetFont(phoneGUI.label["newsphoto"], phoneFont)
	dgsSetProperty(phoneGUI.label["newsphoto"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newsphoto"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.edit["newsphotoedit"] = dgsCreateEdit(5, 275, phoneWidth - 10, 30, viewLoadedNews[newsID].photo, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetFont(phoneGUI.edit["newsphotoedit"], phoneFont)
	
	phoneGUI.label["newstype"] = dgsCreateLabel(5, 315, phoneWidth - 10, 15, newsTypeText, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetFont(phoneGUI.label["newstype"], phoneFont)
	dgsSetProperty(phoneGUI.label["newstype"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["newstype"], "textColor", tocolor(0, 0, 0, 150))
	
	phoneGUI.gridlist["newstypelist"] = dgsCreateGridList(5, 330, phoneWidth - 10, 90, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsGridListAddColumn(phoneGUI.gridlist["newstypelist"], "", 1)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"],"leading", 0)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "bgColor", tocolor(0, 0, 0, 20))
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowTextColor", tocolor(0, 0, 0, 150))
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(33, 39, 93, 150), tocolor(33, 39, 93, 200)})
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowHeight", 30)
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["newstypelist"], "rowTextSize", {0.8, 0.8})
	
	local crimesRow = dgsGridListAddRow(phoneGUI.gridlist["newstypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["newstypelist"], crimesRow, 1, "Crimes")
	local eventsRow = dgsGridListAddRow(phoneGUI.gridlist["newstypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["newstypelist"], eventsRow, 1, "Events")
	local otherRow = dgsGridListAddRow(phoneGUI.gridlist["newstypelist"])
	dgsGridListSetItemText(phoneGUI.gridlist["newstypelist"], otherRow, 1, "Other")
	
	if viewLoadedNews[newsID].newstype == "crimes" then
		dgsGridListSetSelectedItem(phoneGUI.gridlist["newstypelist"], 1)
	elseif viewLoadedNews[newsID].newstype == "events" then
		dgsGridListSetSelectedItem(phoneGUI.gridlist["newstypelist"], 2)
	else
		dgsGridListSetSelectedItem(phoneGUI.gridlist["newstypelist"], 3)
	end
	
	phoneGUI.button["checknews"] = dgsCreateButton(125*scaleRatio, 430, 225*scaleRatio, 50*scaleRatio, checkNewsText, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetProperty(phoneGUI.button["checknews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
	dgsCenterElement(phoneGUI.button["checknews"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["checknews"], function()
		if source == phoneGUI.button["checknews"] then
			local newsTitle = dgsGetText(phoneGUI.edit["newstitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["newstypelist"])
			if selectedType == -1 then
				newsType = "other"
			elseif selectedType == 1 then
				newsType = "crimes"
			elseif selectedType == 2 then
				newsType = "events"
			elseif selectedType == 3 then
				newsType = "other"
			end
			
			local newsDesc = dgsGetText(phoneGUI.memo["newsdescmemo"])
			local newsURL = dgsGetText(phoneGUI.edit["newsphotoedit"])
			
			triggerServerEvent("authorizeNews", localPlayer, localPlayer, newsTitle, newsType, newsDesc, newsURL)
		end
	end)
	
	phoneGUI.button["postnews"] = dgsCreateButton(125*scaleRatio, 475, 225*scaleRatio, 50*scaleRatio, postNewsText, false, phoneGUI.scrollpane["editnewsscroll"])
	dgsSetProperty(phoneGUI.button["postnews"], "color", {tocolor(40, 40, 40),tocolor(33, 39, 93),tocolor(33, 39, 93, 200)})
	dgsCenterElement(phoneGUI.button["postnews"], false, true)
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["postnews"], function()
		if source == phoneGUI.button["postnews"] then
			local newsTitle = dgsGetText(phoneGUI.edit["newstitleedit"])
			
			local selectedType = dgsGridListGetSelectedItem(phoneGUI.gridlist["newstypelist"])
			if selectedType == 1 then
				newsType = "crimes"
			elseif selectedType == 2 then
				newsType = "events"
			elseif selectedType == 3 then
				newsType = "other"
			else
				newsType = "error"
			end
			
			local newsDesc = dgsGetText(phoneGUI.memo["newsdescmemo"])
			local newsURL = dgsGetText(phoneGUI.edit["newsphotoedit"])
			
			triggerServerEvent("updateNews", localPlayer, localPlayer, viewLoadedNews[newsID].dbid, newsTitle, newsType, newsDesc, newsURL, currentNewsUsername, currentPhoneNumber)
			
			loadedNews = nil
			phoneAppNews()
		end
	end)
	dgsSetEnabled(phoneGUI.button["postnews"], false)
	--APP END

	phoneGUI.image["seperator"] = dgsCreateImage(0, 400, phoneWidth, 5*scaleRatio, ":tm_phone/files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
end