addEventHandler( "onVehicleEnter", getRootElement( ),
	function( player )
		if exports.global:hasItem(source, 84) then
			setTimer(function(player)
				exports.hud:sendBottomNotification(player, "Radar Detector", "This vehicle is fitted with a Radar Detector, use /togglecradar to toggle it.")
				
				triggerClientEvent(player, "enablePoliceRadar", player)
			end, 1000, 1, player)
		end
	end
)