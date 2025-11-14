
function setSantaMariaPathway()
	removeWorldModel(1408, 100, 351.7265625, -1658.8759765625, 32.286117553711)
	removeWorldModel(620, 100, 351.7265625, -1658.8759765625, 32.286117553711)
	removeWorldModel(621, 100, 351.7265625, -1658.8759765625, 32.286117553711)
	removeWorldModel(712, 100, 351.7265625, -1658.8759765625, 32.286117553711)
	removeWorldModel(730, 100, 351.7265625, -1658.8759765625, 32.286117553711)
	
	bildtxd = engineLoadTXD("World/Santa-Maria-Path/files/path.txd")
	engineImportTXD(bildtxd, 6443)
	bild = engineLoadDFF("World/Santa-Maria-Path/files/path.dff", 6443)
	engineReplaceModel(bild, 6443)
	bildcol = engineLoadCOL("World/Santa-Maria-Path/files/path.col")
    engineReplaceCOL(bildcol, 6443)
	
	bildtxd = engineLoadTXD("World/Santa-Maria-Path/files/trees.txd")
	engineImportTXD(bildtxd, 6445)
	bild = engineLoadDFF("World/Santa-Maria-Path/files/trees.dff", 6445)
	engineReplaceModel(bild, 6445)
	bildcol = engineLoadCOL("World/Santa-Maria-Path/files/trees.col")
    engineReplaceCOL(bildcol, 6445)
	
	
end
addEventHandler ( "onClientResourceStart", getResourceRootElement(getThisResource()),
     function()
		--do dis cus sometime when u rerplace an shit it bug teh FUNK OUT so u double do do k?
         setSantaMariaPathway()
end
)