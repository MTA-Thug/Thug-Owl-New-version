
addEventHandler('onClientResourceStart', resourceRoot,
function()
	local txd = engineLoadTXD('macpark1tr_lae.txd',true)
	engineImportTXD(txd, 5458)
	local dff = engineLoadDFF('laeMacPark01.dff', 0)
	engineReplaceModel(dff, 5458)
	col = engineLoadCOL( "laeMacPark01.col" )
	engineReplaceCOL( col, 5458 )
end)
