--loadstring(exports.dgs:dgsG2DLoadHooker())()  --Load G2D Hooker

wEmployment, jobList, bAcceptJob, bCancel = nil

--[[
local jessie = createPed( 141, 1474.5302734375, -1936.638671875, 290.70001220703 )
setPedRotation( jessie, 0 )
setElementDimension( jessie, 9 )
setElementInterior( jessie , 1 )
setElementData( jessie, "talk", 1, false )
setElementData( jessie, "name", "Jessie Smith", false )
--setPedAnimation ( jessie, "INT_OFFICE", "OFF_Sit_Idle_Loop", -1, true, false, false )
setElementFrozen(jessie, true)
--]]

function showEmploymentWindow()

	triggerServerEvent("onEmploymentServer", localPlayer)
	local width, height = 300, 400
	local scrWidth, scrHeight = guiGetScreenSize()
	local x = scrWidth/2 - (width/2)
	local y = scrHeight/2 - (height/2)

	wEmployment = guiCreateWindow(x, y, width, height, "Tablero de Empleos", false)

	jobList = guiCreateGridList(0.05, 0.05, 0.9, 0.8, true, wEmployment)
	local column = guiGridListAddColumn(jobList, "Título del Trabajo", 0.9)

	-- TRUCKER
	local row = guiGridListAddRow(jobList)
	guiGridListSetItemText(jobList, row, column, "Operador de camiones", false, false)

	-- TAXI
	local row = guiGridListAddRow(jobList)
	guiGridListSetItemText(jobList, row, column, "Operador de taxi", false, false)

	-- BUS
	local row = guiGridListAddRow(jobList)
	guiGridListSetItemText(jobList, row, column, "Operador de autobús", false, false)

	-- Sanidad de calles
	if not exports.factions:isInFactionType(localPlayer, 2) then
		local rowmaintenance = guiGridListAddRow(jobList)
		guiGridListSetItemText(jobList, rowmaintenance, column, "Sanidad de calles", false, false)
	end

	-- MECÁNICO
--	local row = guiGridListAddRow(jobList)
	--guiGridListSetItemText(jobList, row, column, "Mecánico", false, false)

	-- CERRAJERO
--	local row = guiGridListAddRow(jobList)
--	guiGridListSetItemText(jobList, row, column, "Cerrajero", false, false)
	
	-- Entregas de Pizza
	local row = guiGridListAddRow(jobList)
	guiGridListSetItemText(jobList, row, column, "Repartidor de pizza", false, false)
	
	local row = guiGridListAddRow(jobList)
	guiGridListSetItemText(jobList, row, column, "Minero", false, false)
	
	bAcceptJob = guiCreateButton(0.05, 0.85, 0.45, 0.1, "Aceptar Trabajo", true, wEmployment)
	bCancel = guiCreateButton(0.5, 0.85, 0.45, 0.1, "Cancelar", true, wEmployment)

	showCursor(true)

	addEventHandler("onClientGUIClick", bAcceptJob, acceptJob)
	addEventHandler("onClientGUIDoubleClick", jobList, acceptJob)
	addEventHandler("onClientGUIClick", bCancel, cancelJob)
end
addEvent("onEmployment", true)
addEventHandler("onEmployment", root, showEmploymentWindow)

function acceptJob(button, state)
	if (button=="left") then
		local row, col = guiGridListGetSelectedItem(jobList)
		local job = getElementData(localPlayer, "job")

		if (row==-1) or (col==-1) then
			outputChatBox("¡Por favor selecciona un trabajo primero!", 255, 0, 0)
		elseif (job>0) then
			outputChatBox("Ya estás empleado, por favor abandona tu otro trabajo primero (( /quitjob )).", 255, 0, 0)
		else
			local job = 0
			local jobtext = guiGridListGetItemText(jobList, guiGridListGetSelectedItem(jobList), 1)

			if (jobtext=="Operador de camiones" or jobtext=="Operador de taxi" or jobtext=="Operador de autobús") then  -- Trabajo de conducción, requiere licencia
				local carlicense = getElementData(localPlayer, "license.car")
				if (carlicense~=1) then
					outputChatBox("Necesitas una licencia de conducir para este trabajo.", 255, 0, 0)
					return
				end
			end

			if (jobtext=="Operador de camiones") then
				exports["job-system-trucker"]:displayTruckerJob()
				job = 1
			elseif (jobtext=="Operador de taxi") then
				job = 2
				displayTaxiJob()
			elseif  (jobtext=="Operador de autobús") then
				job = 3
				displayBusJob()
			elseif (jobtext=="Sanidad de calles") then
				job = 4
			elseif (jobtext=="Mecánico") then
				displayMechanicJob()
				job = 5
			elseif (jobtext=="Cerrajero") then
				displayLocksmithJob()
				job = 6
			elseif (jobtext=="Repartidor de pizza") then
				triggerEvent("displayPizzaDeliveryJob", localPlayer, true)
				job = 7
			elseif (jobtext=="Minero") then
				triggerEvent("displayMinerJob", localPlayer, true)
				job = 8
			end

			triggerServerEvent("acceptJob", localPlayer, job)

			destroyElement(jobList)
			destroyElement(bAcceptJob)
			destroyElement(bCancel)
			destroyElement(wEmployment)
			wEmployment, jobList, bAcceptJob, bCancel = nil, nil, nil, nil
			showCursor(false)
		end
	end
end

function cancelJob(button, state)
	if (source==bCancel) and (button=="left") then
		destroyElement(jobList)
		destroyElement(bAcceptJob)
		destroyElement(bCancel)
		destroyElement(wEmployment)
		wEmployment, jobList, bAcceptJob, bCancel = nil, nil, nil, nil
		showCursor(false)
	end
end
