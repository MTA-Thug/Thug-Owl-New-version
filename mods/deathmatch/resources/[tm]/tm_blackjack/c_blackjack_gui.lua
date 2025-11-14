setCameraTarget(localPlayer)

local showingBJGUI = false
local sx, sy = guiGetScreenSize()
local betIncrement = 1
local currentBet = 1
local currentTableLevel = 1
local lockedIn = false
local cameraState = false

local serverColour = exports["global"]:getServerColour()

local currencyCharacter = exports["global"]:getCurrencyCharacter()
local timeremainingTick = false
function showBlackjackGUI()
	if not serverColour then
		serverColour = exports["global"]:getServerColour()
	end
	--CONTROLS GUI LEFT
	local offset = 50
	dxDrawRectangle(10, sy-310+offset, 250, 30, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), false) -- BACKGROUND
	dxDrawRectangle(10, sy-280+offset, 250, 190, tocolor(20, 20, 20, 150)) -- BACKGROUND
	
	dxDrawText("Control de Blackjack:", 20, sy-300+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Click Izquierdo en Ti ~ Salir de la Mesa", 20, sy-270+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Flecha Arriba ~ Aumentar Apuesta", 20, sy-250+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Flecha Abajo ~ Disminuir Apuesta", 20, sy-230+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Enter - Realizar Apuesta", 20, sy-210+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("E ~ Pedir Carta", 20, sy-190+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Q ~ Plantarse", 20, sy-170+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("C ~ Cámara", 20, sy-150+offset, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	
	
	--GAME STUFF RIGHT
	local offsetr = 50
	dxDrawRectangle(sx-260, sy-310+offsetr, 250, 30, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), false) -- BACKGROUND
	dxDrawRectangle(sx-260, sy-280+offsetr, 250, 190, tocolor(20, 20, 20, 150)) -- BACKGROUND
	
	dxDrawText("Estado del juego:", sx-250, sy-300+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	
	local timeremaining = ""
	local currentState = "Esperando..."
	if getElementData(localPlayer, "blackjack:placingbet") then		
		currentState = "Colocando apuesta"
	elseif getElementData(localPlayer, "blackjack:bust") then		
		currentState = "Te pasaste"
	elseif getElementData(localPlayer, "blackjack:standing") then
		currentState = "Plantado"
		if getElementData(localPlayer, "blackjack:choosingmove") then
			local realChair = getElementAttachedTo(localPlayer) -- get players chair
			if realChair then
				local gameID = getElementData(realChair, "bj:id")
				local chairID = getElementData(realChair, "bj:chair")
				if gameID and chairID then
					triggerServerEvent("chooseBlackjackMoveEv", localPlayer, localPlayer, gameID, chairID, "stand")
					setElementData(localPlayer, "blackjack:choosingmove", false, true)
				end
			end
		end
	elseif getElementData(localPlayer, "blackjack:choosingmove") then
		currentState = "Eligiendo movimiento"
		if not timeremainingTick then
			timeremainingTick = getTickCount()
		end
		
		timeremaining = (getTickCount() - timeremainingTick) / 1000
	elseif currentState == "Esperando..." then
		timeremainingTick = false
	end
	
	local hand = 0
	local dealerhand = 0
	if getElementData(localPlayer, "blackjack:handcount") then
		hand = getElementData(localPlayer, "blackjack:handcount")
		dealerhand = getElementData(localPlayer, "blackjack:dealerhandcount") or 0
	end
	
	dxDrawText("Estado del jugador: "..currentState.."", sx-250, sy-270+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	if lockedIn then
		dxDrawText("Apuesta actual: "..currencyCharacter..""..exports["global"]:formatMoney(currentBet).." - Bloqueada ", sx-250, sy-250+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	else
		dxDrawText("Apuesta actual: "..currencyCharacter..""..exports["global"]:formatMoney(currentBet).."", sx-250, sy-250+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	end
	dxDrawText("Mano actual: "..hand.."", sx-250, sy-230+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Mano del crupier: "..dealerhand.."", sx-250, sy-210+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	
	if timeremaining ~= "" then
		dxDrawText("Tiempo restante: ".. math.floor(timeremaining) .." de 15 segundos", sx-250, sy-170+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
		
		if timeremaining > blackjackMoveTimeSeconds then
			local realChair = getElementAttachedTo(localPlayer) -- get players chair
			if realChair then
				local gameID = getElementData(realChair, "bj:id")
				local chairID = getElementData(realChair, "bj:chair")
				if gameID and chairID then
					timeremainingTick = false
					setElementData(localPlayer, "blackjack:choosingmove", false, true)
					triggerServerEvent("chooseBlackjackMoveEv", localPlayer, localPlayer, gameID, chairID, "hit")
				end
			end
		end
	end
	
	dxDrawText("Blackjack = 2.5x (apuesta)", sx-250, sy-150+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("21 = 2x (apuesta)", sx-250, sy-130+offsetr, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	
	if cameraState and getElementData(localPlayer, "blackjack:table") then
		local theTable = getElementData(localPlayer, "blackjack:table")
		if theTable then
			local x, y, z = getPositionFromElementOffset(theTable, 0, -0.625, 0)
			local rx, ry, rz = getElementRotation(theTable)
			setCameraMatrix(x, y, z+1.75, x, y, z, rz)
		else
			cameraState = false
			setCameraTarget(localPlayer)
		end
	end
end

function showBlackjackDetails()
	if not cameraState then
		local px, py, pz = getElementPosition(localPlayer)
		local players = getElementsWithinRange(px, py, pz, 3, "player")
		local dealers = getElementsWithinRange(px, py, pz, 3, "ped")
		if players then
			for k, v in pairs(players) do
				if getElementData(v, "blackjack:handcount") then
					local cx, cy, cz = getElementPosition(v)
					local wx, wy = getScreenFromWorldPosition(cx, cy, cz)
					if wy then
						wy = wy + 60
						dxDrawText("Mano actual:", wx, wy, wx, wy, tocolor(255, 255, 255, 255), 0.9, "default-bold", "center", "top", false, false, false, true, true)
						wy = wy + 13
						
						local color2 = false
						local color = tocolor(255, 255, 255)
						local handCount = getElementData(v, "blackjack:handcount")
						if getElementData(v, "blackjack:choosingmove") and not getElementData(v, "blackjack:standing") and not getElementData(v, "blackjack:bust") then
							color2 = tocolor(20, 240, 200)
						end
						
						if getElementData(v, "blackjack:standing") then
							color = tocolor(240, 120, 20)
						elseif handCount == 21 then
							color = tocolor(0, 255, 0)
						elseif handCount > 21 then
							color = tocolor(255, 0, 0)
						end
						
						dxDrawText(""..handCount.."", wx, wy, wx, wy, color, 0.9, "default-bold", "center", "top", false, false, false, true, true)
						wy = wy + 13
						if color2 then
							dxDrawText("* Es su turno *", wx, wy, wx, wy, color2, 0.9, "default-bold", "center", "top", false, false, false, true, true)
						end
					end
				end
			end
		end
		if dealers then
			for k, v in pairs(dealers) do
				if getElementData(v, "blackjack:handcount") then
					local cx, cy, cz = getElementPosition(v)
					local wx, wy = getScreenFromWorldPosition(cx, cy, cz)
					if wy then
						wy = wy -30
						dxDrawText("Mano actual:", wx, wy, wx, wy, tocolor(255, 255, 255, 255), 0.9, "default-bold", "center", "top", false, false, false, true, true)
						wy = wy + 13
						
						local color = tocolor(255, 255, 255)
						local handCount = getElementData(v, "blackjack:handcount")
						if not tonumber(handCount) then
							color = tocolor(255, 255, 255)
						elseif handCount > 16 then
							color = tocolor(240, 120, 20)
						elseif handCount == 21 then
							color = tocolor(0, 255, 0)
						elseif handCount > 21 then
							color = tocolor(255, 0, 0)
						end
						
						dxDrawText(""..handCount.."", wx, wy, wx, wy, color, 0.9, "default-bold", "center", "top", false, false, false, true, true)
					end
				end
			end
		end
	end
end
addEventHandler("onClientRender", root, showBlackjackDetails)

function resetBetAmount(tableLevel)
	betIncrement = 1
	currentBet = blackjackTableLevels[tableLevel].betIncrements[1]
	currentTableLevel = tableLevel
	lockedIn = false
end
addEvent("resetBetAmountEv", true)
addEventHandler("resetBetAmountEv", root, resetBetAmount)

function playerPressedKey(button, press)
	if not isCursorShowing() and not isConsoleActive() and not isChatBoxInputActive()  and showingBJGUI then
		if (press) then -- Only output when they press it down
			if button == "c" then
				if not cameraState then
					cameraState = true
				else
					cameraState = false
					setCameraTarget(localPlayer)
				end
				
				return
			end
			
			if getElementData(localPlayer, "blackjack:placingbet") then -- check if player is placing bet
				if button == "arrow_u" then -- increase bet
					local newBetIncrement = betIncrement + 1
					if blackjackTableLevels[currentTableLevel]["betIncrements"][newBetIncrement] then
						if exports["global"]:hasMoney(localPlayer, blackjackTableLevels[currentTableLevel]["betIncrements"][newBetIncrement]) then -- does he have it?
							playSoundFrontEnd(18)
							currentBet = blackjackTableLevels[currentTableLevel]["betIncrements"][newBetIncrement]
							betIncrement = newBetIncrement
						else -- no
							outputChatBox("No tienes suficiente dinero para hacer esta apuesta!", 255, 0, 0)
							playSoundFrontEnd(15)
						end
					end
				elseif button == "arrow_d" then -- decrease bet
					local newBetIncrement = betIncrement - 1
					if blackjackTableLevels[currentTableLevel]["betIncrements"][newBetIncrement] then
						playSoundFrontEnd(18)
						
						currentBet = blackjackTableLevels[currentTableLevel]["betIncrements"][newBetIncrement]
						betIncrement = newBetIncrement 
					end
				elseif button == "enter" then
					local realChair = getElementAttachedTo(localPlayer) -- get players chair
					if realChair then
						local gameID = getElementData(realChair, "bj:id")
						local chairID = getElementData(realChair, "bj:chair")
						if gameID and chairID then
							timeremainingTick = false
							lockedIn = true
							triggerServerEvent("placeBetBlackjackEv", localPlayer, localPlayer, gameID, chairID, currentBet)
						end
					end
				end
			elseif getElementData(localPlayer, "blackjack:choosingmove") then -- are we choosing next move?
				if button == "e" then -- HIT
					local realChair = getElementAttachedTo(localPlayer) -- get players chair
					if realChair then
						local gameID = getElementData(realChair, "bj:id")
						local chairID = getElementData(realChair, "bj:chair")
						if gameID and chairID then
							timeremainingTick = false
							setElementData(localPlayer, "blackjack:choosingmove", false) -- do this client side too so it happens instantly to prevent multi presses before server receives it
							triggerServerEvent("chooseBlackjackMoveEv", localPlayer, localPlayer, gameID, chairID, "hit")
						end
					end
				elseif button == "q" then -- STAND
					local realChair = getElementAttachedTo(localPlayer) -- get players chair
					if realChair then
						local gameID = getElementData(realChair, "bj:id")
						local chairID = getElementData(realChair, "bj:chair")
						if gameID and chairID then
							timeremainingTick = false 
							setElementData(localPlayer, "blackjack:standing", false) -- do this client side too so it happens instantly to prevent multi presses before server receives it
							triggerServerEvent("chooseBlackjackMoveEv", localPlayer, localPlayer, gameID, chairID, "stand")
						end
					end
				end
			end
		end
	end
end
addEventHandler("onClientKey", root, playerPressedKey)

function blackjackTableStateChange(theKey, oldValue, newValue)
    if source == localPlayer and (theKey == "blackjack") then
		if newValue == 1 then
			if not showingBJGUI then
				showingBJGUI = true
				betIncrement = 1
				currentBet = 10
				lockedIn = false
				
				addEventHandler("onClientRender", root, showBlackjackGUI)
			end
		else	
			if showingBJGUI then
				showingBJGUI = false
				removeEventHandler("onClientRender", root, showBlackjackGUI)
			end
		end
    end
end
addEventHandler("onClientElementDataChange", root, blackjackTableStateChange)