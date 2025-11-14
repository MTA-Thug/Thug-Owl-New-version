
local function hookItUpM82345()
	local txd = engineLoadTXD('foodlawn.txd',true)
	engineImportTXD(txd, 5762)
end
addEventHandler ( "onClientResourceStart", resourceRoot, hookItUpM82345)