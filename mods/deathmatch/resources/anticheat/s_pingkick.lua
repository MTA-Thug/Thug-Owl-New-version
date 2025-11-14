local pingKickEnabled = true

if pingKickEnabled then
	local pingWarnings = {}
	local maxPing = 2500
	local maxPingWarnings = 3

	function checkPlayerPings()
		local players = getElementsByType("player")
		for k, player in pairs(players) do
			local ping = getPlayerPing(player)
			
			if ping > maxPing then 
				givePlayerPingWarning(player, ping)
			end
		end
		
		setTimer(checkPlayerPings, 5000, 1)
	end
	addEventHandler("onResourceStart", resourceRoot, checkPlayerPings)

	function givePlayerPingWarning(thePlayer, ping)
		-- player already had one
		if pingWarnings[thePlayer] then
			if pingWarnings[thePlayer] + 1 == maxPingWarnings then
				kickPlayer(thePlayer, "Kicked for high ping.")
				
				-- add send to admins
			else
				pingWarnings[thePlayer] = pingWarnings[thePlayer] + 1
			end
		else
			pingWarnings[thePlayer] = 1
		end
		
		if pingWarnings[thePlayer] == 1 then
			exports.hud:sendBottomNotification(thePlayer, "Ping Warning", "You have received your first warning for your ping("..ping.."ms), this is warning 1 of "..maxPingWarnings..".")
		else
			exports.hud:sendBottomNotification(thePlayer, "Ping Warning", "You have received a warning for your ping("..ping.."ms), this is warning "..pingWarnings[thePlayer].." of "..maxPingWarnings..".")
		end
	end
end