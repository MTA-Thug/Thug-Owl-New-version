-- Created by Nando 24/12/2022

local sx,sy = guiGetScreenSize()

function showByeMsg()
	addEventHandler( "onClientRender", root, drawByeMsg)
end
addEvent("shutdown:byemsg", true)
addEventHandler("shutdown:byemsg", resourceRoot, showByeMsg)


function drawByeMsg()
	dxDrawText("Server will now restart. See you soon!", 0,0, sx,sy, "0xff00ff00", 2, "default-bold", "center", "center", false,false, true)
end