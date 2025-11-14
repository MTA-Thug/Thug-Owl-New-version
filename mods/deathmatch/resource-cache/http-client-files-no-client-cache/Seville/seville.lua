
function setSevilleEnvMod()
	removeWorldModel(3638, 45, 2663.083984375, -1947.9814453125, 17.63256072998)
	removeWorldModel(3244, 75, 2663.083984375, -1947.9814453125, 17.63256072998)
	removeWorldModel(3636, 300, 2753.8818359375, -2112.435546875, 13.625875473022)
	removeWorldModel(3683, 300, 2753.8818359375, -2112.435546875, 13.625875473022)
	removeWorldModel(3244, 45, 2758.4297, -2124.859, 10.63256072998)
	removeWorldModel(1413, 25,  2723.3798828125, -2061.423828125, 13.5546875)
	
	bildtxd = engineLoadTXD("files/lasground2_las2.txd")
	engineImportTXD(bildtxd, 5151)
	
	bild = engineLoadDFF("files/lasground2_las2.dff", 5151)
	engineReplaceModel(bild, 5151)
	bildcol = engineLoadCOL("files/lasground2_las2.col")
    engineReplaceCOL(bildcol, 5151)
	bild = engineLoadDFF("files/wires.dff", 5265 )
	engineReplaceModel(bild, 5265)
	
	bildtxd = engineLoadTXD("files/sevilleland.txd")
	engineImportTXD(bildtxd, 5113)
	bild = engineLoadDFF("files/sevilleland.dff", 5113)
	engineReplaceModel(bild, 5113)
	engineReplaceModel(bild, 5113)
	bildcol = engineLoadCOL("files/sevilleland.col")
    engineReplaceCOL(bildcol, 5113)
end
addEventHandler ( "onClientResourceStart", resourceRoot, setSevilleEnvMod)