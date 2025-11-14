local mapReplacement = {
	{ID = 8537, fileName= "baitshop"},
}

function replaceMapping()
	for k,v in pairs(mapReplacement) do
		if fileExists("files/"..v.fileName..".col") then
			local buildingCOL = engineLoadCOL("files/"..v.fileName..".col")
			engineReplaceCOL(buildingCOL, v.ID)
		end
		
		if fileExists("files/"..v.fileName..".txd") then
			local buildingTXD = engineLoadTXD("files/"..v.fileName..".txd")
			engineImportTXD(buildingTXD, v.ID)
		end
		
		local buildingDFF = engineLoadDFF("files/"..v.fileName..".dff")
		engineReplaceModel(buildingDFF, v.ID, true)
		
		engineSetModelLODDistance(v.ID, 500)
	end
end

addEventHandler ( "onClientResourceStart", resourceRoot,
     function()
        replaceMapping()
	end
)