addEventHandler("onClientElementStreamIn", root,
	function()
		if getElementType(source) == "vehicle" then
			local theTruck = getElementData(source, "towed:by")
			if theTruck then
				attachTrailerToVehicle(theTruck, source)
			end
		end
	end
);

parts = {
	[1] = "bump_front_dummy",
	[2] = "bump_rear_dummy",
	[3] = "door_lf_dummy",
	[4] = "door_lr_dummy",
	[5] = "door_rf_dummy",
	[6] = "door_rr_dummy",
	[7] = "bonnet_dummy",
	[8] = "boot_dummy",
	[9] = "windscreen_dummy",
}

function updateVehicleParts()
	if getElementType(source) == "vehicle" then
		local comps = getVehicleComponents(source)
        for k, v in pairs (comps) do
			local dbid = getElementData(source, "dbid")
			if dbid and dbid > 0 then
				local compStates = getElementData(source, "component:states")
				if compStates then
					local compStates = fromJSON(compStates)
					for k, v in pairs (parts) do
						if compStates[k] == 0 then
							local part = parts[k]
							setVehicleComponentVisible(source, part, true)
						else
							local part = parts[k]
							setVehicleComponentVisible(source, part, false)
						end
					end
				end
			end
		end
	end
end
addEventHandler("onClientElementStreamIn", root, updateVehicleParts)

function handleVehicleDamage(attacker, weapon, loss, x, y, z, tyre)
    updateVehicleParts()
end
addEventHandler("onClientVehicleDamage", root, handleVehicleDamage)