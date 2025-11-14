local minTimeBetweenTips, maxTimeBetweenTips = 5, 15

local tipTimer = false
local lastTip = false

local tipsAndTricks = {
	[1] = {title="¿Sabías que...", content="No necesitas tener un vehículo para moverte. ¿Por qué no llamas a un taxi? ¿O tomas un autobús? ¡Incluso puedes alquilar un scooter eléctrico!"},
	[2] = {title="¿Sabías que...", content="Mantener dinero en tu cuenta bancaria te permitirá generar intereses con el tiempo."},
	[3] = {title="¿Sabías que...", content="Tu resistencia, hambre y sed se basan en las actividades físicas que realizas."},
	[4] = {title="¿Sabías que...", content="Es posible realizar volteretas, rotaciones y saltos más altos con una BMX cuando estás en un skatepark."},
	[5] = {title="¿Sabías que...", content="Los negocios pueden estar vinculados a sus surtidores de combustible y lavados a presión, permitiendo a los dueños de negocios obtener beneficios de ellos."},
	[6] = {title="¿Sabías que...", content="Puedes instalar un enganche de remolque en cualquier vehículo y remolcar un tráiler para automóviles."},
	[7] = {title="¿Sabías que...", content="Una forma pasiva de ganar dinero de manera legal es poseer y gestionar negocios."},
	[8] = {title="¿Sabías que...", content="Puedes crear tus propias tarjetas de presentación personalizadas en la Imprenta."},
	[9] = {title="¿Sabías que...", content="¡Debes estar atento a las cámaras de velocidad! Antes de que empiecen a costarte mucho dinero..."},
	[10] = {title="¿Sabías que...", content="Si tu amigo se registra utilizando tu nombre de usuario como referencia, se te otorgará una cuarta parte de todas sus recompensas de GameCoin."},
	[11] = {title="¿Sabías que...", content="Puedes subir una skin personalizada para tu personaje en la tienda Binco en Idlewood."},
	[12] = {title="¿Sabías que...", content="Si tienes hambre o sed, puedes comprar comida y bebidas en las máquinas expendedoras."},
	[13] = {title="¿Sabías que...", content="Si tienes dinero sucio, puedes buscar un NPC Lavador de Dinero para convertirlo en dinero real."},
}


addEventHandler("onClientResourceStart", resourceRoot, function()
	generateNewTip()
end)

function generateNewTip()
	local randomizepls = math.randomseed(getTickCount())
	local randomTipID = math.random(1, #tipsAndTricks)
	
	if lastTip and lastTip == randomTipID then
		if tipsAndTricks[randomTipID+1] then
			randomTipID = randomTipID + 1
		else
			if randomTipID - 1 == 0 then
				randomTipID = 2
			else
				randomTipID = randomTipID - 1
			end
		end
	end
	
	tipTimer = setTimer(function(tipID)
		local loggedin = getElementData(localPlayer, "loggedin")
		if not loggedin or loggedin == 0 then generateNewTip() return end
		local tips_tricks = getElementData(localPlayer, "tips_tricks")
		if tips_tricks and (tips_tricks == "0" or tips_tricks == 0) then return end
		-- add a check here to check if a player has them toggled off
		
		if not isBottomNotificationShowing() then
			sendBottomNotification(localPlayer, "Tip #"..tipID.." - "..tipsAndTricks[tipID].title, tipsAndTricks[tipID].content)
		end
		
		-- still cycle a new one
		lastTip = tipID
		generateNewTip()
	end, (1000 * 60) * math.random(minTimeBetweenTips, maxTimeBetweenTips), 1, randomTipID)
end