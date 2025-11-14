function phoneAppSnake()
	setupPhoneApp("snake")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 30, dxGetTextWidth("Snake", 0.8, phoneBigBoldFont), 10, "Snake", false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	if webBrowser and isElement(webBrowser) then destroyElement(webBrowser) end
	webBrowser = dgsCreateBrowser(0, 70, phoneWidth, 550*scaleRatio, false, phoneGUI.image["phonewallpaper"], true, false, 200 * 2, 300 * 2)
	addEventHandler("onClientBrowserCreated", webBrowser, function()
		loadBrowserURL(webBrowser, "http://mta/tm_phone/apps/snake.html")
	end)
	--APP END
end