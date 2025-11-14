staffTitles = exports.integration:getStaffTitles()

function killTimerIfExisted(timer)
	if isTimer(timer) then
		killTimer(timer)
	end
end

function canPlayerAccessStaffManager(thePlayer)
	if exports["integration"]:isPlayerHeadAdmin(thePlayer) then return true end
	return false
end