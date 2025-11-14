
function setBaitShopMap()
	removeWorldModel(17066, 50, -89.03125, -1202.51171875, 2.890625)
	
	local txd = engineLoadTXD('World/BaitShop/cuntwland49b.txd',true)
	engineImportTXD(txd, 17301)
	local dff = engineLoadDFF('World/BaitShop/cuntwland49b.dff', 0)
	engineReplaceModel(dff, 17301)
	col = engineLoadCOL( "World/BaitShop/cuntwland49b.col" )
	engineReplaceCOL( col, 17301 )
end
addEventHandler ( "onClientResourceStart", getResourceRootElement(getThisResource()),
     function()
		--do dis cus sometime when u rerplace an shit it bug teh FUNK OUT so u double do do k?
         setBaitShopMap()
end
)