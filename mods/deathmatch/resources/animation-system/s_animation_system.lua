--[[
function bindKeysOnJoin()
	bindKey(source, "space", "down", stopAnimation)
end
addEventHandler("onPlayerJoin", root, bindKeysOnJoin)
]]

function bindAnimationStopKey()
	bindKey(source, "space", "down", stopAnimation)
end
addEvent("bindAnimationStopKey", false)
addEventHandler("bindAnimationStopKey", root, bindAnimationStopKey)

function forcedAnim()
	exports.anticheat:changeProtectedElementDataEx(source, "forcedanimation", 1, false)
end
addEvent("forcedanim", true)
addEventHandler("forcedanim", root, forcedAnim)

function unforcedAnim()
	exports.anticheat:changeProtectedElementDataEx(source, "forcedanimation", 0, false)
end
addEvent("unforcedanim", true)
addEventHandler("unforcedanim", root, unforcedAnim)

function unbindAnimationStopKey()
	unbindKey(source, "space", "down", stopAnimation)
end
addEvent("unbindAnimationStopKey", true)
addEventHandler("unbindAnimationStopKey", root, unbindAnimationStopKey)

function stopAnimation(thePlayer)
	if not getElementData( thePlayer, "superman:flying" ) and getElementData(thePlayer, 'animation') and ( getElementData( thePlayer, 'forcedanimation' ) or 0 ) == 0 then
		setPedAnimation ( thePlayer )
		toggleAllControls( thePlayer, true, true, false )
		-- stop jumping for a sec
		toggleControl ( thePlayer, 'jump', false )
		setTimer( toggleControl, 1000, 1, thePlayer, 'jump', true )
		exports.anticheat:setEld( thePlayer, 'animation', nil, 'all' )
		unbindKey( thePlayer , "space", "down", stopAnimation )
	end
end
addCommandHandler("stopanim", stopAnimation, false, false)
addCommandHandler("stopani", stopAnimation, false, false)

-- making sure noone is stuck in any animation when resource stops.
addEventHandler( 'onResourceStop', resourceRoot, function()
	for i, thePlayer in pairs( getElementsByType('player') ) do
		if getElementData(thePlayer, 'animation') then
			setPedAnimation ( thePlayer )
			toggleAllControls( thePlayer, true, true, false )
			exports.anticheat:setEld( thePlayer, 'animation', nil, 'all' )
		end
	end
end)

--[[
function stopAnimationFix2(localPlayer)
	setPedAnimation (localPlayer)
end
addEvent("stopAnimationFix2", true)
addEventHandler( "stopAnimationFix2", root, stopAnimationFix2 )
]]

function animationList(thePlayer)
	outputChatBox("/orinar /masturbarse /cachetada /arreglacarro /manosarriba /llamarTaxi /rascar /fuchi /chatcar /cansado /cubrir", thePlayer, 255, 194, 14)
	outputChatBox("/desnudarse 1-2 /encender /beber /pedir /llorar /animar 1-3 /bailar 1-3 /drogas 1-4 /caminar(2) 1-37", thePlayer, 255, 194, 14)
	outputChatBox("/firmar 1-5 /vomitar /rap 1-3 /sentar 1-5 /fumar 1-3 /fumarrecostado /reir /carrera /bate 1-3", thePlayer, 255, 194, 14)
	outputChatBox("/dar 1-2 /empujar /bofetada /sorprendido /caer /que /caerfrente /cpr /alejarpolicia", thePlayer, 255, 194, 14)
	outputChatBox("/llamarpolicia /girarpolicia /detenerpolicia /esperar /pensar /sacudida /idle /acostarse 1-2 /llorar /apuntar /arrastrar /ganar 1-2", thePlayer, 255, 194, 14)
	outputChatBox("/deteneranim o presiona la barra espaciadora para cancelar animaciones.", thePlayer, 255, 194, 14)
end
addCommandHandler("animlist", animationList, false, false)
addCommandHandler("animhelp", animationList, false, false)
addCommandHandler("anims", animationList, false, false)
addCommandHandler("animations", animationList, false, false)

function resetAnimation(thePlayer)
	exports.global:removeAnimation(thePlayer)
end

-- /cover animtion -------------------------------------------------
-- Animación de cubrirse
function coverAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")

	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "ped", "duck_cower", -1, false, false, false)
	end
end
addCommandHandler("cubrir", coverAnimation, false, false)

-- Animación de RCP
function cprAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "medic", "cpr", 8000, false, true, false)
	end
end
addCommandHandler("rcp", cprAnimation, false, false)

-- Animación de "alejarse" para la policía
function copawayAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "police", "coptraf_away", 1300, true, false, false)
	end
end
addCommandHandler("alejarpolicia", copawayAnimation, false, false)

-- Animación de "venir" para la policía
function copcomeAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "POLICE", "CopTraf_Come", -1, true, false, false)
	end
end
addCommandHandler("venirpolicia", copcomeAnimation, false, false)

-- Animación de "ir" para la policía
function copleftAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "POLICE", "CopTraf_Left", -1, true, false, false)
	end
end
addCommandHandler("irpolicia", copleftAnimation, false, false)

-- Animación de "detenerse" para la policía
function copstopAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "POLICE", "CopTraf_Stop", -1, true, false, false)
	end
end
addCommandHandler("detenerpolicia", copstopAnimation, false, false)

-- Animación de esperar
function pedWait(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "COP_AMBIENT", "Coplook_loop", -1, true, false, false)
	end
end
addCommandHandler("esperar", pedWait, false, false)

-- Animación de pensar (/wait modificador)
function pedThink(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "COP_AMBIENT", "Coplook_think", -1, true, false, false)
	end
end
addCommandHandler("pensar", pedThink, false, false)

-- Animación de sacudirse (/wait modificador)
function pedShake(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "COP_AMBIENT", "Coplook_shake", -1, true, false, false)
	end
end
addCommandHandler("sacudida", pedShake, false, false)

-- Animación de inclinarse
function pedLean(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "GANGS", "leanIDLE", -1, true, false, false)
	end
end
addCommandHandler("inclinar", pedLean, false, false)

-- Animación de inactividad
function idleAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "DEALER", "DEALER_IDLE_01", -1, true, false, false)
	end
end
addCommandHandler("inactivo", idleAnimation, false, false)

-- Animación de orinar
function pedPiss(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "PAULNMAC", "Piss_loop", -1, true, false, false)
	end
end
addCommandHandler("orinar", pedPiss, false, false)

-- Animación de masturbarse
function pedWank(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "PAULNMAC", "wank_loop", -1, true, false, false)
	end
end
addCommandHandler("masturbarse", pedWank, false, false)

-- Animación de cachetada en el trasero
function pedSlapAss(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "SWEET", "sweet_ass_slap", 2000, true, false, false)
	end
end
addCommandHandler("cachetada", pedSlapAss, false, false)


-- fix car Animation -------------------------------------------------------------------------
function pedCarFix(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation( thePlayer, "CAR", "Fixn_Car_loop", -1, true, false, false)
	end
end
--addCommandHandler ( "fixcar", pedCarFix, false, false )

-- Hands Up Animation -------------------------------------------------------------------------
function pedHandsup(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation( thePlayer, "ped", "handsup", -1, false, false, false)
	end
end
addCommandHandler ( "manosarriba", pedHandsup, false, false )

-- Hail Taxi -----------------------------------------------------------------------------------
function pedTaxiHail(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation( thePlayer, "MISC", "Hiker_Pose", -1, false, true, false)
	end
end
addCommandHandler ("pedirtaxi", pedTaxiHail, false, false )

-- Scratch Balls Animation -------------------------------------------------------------------------
-- Animación de rascarse
function pedScratch(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "MISC", "Scratchballs_01", -1, true, true, false)
	end
end
addCommandHandler("rascar", pedScratch, false, false)

-- Animación de F*** You
function pedFU(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "RIOT", "RIOT_FUKU", 800, false, true, false)
	end
end
addCommandHandler("fu", pedFU, false, false)

-- Animación de desnudarse
function pedStrip(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "STRIP", "STR_Loop_C", -1, false, true, false)
		else
			exports.global:applyAnimation(thePlayer, "STRIP", "strip_D", -1, false, true, false)
		end
	end
end
addCommandHandler("desnudarse", pedStrip, false, false)

-- Animación de encender (luz o cigarro)
function pedLightup(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "SMOKING", "M_smk_in", 4000, true, true, false)
	end
end
addCommandHandler("encender", pedLightup, false, false)

-- Light up Animation -------------------------------------------------------------------------
-- Animación de saludo (Heil)
function pedHeil(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "ON_LOOKERS", "Pointup_in", 999999, false, true, false)
	end
end
addCommandHandler("saludo", pedHeil, false, false)

-- Animación de beber
function pedDrink(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "BAR", "dnk_stndM_loop", 2300, false, false, false)
	end
end
addCommandHandler("beber", pedDrink, false, false)

-- Animación de tumbarse
function pedLay(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "BEACH", "sitnwait_Loop_W", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "BEACH", "Lay_Bac_Loop", -1, true, false, false)
		end
	end
end
addCommandHandler("tumbarse", pedLay, false, false)

-- Animación de mendigar
function begAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "SHOP", "SHP_Rob_React", 4000, true, false, false)
	end
end
addCommandHandler("mendigar", begAnimation, false, false)

-- Animación de luto
function pedMourn(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "GRAVEYARD", "mrnM_loop", -1, true, false, false)
	end
end
addCommandHandler("luto", pedMourn, false, false)

-- Animación de llorar
function pedCry(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "GRAVEYARD", "mrnF_loop", -1, true, false, false)
	end
end
addCommandHandler("llorar", pedCry, false, false)

-- Animación de animar
function pedCheer(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "OTB", "wtchrace_win", -1, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "RIOT", "RIOT_shout", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "STRIP", "PUN_HOLLER", -1, true, false, false)
		end
	end
end
addCommandHandler("animar", pedCheer, false, false)

-- Animación de bailar
function danceAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "DANCING", "DAN_Down_A", -1, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "DANCING", "dnce_M_d", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "DANCING", "DAN_Right_A", -1, true, false, false)
		end
	end
end
addCommandHandler("bailar", danceAnimation, false, false)


-- Crack Animation -------------------------------------------------------------------------
-- Animación de crack
function crackAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "CRACK", "crckidle1", -1, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "CRACK", "crckidle3", -1, true, false, false)
		elseif arg == 4 then
			exports.global:applyAnimation(thePlayer, "CRACK", "crckidle4", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "CRACK", "crckidle2", -1, true, false, false)
		end
	end
end
addCommandHandler("crack", crackAnimation, false, false)

-- Animación de señal (gsign)
function gsignAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "GHANDS", "gsign2", 4000, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "GHANDS", "gsign3", 4000, true, false, false)
		elseif arg == 4 then
			exports.global:applyAnimation(thePlayer, "GHANDS", "gsign4", 4000, true, false, false)
		elseif arg == 5 then
			exports.global:applyAnimation(thePlayer, "GHANDS", "gsign5", 4000, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "GHANDS", "gsign1", 4000, true, false, false)
		end
	end
end
addCommandHandler("señal", gsignAnimation, false, false)

-- Animación de vomitar
function pukeAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "FOOD", "EAT_Vomit_P", 8000, true, false, false)
	end
end
addCommandHandler("vomitar", pukeAnimation, false, false)

-- Animación de rap
function rapAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "LOWRIDER", "RAP_B_Loop", -1, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "LOWRIDER", "RAP_C_Loop", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "LOWRIDER", "RAP_A_Loop", -1, true, false, false)
		end
	end
end
addCommandHandler("rap", rapAnimation, false, false)

-- Animación de apuntar
function aimAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "SHOP", "ROB_Loop_Threat", 99999999, true, false, false)
	end
end
addCommandHandler("apuntar", aimAnimation, false, false)

-- Animación de sentarse
function sitAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if isPedInVehicle(thePlayer) then
			if arg == 2 then
				setPedAnimation(thePlayer, "CAR", "Sit_relaxed")
			else
				setPedAnimation(thePlayer, "CAR", "Tap_hand")
			end
			source = thePlayer
			bindAnimationStopKey()
		else
			if arg == 2 then
				exports.global:applyAnimation(thePlayer, "FOOD", "FF_Sit_Look", -1, true, false, false)
			elseif arg == 3 then
				exports.global:applyAnimation(thePlayer, "Attractors", "Stepsit_loop", -1, true, false, false)
			elseif arg == 4 then
				exports.global:applyAnimation(thePlayer, "BEACH", "ParkSit_W_loop", 1, true, false, false)
			elseif arg == 5 then
				exports.global:applyAnimation(thePlayer, "BEACH", "ParkSit_M_loop", 1, true, false, false)
			else
				exports.global:applyAnimation(thePlayer, "ped", "SEAT_idle", -1, true, false, false)
			end
		end
	end
end
addCommandHandler("sentarse", sitAnimation, false, false)

-- Animación de fumar
function smokeAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "SMOKING", "M_smkstnd_loop", -1, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "LOWRIDER", "M_smkstnd_loop", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "GANGS", "smkcig_prtl", -1, true, false, false)
		end
	end
end
addCommandHandler("fumar", smokeAnimation, false, false)

-- Animación de fumar mientras se inclina
function smokeleanAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "LOWRIDER", "M_smklean_loop", -1, true, false, false)
	end
end
addCommandHandler("fumarinclinado", smokeleanAnimation, false, false)

-- Animación de arrastrar cigarro
function smokedragAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "SMOKING", "M_smk_drag", 4000, true, false, false)
	end
end
addCommandHandler("arrastrarcigarro", smokedragAnimation, false, false)

-- Animación de reír
function laughAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "RAPPING", "Laugh_01", -1, true, false, false)
	end
end
addCommandHandler("reir", laughAnimation, false, false)

-- Animación de carrera de estrellas
function startraceAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "CAR", "flag_drop", 4200, true, false, false)
	end
end
addCommandHandler("carreradeestrellas", startraceAnimation, false, false)

-- Animación de charla en el coche
function carchatAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "CAR_CHAT", "car_talkm_loop", -1, true, false, false)
	end
end
addCommandHandler("charlarencoche", carchatAnimation, false, false)

-- Animación de cansancio
function tiredAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "FAT", "idle_tired", -1, true, false, false)
	end
end
addCommandHandler("cansado", tiredAnimation, false, false)

-- Animación de saludo con choque de manos
function handshakeAnimation(thePlayer, cmd, otherGuy)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		if otherGuy then
			local otherPlayer = exports.global:findPlayerByPartialNick(thePlayer, otherGuy)
			if otherPlayer then
				if (getPedOccupiedVehicle(thePlayer) == false and getPedOccupiedVehicle(otherPlayer) == false) then
					local x, y, z = getElementPosition(thePlayer)
					local tx, ty, tz = getElementPosition(otherPlayer)
					if (getDistanceBetweenPoints3D(x, y, z, tx, ty, tz) < 1) then -- ¿Están al lado uno del otro?
					exports.global:applyAnimation(thePlayer, "GANGS", "hndshkfa", -1, false, false, false)
					exports.global:applyAnimation(otherPlayer, "GANGS", "hndshkfa", -1, false, false, false)
					else
					outputChatBox("Estás demasiado lejos para hacer el saludo con choque de manos con este jugador.", thePlayer, 255, 0, 0)
					end
				else
				outputChatBox("No puedes hacer el saludo con choque de manos si tú o el otro jugador están en un vehículo.", thePlayer, 255, 0, 0)
				end
			end
		else
			exports.global:applyAnimation(thePlayer, "GANGS", "hndshkfa", -1, false, false, false)
		end
	end
end
addCommandHandler("saludar", handshakeAnimation, false, false)


-- /shove animtion -------------------------------------------------
-- Animación de empujar
function shoveAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "GANGS", "shake_carSH", -1, true, false, false)
	end
end
addCommandHandler("empujar", shoveAnimation, false, false)

-- Animación de bofetada
function bitchslapAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "MISC", "bitchslap", -1, true, false, false)
	end
end
addCommandHandler("bofetada", bitchslapAnimation, false, false)

-- Animación de estar impactado
function shockedAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "ON_LOOKERS", "panic_loop", -1, true, false, false)
	end
end
addCommandHandler("impactado", shockedAnimation, false, false)

-- Animación de zambullida
function diveAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "ped", "EV_dive", -1, false, true, false)
	end
end
addCommandHandler("zambullida", diveAnimation, false, false)

-- Animación de qué
function whatAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "RIOT", "RIOT_ANGRY", -1, true, false, false)
	end
end
addCommandHandler("que", whatAnimation, false, false)

-- Animación de caer hacia adelante
function fallfrontAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "ped", "FLOOR_hit_f", -1, false, false, false)
	end
end
addCommandHandler("caeradelante", fallfrontAnimation, false, false)

-- Animación de caer
function fallAnimation(thePlayer)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "ped", "FLOOR_hit", -1, false, false, false)
	end
end
addCommandHandler("caer", fallAnimation, false, false)


-- /walk animation -------------------------------------------------------------------------
local walk = {
	"WALK_armed", "WALK_civi", "WALK_csaw", "WOMAN_walksexy", "WALK_drunk", "WALK_fat", "WALK_fatold", "WALK_gang1", "WALK_gang2", "WALK_old",
	"WALK_player", "WALK_rocket", "WALK_shuffle", "Walk_Wuzi", "woman_run", "WOMAN_runbusy", "WOMAN_runfatold", "woman_runpanic", "WOMAN_runsexy", "WOMAN_walkbusy",
	"WOMAN_walkfatold", "WOMAN_walknorm", "WOMAN_walkold", "WOMAN_walkpro", "WOMAN_walksexy", "WOMAN_walkshop", "run_1armed", "run_armed", "run_civi", "run_csaw",
	"run_fat", "run_fatold", "run_gang1", "run_old", "run_player", "run_rocket", "Run_Wuzi"
}
-- Animación de caminar
function walkAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
	
		if getPedOccupiedVehicle(thePlayer) then
			return
		end
		
		if not walk[arg] then
			arg = 2
		end
		
		exports.global:applyAnimation(thePlayer, "PED", walk[arg], -1, true, true, false)
	end
end
addCommandHandler("caminar", walkAnimation, false, false)
addCommandHandler("caminar2", walkAnimation, false, false)

-- Animación de bate
function batAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "CRACK", "Bbalbat_Idle_02", -1, true, false, false)
		elseif arg == 3 then
			exports.global:applyAnimation(thePlayer, "Baseball", "Bat_IDLE", -1, true, false, false)
		else
			exports.global:applyAnimation(thePlayer, "CRACK", "Bbalbat_Idle_01", -1, true, false, false)
		end
	end
end
addCommandHandler("bate", batAnimation, false, false)

-- Animación de ganar
function winAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	arg = tonumber(arg)
	
	if (logged==1) then
		if arg == 2 then
			exports.global:applyAnimation(thePlayer, "CASINO", "manwinb", 2000, false, false, false)
		else
			exports.global:applyAnimation(thePlayer, "CASINO", "manwind", 2000, false, false, false)
		end
	end
end
addCommandHandler("ganar", winAnimation, false, false)

-- Animación de patada en los testículos
function kickballsAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")
	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "FIGHT_E", "FightKick_B", 1, false, false, false)
	end
end
addCommandHandler("patadastesticulos", kickballsAnimation, false, false)

-- Animación de agarrar botella
function grabbAnimation(thePlayer, cmd, arg)
	local logged = getElementData(thePlayer, "loggedin")

	if (logged==1) then
		exports.global:applyAnimation(thePlayer, "BAR", "Barserve_bottle", 2000, false, false, false)
	end
end
addCommandHandler("agarrarbottle", grabbAnimation, false, false)

-- Animación de beso
function kissingAnimation(thePlayer, commandName, target)
	local logged = getElementData(thePlayer, "loggedin")
	if not target or target == "" then
		outputChatBox("USO: /" .. commandName .. " [Jugador, apodo parcial / ID]", thePlayer, 255, 194, 14)
		return false
	end
	local targetPlayer = exports.global:findPlayerByPartialNick(thePlayer, target)
	if not(logged==1) then
		return false
	end	
		
	if not (targetPlayer) then
		outputChatBox("USO: /" .. commandName .. " [Jugador, apodo parcial / ID]", thePlayer, 255, 194, 14)
		return false
	end

	local x, y, z = getElementPosition(thePlayer)
	local tx, ty, tz = getElementPosition(targetPlayer)
	if (getDistanceBetweenPoints3D(x, y, z, tx, ty, tz)<1) and getPedOccupiedVehicle(thePlayer) == false and getPedOccupiedVehicle(targetPlayer) == false then
		exports.global:applyAnimation(thePlayer, "KISSING", "Grlfrd_Kiss_01", -1, false, false, false)
		exports.global:applyAnimation(targetPlayer, "KISSING", "Grlfrd_Kiss_01", -1, false, false, false)
	end
end
addCommandHandler("besar", kissingAnimation, false, false)

-- Animación de apretón de manos
function realHandshakeAnimation(thePlayer, cmd, otherGuy)
	local logged = getElementData(thePlayer, "loggedin")
	
	if (logged==1) then
		if otherGuy then
			local otherPlayer = exports.global:findPlayerByPartialNick(thePlayer, otherGuy)
			if otherPlayer then
				if (getPedOccupiedVehicle(thePlayer) == false and getPedOccupiedVehicle(otherPlayer) == false) then
					local x, y, z = getElementPosition(thePlayer)
					local tx, ty, tz = getElementPosition(otherPlayer)
					if (getDistanceBetweenPoints3D(x, y, z, tx, ty, tz)<1.5) then -- ¿Están al lado uno del otro?
						exports.global:applyAnimation(thePlayer, "GANGS", "prtial_hndshk_biz_01", -1, false, false, false)
						exports.global:applyAnimation(otherPlayer, "GANGS", "prtial_hndshk_biz_01", -1, false, false, false)
					else
						outputChatBox("Estás demasiado lejos para estrechar la mano a este jugador.", thePlayer, 255, 0, 0)
					end
				else
					outputChatBox("No puedes estrechar la mano si tú o el otro jugador están en un vehículo.", thePlayer, 255, 0, 0)
				end
			end
		else
			exports.global:applyAnimation(thePlayer, "GANGS", "prtial_hndshk_biz_01", -1, false, false, false)
		end
	end
end
addCommandHandler("apretónmanos", realHandshakeAnimation, false, false)
