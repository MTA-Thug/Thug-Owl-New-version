--[[
	Author: https://github.com/Fernando-A-Rocha

	mod_list.lua

	
	Default mods are defined here in 'modList'.
	
	If you to add your mods with other resources (recommended) then you can delete this file.
		The server will assume an empty modList.
]]

-- ....................................... modList explained .......................................
	
-- The following mod list is stored in server only, then sent to client on request
-- These are the default mods, more than be added via functions from other resources

-- 'id' must be unique and out of the default GTA (& preferrably SA-MP too) ID ranges

-- 'base_id' is the model the mod will inherit some properties from
--	Doesn't make much difference on peds(skins), but it does on vehicles & objects

-- 'path' can be:
--		a string, in which case it expects files to be named ID.dff or ID.txd in that folder
-- 		an array(table), in which case it expects an array of file names like {dff="filepath.dff", txd="filepath.txd", col="filepath.col"}
--  		For files encrypted using NandoCrypt, don't add the .nandocrypt extension, it's defined by the 'NANDOCRYPT_EXT' setting
-- 	All paths defined manually in this file need to be local (this resource)
--		To add a mod from another resource see the examples provided in the documentation.

-- 'name' can be whatever you want (string)

-- + optional parameters:

-- 		'lodDistance' : custom LOD distance in GTA units (number), see possible values https://wiki.multitheftauto.com/wiki/EngineSetModelLODDistance
-- 		'ignoreTXD', 'ignoreDFF', 'ignoreCOL' : if true, the script won't try to load TXD/DFF/COL for the mod
--		'metaDownloadFalse' : if true, the mod will be only be downloaded when needed (when trying to set model)
-- 		'disableAutoFree' : if true, the allocated mod ID will not be freed when no element streamed in is no longer using the mod ID
--  		This causes the mod to stay in memory, be careful when enabling for big mods
-- 		'filteringEnabled' (engineLoadTXD)
-- 		'alphaTransparency' (engineReplaceModel)

wheelModsFolder = "models/wheels/"
vehiclePartsModsFolder = "models/vehicleparts/"

modList = {
	
	ped = {
		--[[{id=20001, base_id=1, path="models/peds/", name="Mafioso 1"},
		{id=20003, base_id=1, path="models/peds/", name="Mafioso 2"},
		{id=20002, base_id=1, path="models/peds/", name="Mafioso 3", metaDownloadFalse = true},]]
		{id=40001, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 1"},
		{id=40002, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 2"},
		{id=40003, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 3"},
		{id=40004, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 4"},
		{id=40005, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 5"},
		{id=40006, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 6"},
		{id=40007, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 7"},
		{id=40008, base_id=280, path="models/peds/", name="Division de Seguridad Ciudadana 8"},
		{id=40009, base_id=280, path="models/peds/", name="Scarpie Rosse 1"},
		{id=40010, base_id=280, path="models/peds/", name="Scarpie Rosse 2"},
		{id=40011, base_id=280, path="models/peds/", name="Scarpie Rosse 3"},
		{id=40012, base_id=280, path="models/peds/", name="Scarpie Rosse 4"},
		{id=40013, base_id=280, path="models/peds/", name="Scarpie Rosse 5"},
		{id=40014, base_id=280, path="models/peds/", name="Division de Investigacion 1"},
		{id=40015, base_id=280, path="models/peds/", name="Division de Investigacion 2"},
		{id=40016, base_id=280, path="models/peds/", name="Division de Investigacion 3"},
		{id=40017, base_id=280, path="models/peds/", name="Division de Investigacion 4"},
		{id=40018, base_id=280, path="models/peds/", name="Division Aerea 1"},
		{id=40019, base_id=280, path="models/peds/", name="Division Aerea 2"},
		{id=40020, base_id=280, path="models/peds/", name="Division Aerea 3"},
		{id=40021, base_id=280, path="models/peds/", name="Division Aerea 4"},
		{id=40022, base_id=280, path="models/peds/", name="LSFD 1"},
		{id=40023, base_id=280, path="models/peds/", name="LSFD 2"},
		{id=40024, base_id=280, path="models/peds/", name="LSFD 3"},
		{id=40025, base_id=280, path="models/peds/", name="LSFD 4"},
		{id=40026, base_id=280, path="models/peds/", name="LSFD 5"},
		{id=40027, base_id=280, path="models/peds/", name="LSFD 6"},
		{id=40028, base_id=280, path="models/peds/", name="LSFD 7"},
		{id=40029, base_id=280, path="models/peds/", name="LSFD 8"},
		{id=40030, base_id=280, path="models/peds/", name="LSFD 9"},
		{id=40031, base_id=280, path="models/peds/", name="LSFD 10"},
		{id=40032, base_id=280, path="models/peds/", name="LSFD 11"},
		{id=40033, base_id=280, path="models/peds/", name="LSFD 12"},
		{id=40034, base_id=280, path="models/peds/", name="LSFD 13"},
		{id=40035, base_id=280, path="models/peds/", name="LSFD 14"},
		{id=40036, base_id=280, path="models/peds/", name="LSFD 15"},
		{id=40037, base_id=280, path="models/peds/", name="LSFD 16"},
		{id=40038, base_id=280, path="models/peds/", name="LSFD 17"},
		{id=40039, base_id=280, path="models/peds/", name="LSFD 18"},
		{id=40040, base_id=280, path="models/peds/", name="LSFD 19"},
		{id=40041, base_id=280, path="models/peds/", name="LSFD 20"},
		{id=40042, base_id=280, path="models/peds/", name="LSFD 21"},
		{id=40043, base_id=280, path="models/peds/", name="LSFD 22"},
		{id=40044, base_id=280, path="models/peds/", name="LSFD 23"},
		{id=40045, base_id=280, path="models/peds/", name="LSFD 24"},
		{id=40046, base_id=280, path="models/peds/", name="LSFD 25"},
		{id=40047, base_id=280, path="models/peds/", name="LSFD 26"},
		{id=40048, base_id=280, path="models/peds/", name="LSFD 27"},
		{id=40049, base_id=280, path="models/peds/", name="LSFD 28"},
		{id=40050, base_id=280, path="models/peds/", name="LSFD 29"},
		{id=40051, base_id=280, path="models/peds/", name="LSFD 30"},
		{id=40052, base_id=280, path="models/peds/", name="LSFD 31"},
		{id=40053, base_id=280, path="models/peds/", name="LSFD 32"},
		{id=40054, base_id=280, path="models/peds/", name="LSFD 33"},
		{id=40055, base_id=280, path="models/peds/", name="LSFD 34"},
		{id=40056, base_id=280, path="models/peds/", name="LSFD 35"},
		{id=40057, base_id=280, path="models/peds/", name="LSFD 36"},
		{id=40058, base_id=280, path="models/peds/", name="LSFD 37"},
		{id=40059, base_id=280, path="models/peds/", name="LSFD 38"},
		{id=40060, base_id=280, path="models/peds/", name="LSFD 39"},
		{id=40061, base_id=280, path="models/peds/", name="LSFD 40"},
		{id=40062, base_id=280, path="models/peds/", name="LSFD 41"},
		{id=40063, base_id=280, path="models/peds/", name="LSFD 42"},
		{id=40064, base_id=280, path="models/peds/", name="LSFD 43"},
		{id=40065, base_id=280, path="models/peds/", name="LSFD 44"},
		{id=40066, base_id=280, path="models/peds/", name="LSFD 45"},
		{id=40067, base_id=280, path="models/peds/", name="LSFD 46"},
		{id=40068, base_id=280, path="models/peds/", name="LSFD 47"},
		{id=40069, base_id=280, path="models/peds/", name="LSFD 48"},
		{id=40070, base_id=280, path="models/peds/", name="LSFD 49"},
		{id=40071, base_id=280, path="models/peds/", name="Amelie Edwards"},
	},

	vehicle = {
		{id=80001, base_id=477, path="models/vehicles/", name="Toyota Trueno 1987"},
		{id=80002, base_id=490, path="models/vehicles/", name="Ford Excursion 2001"},
		{id=80003, base_id=490, path="models/vehicles/", name="Chevrolet Tahoe 1994"},
		{id=80004, base_id=558, path="models/vehicles/", name="Karin Zircon DX 2011"},
		{id=80005, base_id=475, path="models/vehicles/", name="Declasse Sabre Chumash 2001"},
		{id=80006, base_id=507, path="models/vehicles/", name="Classique 69 Cruiser 1991"},
		{id=80007, base_id=589, path="models/vehicles/", name="Dinka Mizetto 2014"},
		{id=80008, base_id=543, path="models/vehicles/", name="Chevrolett Cheyenne 1973"},
		{id=80009, base_id=558, path="models/vehicles/", name="Bullion Star 2005"},
		{id=80010, base_id=579, path="models/vehicles/", name="Jeep Grand Cherokee 2016"},
		{id=80011, base_id=451, path="models/vehicles/", name="Ferrari 812 Superfast 2017"},
		{id=80012, base_id=566, path="models/vehicles/", name="Cadillac Seville STS 1996"},
		{id=80013, base_id=579, path="models/vehicles/", name="Cadillac Deville 2022"},
		{id=80014, base_id=579, path="models/vehicles/", name="Ford F150 2015"},
		{id=80015, base_id=400, path="models/vehicles/", name="Fiat Toro 2014"},
		{id=80016, base_id=506, path="models/vehicles/", name="BMW M3 2005"},
		{id=80017, base_id=402, path="models/vehicles/", name="Dodge Challenger SRT8 2013"},
		{id=80018, base_id=565, path="models/vehicles/", name="Mercedes Benz 560 1991"},
		{id=80019, base_id=489, path="models/vehicles/", name="Chevrolet Blazer K5 2003"},
		{id=80020, base_id=527, path="models/vehicles/", name="Honda Civic EJ1 1993"},
		{id=80021, base_id=479, path="models/vehicles/", name="Vista Cruiser 1972"},
		{id=80022, base_id=508, path="models/vehicles/", name="Journey Star 2005"},
		{id=80023, base_id=554, path="models/vehicles/", name="Chevrolet Cheyenne 2003"},
		{id=80024, base_id=421, path="models/vehicles/", name="Lincoln Navigator 2018"},
		{id=80025, base_id=579, path="models/vehicles/", name="Ford Explorer 2017"},
		{id=80026, base_id=579, path="models/vehicles/", name="Toyota Hillux 2017"},
		{id=80027, base_id=492, path="models/vehicles/", name="Ford Crown Victoria LTD 1990"},
		{id=80028, base_id=496, path="models/vehicles/", name="AMC Eagle SX4 1982"},
		{id=80029, base_id=475, path="models/vehicles/", name="Dodge Charger 1970"},
		{id=80030, base_id=429, path="models/vehicles/", name="Porsche 911 1969"},
		{id=80031, base_id=475, path="models/vehicles/", name="Ford Mustang 1968"},
		{id=80032, base_id=579, path="models/vehicles/", name="Chevrolet Tahoe 2008"},
		{id=80033, base_id=489, path="models/vehicles/", name="Ford F150 Raptor 2015"},
		{id=80034, base_id=470, path="models/vehicles/", name="Star Gladiator FXT 2018"},
		{id=80035, base_id=579, path="models/vehicles/", name="Range Rover Sport SVR 2018"},
		{id=80036, base_id=400, path="models/vehicles/", name="Lexus LX 470 2016"},
		{id=80037, base_id=550, path="models/vehicles/", name="Toyota Camry 2014"},
		{id=80038, base_id=579, path="models/vehicles/", name="Audi Q8 2017"},
		{id=80039, base_id=480, path="models/vehicles/", name="Mercedes Benz 600 AMG 2016"},
		{id=80040, base_id=490, path="models/vehicles/", name="Chevrolet Silverado 2021"},
		{id=80041, base_id=400, path="models/vehicles/", name="Volkswagen Amarok 2012"},
		{id=80042, base_id=402, path="models/vehicles/", name="Dodge Challenger Hellcat 2015"},
		{id=80043, base_id=596, path="models/vehicles/", name="Ford Crown Victoria Fire & Rescue"},
		{id=80044, base_id=487, path="models/vehicles/", name="Maverick Fire & Rescue"},
		{id=80045, base_id=487, path="models/vehicles/", name="LSPD Maverick 1"},
		{id=80046, base_id=574, path="models/vehicles/", name="Just Pizzas Repartidor 1"},
		{id=80047, base_id=562, path="models/vehicles/", name="Nissan GTR R35 2022"},
        {id=80048, base_id=480, path="models/vehicles/", name="Porsche 911 GTS 2017"},
        {id=80049, base_id=562, path="models/vehicles/", name="Nissan Skyline GTR R34 2002"},
        {id=80050, base_id=502, path="models/vehicles/", name="F1 Competition 2018"},
	},

	object = {	
		{id=690001, base_id=1337, path={dff="models/weapons/fnfal.dff", txd="models/weapons/fnfal.txd", col="models/weapons/fnfal.col"}, name="FN Fal"},
		
		{id=690002, base_id=1337, path={dff="models/weapons/ak47.dff", txd="models/weapons/ak47.txd", col="models/weapons/ak47.col"}, name="AK47 Default"},
		{id=690003, base_id=1337, path={dff="models/weapons/m4.dff", txd="models/weapons/m4.txd", col="models/weapons/m4.col"}, name="M4 Default"},
		{id=690004, base_id=1337, path={dff="models/weapons/colt45.dff", txd="models/weapons/colt45.txd", col="models/weapons/colt45.col"}, name="Colt 45 Default"},
		{id=690005, base_id=1337, path={dff="models/weapons/silenced.dff", txd="models/weapons/silenced.txd", col="models/weapons/silenced.col"}, name="Colt 45 Default"},
		{id=690006, base_id=1337, path={dff="models/weapons/desert_eagle.dff", txd="models/weapons/desert_eagle.txd", col="models/weapons/desert_eagle.col"}, name="Deagle Default"},
		{id=690007, base_id=1337, path={dff="models/weapons/chromegun.dff", txd="models/weapons/chromegun.txd", col="models/weapons/chromegun.col"}, name="Shotgun Default"},
		{id=690008, base_id=1337, path={dff="models/weapons/sawnoff.dff", txd="models/weapons/sawnoff.txd", col="models/weapons/sawnoff.col"}, name="Sawnoff Default"},
		{id=690009, base_id=1337, path={dff="models/weapons/shotgspa.dff", txd="models/weapons/shotgspa.txd", col="models/weapons/shotgspa.col"}, name="Combat Shotgun Default"},
		{id=690010, base_id=1337, path={dff="models/weapons/micro_uzi.dff", txd="models/weapons/micro_uzi.txd", col="models/weapons/micro_uzi.col"}, name="Uzi Default"},
		{id=690011, base_id=1337, path={dff="models/weapons/mp5lng.dff", txd="models/weapons/mp5lng.txd", col="models/weapons/mp5lng.col"}, name="MP5 Default"},
		{id=690012, base_id=1337, path={dff="models/weapons/tec9.dff", txd="models/weapons/tec9.txd", col="models/weapons/tec9.col"}, name="TEC 9 Default"},
		{id=690013, base_id=1337, path={dff="models/weapons/cuntgun.dff", txd="models/weapons/cuntgun.txd", col="models/weapons/cuntgun.col"}, name="Rifle Default"},
		{id=690014, base_id=1337, path={dff="models/weapons/sniper.dff", txd="models/weapons/sniper.txd", col="models/weapons/sniper.col"}, name="Sniper Default"},
		{id=690015, base_id=1337, path={dff="models/weapons/ar15black.dff", txd="models/weapons/ar15black.txd", col="models/weapons/ar15black.col"}, name="AR-15 Black"},
		
		{id=690016, base_id=1337, path={dff="models/weapons/sks.dff", txd="models/weapons/sks.txd", col="models/weapons/sks.col"}, name="SKS"},
		
		{id=690017, base_id=1337, path={dff="models/weapons/fireex.dff", txd="models/weapons/fireex.txd", col="models/weapons/fireex.col"}, name="Fire Extinguisher"},
		{id=690018, base_id=1337, path={dff="models/weapons/spraycan.dff", txd="models/weapons/spraycan.txd", col="models/weapons/spraycan.col"}, name="Spray Can"},
		{id=690019, base_id=1337, path={dff="models/weapons/poolcue.dff", txd="models/weapons/poolcue.txd", col="models/weapons/poolcue.col"}, name="Pool Cue"},
		{id=690020, base_id=1337, path={dff="models/weapons/golfclub.dff", txd="models/weapons/golfclub.txd", col="models/weapons/golfclub.col"}, name="Golf Club"},
		{id=690021, base_id=1337, path={dff="models/weapons/roses.dff", txd="models/weapons/roses.txd", col="models/weapons/roses.col"}, name="Roses"},
		{id=690022, base_id=1337, path={dff="models/weapons/camera.dff", txd="models/weapons/camera.txd", col="models/weapons/camera.col"}, name="Camera"},
		{id=690023, base_id=1337, path={dff="models/weapons/cane.dff", txd="models/weapons/cane.txd", col="models/weapons/cane.col"}, name="Cane"},
		{id=690024, base_id=1337, path={dff="models/weapons/sextoy1.dff", txd="models/weapons/sextoy1.txd", col="models/weapons/sextoy1.col"}, name="Sex Toy 1"},
		{id=690025, base_id=1337, path={dff="models/weapons/sextoy2.dff", txd="models/weapons/sextoy2.txd", col="models/weapons/sextoy2.col"}, name="Sex Toy 2"},
		{id=690026, base_id=1337, path={dff="models/weapons/sextoy3.dff", txd="models/weapons/sextoy3.txd", col="models/weapons/sextoy3.col"}, name="Sex Toy 3"},
		{id=690027, base_id=1337, path={dff="models/weapons/baseballbat.dff", txd="models/weapons/baseballbat.txd", col="models/weapons/baseballbat.col"}, name="Baseball Bat"},
		{id=690028, base_id=1337, path={dff="models/weapons/combatknife.dff", txd="models/weapons/combatknife.txd", col="models/weapons/combatknife.col"}, name="Combat Knife"},
		{id=690029, base_id=1337, path={dff="models/weapons/policebaton.dff", txd="models/weapons/policebaton.txd", col="models/weapons/policebaton.col"}, name="Police Baton"},
		{id=690030, base_id=1337, path={dff="models/weapons/katana.dff", txd="models/weapons/katana.txd", col="models/weapons/katana.col"}, name="Katana"},
		{id=690031, base_id=1337, path={dff="models/weapons/spade.dff", txd="models/weapons/spade.txd", col="models/weapons/spade.col"}, name="Spade"},
		{id=690032, base_id=1337, path={dff="models/weapons/chainsaw.dff", txd="models/weapons/chainsaw.txd", col="models/weapons/chainsaw.col"}, name="Chainsaw"},
		{id=690033, base_id=1337, path={dff="models/weapons/brassknuckles.dff", txd="models/weapons/brassknuckles.txd", col="models/weapons/brassknuckles.col"}, name="Brass Knuckles"},
		
		{id=20001, base_id=1337, path=vehiclePartsModsFolder, name="Push Bar PD"},
		{id=20002, base_id=1337, path=vehiclePartsModsFolder, name="Bush Guard"},
		{id=20003, base_id=1337, path=vehiclePartsModsFolder, name="Pickup Roll Bar"},
		{id=20004, base_id=1337, path=vehiclePartsModsFolder, name="4x4 Snorkel"},
		{id=20005, base_id=1337, path=vehiclePartsModsFolder, name="4x4 Spare Wheel"},
		{id=20006, base_id=1337, path=vehiclePartsModsFolder, name="Tow Hitch"},
		{id=20007, base_id=1337, path=vehiclePartsModsFolder, name="Winch Bumper"},
		{id=20008, base_id=1337, path=vehiclePartsModsFolder, name="Pizza Box"},
		{id=20009, base_id=1337, path=vehiclePartsModsFolder, name="Mounted Winch"},
		
		{id=50001, base_id=1337, path={dff="models/objects/enginehoist.dff", txd="models/objects/enginehoist.txd", col="models/objects/enginehoist.col"}, name="Engine Hoist"},
		{id=50002, base_id=1337, path={dff="models/objects/blindfold.dff", txd="models/objects/blindfold.txd", col="models/objects/blindfold.col"}, name="Blindfold"},
		{id=50003, base_id=1337, path={dff="models/objects/handcuffs.dff", txd="models/objects/handcuffs.txd", col="models/objects/handcuffs.col"}, name="Handcuffs"},
		{id=50004, base_id=1337, path={dff="models/objects/rope.dff", txd="models/objects/rope.txd", col="models/objects/rope.col"}, name="Rope Restraint"},
		{id=50005, base_id=1337, path={dff="models/objects/lcdsign.dff", txd="models/objects/lcdsign.txd", col="models/objects/lcdsign.col"}, name="LCD Sign"},
		{id=50006, base_id=1337, path={dff="models/objects/winch.dff", txd="models/objects/winch.txd", col="models/objects/winch.col"}, name="Winch"},
		{id=50007, base_id=1337, path={dff="models/objects/drone.dff", txd="models/objects/drone.txd", col="models/objects/drone.col"}, name="Drone"},
		{id=50008, base_id=1337, path={dff="models/objects/droneremote.dff", txd="models/objects/droneremote.txd", col="models/objects/droneremote.col"}, name="Drone Remote"},
		{id=50009, base_id=1337, path={dff="models/objects/ramps.dff", txd="models/objects/ramps.txd", col="models/objects/ramps.col"}, name="Veh Lift Ramps"},
		{id=50010, base_id=1337, path={dff="models/objects/liftposts.dff", txd="models/objects/liftposts.txd", col="models/objects/liftposts.col"}, name="Veh Lift Frame"},
		{id=50011, base_id=1337, path={dff="models/objects/pot.dff", txd="models/objects/pot.txd", col="models/objects/pot.col"}, name="Pot"},
		{id=50012, base_id=1337, path={dff="models/objects/marijuana.dff", txd="models/objects/marijuana.txd", col="models/objects/marijuana.col"}, name="Marijuana"},
		{id=50013, base_id=1337, path={dff="models/objects/marijuanabudded.dff", txd="models/objects/marijuanabudded.txd", col="models/objects/marijuanabudded.col"}, name="Marijuana Budded"},
		{id=50014, base_id=1337, path={dff="models/objects/growlight.dff", txd="models/objects/growlight.txd", col="models/objects/growlight.col"}, name="Grow Light"},
		{id=50015, base_id=1337, path={dff="models/objects/jetwashgun.dff", txd="models/objects/jetwashgun.txd", col="models/objects/jetwashgun.col"}, name="Jetwash Gun"},
		{id=50016, base_id=1337, path={dff="models/objects/jetwashmachine.dff", txd="models/objects/jetwashmachine.txd", col="models/objects/jetwashmachine.col"}, name="Jetwash Machine"},
		{id=50017, base_id=1337, path={dff="models/objects/escooterrental.dff", txd="models/objects/escooterrental.txd", col="models/objects/escooterrental.col"}, name="Escooter Rental"},
		{id=50018, base_id=1337, path={dff="models/objects/switchbox.dff", txd="models/objects/switchbox.txd", col="models/objects/switchbox.col"}, name="Hydro Switch Box"},
		{id=50019, base_id=1337, path={dff="models/objects/punchbag.dff", txd="models/objects/punchbag.txd", col="models/objects/punchbag.col"}, name="Punch Bag"},
		{id=50020, base_id=1337, path={dff="models/objects/punchmachine.dff", txd="models/objects/punchmachine.txd", col="models/objects/punchmachine.col"}, name="Punch Machine"},
		{id=50021, base_id=1337, path={dff="models/objects/wheelclamp.dff", txd="models/objects/wheelclamp.txd", col="models/objects/wheelclamp.col"}, name="Wheel Clamp"},
		{id=50022, base_id=1337, path={dff="models/objects/bikerhelmet.dff", txd="models/objects/bikerhelmet.txd", col="models/objects/bikerhelmet.col"}, name="Biker Helmet"},
		{id=50023, base_id=1337, path={dff="models/objects/dufflebag.dff", txd="models/objects/dufflebag.txd", col="models/objects/dufflebag.col"}, name="Dufflebag"},
		{id=50024, base_id=1337, path={dff="models/objects/fullfacehelmet.dff", txd="models/objects/fullfacehelmet.txd", col="models/objects/fullfacehelmet.col"}, name="Full Face Helmet"},
		{id=50025, base_id=1337, path={dff="models/objects/gasmask.dff", txd="models/objects/gasmask.txd", col="models/objects/gasmask.col"}, name="Gas Mask"},
		{id=50026, base_id=1337, path={dff="models/objects/motoxhelmet.dff", txd="models/objects/motoxhelmet.txd", col="models/objects/motoxhelmet.col"}, name="Moto X Helmet"},
		{id=50027, base_id=1337, path={dff="models/objects/kevlar.dff", txd="models/objects/kevlar.txd", col="models/objects/kevlar.col"}, name="Kevlar Vest"},
		{id=50028, base_id=1337, path={dff="models/objects/rod.dff", txd="models/objects/rod.txd", col="models/objects/rod.col"}, name="Fishing Rod"},
		{id=50029, base_id=1337, path={dff="models/objects/balloon.dff", txd="models/objects/balloon.txd", col="models/objects/balloon.col"}, name="Balloon"},
		{id=50030, base_id=1337, path={dff="models/objects/scubaflipl.dff", txd="models/objects/scubaflipl.txd", col="models/objects/scubaflipl.col"}, name="Flipper L"},
		{id=50031, base_id=1337, path={dff="models/objects/scubaflipr.dff", txd="models/objects/scubaflipr.txd", col="models/objects/scubaflipr.col"}, name="Flipper R"},
		{id=50032, base_id=1337, path={dff="models/objects/scubagoggles.dff", txd="models/objects/scubagoggles.txd", col="models/objects/scubagoggles.col"}, name="Scuba Goggles"},
		{id=50033, base_id=1337, path={dff="models/objects/scubasnorkel.dff", txd="models/objects/scubasnorkel.txd", col="models/objects/scubasnorkel.col"}, name="Scuba Snorkel"},
		{id=50034, base_id=1337, path={dff="models/objects/scubatank.dff", txd="models/objects/scubatank.txd", col="models/objects/scubatank.col"}, name="Scuba Tank"},
		{id=50035, base_id=1337, path={dff="models/objects/fishingfloat.dff", txd="models/objects/fishingfloat.txd", col="models/objects/fishingfloat.col"}, name="Fishing Float"},
		{id=50036, base_id=1337, path={dff="models/objects/lightsleft.dff", txd="models/objects/lightsleft.txd", col="models/objects/lightsleft.col"}, name="Drag Light Left"},
		{id=50037, base_id=1337, path={dff="models/objects/lightsright.dff", txd="models/objects/lightsright.txd", col="models/objects/lightsright.col"}, name="Drag Light Right"},
		{id=50038, base_id=1337, path={dff="models/objects/lightstree.dff", txd="models/objects/lightstree.txd", col="models/objects/lightstree.col"}, name="Drag Light Tree"},
		{id=50039, base_id=1337, path={dff="models/objects/towingimpound.dff", txd="models/objects/towingimpound.txd", col="models/objects/towingimpound.col"}, name="Towing Impound Interior"},
		{id=50040, base_id=1337, path={dff="models/objects/pickaxe.dff", txd="models/objects/pickaxe.txd", col="models/objects/pickaxe.col"}, name="Pickaxe"},
		
		{id=130001, base_id=1942, path={dff=wheelModsFolder.."130001.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130001.col"}, name="3 Spokes"},
		{id=130002, base_id=1942, path={dff=wheelModsFolder.."130002.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130002.col"}, name="5 Spokes"},
		{id=130003, base_id=1942, path={dff=wheelModsFolder.."130003.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130003.col"}, name="5 Spokes 2"},
		{id=130004, base_id=1942, path={dff=wheelModsFolder.."130004.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130004.col"}, name="Multispokes 1"},
		{id=130005, base_id=1942, path={dff=wheelModsFolder.."130005.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130005.col"}, name="Multispokes 2"},
		{id=130006, base_id=1942, path={dff=wheelModsFolder.."130006.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130006.col"}, name="10 Spokes 1"},
		{id=130007, base_id=1942, path={dff=wheelModsFolder.."130007.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130007.col"}, name="10 Spokes 2 Gold"},
		{id=130008, base_id=1942, path={dff=wheelModsFolder.."130008.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130008.col"}, name="Radioactive"},
		{id=130009, base_id=1942, path={dff=wheelModsFolder.."130009.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130009.col"}, name="5 Spoke Dish"},
		{id=130010, base_id=1942, path={dff=wheelModsFolder.."130010.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130010.col"}, name="Twists 1"},
		{id=130011, base_id=1942, path={dff=wheelModsFolder.."130011.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130011.col"}, name="Wires 1"},
		{id=130012, base_id=1942, path={dff=wheelModsFolder.."130012.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130012.col"}, name="Wires 2"},
		{id=130013, base_id=1942, path={dff=wheelModsFolder.."130013.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130013.col"}, name="Wires 3"},
		{id=130014, base_id=1942, path={dff=wheelModsFolder.."130014.dff", txd=wheelModsFolder.."UG2.txd", col=wheelModsFolder.."130014.col"}, name="Drag Front 1"},
		{id=130015, base_id=1942, path={dff=wheelModsFolder.."130015.dff", txd=wheelModsFolder.."sanchezsm.txd", col=wheelModsFolder.."130015.col"}, name="Sanchez Sm Front"},
		{id=130016, base_id=1942, path={dff=wheelModsFolder.."130016.dff", txd=wheelModsFolder.."sanchezsm.txd", col=wheelModsFolder.."130016.col"}, name="Sanchez Sm Rear"},
		{id=130017, base_id=1942, path={dff=wheelModsFolder.."130017.dff", txd=wheelModsFolder.."turbinebike.txd", col=wheelModsFolder.."130017.col"}, name="Turbine Bike Front"},
		{id=130018, base_id=1942, path={dff=wheelModsFolder.."130018.dff", txd=wheelModsFolder.."turbinebike.txd", col=wheelModsFolder.."130018.col"}, name="Turbine Bike Rear"},
		{id=130019, base_id=1942, path={dff=wheelModsFolder.."130019.dff", txd=wheelModsFolder.."vehicle.txd", col=wheelModsFolder.."130019.col"}, name="Aero Magnum"},
		{id=130020, base_id=1942, path={dff=wheelModsFolder.."130020.dff", txd=wheelModsFolder.."vehicle.txd", col=wheelModsFolder.."130020.col"}, name="BBS"},
		{id=130021, base_id=1942, path={dff=wheelModsFolder.."130021.dff", txd=wheelModsFolder.."vehicle.txd", col=wheelModsFolder.."130021.col"}, name="Silver Watanbe"},
		{id=130022, base_id=1942, path={dff=wheelModsFolder.."130022.dff", txd=wheelModsFolder.."vehicle.txd", col=wheelModsFolder.."130022.col"}, name="Black Watanbe"},
		{id=130023, base_id=1942, path={dff=wheelModsFolder.."130023.dff", txd=wheelModsFolder.."vehicle.txd", col=wheelModsFolder.."130023.col"}, name="Gold Watanbe"},
		{id=130024, base_id=1942, path={dff=wheelModsFolder.."130024.dff", txd=wheelModsFolder.."130024.txd", col=wheelModsFolder.."130024.col"}, name="Drag Rear Wheel"},
		{id=130025, base_id=1942, path={dff=wheelModsFolder.."130025.dff", txd=wheelModsFolder.."130025.txd", col=wheelModsFolder.."130025.col"}, name="Offroad Wheel"},
	},
}
