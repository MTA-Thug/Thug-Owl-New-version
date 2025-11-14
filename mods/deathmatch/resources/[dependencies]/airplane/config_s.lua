config = {
	------------------------------------------------------------------
	aircraftConfiguration = {
		[592] = { duration = 150000, type = "plane" }, [577] = { duration = 150000, type = "plane" }, [511] = { duration = 170000, type = "plane" },
		[520] = { duration = 45000, type = "plane" },
		[553] = { duration = 160000, type = "plane" }, [519] = { duration = 100000, type = "plane" },
		[548] = { duration = 200000, type = "heli" },
		[425] = { duration = 200000, type = "heli" }, [417] = { duration = 200000, type = "heli" }, [487] = { duration = 200000, type = "heli" },
		[488] = { duration = 200000, type = "heli" }, [497] = { duration = 200000, type = "heli" }, [563] = { duration = 200000, type = "heli" },
		[447] = { duration = 200000, type = "heli" }, [469] = { duration = 200000, type = "heli" }
	}, --
	------------------------------------------------------------------
	aircraftModels = {
		592, 577, 511, 520, 553, 519, -- Airplanes 
		548, 425, 417, 487, 488, 497, 563, 447, 469 -- Helicopters
	}, --
	------------------------------------------------------------------
	aircraftSpawnList = { { vehicle_id = 592, x = 180, y = 1918, z = 180 } }, -- Excample vehicle: { vehicle_id = 592, x = 180, y = 1918, z = 180 } 
	------------------------------------------------------------------
	--[[

		debugMode
		For developers.

    ]] -- 
	debugMode = (function()
		debugMode = tostring( get( "debugMode" ) ):lower() == "true"
		setElementData( resourceRoot, "debugMode", debugMode )
		return debugMode
	end)(), --
	devSettings = {
		displayMapHeight = false --  Heavy to run for older pc's, but shows useful information
	}, -- 
	------------------------------------------------------------------
	--[[

		demoMode
		true = random spawn
		false = your own spawn configuration

	]] -- 
	demoMode = (function()
		local demoMode = tostring( get( "demoMode" ) ):lower() == "true"
		return demoMode
	end)(), --
	------------------------------------------------------------------
	aircraftQuantity = (function()
		local aircraftQuantity = get( "aircraftQuantity" )
		if type( aircraftQuantity ) ~= "number" then
			outputDebugString( "Invalid aircraft quantity setting, expected integer. Value has been reset to 30.", 2 )
			aircraftQuantity = 10
		end
		return aircraftQuantity
	end)() --
	------------------------------------------------------------------
}
