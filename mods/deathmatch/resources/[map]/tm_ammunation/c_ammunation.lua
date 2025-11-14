function giveMeSecretOffice()
	engineImportTXD(engineLoadTXD("newammo.txd"), 4552)
	engineReplaceModel(engineLoadDFF("newammo.dff"), 4552, true)
	col = engineLoadCOL( "newammo.col" )
	engineReplaceCOL( col, 4552 )
	
	removeWorldModel(4711, 150, 1365.9367675781, -1321.1611328125, 13.539077758789)
end
addEventHandler("onClientResourceStart", resourceRoot, giveMeSecretOffice)