
addEventHandler('onClientResourceStart', resourceRoot,
function()
	local txd = engineLoadTXD('1.txd',true)
    engineImportTXD(txd, 4103)
	
	local dff = engineLoadDFF('1.dff', 0) 
	engineReplaceModel(dff, 4103, true)

	local col = engineLoadCOL('1.col') 
	engineReplaceCOL(col, 4103)
	
	engineSetModelLODDistance(4103, 500)
	setOcclusionsEnabled( false )
end)
