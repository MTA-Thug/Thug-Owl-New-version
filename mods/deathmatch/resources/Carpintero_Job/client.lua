function centerWindow (center_window)
    local screenW, screenH = guiGetScreenSize()
    local windowW, windowH = guiGetSize(center_window, false)
    local x, y = (screenW - windowW)/2,(screenH - windowH)/2
    guiSetPosition(center_window, x, y, false)
end

jobpick = createPickup(2387.85, -1315.19, 24.92,3,1210)
setElementInterior(jobpick,0)
setElementDimension(jobpick,0)

function dxDrawTextOnElement(TheElement,text,height,distance,R,G,B,alpha,size,font,...)
    local x, y, z = getElementPosition(jobpick)
    local x2, y2, z2 = getCameraMatrix()
    local distance = distance or 20
    local height = height or 1

    if (isLineOfSightClear(x, y, z+2, x2, y2, z2, ...)) then
        local sx, sy = getScreenFromWorldPosition(x, y, z+height)
        if(sx) and (sy) then
            local distanceBetweenPoints = getDistanceBetweenPoints3D(x, y, z, x2, y2, z2)
            if(distanceBetweenPoints < distance) then
                dxDrawText(text, sx+2, sy+2, sx, sy, tocolor(R or 255, G or 255, B or 255, alpha or 255), (size or 1)-(distanceBetweenPoints / distance), font or "arial", "center", "center")
            end
        end
    end
end

addEventHandler("onClientRender", getRootElement(), 
function ()
  dxDrawTextOnElement(jobpick,"Trabajo de Carpintero",0,20,65,197,35,255,1.5,"default")
end)



function openJobWindow(source)
	if source == localPlayer and getElementType(source) == "player" then
		local job = getElementData(localPlayer,"worldjob")
		if job == true then
			if getElementData(source,"part") == false then
				if getElementData(source,"weapon") == false then
					guiSetVisible(jobquitwindow,true)
					showCursor(true)
				else
					outputChatBox("Primero completa tu trabajo !",200,0,0)
				end
			else
				outputChatBox("Primero completa tu trabajo !",200,0,0)
			end
		elseif job == false then
			guiSetVisible(jobjoinwindow,true)
			showCursor(true)
		end
	end
end
addEventHandler("onClientPickupHit",jobpick,openJobWindow)

jobjoinwindow = guiCreateWindow(0,0,0.40,0.4,"Trabajo de carpintero",true)
guiWindowSetMovable(jobjoinwindow,false)
guiWindowSetSizable(jobjoinwindow,false)
guiSetVisible(jobjoinwindow,false)
centerWindow(jobjoinwindow)
joinlabel = guiCreateLabel(0.03,0.145,1.2,0.9,"Buenas este es el trabajo de carpintero , ve por unos troncos y fabrica!",true,jobjoinwindow)
guiSetFont(joinlabel, "default-bold-small")

closejoinwindow = guiCreateButton(0.65,0.80,0.3,0.2,"Cerrar",true,jobjoinwindow)
guiSetFont(closejoinwindow,"default-bold-small")
guiSetProperty(closejoinwindow, "NormalTextColour", "FF1050FE")

joinjobbutton = guiCreateButton(0.05,0.80,0.3,0.2,"Aceptar",true,jobjoinwindow)
guiSetFont(joinjobbutton,"default-bold-small")
guiSetProperty(joinjobbutton, "NormalTextColour", "FF0024FE")


function closeJoinWindow(button)
	if button == "left" then
		if source == closejoinwindow then
			if guiGetVisible(jobjoinwindow) == true then
				guiSetVisible(jobjoinwindow,false)
				showCursor(false)
			end
		end
	end
end
addEventHandler("onClientGUIClick",closejoinwindow,closeJoinWindow)

function joinJob(button)
	if button == "left" then
		if source == joinjobbutton then
			setElementData(localPlayer,"worldjob",true)
			toggleControl("fire",false)
			toggleControl("sprint",false)
			toggleControl("next_weapon",false)
			toggleControl("previous_weapon",false)
			outputChatBox("Ve a hacer unas sillas y gana dinero!",0,200,0)
			guiSetVisible(jobjoinwindow,false)
			showCursor(false)
		end
	end
end
addEventHandler("onClientGUIClick",joinjobbutton,joinJob)

jobquitwindow = guiCreateWindow(0,0,0.3,0.1,"Trabajo de Carpintero",true)
guiWindowSetMovable(jobquitwindow,false)
guiWindowSetSizable(jobquitwindow,false)
guiSetVisible(jobquitwindow,false)
centerWindow(jobquitwindow)

quitlabel = guiCreateLabel(0.1,0.325,0.9,0.5,"¿Quieres irte?",true,jobquitwindow)
guiSetFont(quitlabel, "default-bold-small")

closequitwindow = guiCreateButton(0.65,0.65,0.3,0.3,"No",true,jobquitwindow)
guiSetFont(closequitwindow, "default-bold-small")
guiSetProperty(closequitwindow, "NormalTextColour", "FF0024FE")

quitjobbutton = guiCreateButton(0.05,0.65,0.3,0.3,"Si",true,jobquitwindow)
guiSetFont(quitjobbutton, "default-bold-small")
guiSetProperty(quitjobbutton, "NormalTextColour", "FF0024FE")

function closeQuitWindow(button)
	if button == "left" then
		if source == closequitwindow then
			if guiGetVisible(jobquitwindow) == true then
				guiSetVisible(jobquitwindow,false)
				showCursor(false)
			end
		end
	end
end
addEventHandler("onClientGUIClick",closequitwindow,closeQuitWindow)

function quitJob(button)
	if button == "left" then
		if source == quitjobbutton then
			if getElementData(localPlayer,"worldjob") == true then
				triggerServerEvent("onPlayerQuitJob",localPlayer,localPlayer)
				triggerServerEvent("giveJobMoney",localPlayer,localPlayer)
				guiSetVisible(jobquitwindow,false)
				showCursor(false)
			else
				outputChatBox("No trabajas en este trabajo para dejarlo!",200,0,0)
			end
		end
	end
end
addEventHandler("onClientGUIClick",quitjobbutton,quitJob)

cashpick = createPickup(2394.30, -1318.50, 25.46,3,1274)
setElementInterior(cashpick,0)
setElementDimension(cashpick,0)

cashwindow = guiCreateWindow(0,0,0.2,0.20,"Sillas vendidas",true)
guiWindowSetMovable(cashwindow,false)
guiWindowSetSizable(cashwindow,false)
guiSetVisible(cashwindow,false)
centerWindow(cashwindow)

cashlabel = guiCreateLabel(0.07,0.15,1,1,"",true,cashwindow)
guiSetFont(cashlabel, "default-bold-small")

takecashwindow = guiCreateButton(0.05,0.77,0.35,0.17,"Cobrar ",true,cashwindow)
guiSetFont(takecashwindow, "default-bold-small")

closecashwindow = guiCreateButton(0.6,0.77,0.35,0.17,"Close",true,cashwindow)
guiSetFont(closecashwindow, "default-bold-small")

function openCashWindow(source)
	if source == localPlayer and getElementType(source) == "player" then
		if getElementData(source,"worldjob") == true then
			if getElementData(source,"jobmoney") >= 20 then
				if guiGetVisible(cashwindow) == false then
					guiSetText ( cashlabel,"Total Ganado : ["..getElementData(localPlayer,"jobmoney").."$]")
					guiSetVisible(cashwindow,true)
					showCursor(true)
				end
			else
				outputChatBox("No obtienes dinero!",200,0,0)
			end
		else
			outputChatBox("No eres carpintero!",200,0,0)
		end
	end
end
addEventHandler("onClientPickupHit",cashpick,openCashWindow)

function closeCashWindow(button)
	if button == "left" then
		if source == closecashwindow then
			if guiGetVisible(cashwindow) == true then
				guiSetVisible(cashwindow,false)
				showCursor(false)
			end
		end
	end
end
addEventHandler("onClientGUIClick",closecashwindow,closeCashWindow)

function giveMeCash(button)
	if button == "left" then
		if source == takecashwindow then
			triggerServerEvent("giveJobMoney",localPlayer,localPlayer)
			guiSetVisible(cashwindow,false)
			showCursor(false)
		end
	end
end
addEventHandler("onClientGUIClick",takecashwindow,giveMeCash)

Works_Job_Enter = createPickup(-751.2705078125, -511.41796875, -26.651079177856,3,1318,10)
--CreateBlipAttachedTo(Works_Job_Enter,47)

function onClientLeaveEnterWorksJoblLSPickup(source)
	if (source == localPlayer and getElementType(source) == "player" and not isPedInVehicle(source)) then
		toggleControl("enter_exit",true)
		unbindKey("F","down",WorksJobEnterDoor)
	end
end
addEventHandler("onClientPickupLeave",Works_Job_Enter,onClientLeaveEnterWorksJoblLSPickup)

function onClientHitEnterWorksJobPickup(source)
	if (source == localPlayer and getElementType(source) == "player" and not isPedInVehicle(source)) then
		toggleControl("enter_exit",false)
		triggerServerEvent("WorksJobEnterDoor",localPlayer,localPlayer)
	end
end
addEventHandler("onClientPickupHit",Works_Job_Enter,onClientHitEnterWorksJobPickup)

function WorksJobEnterDoor()
	triggerServerEvent("WorksJobEnterDoor",localPlayer,localPlayer)
end

Works_Job_Exit = createPickup(-751.2705078125, -511.41796875, -26.651079177856,3,1318,10)
setElementInterior(Works_Job_Exit,2)
setElementDimension(Works_Job_Exit,1)

function onClientHitExitWorksJobPickup(source)
	if (source == localPlayer and getElementType(source) == "player" and not isPedInVehicle(source)) then
		triggerServerEvent("WorksJobExitDoor",localPlayer,localPlayer)
	end
end
addEventHandler("onClientPickupHit",Works_Job_Exit,onClientHitExitWorksJobPickup)

function onClientLeaveExitWorksJobPickup(source)
	if (source == localPlayer and getElementType(source) == "player" and not isPedInVehicle(source)) then
		toggleControl("enter_exit",true)
		unbindKey("F","down",WorksJobExitDoor)
	end
end
addEventHandler("onClientPickupLeave",Works_Job_Exit,onClientLeaveExitWorksJobPickup)

function WorksJobExitDoor()
	triggerServerEvent("WorksJobExitDoor",localPlayer,localPlayer)
end

function renderJobName()
	if isElement(Works_Job_Enter) then
		local cx,cy,cz = getCameraMatrix()
		local px,py,pz = getElementPosition(Works_Job_Enter)
		local distance = getDistanceBetweenPoints3D(cx,cy,cz,px,py,pz)
		local posx,posy = getScreenFromWorldPosition(px,py,pz+0.025*distance+0.40)
		if posx and distance <= 15 then
			dxDrawBorderedText("Fabrica de armas",posx-(0.5),posy-(20),posx-(0.5),posy-(20),tocolor(255,175,0,255),1,1,"default-bold","center","top",false,false,false)
		end
	end
end
addEventHandler("onClientHUDRender",root,renderJobName)

function renderJobNameExit()
	if isElement(Works_Job_Exit) then
		local cx,cy,cz = getCameraMatrix()
		local px,py,pz = getElementPosition(Works_Job_Exit)
		local distance = getDistanceBetweenPoints3D(cx,cy,cz,px,py,pz)
		local posx,posy = getScreenFromWorldPosition(px,py,pz+0.025*distance+0.40)
		if posx and distance <= 15 then
			dxDrawBorderedText("Fabrica de armas",posx-(0.5),posy-(20),posx-(0.5),posy-(20),tocolor(255,175,0,255),1,1,"default-bold","center","top",false,false,false)
		end
	end
end
addEventHandler("onClientHUDRender",root,renderJobNameExit)

function dxDrawBorderedText(text,left,top,right,bottom,color,scale,outlinesize,font,alignX,alignY,clip,wordBreak,postGUI,colorCoded)
	local outlinesize = math.min(scale,outlinesize)
	if outlinesize > 0 then
		for offsetX=-outlinesize,outlinesize,outlinesize do
			for offsetY=-outlinesize,outlinesize,outlinesize do
				if not (offsetX == 0 and offsetY == 0) then
					dxDrawText(text:gsub("#%x%x%x%x%x%x",""), left+offsetX, top+offsetY, right+offsetX, bottom+offsetY, tocolor(0, 0, 0, 255), scale, font, alignX, alignY, clip, wordBreak, postGUI)
				end
			end
		end
	end
	dxDrawText(text, left, top, right, bottom, color, scale, font, alignX, alignY, clip, wordBreak, postGUI, colorCoded)
end