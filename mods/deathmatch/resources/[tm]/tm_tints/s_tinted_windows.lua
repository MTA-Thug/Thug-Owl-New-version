function responce()
	triggerClientEvent(source, "legitimateResponceRecived", source, false, getServerName())
end
addEvent("tintDemWindows", true)
addEventHandler("tintDemWindows", root, responce)