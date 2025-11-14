function replaceMetroTowing()
	local txd = engineLoadTXD('files/railway_las.txd',true)
	engineImportTXD(txd, 4873)
	engineImportTXD(txd, 4860)
	
	local dff = engineLoadDFF('files/unionstwarc2_las.dff', 0)
	engineReplaceModel(dff, 4873)
	
	bildcol = engineLoadCOL("files/unionstwarc2_las.col")
    engineReplaceCOL(bildcol, 4873)
	
	local dff = engineLoadDFF('files/unionstwar_las.dff', 0)
	engineReplaceModel(dff, 4860)
	
	local bildcol = engineLoadCOL("files/unionstwar_las.col")
    engineReplaceCOL(bildcol, 4860)
	
	removeWorldModel(3573, 15, 1798.6484, -2057.9141, 15)
	removeWorldModel(1290, 15, 1780.9267578125, -2075.9150390625, 13.591212272644)
	removeWorldModel(1290, 15, 1688.2685546875, -2075.818359375, 13.687790870667)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceMetroTowing)