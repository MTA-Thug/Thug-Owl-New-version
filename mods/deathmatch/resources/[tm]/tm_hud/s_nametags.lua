function checkRestartRes(res)
	local resName = getResourceName(res)
	
	if resName == "global" or resName == "dgs" then
		if resName == "dgs" then
			setTimer(function()
				outputDebugString("Restarting Nametags")
				restartResource(getResourceFromName("tm_hud"))
			end, 5000, 1)
		else
			outputDebugString("Restarting Nametags")
			restartResource(getResourceFromName("tm_hud"))
		end
	end
end
addEventHandler("onResourceStart", root, checkRestartRes)