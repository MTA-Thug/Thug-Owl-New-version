function createDragRacingPeds()
	for k, v in pairs(dragRacingPeds) do
		local ped = createPed(v.skin, v.xyz[1], v.xyz[2], v.xyz[3])
		
		if ped then
			setElementRotation(ped, 0, 0, v.rot)
			setElementInterior(ped, v.int)
			setElementDimension(ped, v.dim)
			setElementFrozen(ped, true)
			setElementData(ped, "name", v.name, true)
			setElementData(ped, "tm:pedtype", v.pedType, true)
			
			if v.chair then
				local pedChair = createObject(2121, v.xyz[1], v.xyz[2], v.xyz[3]-0.5, 0, 0, v.rot-180)
				setElementCollisionsEnabled(pedChair, false)
				
				attachElements(pedChair, ped, 0, -0.5, -0.55, 0, 0, 180)
				setTimer(function()
					setPedAnimation(ped, "ped", "SEAT_idle", 100000, true, false, true, true, 250, false)
				end, 100, 1)
			end
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, createDragRacingPeds)