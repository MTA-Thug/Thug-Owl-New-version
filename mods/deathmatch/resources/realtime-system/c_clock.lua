function updateHudClock()
	-- 			watch											cellphone                                      PDA
	if exports.global:hasItem(localPlayer, 17) or exports.global:hasItem(localPlayer, 2) or exports.global:hasItem(localPlayer, 96) or not getPedOccupiedVehicle(localPlayer) == false then
		showPlayerHudComponent("clock", true)
	else
		showPlayerHudComponent("clock", false)
	end
end
addEvent ( "updateHudClock", true )
addEventHandler ( "updateHudClock", root, updateHudClock )
