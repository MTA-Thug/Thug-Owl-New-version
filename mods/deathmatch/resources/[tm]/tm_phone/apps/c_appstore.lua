function phoneAppStore()	
	setupPhoneApp("appstore")
	
	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 80*scaleRatio, dxGetTextWidth("App Store", 0.8, phoneBigBoldFont), 10, "App Store", false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)

	phoneGUI.gridlist["appstorelist"] = dgsCreateGridList(0, 90, phoneWidth, 525*scaleRatio, false, phoneGUI.image["phonewallpaper"])
	dgsSetFont(phoneGUI.gridlist["appstorelist"], phoneFont)
	dgsGridListAddColumn(phoneGUI.gridlist["appstorelist"], "", 0.6)
	dgsGridListAddColumn(phoneGUI.gridlist["appstorelist"], "", 0.2)
	dgsGridListAddColumn(phoneGUI.gridlist["appstorelist"], "", 0.2)
	dgsSetProperty(phoneGUI.gridlist["appstorelist"],"leading", 15)
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "columnHeight", 0)
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "scrollBarThick", 0)
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "bgColor", tocolor(0, 0, 0, 20))
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "rowTextColor", tocolor(255, 255, 255, 150))
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "rowColor", {tocolor(100, 100, 100, 40), tocolor(249,139,6, 80), tocolor(249,139,6, 100)})
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "rowHeight", 45)
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "rowTextPosOffset", {2, 0})
	dgsSetProperty(phoneGUI.gridlist["appstorelist"], "rowTextSize", {0.8, 0.8})
	--dgsSetProperty(phoneGUI.gridlist["appstorelist"], "rowTextColor", tocolor(0, 0, 0, 150))
	
	dgsGridListSetSortFunction(phoneGUI.gridlist["appstorelist"], alphabetSortFunc) -- set and load the sorting function
	dgsGridListSetSortColumn(phoneGUI.gridlist["appstorelist"], 1)
	dgsGridListSetAutoSortEnabled(phoneGUI.gridlist["appstorelist"],true)
	
	addEventHandler("onDgsGridListSelect", phoneGUI.gridlist["appstorelist"], function ( current, currentcolumn, previous, previouscolumn )
		if current ~= -1 then
			local appID = dgsGridListGetItemData(phoneGUI.gridlist["appstorelist"], current, 1)
			
			if appID then
				phoneAppViewApp(appID)
			end
		end
	end, false)

	for i, v in pairs(phoneButtons) do
		if v.appStore then
			local row = dgsGridListAddRow(phoneGUI.gridlist["appstorelist"])
			
			if currentApps[v.name] then
				installed = "✓"
				installedColour = tocolor(0, 255, 0)
			else
				installed = "X"
				installedColour = tocolor(255, 0, 0)
			end
			
			dgsGridListSetItemText(phoneGUI.gridlist["appstorelist"], row, 1, v.displayName)
			
			dgsGridListSetItemText(phoneGUI.gridlist["appstorelist"], row, 2, installed)
			dgsGridListSetItemColor(phoneGUI.gridlist["appstorelist"], row, 2, installedColour)
			
			dgsGridListSetItemData(phoneGUI.gridlist["appstorelist"], row, 1, i)
		end
	end
end