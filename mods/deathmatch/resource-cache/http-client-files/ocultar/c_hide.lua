local hideKey = "F9"
local hideALL = false
local sx, sy = guiGetScreenSize()
local screen = dxCreateScreenSource ( sx, sy ) 
bindKey ( hideKey, "down", function()
    if hideALL then
        showChat ( true ) 		
		hideALL = false
	else
	   showChat ( false ) 
	   hideALL = true
	end
end)
addEventHandler( "onClientRender", root, function()
	if hideALL then
		dxUpdateScreenSource( screen )                  
		dxDrawImage( 0,  0,  sx, sy, screen )      
	end
end)