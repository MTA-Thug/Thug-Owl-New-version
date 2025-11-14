function loadTheMods()
	engineImportTXD(engineLoadTXD("mods/cuntwland17_de.txd"), 17091)
	engineReplaceModel(engineLoadDFF("mods/cuntwland17_de.dff"), 17091)
	engineReplaceCOL(engineLoadCOL("mods/cuntwland17_de.col"), 17091)
	
	engineImportTXD(engineLoadTXD("mods/cuntwland22b.txd"), 17096)
	engineReplaceModel(engineLoadDFF("mods/cuntwland22b.dff"), 17096)
	engineReplaceCOL(engineLoadCOL("mods/cuntwland22b.col"), 17096)
	
	engineImportTXD(engineLoadTXD("mods/cuntwland21b.txd"), 17095)
	engineReplaceModel(engineLoadDFF("mods/cuntwland21b.dff"), 17095)
	engineReplaceCOL(engineLoadCOL("mods/cuntwland21b.col"), 17095)
	
	engineImportTXD(engineLoadTXD("mods/cuntwland16b.txd"), 17090)
	engineReplaceModel(engineLoadDFF("mods/cuntwland16b.dff"), 17090)
	engineReplaceCOL(engineLoadCOL("mods/cuntwland16b.col"), 17090)
	
	--[[removeWorldModel(17091, 6000, 0, 0, 0)
	removeWorldModel(17096, 6000, 0, 0, 0)
	removeWorldModel(17090, 6000, 0, 0, 0)
	removeWorldModel(17095, 6000, 0, 0, 0)]]
	
	removeWorldModel(17364, 6000, 0, 0, 0)
	removeWorldModel(17366, 6000, 0, 0, 0)
	removeWorldModel(17363, 6000, 0, 0, 0)
	removeWorldModel(17367, 6000, 0, 0, 0)
	
	local obj = createObject(17091, -1189.51, -935.95, 124.1480)
	assignLOD(obj)
	local obj = createObject(17095, -947.53, -1219.17, 121.3750)
	assignLOD(obj)
	local obj = createObject(17096, -855.41, -858.34, 121.1880)
	assignLOD(obj)
	local obj = createObject(17090, -1172.23, -1171.09, 131.1020)
	assignLOD(obj)
end
addEventHandler("onClientResourceStart", resourceRoot, loadTheMods)

function assignLOD(element)
    local lod = createObject(getElementModel(element),0, 0 ,0, 0, 0, 0, true)
    setElementDimension(lod,getElementDimension(element))
    setElementPosition(lod, getElementPosition(element))
    setElementRotation(lod, getElementRotation(element))
    setElementCollisionsEnabled(lod,false)
    setLowLODElement(element,lod)
    return lod
end