
addEventHandler('onClientResourceStart', resourceRoot,
function()
	local txd = engineLoadTXD('motel.txd',true)
	engineImportTXD(txd, 5425)
	local dff = engineLoadDFF('motel.dff', 0)
	engineReplaceModel(dff, 5425)
	col = engineLoadCOL( "motel.col" )
	engineReplaceCOL( col, 5425 )
end)
