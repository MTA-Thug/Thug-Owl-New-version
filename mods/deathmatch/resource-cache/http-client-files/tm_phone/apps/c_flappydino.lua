function phoneAppFlappyDino()
	setupPhoneApp("flappydino")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 50*scaleRatio, dxGetTextWidth("Flappy Dino", 0.8, phoneBigBoldFont), 10, "Flappy Dino", false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor2)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	if webBrowser and isElement(webBrowser) then destroyElement(webBrowser) end
	webBrowser = dgsCreateBrowser(0, 90*scaleRatio, phoneWidth, 550*scaleRatio, false, phoneGUI.image["phonewallpaper"], true, false, 200 * 2, 325 * 2)
	addEventHandler("onClientBrowserCreated", webBrowser, function()
		loadBrowserURL(webBrowser, "http://mta/tm_phone/apps/flappydino.html")
	end)
	--APP END
end