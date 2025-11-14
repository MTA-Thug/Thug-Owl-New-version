local mapReplacement = {
	{ID = 16059, LODID=false, fileName= "quarry_bit03"},
	{ID = 16056, LODID=false, fileName= "quarry_bit02"},
	{ID = 16055, LODID=false, fileName= "quarry_bit04"},
	{ID = 16593, LODID=false, fileName= "se_bit_19"},
	{ID = 12805, LODID=false, fileName= "ce_bigshed1"},
}

function replaceMapping()
	for k,v in pairs(mapReplacement) do
		if fileExists("files/"..v.fileName..".col") then
			local buildingCOL = engineLoadCOL("files/"..v.fileName..".col")
			engineReplaceCOL(buildingCOL, v.ID)
			
			--[[if v.LODID then
				engineReplaceCOL(buildingCOL, v.LODID)
			end]]
		end
		
		if fileExists("files/"..v.fileName..".txd") then
			local buildingTXD = engineLoadTXD("files/"..v.fileName..".txd")
			engineImportTXD(buildingTXD, v.ID)
			
			--[[if v.LODID then
				engineImportTXD(buildingTXD, v.LODID)
			end]]
		end
		
		local buildingDFF = engineLoadDFF("files/"..v.fileName..".dff")
		engineReplaceModel(buildingDFF, v.ID, true)
		--[[if v.LODID then
			print("replace lod")
			engineReplaceModel(buildingDFF, v.LODID, true)
			engineSetModelLODDistance(v.LODID, 170)
		end]]
	end
end

addEventHandler ( "onClientResourceStart", resourceRoot,
     function()
        replaceMapping()
	end
)