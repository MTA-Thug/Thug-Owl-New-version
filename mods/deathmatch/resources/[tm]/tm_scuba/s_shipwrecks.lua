cargoBoatLocations = {
	-- angel pine ship
	[1] = {x = -2951.5712890625, y = -2127.7880859375, z = -43, rx=2, ry=5, rz=0, lootpiles = {
			{-2950.2587890625, -2106.341796875, -57.265625}, 
			{-2931.4990234375, -2126.798828125, -57.271060943604}, 
			{-2982.8779296875, -2156.025390625, -57.331783294678}
		}
	},
	--under the sf red bridge
	[2] = {x = -2604.35546875, y = 2022.8583984375, z = -35, rx=2, ry=5, rz=0, lootpiles = {
			{-2562.6318359375, 1997.5400390625, -50.339965820312}, 
			{-2584.1103515625, 2041.8232421875, -49.050888061523}, 
			{-2637.6953125, 2011.7705078125, -45.703853607178}
		}
	},
	-- blueberry bridge
	[3] = {x = -173.7666015625, y = 349.9482421875, z = -39.4404296875, rx=2, ry=5, rz=0, lootpiles = {
			{-155.095703125, 366.826171875, -51.229675292969}, 
			{-158.8310546875, 314.72265625, -48.586170196533}, 
			{-197.146484375, 371.2919921875, -50.058547973633}
		}
	},
	-- blueberry bridge 2
	[4] = {x = 440.24609375, y = 449.9794921875, z = -30, rx=2, ry=5, rz=0, lootpiles = {
			{407.0888671875, 455.5146484375, -44.56954574585},
			{452.05078125, 470.3955078125, -43.061336517334},
			{466.2314453125, 429.1611328125, -40.675247192383},
		}
	},
	-- blueberry bridge 3
	[5] = {x = 1630.5947265625, y = 498.6044921875, z = -40, rx=2, ry=5, rz=0, lootpiles = {
			{1605.7978515625, 523.990234375, -44.512054443359},
			{1611.0048828125, 478.0029296875, -48.730361938477},
			{1667.3544921875, 508.322265625, -56.818923950195},
		}
	},
	-- top right corner ls
	[6] = {x = 2945.4453125, y = 321.138671875, z = -45, rx=2, ry=5, rz=0, lootpiles = {
			{2943.810546875, 355.2177734375, -60.318618774414},
			{2932.44140625, 334.708984375, -59.706790924072},
			{2945.39453125, 297.7060546875, -59.756977081299},
		}
	},
	-- ls docks
	[7] = {x = 2743.1015625, y = -2309.298828125, z = 5, rx=2, ry=5, rz=0, lootpiles = {
			{2748.27734375, -2281.8857421875, -6.5926804542542},
			{2712.3642578125, -2271.93359375, -10.397030830383},
			{2700.3896484375, -2302.234375, -14.699652671814},
		}
	},
}

local spawnedCargoBoats = {}

function spawnCargoBoats()
	removeWorldModel(cargoBoatWreckID, 5000, 0, 0, 0)
	
	for k, v in pairs(spawnedCargoBoats) do
		if isElement(v) then
			destroyElement(v) -- delete the old boats
		end
	end
	
	for k, v in pairs(cargoBoatLocations) do
		local chanceOfSpawn = math.random(1, 10)
		if chanceOfSpawn == 10 then
			outputDebugString("Spawned Boat ID: ".. k)
			local x, y, z = v.x, v.y, v.z
			local rx, ry, rz = v.rx, v.ry, v.rz
		
			local objectID = cargoBoatWreckID
			local randomLootMath = math.random(1, 4)
			
			if randomLootMath == 1 then
				randomLootTypeID = 1
			elseif randomLootMath == 2 then
				randomLootTypeID = 2
			elseif randomLootMath == 3 then
				randomLootTypeID = 4
			elseif randomLootMath == 4 then
				local moreMath = math.random(1, 100)
				if moreMath == 100 then
					randomLootTypeID = 11
					objectID = 8493
					outputDebugString("A FUCKING MEGA RARE SHIP IS SPAWNED!!!!")
				else
					randomLootTypeID = 1
				end
			end
			
			spawnedCargoBoats[k] = createObject(objectID, x, y, z, v.rx, v.ry, math.random(1, 359))
			setElementData(spawnedCargoBoats[k], "boatcrash", true)
		end
	end
end

function initiliazeCargoBoatCrashes()
	spawnCargoBoats()
	
	setTimer(function()
		spawnCargoBoats()
	end, 1000 * 60 * 60 * 12, 0)
end
addEventHandler("onResourceStart", resourceRoot, spawnCargoBoats)

function respawnBoats(thePlayer)
	if exports["integration"]:isPlayerHeadAdmin(thePlayer) then
		spawnCargoBoats()
		
		setTimer(function()
			spawnCargoBoats()
		end, 1000 * 60 * 60 * 12, 0)
	end
end
addCommandHandler("respawnboats", respawnBoats)