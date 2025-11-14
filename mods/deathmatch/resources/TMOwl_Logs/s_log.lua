-- annoyingly, this doesn't work.
--[[addEventHandler("onResourceStop", resourceRoot,
    function(res)
        if getResourceName(res) ~= ""..exports["global"]:getServerShortName().."Logs" then
			stopResource(res)
			
			renameResource(getResourceName(res), ""..exports["global"]:getServerShortName().."Logs")
			
			print("Automatically renamed server log resource to '"..exports["global"]:getServerShortName().."Logs'")
		end
    end
)]]