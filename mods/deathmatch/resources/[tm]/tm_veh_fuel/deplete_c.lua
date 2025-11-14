--[[
* ***********************************************************************************************************************


* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

function syncFuel(ifuel, battery_)
	if ifuel then
		setElementData( source, 'fuel', ifuel, false )
	end
	if battery_ then
		setElementData( source, 'battery', battery_, false )
	end
end
addEvent( "syncFuel", true )
addEventHandler( "syncFuel" , root, syncFuel)