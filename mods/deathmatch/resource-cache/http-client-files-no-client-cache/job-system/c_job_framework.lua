job = 0

function playerSpawn()
	local logged = getElementData(localPlayer, "loggedin")

	if (logged==1) then
		job = tonumber(getElementData(localPlayer, "job"))
		if (job==1) then -- OPERADOR DE CAMIONES
			exports["job-system-trucker"]:displayTruckerJob()
		else
			exports["job-system-trucker"]:resetTruckerJob()
		end
		
		if (job==2) then -- OPERADOR DE TAXI
			displayTaxiJob()
		else
			resetTaxiJob()
		end
		
		if (job==3) then -- OPERADOR DE AUTOBÚS
			displayBusJob()
		else
			resetBusJob()
		end
		
		if (job==7) then -- REPARTIDOR DE PIZZA
			triggerEvent("displayPizzaDeliveryJob", localPlayer)
		else
			triggerEvent("stopPizzaDeliveryJob", localPlayer)
		end
	end
end
addEventHandler("onClientPlayerSpawn", localPlayer, 
	function()
		setTimer(playerSpawn, 1000, 1)
	end
)

function quitJob(job)
	if (job==1) then -- OPERADOR DE CAMIONES
		exports["job-system-trucker"]:resetTruckerJob()
		outputChatBox("Ahora has dejado tu trabajo como operador de camiones.", 0, 255, 0)
	elseif (job==2) then -- OPERADOR DE TAXI
		resetTaxiJob()
		outputChatBox("Ahora has dejado tu trabajo como operador de taxi.", 0, 255, 0)
	elseif (job==3) then -- OPERADOR DE AUTOBÚS
		resetBusJob()
		outputChatBox("Ahora has dejado tu trabajo como operador de autobús.", 0, 255, 0)
	elseif (job==4) then -- MANTENIMIENTO DE LA CIUDAD
		outputChatBox("Ahora has dejado tu trabajo como trabajador de mantenimiento de la ciudad.", 0, 255, 0)
		triggerServerEvent("cancelCityMaintenance", localPlayer)
	elseif (job==5) then -- MECÁNICO
		outputChatBox("Ahora has dejado tu trabajo como mecánico.", 0, 255, 0)
	elseif (job==6) then -- CERRAJERO
		outputChatBox("Ahora has dejado tu trabajo como cerrajero.", 0, 255, 0)
	elseif (job==7) then -- REPARTIDOR DE PIZZA
		outputChatBox("Ahora has dejado tu trabajo como repartidor de pizza.", 0, 255, 0)
	end
end
addEvent("quitJob", true)
addEventHandler("quitJob", localPlayer, quitJob)
