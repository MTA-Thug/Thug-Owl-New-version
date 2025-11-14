local function initScript()	
	addEvent("onDriftEnd",true)
	
	setElementData(resourceRoot, "drifting:open", true, true) -- replace this with a "element" and use getElementsByType("motorsports")[1]
end
addEventHandler("onResourceStart",resourceRoot,initScript)