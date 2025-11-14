function replaceBumperMods()
	--engineImportTXD(engineLoadTXD("files/bumperarena.txd"), 2188)
	engineReplaceModel(engineLoadDFF("files/blackjacktable.dff"), 2188, true)
	--engineReplaceCOL(engineLoadCOL("files/bumperarena.col"), 2188)
	
	removeWorldModel(2188, 6000, 0, 0, 0, -1)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceBumperMods)