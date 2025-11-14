
addEventHandler('onClientResourceStart', resourceRoot,
function()
	local txd = engineLoadTXD('laeglenpark04.txd',true)
	engineImportTXD(txd, 5462)
	local dff = engineLoadDFF('laeglenpark04.dff', 0)
	engineReplaceModel(dff, 5462)
	col = engineLoadCOL( "laeglenpark04.col" )
	engineReplaceCOL( col, 5462 )
end)
