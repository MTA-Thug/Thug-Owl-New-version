
function setSantaMariaSkatepark()
	removeWorldModel(3615, 15, 553.2275390625, -1869.41015625, 5.5859375)
	removeWorldModel(3778, 15, 553.2275390625, -1869.41015625, 5.5859375)
	
	bildtxd = engineLoadTXD("World/Santa-Maria-Skatepark/files/santamonicalaw2.txd")
	engineImportTXD(bildtxd, 6281)
	bild = engineLoadDFF("World/Santa-Maria-Skatepark/files/Beach02_LAw2.dff", 6281)
	engineReplaceModel(bild, 6281)
	bildcol = engineLoadCOL("World/Santa-Maria-Skatepark/files/col.col")
    engineReplaceCOL(bildcol, 6281)
	
	--lighthouse
	local txd = engineLoadTXD('World/lighthouse/lawland2.txd',true)
	engineImportTXD(txd, 6295)
	local dff = engineLoadDFF('World/lighthouse/sanpedlithus_LAw2.dff', 0)
	engineReplaceModel(dff, 6295)
	col = engineLoadCOL( "World/lighthouse/law2_3.col" )
	engineReplaceCOL(col, 6295)
end
addEventHandler ( "onClientResourceStart", getResourceRootElement(getThisResource()),
     function()
		--do dis cus sometime when u rerplace an shit it bug teh FUNK OUT so u double do do k?
         setSantaMariaSkatepark()
end
)