-- ERMAGHERD PLS DONT STEEL M8

function hookItUpM82()
	-- Load up teh shitz
	bildtxd = engineLoadTXD("files/ce_terminal.txd")
	engineImportTXD(bildtxd, 13295)
	bild = engineLoadDFF("files/ce_terminal1.dff", 13295)
	engineReplaceModel(bild, 13295)
	bildcol = engineLoadCOL("files/ce_terminal1.col")
    engineReplaceCOL(bildcol, 13295)
end
addEventHandler("onClientResourceStart", resourceRoot, hookItUpM82)