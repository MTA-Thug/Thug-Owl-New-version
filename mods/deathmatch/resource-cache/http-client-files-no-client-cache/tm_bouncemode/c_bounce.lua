local replaceHuntleyWithMaybach = true

function doWeAddMaybach()
	if replaceHuntleyWithMaybach then
		engineImportTXD(engineLoadTXD("maybach.txd"), 579)
		engineReplaceModel(engineLoadDFF("maybach.dff"), 579)
	end
end
addEventHandler("onClientResourceStart", resourceRoot, doWeAddMaybach)