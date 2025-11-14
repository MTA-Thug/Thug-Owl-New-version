function phoneAppViewApp(appID)	
	setupPhoneApp("appview")
	
	local app = phoneButtons[appID]
	if not app or (app and not app.appStore) then
		phoneAppHome()
		return
	end
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 80*scaleRatio, dxGetTextWidth(app.displayName, 0.8, phoneBigBoldFont), 10, app.displayName, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	phoneGUI.scrollpane["appscroll"] = dgsCreateScrollPane(0, 100*scaleRatio, phoneWidth, 500*scaleRatio, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["appscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["appscroll"], false, true)
	
	phoneGUI.image["appimg"] = dgsCreateImage(0, 10, 160, 160, app.image, false, phoneGUI.scrollpane["appscroll"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["appimg"], false, true)
	
	if currentApps[app.name] then -- uninstall
		phoneGUI.button["installapp"] = dgsCreateButton(125*scaleRatio, 185, 225*scaleRatio, 30, appUninstallText, false, phoneGUI.scrollpane["appscroll"])
		dgsCenterElement(phoneGUI.button["installapp"], false, true)
	else -- install
		phoneGUI.button["installapp"] = dgsCreateButton(125*scaleRatio, 185, 225*scaleRatio, 30, appInstallText, false, phoneGUI.scrollpane["appscroll"])
		dgsCenterElement(phoneGUI.button["installapp"], false, true)
	end
	
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["installapp"], function()
		if dgsGetText(source) == appInstallText then
			currentApps[app.name] = true
			
			dgsSetText(source, appUninstallText)
		else
			currentApps[app.name] = nil
			
			dgsSetText(source, appInstallText)
		end
	end, false)

	phoneGUI.label["appdesc"] = dgsCreateLabel(10, 225, phoneWidth - 20, 15, advertDescText, false, phoneGUI.scrollpane["appscroll"])
	dgsSetFont(phoneGUI.label["appdesc"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["appdesc"], "left")
	dgsSetProperty(phoneGUI.label["appdesc"], "textColor", pageTitleColor2)
	
	phoneGUI.label["appdesc"] = dgsCreateLabel(10, 250, phoneWidth - 20, 15, app.desc, false, phoneGUI.scrollpane["appscroll"])
	dgsSetFont(phoneGUI.label["appdesc"], phoneFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["appdesc"], "left")
	dgsSetProperty(phoneGUI.label["appdesc"], "textSize", {0.75, 0.75})
	dgsSetProperty(phoneGUI.label["appdesc"], "wordBreak", true)
	dgsSetProperty(phoneGUI.label["appdesc"], "textColor", pageTitleColor2)
end