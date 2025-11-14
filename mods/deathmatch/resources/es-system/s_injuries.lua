local playerInjuries = {} -- crear una tabla para guardar las lesiones

function copy( t )
	local r = {}
	if type(t) == 'table' then
		for k, v in pairs( t ) do
			r[k] = v
		end
	end
	return r
end

function isMelee( weapon )
	return weapon and weapon <= 15
end

function killknockedout(source)
	setElementHealth(source, 0)
end

function knockout()
	if playerInjuries[source] and not isTimer( playerInjuries[source]['knockout'] ) then
		outputChatBox("¡Has sido noqueado!", source, 255, 0, 0)
		toggleAllControls(source, false, true, false)
		--fadeCamera(source, false, 120)
		playerInjuries[source]['knockout'] = setTimer(killknockedout, 120000, 1, source)
		
		exports.global:applyAnimation( source, "CRACK", "crckidle2", -1, true, false, true)
		exports.anticheat:changeProtectedElementDataEx(source, "injuriedanimation", true, false)
		executeCommandHandler('ame', source, " cae noqueado.")
	end
end

function injuries(attacker, weapon, bodypart, loss)
	-- paintball
	if getElementData(source, "paintball") and getElementData(source, "paintball") == 2 then
		return
	end
	
	if not loss or loss < 0.5 then
		return
	end
	
	-- ahogamiento
	if weapon == 53 then
		return
	end
	
	-- source = jugador que fue golpeado
	if not bodypart and getPedOccupiedVehicle(source) then
		bodypart = 3
	end
	
	-- PROTECCIÓN CON ARMADURA
	if bodypart == 3 and getPedArmor(source) > 0 then -- PROTECCIÓN TORÁCICA?
		cancelEvent()
		return
	end

	-- katana 25% de posibilidad de matar
	if weapon == 8 then
		if math.random( 1, 4 ) == 1 then
			setPedHeadless(source, true)
			killPed(source, attacker, weapon, bodypart)
			return
		end
	end

	--[[
	-- 25% de posibilidad de noquear con melee
	if isMelee( weapon ) then
		if math.random( 1, 4 ) == 1 then
			knockout()
		end
		return
	end
	]]
	
	-- si tenemos lesiones guardadas para el jugador, las añadimos a su tabla
	local injuredBefore = copy( playerInjuries[source] )
	if playerInjuries[source] then
		playerInjuries[source][bodypart] = true
	else
		-- crear una nueva tabla para ese jugador
		playerInjuries[source] = { [bodypart] = true } -- tabla
	end
	
	if ( bodypart == 3 and loss >= 15 ) or bodypart == 7 or bodypart == 8 then -- dañado en una de las piernas
		if bodypart == 3 then
			bodypart = math.random( 7, 8 )
			playerInjuries[source][bodypart] = true
		end

		if playerInjuries[source][7] and playerInjuries[source][8] then -- ambas ya fueron golpeadas
			toggleControl(source, 'forwards', false) -- desactivar caminar hacia adelante para el jugador golpeado
			toggleControl(source, 'left', false)
			toggleControl(source, 'right', false)
			toggleControl(source, 'backwards', false)
			toggleControl(source, 'enter_passenger', false)
			toggleControl(source, 'enter_exit', false)
		end
		
		-- podemos estar seguros de que al menos una de las piernas fue golpeada aquí, ya que lo verificamos arriba
		toggleControl(source, 'sprint', false) -- desactivar correr para el jugador golpeado
		toggleControl(source, 'jump', false) -- ¿intentaste saltar con las piernas rotas aún?
		
		executeCommandHandler('ame', source, " se golpea su pierna " .. ( bodypart == 7 and "izquierda" or "derecha" ) .. ".")
	elseif bodypart == 5 or bodypart == 6 then -- brazo dañado
		if playerInjuries[source][5] and playerInjuries[source][6] then -- ambos ya fueron golpeados
			toggleControl(source, 'fire', false) -- desactivar disparar armas para el jugador golpeado
		end

		toggleControl(source, 'aim_weapon', false) -- desactivar apuntar para el jugador golpeado (puede disparar, pero sin mirilla)
		toggleControl(source, 'jump', false) -- no puede escalar sobre la pared con un brazo roto

		executeCommandHandler('ame', source, " se golpea su brazo " .. ( bodypart == 5 and "izquierdo" or "derecho" ) .. ".")
	elseif bodypart == 3 then
		if not weapon == 17 then
			executeCommandHandler('ame', source, " se golpea su torso.", source)
		end
	elseif bodypart == 9 then -- disparo a la cabeza
		if (weapon >= 22 and weapon <=38) then
			local tazer
			if weapon == 24 then
				if attacker and getElementData(attacker, "deaglemode") == 0 then
					tazer = true
				end
			end
			if not tazer then
				setPedHeadless(source, true)
				executeCommandHandler('ame', source, " se vuela la cabeza.", source)
				killPed(source, attacker or source, weapon, bodypart)
				return
			end
		else
			doHeadHit(source)
			return
		end
	end
	--[[
	if ( getElementHealth(source) < 20 or ( isElement( attacker ) and getElementType( attacker ) == "vehicle" and getElementHealth(source) < 40 ) ) and math.random( 1, 3 ) <= 2 then
		knockout()
	end
	]]
end
addEventHandler( "onPlayerDamage", root, injuries )

function doHeadHit(headHitPlayer)
	outputChatBox("¡Te han golpeado en la cabeza!", headHitPlayer, 255, 0, 0)
	setElementHealth(headHitPlayer, math.max(0, getElementHealth(headHitPlayer) - 80))
	exports.global:applyAnimation( headHitPlayer, "CRACK", "crckidle2", -1, true, false, true)
	executeCommandHandler('ame', headHitPlayer, " se golpea la cabeza.")
end
addEvent( "doHeadHit", true )
addEventHandler( "doHeadHit", root, doHeadHit )

addCommandHandler( "heridafalsa",
	function(thePlayer, command, weapon, bodypart, loss)
		if exports.integration:isPlayerTrialAdmin(thePlayer) then
			source = thePlayer
			loss = tonumber(loss)
			setElementHealth(thePlayer, math.max(0, getElementHealth(thePlayer) - loss))
			injuries(nil, tonumber(weapon), tonumber(bodypart), loss)
		end
	end
)

function stabilize()
	if playerInjuries[source] and not isPedHeadless(source) then
		if playerInjuries[source]['knockout'] then
			exports.anticheat:changeProtectedElementDataEx(source, "injuriedanimation", false, false)
			if isTimer(playerInjuries[source]['knockout']) then
				killTimer(playerInjuries[source]['knockout'])
				playerInjuries[source]['knockout'] = nil
				
				--fadeCamera(source, true, 2)
				setPedAnimation(source)
				exports.global:removeAnimation(source)

				toggleControl(source, 'forwards', true)
				toggleControl(source, 'left', true)
				toggleControl(source, 'right', true)
				toggleControl(source, 'backwards', true)
				toggleControl(source, 'enter_passenger', true)
				setElementHealth(source, math.max( 20, getElementHealth(source) ) )
			end
		end
		
		if playerInjuries[source][7] and playerInjuries[source][8] then
			toggleControl(source, 'forwards', true)
			toggleControl(source, 'left', true)
			toggleControl(source, 'right', true)
			toggleControl(source, 'backwards', true)
			toggleControl(source, 'enter_passenger', true)
		end
	end
end

addEvent( "onPlayerStabilize", false )
addEventHandler( "onPlayerStabilize", root, stabilize )


function examine(to)
	local name = getPlayerName(source):gsub("_", " ")
	if isPedDead(source) then
		outputChatBox(name .. " está muerto.", to, 255, 0, 0)
	elseif playerInjuries[source] and not isPedHeadless(source) then
		if playerInjuries[source]['knockout'] then
			outputChatBox(name.. " está inconsciente.", to, 255, 255, 0)
		end

		if playerInjuries[source][7] and playerInjuries[source][8] then
			outputChatBox("Ambas piernas de " .. name .. " están rotas.", to, 255, 255, 0)
		elseif playerInjuries[source][7] then
			outputChatBox("La pierna izquierda de " .. name .. " está rota.", to, 255, 255, 0)
		elseif playerInjuries[source][8] then
			outputChatBox("La pierna derecha de " .. name .. " está rota.", to, 255, 255, 0)
		end

		if playerInjuries[source][5] and playerInjuries[source][6] then
			outputChatBox("Ambos brazos de " .. name .. " están rotos.", to, 255, 255, 0)
		elseif playerInjuries[source][5] then
			outputChatBox("El brazo izquierdo de " .. name .. " está roto.", to, 255, 255, 0)
		elseif playerInjuries[source][6] then
			outputChatBox("El brazo derecho de " .. name .. " está roto.", to, 255, 255, 0)
		end
	else
		outputChatBox(name .. " no está herido.", to, 255, 255, 0)
	end
end

addEvent( "onPlayerExamine", false )
addEventHandler( "onPlayerExamine", root, examine )

function healInjuries(healed)
	if playerInjuries[source] and not isPedHeadless(source) then
		if playerInjuries[source]['knockout'] then
			exports.anticheat:changeProtectedElementDataEx(source, "injuriedanimation", false, false)
			if isTimer(playerInjuries[source]['knockout']) then
				killTimer(playerInjuries[source]['knockout'])
				playerInjuries[source]['knockout'] = nil
				
				if healed then
					--fadeCamera(source, true, 2)
					setPedAnimation(source)
					exports.global:removeAnimation(source)
				end
			end
			toggleAllControls(source, true, true, false)
		else
			if playerInjuries[source][7] and playerInjuries[source][8] then
				toggleControl(source, 'forwards', true) -- desactivar caminar hacia adelante para el jugador herido
				toggleControl(source, 'left', true)
				toggleControl(source, 'right', true)
				toggleControl(source, 'backwards', true)
				toggleControl(source, 'enter_passenger', true)
				toggleControl(source, 'enter_exit', true)
			end
			if playerInjuries[source][7] or playerInjuries[source][8] then
				toggleControl(source, 'sprint', true)
				toggleControl(source, 'jump', true)
			end
			
			if playerInjuries[source][5] and playerInjuries[source][6] then
				toggleControl(source, 'fire', true)
			end
			if playerInjuries[source][5] or playerInjuries[source][6] then
				toggleControl(source, 'aim_weapon', true)
				toggleControl(source, 'jump', true)
			end
		end
		playerInjuries[source] = nil
	end
end

addEvent( "onPlayerHeal", false ) -- añadir un nuevo evento para esto (llamado desde /heal)
addEventHandler( "onPlayerHeal", root, healInjuries)

function restoreInjuries()
	if playerInjuries[source] and not isPedHeadless(source) then
		if playerInjuries[source][7] and playerInjuries[source][8] then
			toggleControl(source, 'forwards', false)
			toggleControl(source, 'left', false)
			toggleControl(source, 'right', false)
			toggleControl(source, 'backwards', false)
			toggleControl(source, 'enter_passenger', false)
			toggleControl(source, 'enter_exit', false)
		end
		if playerInjuries[source][7] or playerInjuries[source][8] then
			toggleControl(source, 'sprint', false)
			toggleControl(source, 'jump', false)
		end
		
		if playerInjuries[source][5] and playerInjuries[source][6] then
			toggleControl(source, 'fire', false)
		end
		if playerInjuries[source][5] or playerInjuries[source][6] then
			toggleControl(source, 'aim_weapon', false)
			toggleControl(source, 'jump', false)
		end
	end
end
addEventHandler( "onPlayerStopAnimation", root, restoreInjuries )

function resetInjuries() -- en realidad tiene algunos parámetros, pero solo necesitamos source por ahora - el wiki los explica
	setPedHeadless(source, false)

	if playerInjuries[source] then
		-- resetear heridas
		healInjuries()
	end
end

addEventHandler( "onPlayerSpawn", root, resetInjuries) -- asegurarse de que las heridas viejas no se transfieran
addEventHandler( "onPlayerQuit", root, resetInjuries) -- limpieza cuando el jugador se desconecta

local currencyCharacter = exports["global"]:getCurrencyCharacter()

function lvesHeal(thePlayer, commandName, targetPartialNick)
    if not targetPartialNick then -- si falta el jugador objetivo
        outputChatBox("SINTAXIS: /" .. commandName .. " [Nick / ID Parcial del Jugador]", thePlayer, 255, 194, 14)
    else
        local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPartialNick)
        if targetPlayer then -- ¿está el jugador en línea?
            local logged = getElementData(thePlayer, "loggedin")
    
            if (logged==1) then
                if not (exports.factions:isInFactionType(thePlayer, 4)) then
                    outputChatBox("No tienes habilidades médicas básicas, contacta al ES.", thePlayer, 255, 0, 0)
                elseif (targetPlayer == thePlayer) then
                    outputChatBox("No puedes curarte a ti mismo.", thePlayer, 255, 0, 0)
                elseif (isPedDead(targetPlayer)) then
                    outputChatBox("¡Esta persona está muerta!", thePlayer, 255, 0, 0)
                else
                    local x, y, z = getElementPosition(thePlayer)
                    local tx, ty, tz = getElementPosition(targetPlayer)
                    
                    if (getDistanceBetweenPoints3D(x, y, z, tx, ty, tz) > 3) then -- ¿están juntos?
                        outputChatBox("Estás demasiado lejos para curar a '".. targetPlayerName .."'.", thePlayer, 255, 0, 0)
                    else
                        local foundkit, slot, itemValue = exports.global:hasItem(thePlayer, 70)
                        if foundkit then
                            setElementHealth(targetPlayer, 100)
                            triggerEvent("onPlayerHeal", targetPlayer, true)
                            outputChatBox("Curaste a '" ..targetPlayerName.. "'.", thePlayer, 0, 255, 0)
                            outputChatBox("Has sido curado por '" ..getPlayerName(thePlayer).. "'.", targetPlayer, 0, 255, 0)
                            exports.logs:dbLog(thePlayer, 35, targetPlayer, "CURAR GRATIS")

                            if itemValue > 1 then
                                exports['item-system']:updateItemValue(thePlayer, slot, itemValue - 1)
                            else
                            --    exports.global:takeItem(thePlayer, 70, itemValue)
                                if not exports.global:hasItem(thePlayer, 70) then
                                    outputChatBox("Advertencia, te has quedado sin kits de primeros auxilios. Re /duty para obtener nuevos.", thePlayer, 255, 0, 0)
                                end
                            end
                        else
                            outputChatBox("Necesitas un kit de primeros auxilios para curar a las personas.", thePlayer, 255, 0, 0)
                        end
                    end
                end
            end
        end
    end
end

addCommandHandler("curar", lvesHeal, false, false)
addCommandHandler("heal", lvesHeal, false, false)


function lvesExamine(thePlayer, commandName, targetPartialNick)
	if not targetPartialNick then -- si falta el jugador objetivo
		outputChatBox("SINTAXIS: /" .. commandName .. " [Nick / ID Parcial del Jugador]", thePlayer, 255, 194, 14)
	else
		local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPartialNick)
		if targetPlayer then -- ¿está el jugador en línea?
			local logged = getElementData(thePlayer, "loggedin")
	
			if logged==1 then
				
				if not (exports.factions:isInFactionType(thePlayer, 4)) then
					outputChatBox("No tienes habilidades médicas básicas, contacta al ES.", thePlayer, 255, 0, 0)
				else
					local x, y, z = getElementPosition(thePlayer)
					local tx, ty, tz = getElementPosition(targetPlayer)
				
					if (getDistanceBetweenPoints3D(x, y, z, tx, ty, tz)>5) then -- ¿están juntos?
						outputChatBox("Estás demasiado lejos para examinar a '"..targetPlayerName.."'.", thePlayer, 255, 0, 0)
					else
						triggerEvent("onPlayerExamine", targetPlayer, thePlayer)
					end
				end
			end
		end
	end
end
addCommandHandler("examine", lvesExamine, false, false)
addCommandHandler("examinar", lvesExamine, false, false)
