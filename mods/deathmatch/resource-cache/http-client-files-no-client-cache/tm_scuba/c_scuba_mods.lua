function replaceShip()
	TXD1 = engineLoadTXD("files/shipwreck.txd")
	engineImportTXD(TXD1, cargoBoatWreckID)

	DFF1 = engineLoadDFF("files/shipwreck.dff", cargoBoatWreckID)
	engineReplaceModel(DFF1, cargoBoatWreckID)
	
	COL1 = engineLoadCOL("files/shipwreck.col", cargoBoatWreckID)
	engineReplaceCOL(COL1, cargoBoatWreckID)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceShip)