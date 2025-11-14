function phoneAppYouTubeMusic()
	setupPhoneApp("youtubemusic")
	
	if webBrowser and isElement(webBrowser) then destroyElement(webBrowser) end
	webBrowser = dgsCreateBrowser(0, 50*scaleRatio, phoneWidth, 650*scaleRatio, false, phoneGUI.image["phonewallpaper"], false, false, 184 * 2, 288 * 2)
	setBrowserProperty(webBrowser, "mobile", "1")
	addEventHandler("onClientBrowserCreated", webBrowser, function()
		loadBrowserURL(webBrowser, "https://music.youtube.com")
		setBrowserVolume(webBrowser, 0.5)
	end)
end