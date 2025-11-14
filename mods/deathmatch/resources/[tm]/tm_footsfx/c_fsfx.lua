local footStepSounds = {}

local material2SFXCat = { 
	[0] = "Tile",
	[1] = "Tile",
	[2] = "Tile",
	[3] = "Tile",
	[4] = "Tile",
	[5] = "Tile",
	[7] = "Tile",
	[34] = "Tile",
	[89] = "Tile",
	[127] = "Tile",
	[135] = "Tile",
	[136] = "Tile",
	[137] = "Tile",
	[138] = "Tile",
	[139] = "Tile",
	[144] = "Tile",
	[165] = "Tile",
	[26] = "Tile",
	
	[9] = "Grass",
	[11] = "Grass",
	[12] = "Grass",
	[13] = "Grass",
	[14] = "Grass",
	[15] = "Grass",
	[16] = "Grass",
	[17] = "Grass",
	[20] = "Grass",
	[81] = "Grass",
	[82] = "Grass",
	[115] = "Grass",
	[116] = "Grass",
	[117] = "Grass",
	[118] = "Grass",
	[119] = "Grass",
	[120] = "Grass",
	[121] = "Grass",
	[122] = "Grass",
	[125] = "Grass",
	[146] = "Grass",
	[147] = "Grass",
	[148] = "Grass",
	[149] = "Grass",
	[150] = "Grass",
	[151] = "Grass",
	[152] = "Grass",
	[153] = "Grass",
	[160] = "Grass",
	[10] = "Grass",
	[80] = "Grass",
	[149] = "Grass",
	
	-- actually dirt...
	[19] = "Grass",
	[21] = "Grass",
	[22] = "Grass",
	[24] = "Grass",
	[25] = "Grass",
	[26] = "Grass",
	[27] = "Grass",
	[40] = "Grass",
	[83] = "Grass",
	[84] = "Grass",
	[87] = "Grass",
	[88] = "Grass",
	[100] = "Grass",
	[110] = "Grass",
	[123] = "Grass",
	[124] = "Grass",
	[126] = "Grass",
	[128] = "Grass",
	[129] = "Grass",
	[130] = "Grass",
	[132] = "Grass",
	[133] = "Grass",
	[141] = "Grass",
	[142] = "Grass",
	[145] = "Grass",
	[155] = "Grass",
	[156] = "Grass",
	[6] = "Grass",
	
	-- actually sand...
	[28] = "Grass",
	[29] = "Grass",
	[30] = "Grass",
	[31] = "Grass",
	[32] = "Grass",
	[33] = "Grass",
	[74] = "Grass",
	[75] = "Grass",
	[76] = "Grass",
	[77] = "Grass",
	[78] = "Grass",
	[79] = "Grass",
	[86] = "Grass",
	[96] = "Grass",
	[97] = "Grass",
	[98] = "Grass",
	[99] = "Grass",
	[131] = "Grass",
	[143] = "Grass",
	[157] = "Grass",
	
	-- gravel
	[6] = "Gravel",
	[85] = "Gravel",
	[101] = "Gravel",
	[134] = "Gravel",
	[140] = "Gravel",
	
	-- wood
	[42] = "Wood",
	[43] = "Wood",
	[44] = "Wood",
	[70] = "Wood",
	[72] = "Wood",
	[73] = "Wood",
	[172] = "Wood",
	[173] = "Wood",
	[174] = "Wood",
	
	-- metal
	[50] = "Metal",
	[51] = "Metal",
	[52] = "Metal",
	[53] = "Metal",
	[54] = "Metal",
	[55] = "Metal",
	[56] = "Metal",
	[57] = "Metal",
	[58] = "Metal",
	[59] = "Metal",
	[63] = "Metal",
	[64] = "Metal",
	[65] = "Metal",
	[162] = "Metal",
	[164] = "Metal",
	[167] = "Metal",
	[168] = "Metal",
	[171] = "Metal",
	
	--water
	[38] = "Water",
	[39] = "Water",
}  

function getSurfaceMaterial(thePlayer)
    local x, y, z = getElementPosition(thePlayer) 
    local gz = getGroundPosition(x,y,z) 
    if not gz then return 0 end 
	
    local hit, _,_,_,ele,_,_,_,material = processLineOfSight ( x,y,z, x,y,gz-10, true,false,false,false,false,true,true,true,thePlayer,true) 

	return tonumber(material)
end

addEventHandler("onClientPedStep", root, function(leftFoot)
	if getElementType(source) == "player" then
		if footStepSounds[source] then
			if isElement(footStepSounds[source]) then
				destroyElement(footStepSounds[source]) 
			end
			
			footStepSounds[soruce] = nil
		end
		
		local floorMaterial = getSurfaceMaterial(source)
		if isElementInWater(source) then
			floorMaterial = 38
		end
		
		if floorMaterial and material2SFXCat[floorMaterial] then
			local category = material2SFXCat[floorMaterial]
			local x, y, z = getElementPosition(source)
			local randomSound = footSFXTable[category][math.random(1, #footSFXTable[category])]
			local sound = playSound3D(randomSound, x, y, z, false)
			setSoundVolume(sound, isPedDucked(source) and footSFXVolumes[category]/2 or footSFXVolumes[category])
		end
	end
end)