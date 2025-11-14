boxes = {}
obj = {
	{2578.4,-1289.9513,1044.1250},
	{2522.9,-1286.0757,1054.6406},
}
markers = {
	{2403.06, -1308.89, 25.37},
	{2402.87, -1306.87, 25.37},
	{2019.1014404297, -1907.4245605469, 13.546875},
	{2017.1531982422, -1909.2766113281, 13.546875},
	{2014.9860839844, -1911.34375, 13.546875},
	{2014.484375, -1913.2729492188, 13.546875},
	{2022.2890625, -1904.6707763672, 13.546875},
	{2019.900390625, -1906.6735839844, 13.546875},
}
jobmarkers = {
	{2401.28, -1293.99, 25.39},
	{2401.28, -1293.99, 25.39},
}

checkm = false

centerMarker = createMarker(2387.68, -1310.90, 25.15,"cylinder",1.8,255,0,0,150)
setElementInterior(centerMarker,0)
setElementDimension(centerMarker,0)
setElementVisibleTo(centerMarker,root,false)

for i,pos in ipairs(obj) do
	obj[i] = createObject(3095,pos[1], pos[2], pos[3],0,90,180)
	setElementInterior(obj[i],0)
	setElementDimension(obj[i],0)
end

function onPlayerTakenParts(player,matchingDimension)
	if getElementType(player) == "player" then
		if getElementData(player,"worldjob") == true then
			if not getElementData(player,"part") == true then
				if not getElementData(player,"weapon") == true then
					setPedAnimation (player,"WEAPONS","SHP_2H_LIFT",-1,false,false,true,false)
					giveWeapon(player,12,1)
					setPedWeaponSlot(player,3)
					setElementData(player,"part",true)
					outputChatBox("Listo , Tienes Maderas y clavos!",player,200,170,0)
				else
					outputChatBox("Debes Llevarlas a las mesas para fabricar.",player,200,0,0)
				end
			else
				outputChatBox("Ya Tienes Maderas y clavos llevala a la mesa para fabricar",player,200,0,0)
			end
		end
	end
end

for i,pos in ipairs(jobmarkers) do
	jobmarkers[i] = createMarker(pos[1], pos[2], pos[3],"corona",0.8,255,255,0,0)
	setElementInterior(jobmarkers[i],0)
	setElementDimension(jobmarkers[i],0)
	addEventHandler("onMarkerHit", jobmarkers[i], onPlayerTakenParts)
end

function onPlayerStartToCreateWeapon(player,matchingDimension)
	if getElementType(player) == "player" then
		if getElementData(player,"worldjob") == true then
			if not getElementData(player,"weapon") then
				if getElementData(player,"part") == true then
					outputChatBox("Empiezas A Crear Sillas.",player,255,140,0)
					setElementFrozen(player,true)
					setPedAnimation(player,"BASEBALL", "Bat_M",-1,true,false,true,false)
					setElementData(player,"part",false)
					toggleAllControls(player,false)
					setTimer(function()
						for i = 1, #markers do
							if isElementWithinMarker ( player, markers [ i ] ) then
								checkm = true
								break
							end
						end
						if checkm == true then
							if not isElementVisibleTo(centerMarker,player) then
								setElementVisibleTo(centerMarker,player,true)
							end
							setElementFrozen(player,false)
							--setPedAnimation(player,"CARRY","crry_prtial",1,true,true,false)
							setPedAnimation (player,"WEAPONS","SHP_2H_LIFT",-1,false, false, false, false)
							--takeWeapon(player,25)						
							--boxes = createObject( 1271, 0, 0, 0 );
							--exports.bone_attach:attachElementToBone( boxes, player, 4, 0, 0.4, - 0.6, -90, 0, 0 );
							setElementData(player,"weapon",true)
							toggleAllControls(player,true)
							toggleControl(player,"fire",false)
							toggleControl(player,"sprint",false)
							toggleControl(player,"next_weapon",false)
							toggleControl(player,"previous_weapon",false)
							outputChatBox("Sillas Creadas, Llevalas Al Pilar",player,0,200,0)
						else
							setPedAnimation(player,false)
							toggleAllControls(player,true)
							setElementFrozen(player,false)
							toggleControl(player,"fire",false)
							toggleControl(player,"sprint",false)
							toggleControl(player,"next_weapon",false)
							toggleControl(player,"previous_weapon",false)
							outputChatBox("Me fui del trabajo.",player,200,0,0)
						end
					end,10000,1)
				end
			end
		end
	end
end

for i,pos in ipairs(markers) do
	markers[i] = createMarker(pos[1], pos[2], pos[3],"cylinder",0.8,255,0,0,0)
	setElementInterior(markers[i],0)
	setElementDimension(markers[i],0)
	addEventHandler("onMarkerHit", markers[i], onPlayerStartToCreateWeapon)
end

function onPlayerFinishToCreateWeapon(player,matchingDimension)
	if source == centerMarker then
		if getElementType(player) == "player" then
			if getElementData(player,"worldjob") == true then
				if getElementData(player,"weapon") == true then
					local rand = math.random(49,80)
					if isElementVisibleTo(centerMarker,player) then
						setElementVisibleTo(centerMarker,player,false)
					end
					if getElementData(player,"jobmoney") then
						setElementData(player,"jobmoney",getElementData(player,"jobmoney")+rand)
					else
						setElementData(player,"jobmoney",rand)
					end
					setPedAnimation (player,"CARRY","putdwn",-1,false,false,true,false)
					--setTimer(takeWeapon,600,1,player,25)
					
				--	exports.bone_attach:detachElementFromBone(boxes)
					--destroyElement(boxes)
				--	boxes[player] = nil
					takeWeapon(player,12)
					
					setElementData(player,"weapon",false)
					outputChatBox("Total Ganado : ["..getElementData(player,"jobmoney").."$]",player,0,200,0,true)
				end
			end
		end
	end
end
addEventHandler("onMarkerHit",root,onPlayerFinishToCreateWeapon)

function quitJob(player)
	if player then
		if getElementData(player,"worldjob") == true then
			if isElementVisibleTo(centerMarker,player) then
				setElementVisibleTo(centerMarker,player,false)
			end
			toggleControl(player,"fire",true)
			toggleControl(player,"sprint",true)
			toggleControl(player,"next_weapon",true)
			toggleControl(player,"previous_weapon",true)
			setElementData(player,"worldjob",false)
			setElementData(player,"part",false)
			setElementData(player,"weapon",false)
			setPedAnimation(player,false)
			takeWeapon(player, 12)
			outputChatBox("Has dejado el trabajo!",player,0,150,0)
		end
	end
end
addEvent("onPlayerQuitJob",true)
addEventHandler("onPlayerQuitJob",root,quitJob)

function giveJobMoney(player)
	if player then
		local money = getElementData(player,"jobmoney")
		if money >= 20 then
			exports.global:giveMoney(player, money)
			setElementData(player,"jobmoney",0)
			outputChatBox("Salario : #FFFFFF"..money.."$",player,0,200,0,true)
		end
	end
end
addEvent("giveJobMoney",true)
addEventHandler("giveJobMoney",root,giveJobMoney)

function quitPlayerOnJob()
	if getElementData(source,"worldjob") == true then
		takeWeapon(source,12)
		giveJobMoney(source)
		if isElement(boxes[source]) then
			exports.bone_attach:detachElementFromBone(boxes[source])
			destroyElement(boxes[source])
			boxes[source] = nil
		end
	end
end
addEventHandler("onPlayerQuit",root,quitPlayerOnJob)

function worksJobEnterDoor(player)
	if not isPedInVehicle(player) then
		fadeCamera(player,false,2.0,0,0,0)
		setTimer(setElementPosition,1000,1,player,2575.6145,-1289.7745,1044.1250)
		setTimer(setElementInterior,1000,1,player,2)
		setTimer(setElementDimension,1000,1,player,1)
		setTimer(setCameraTarget,1050,1,player,player)
		setTimer(fadeCamera,1000,1,player,true)
		setTimer(toggleControl,1000,1,player,"enter_exit",true)
	end
end
addEvent("WorksJobEnterDoor",true)
addEventHandler("WorksJobEnterDoor",root,worksJobEnterDoor)

function worksJobExitDoor(player)
	if not isPedInVehicle(player) then
		if getElementData(player,"worldjob") == true then
			outputChatBox("No puedes irte sin dejar el trabajo!",player,200,0,0)
			return
		end
		fadeCamera(player,false,2.0,0,0,0)
		setTimer(setElementPosition,1000,1,player,-575.1650390625, -529.9267578125, 26.953014373779)
		setTimer(setElementInterior,1000,1,player,0)
		setTimer(setElementDimension,1000,1,player,0)
		setTimer(setCameraTarget,1050,1,player,player)
		setTimer(fadeCamera,1000,1,player,true)
		setTimer(toggleControl,1000,1,player,"enter_exit",true)
	end
end
addEvent("WorksJobExitDoor",true)
addEventHandler("WorksJobExitDoor",root,worksJobExitDoor)

--[[function checkStart()
	if getResourceFromName("bone_attach") and getResourceState(getResourceFromName("bone_attach")) == "running" then
	else
		outputChatBox("Ресурс bone_attach не запущен!",root,255,0,0)
		cancelEvent()
	end
end
addEventHandler("onResourceStart",resourceRoot,checkStart)]]