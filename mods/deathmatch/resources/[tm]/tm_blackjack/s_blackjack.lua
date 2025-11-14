local dealerTimers = {}

--JOIN BJ TABLE
function joinBlackjackGame(thePlayer, seat)
	if thePlayer and seat then
		local gameID = getElementData(seat, "bj:id")
		local chairID = getElementData(seat, "bj:chair")
		if gameID and blackjackTables[gameID] and not blackjackTables[gameID]["players"][chairID] then
			local _, _, rz = getElementRotation(seat)
			setPedRotation(source, rz-90)
			attachElements(thePlayer, seat, 0, 0, 1.3, 0, 0, rz+90)
			exports.global:applyAnimation(thePlayer, "FOOD", "FF_Sit_Look", -1, true, false, true)
			
			local playerCount = countPlayersOnTable(gameID) -- get player count before adding player
			blackjackTables[gameID]["players"][chairID] = thePlayer -- assign player to the players table
			blackjackTables[gameID]["playersstates"][chairID] = false -- its false because they are not ready
			blackjackTables[gameID]["playersbets"][chairID] = nil -- its false because they are not ready
			
			if not blackjackTables[gameID].inProgress then
				setElementData(thePlayer, "blackjack:placingbet", true, true) -- make sure they not placing bet yet
			else
				setElementData(thePlayer, "blackjack:placingbet", false, true) -- make sure they not placing bet yet
			end
			
			setElementData(thePlayer, "blackjack:choosingmove", false, true) -- make sure they can't choose a move yet
			setElementData(thePlayer, "blackjack:standing", false, true)
			setElementData(thePlayer, "blackjack:bust", false, true)
			setElementData(thePlayer, "blackjack:handcount", 0, true) -- reset hand count
			setElementData(thePlayer, "blackjack:table", blackjackTables[gameID].obj, true) -- reset hand count
			setElementData(thePlayer, "blackjack:seat", seat, true) -- reset hand count
			
			setElementData(thePlayer, "blackjack", 1, true)
		
			local gameLevel = getElementData(seat, "blackjack:level")
			triggerClientEvent(thePlayer, "resetBetAmountEv", thePlayer, gameLevel) -- reset the players bet amount, increment and lock in state
			
			triggerEvent("sendAme", thePlayer, "entra a la mesa de las "..blackjackTableLevels[gameLevel].tableName..".")
			
			-- nobody assigned, so we start a new game
			if playerCount == 0 then
				startBlackjackGame(gameID)
			end
		end
	end
end
addEvent("joinBlackjackGameEv", true)
addEventHandler("joinBlackjackGameEv", root, joinBlackjackGame)

--LEAVE BJ TABLE
function leaveBlackjackGame(thePlayer)
	if thePlayer then
		local seat = getElementAttachedTo(thePlayer)
		
		if seat then
			local gameID = getElementData(seat, "bj:id")
			local chairID = getElementData(seat, "bj:chair")
			print("1")
			if gameID and chairID and blackjackTables[gameID]["players"][chairID] == thePlayer then
				if not getElementData(thePlayer, "blackjack:placingbet") or blackjackTables[gameID]["playersbets"][chairID] or dealerTimers[gameID] then
					outputChatBox("No puedes irte hasta que juegues tu apuesta actual o hasta que un juego esté activo.", thePlayer, 255, 0, 0)
					return
				end
			
				playSoundToTable(gameID, "script", 19, math.random(52, 53))
				
				local gameLevel = getElementData(seat, "blackjack:level")
				triggerClientEvent(thePlayer, "resetBetAmountEv", thePlayer, gameLevel) -- reset the players bet amount, increment and lock in state
				exports.global:removeAnimation(thePlayer)
				detachElements(thePlayer, seat)
				
				local x, y, z = getPositionFromElementOffset(seat, -0.75, 0, 0)
				setElementPosition(thePlayer, x, y, z)
				
				blackjackTables[gameID]["players"][chairID] = false -- remove player from players table
				blackjackTables[gameID]["playersstates"][chairID] = nil -- remove player from players table
				blackjackTables[gameID]["playersbets"][chairID] = nil -- remove player from players table
				
				setElementData(thePlayer, "blackjack", false, true)
				setElementData(thePlayer, "blackjack:placingbet", false, true)
				setElementData(thePlayer, "blackjack:choosingmove", false, true)
				setElementData(thePlayer, "blackjack:standing", false, true)
				setElementData(thePlayer, "blackjack:bust", false, true)
				setElementData(thePlayer, "blackjack:handcount", false, true) -- reset hand count
				setElementData(thePlayer, "blackjack:table", false, true)
				
				sendTableDataClient(gameID) -- update cards
				
				triggerEvent("sendAme", thePlayer, "se retira de la mesa de las "..blackjackTableLevels[gameLevel].tableName..".")
				
				local playerCount = countPlayersOnTable(gameID)	-- get the player count after leaving, if 0 we stop the current game if playing
				local activePlayerCount = countActivePlayersOnTable(gameID)	-- get the player count after leaving, if 0 we stop the current game if playing
				if playerCount == 0 then -- no players on table
					stopBlackjackGame(gameID)
				else -- still players in game, so continue
					if blackjackTables[gameID].inProgress and activePlayerCount > 0 then -- check the game is in progress
						if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then return end
						if isPlayerChoosingMove(gameID) then return end
						if sendNextPlayerMove(gameID, chairID) then return end -- is there a next player active?
						if sendFirstPlayerMove(gameID) then return end -- no, is there player in seat 1 active?
						
						startDealerPlay(gameID)
					end
				end
			end
		end
	end
end
addEvent("leaveBlackjackGameEv", true)
addEventHandler("leaveBlackjackGameEv", root, leaveBlackjackGame)

function checkPlayerBlackjackDisconnect()
	if getElementData(source, "blackjack") then
		leaveBlackjackGame(source)
	end
end
addEventHandler("onPlayerWasted", root, checkPlayerBlackjackDisconnect)
addEventHandler("onPlayerQuit", root, checkPlayerBlackjackDisconnect)

--START NEW GAME
function startBlackjackGame(gameID, delay)
	if gameID and blackjackTables[gameID] then
		if not delay then delay = 0 end
		ods("[BJ# "..gameID.."] Game Starting")
		
		local gotPlayers = countPlayersOnTable(gameID)
		
		if gotPlayers == 0 then
			stopBlackjackGame(gameID)
			return
		end
		
		--moved it all up here so it doesn't wait to reset it all
		blackjackTables[gameID].dealercards = {}
		blackjackTables[gameID].playerscards = {}
		blackjackTables[gameID].playersbets = {}
		blackjackTables[gameID].pot = 0
		blackjackTables[gameID].deck = table.copy(masterdeck, true)
		
		if blackjackTables[gameID].startTimer and isTimer(blackjackTables[gameID].startTimer) then killTimer(blackjackTables[gameID].startTimer) end -- if the timer exists, kill it, or it goes mental
		
		if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
		dealerTimers[gameID] = setTimer(function()
			setElementData(blackjackTables[gameID]["dealer"], "blackjack:handcount", 0, true)
			
			playSoundToTable(gameID, "script", 19, 10) -- place ur bets
			
			for k, player in pairs(blackjackTables[gameID]["players"]) do
				if player and isElement(player) then
					-- reset all game stats etc for each player
					setElementData(player, "blackjack:placingbet", true, true)
					setElementData(player, "blackjack:standing", false, true)
					setElementData(player, "blackjack:bust", false, true)
					setElementData(player, "blackjack:handcount", 0, true)
					setElementData(player, "blackjack:dealerhandcount", 0, true)
					
					local seat = getElementData(player, "blackjack:seat")
					local gameLevel = getElementData(seat, "blackjack:level")
					triggerClientEvent(player, "resetBetAmountEv", player, gameLevel) -- reset the players bet amount, increment and lock in state
					
					gotPlayers = true
				end
			end
	
			outputTableChatBox(gameID, "[BJ] Un nuevo juego de blackjack iniciará en 15 segundos!", 0, 255, 0)
			
			if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
			blackjackTables[gameID].startTimer = setTimer(function()
				blackjackTables[gameID].startTimer = false
				blackjackTables[gameID].inProgress = true
				
				dealPlayerCards(gameID)
			end, 1000 * blackjackGameStartTimeSeconds, 1)
			
			sendTableDataClient(gameID) -- update cards
		end, delay * 1000, 1)
	end
end

--TOTALLY END GAME
function stopBlackjackGame(gameID)
	if gameID and blackjackTables[gameID] then
		ods("[BJ# "..gameID.."] Game Stopping")
		
		if blackjackTables[gameID].startTimer and isTimer(blackjackTables[gameID].startTimer) then killTimer(blackjackTables[gameID].startTimer) end
		blackjackTables[gameID].startTimer = false
		
		blackjackTables[gameID].dealercards = {}
		blackjackTables[gameID].playerscards = {}
		blackjackTables[gameID].playersbets = {}
		blackjackTables[gameID].pot = 0
		blackjackTables[gameID].inProgress = false
		
		setElementData(blackjackTables[gameID]["dealer"], "blackjack:handcount", false, true)
		
		if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
		
		sendTableDataClient(gameID) -- update cards
	end
end

--DEAL CARDS
function dealPlayerCards(gameID)
	if gameID and blackjackTables[gameID] then
		local playerCount = countPlayersOnTable(gameID)
		if playerCount > 0 then
			local playersOnTable = getPlayersOnTable(gameID)
			local activePlayers = getActivePlayersOnTable(gameID)
			local activePlayersCount = countActivePlayersOnTable(gameID)

			for k, player in pairs(playersOnTable) do
				if player and isElement(player) then
					if blackjackTables[gameID]["playersbets"][k] then -- got a bet locked in
						activePlayersCount = activePlayersCount + 1 -- bump up player count
					else
						outputChatBox("[BJ] No hiciste una apuesta y te quedarás sentado en esta ronda!", player, 255, 0, 0) -- did not place a bet
						setElementData(player, "blackjack:placingbet", false, true)
					end
					
					setElementData(player, "blackjack:placingbet", false, true) -- no longer placing a bet
				end
			end
			
			playSoundToTable(gameID, "script", 19, math.random(26, 28)) -- no more bets pls
			
			if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
			dealerTimers[gameID] = setTimer(function() -- card draw timer
				local finishedDrawing = false
				local activePlayers = getActivePlayersOnTable(gameID)
				
				local x, y, z = getElementPosition(blackjackTables[gameID]["dealer"])
				if activePlayers[1] and not blackjackTables[gameID]["playerscards"][1] then
					local px, py, pz = getElementPosition(activePlayers[1])
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard(activePlayers[1], gameID, 1)
					outputTableChatBox(gameID, "[BJ] "..getPlayerName(activePlayers[1]):gsub("_", " ").." recibe un "..name..".", 200, 200, 200)
				elseif activePlayers[2] and not blackjackTables[gameID]["playerscards"][2] then
					local px, py, pz = getElementPosition(activePlayers[2])
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard(activePlayers[2], gameID, 2)
					outputTableChatBox(gameID, "[BJ] "..getPlayerName(activePlayers[2]):gsub("_", " ").." recibe un "..name..".", 200, 200, 200)
				elseif activePlayers[3] and not blackjackTables[gameID]["playerscards"][3] then
					local px, py, pz = getElementPosition(activePlayers[3])
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard(activePlayers[3], gameID, 3)
					outputTableChatBox(gameID, "[BJ] "..getPlayerName(activePlayers[3]):gsub("_", " ").." recibe un "..name..".", 200, 200, 200)
				elseif activePlayers[1] and blackjackTables[gameID]["playerscards"][1] and not blackjackTables[gameID]["playerscards"][1][2] then
					local px, py, pz = getElementPosition(activePlayers[1])
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard(activePlayers[1], gameID, 1)
					outputTableChatBox(gameID, "[BJ] "..getPlayerName(activePlayers[1]):gsub("_", " ").." recibe un "..name..".", 200, 200, 200)
					
					local newCardCount = countBlackjackHand(activePlayers[1], gameID, 1)
					if newCardCount == 21 then -- you got 21
						playSoundToTable(gameID, "script", 19, 11)
						setElementData(activePlayers[1], "blackjack:standing", true, true)
					end
				elseif activePlayers[2] and blackjackTables[gameID]["playerscards"][2] and not blackjackTables[gameID]["playerscards"][2][2] then
					local px, py, pz = getElementPosition(activePlayers[2])
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard(activePlayers[2], gameID, 2)
					outputTableChatBox(gameID, "[BJ] "..getPlayerName(activePlayers[2]):gsub("_", " ").." recibe un "..name..".", 200, 200, 200)
					
					local newCardCount = countBlackjackHand(activePlayers[2], gameID, 2)
					if newCardCount == 21 then -- you got 21
						playSoundToTable(gameID, "script", 19, 11)
						setElementData(activePlayers[2], "blackjack:standing", true, true)
					end
				elseif activePlayers[3] and blackjackTables[gameID]["playerscards"][3] and not blackjackTables[gameID]["playerscards"][3][2] then
					local px, py, pz = getElementPosition(activePlayers[3])
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard(activePlayers[3], gameID, 3)
					outputTableChatBox(gameID, "[BJ] "..getPlayerName(activePlayers[3]):gsub("_", " ").." recibe un "..name..".", 200, 200, 200)
					
					local newCardCount = countBlackjackHand(activePlayers[3], gameID, 3)
					if newCardCount == 21 then -- you got 21
						playSoundToTable(gameID, "script", 19, 11)
						setElementData(activePlayers[3], "blackjack:standing", true, true)
					end
				else
					finishedDrawing = true
				end
				
				if not finishedDrawing then
					sendTableDataClient(gameID) -- update cards
				end
				
				if finishedDrawing then -- all cards have been drawn, now go to dealer
					local activePlayersCount = countActivePlayersOnTable(gameID)
					
					local px, py, pz = getElementPosition(getElementParent(blackjackTables[gameID]["dealer"]))
					setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
					
					if activePlayersCount > 0 then -- only do these if there is player
						dealDealersCards(gameID)
					else
						if countPlayersOnTable(gameID) == 0 then -- player count is 0
							ods("0 jugadores en la mesa, corta el juego 1")
							stopBlackjackGame(gameID) -- so we stop it
						else
							outputTableChatBox(gameID, "[BJ] No se realizaron apuestas!", 255, 0, 0)
							
							startBlackjackGame(gameID, 5)
						end
					end
				end
			end, 2000, 0) -- card draw timer end
		else -- player count is 0
			ods("0 players on table, cut game 2")
			stopBlackjackGame(gameID) -- so we stop it
		end
	end
end

function dealDealersCards(gameID)
	if gameID and blackjackTables[gameID] then		
		if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
		dealerTimers[gameID] = setTimer(function() -- card draw timer
			--if not blackjackTables[gameID].inProgress then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil return end
			
			setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
			local card, cardtype, name = giveRandomCard("dealer", gameID, 3)
			local newDealerCardCount = countBlackjackHand("dealer", gameID, 3)
			
			sendTableDataClient(gameID) -- update cards
			
			if #blackjackTables[gameID]["dealercards"] == 2 then
				outputTableChatBox(gameID, "[BJ] El crupier ha sacado una carta boca abajo.", 200, 200, 200)
				
				if sendFirstPlayerMove(gameID) then return end
					
				-- if we got here it means ^ never happened, so all players are bust or standing
				startDealerPlay(gameID)
			else
				outputTableChatBox(gameID, "[BJ] El crupier ha sacado un "..(name ~= "" and name or card)..".", 200, 200, 200)
			end
		end, 2000, 2)
	end
end

function chooseBlackjackMove(thePlayer, gameID, chairID, moveType) --PERFORM MOVE
	if thePlayer and chairID and gameID then
		local initialTimer = 2000
		if moveType == "hit" then -- give player card
			local x, y, z = getElementPosition(blackjackTables[gameID]["dealer"])
			local px, py, pz = getElementPosition(thePlayer)
			setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
			
			setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
			triggerEvent("sendAme", thePlayer, "elige sacar una carta.")
			
			if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
			dealerTimers[gameID] = setTimer(function()
				local card, cardtype, name = giveRandomCard(thePlayer, gameID, chairID)
				outputChatBox("[BJ] Te repartieron un "..(name ~= "" and name or card)..".", thePlayer, 255, 255, 255)
				
				local newCardCount = countBlackjackHand(thePlayer, gameID, chairID)
				
				if newCardCount > 21 then
					triggerEvent("sendAme", thePlayer, "se pasa con "..newCardCount..".")
					setElementData(thePlayer, "blackjack:bust", true, true)

					outputChatBox("[BJ] Te pasaste del 21!", thePlayer, 255, 0, 0)
					playSoundToTable(gameID, "script", 19, math.random(13, 14)) -- you bust
				elseif newCardCount == 21 then
					triggerEvent("sendAme", thePlayer, "logra hacer un 21.")
					
					playSoundToTable(gameID, "script", 19, 40) -- you got 21
					setElementData(thePlayer, "blackjack:standing", true, true)
				end
				
				sendTableDataClient(gameID) -- update cards, moved it here since no need to update them if standing
				
				-- set dealer facing back to the table
				local x, y, z = getElementPosition(blackjackTables[gameID]["dealer"])
				local px, py, pz = getElementPosition(getElementParent(blackjackTables[gameID]["dealer"]))
				setPedRotation(blackjackTables[gameID]["dealer"], findRotation(x,y,px,py))
			end, initialTimer, 1)
			initialTimer = initialTimer + 2000
		elseif moveType == "stand" then -- player chose to stand
			local currentCardCount = countBlackjackHand(thePlayer, gameID, chairID)
			
			triggerEvent("sendAme", thePlayer, "está plantado en "..currentCardCount..".")
			setElementData(thePlayer, "blackjack:standing", true, true)
		--[[elseif moveType == "doubledown" then -- player chose to doubledown, will finish this at a later date if felt necessary
			local currentCardCount = countBlackjackHand(thePlayer, gameID, chairID)
			
			triggerEvent("sendAme", thePlayer, "has chosen to double down.")
			setElementData(thePlayer, "blackjack:standing", true, true)]]
		end
		
		setElementData(thePlayer, "blackjack:choosingmove", false, true)
		
		--if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
		dealerTimers[gameID] = setTimer(function()
			if sendNextPlayerMove(gameID, chairID) then return end -- is there a next player active?
			if sendFirstPlayerMove(gameID) then return end -- no, is there player in seat 1 active?
			
			-- didn't get either of those, now it's dealers turn

			startDealerPlay(gameID)
		end, initialTimer, 1)
	end
end
addEvent("chooseBlackjackMoveEv", true)
addEventHandler("chooseBlackjackMoveEv", root, chooseBlackjackMove)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function startDealerPlay(gameID)
	if blackjackTables[gameID] then
		ods("[BJ# "..gameID.."] - Dealers turn")
		if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then
			killTimer(dealerTimers[gameID])
			dealerTimers[gameID] = nil
			ods("Killed dealerTimer")
		end
		
		local activePlayers = countActivePlayersOnTable(gameID)
		if activePlayers == 0 then -- everybody is out
			local currentPot = getTablePot(gameID)
			outputTableChatBox(gameID, "[BJ] #ff0000Todos los jugadores se pasaron, #00FF00la casa gana "..currencyCharacter..""..exports["global"]:formatMoney(currentPot)..".", 200, 200, 200, true)
			
			unflipDealerCard(gameID) -- set the card unflipped so we can see it m8
			local dealerCardCount = countBlackjackHand("dealer", gameID, 3)
			sendTableDataClient(gameID) -- update cards
			playSoundToTable(gameID, "script", 19, 19) -- house wins
			
			--aaaaaaaaaaaaall cash goes to the casino m8, no reason to calculate anything.
			setTimer(function()
				startBlackjackGame(gameID, 5)
			end, 1500, 1)
			return
		else
			--ods("some players are in, do dealer stuff.")
			unflipDealerCard(gameID) -- set the card unflipped so we can see it m8, put this before countBlackjackHand because cbjh will update all players with the dealers hand count
			local dealerCardCount = countBlackjackHand("dealer", gameID, 3)
			sendTableDataClient(gameID) -- update cards to see flipped card
				
			if dealerCardCount < 17 then
				if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end
				dealerTimers[gameID] = setTimer(function()
					if not blackjackTables[gameID].inProgress then 
						if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil return end
					end
			
					setPedAnimation(blackjackTables[gameID]["dealer"], "CASINO", "dealone", 1000, true, false, false, false, 250, false) -- dealer do deal anim
					local card, cardtype, name = giveRandomCard("dealer", gameID, 3)
					sendTableDataClient(gameID) -- update cards
					
					local finishedDraw = false -- if the dealer has finished drawing or not
					local newDealerCardCount = countBlackjackHand("dealer", gameID, 3)
					outputTableChatBox(gameID, "[BJ] El crupier ha sacado un "..(name ~= "" and name or card)..".", 200, 200, 200)
						
					if newDealerCardCount == 21 then -- 21
						--ods("dealer 21")
						finishedDraw = true
					elseif newDealerCardCount > 21 then -- over 21
						--ods("dealer bust")
						finishedDraw = true
					elseif newDealerCardCount > 16 then -- 17 or up 
						--ods("17 or up")
						finishedDraw = true
					end
					
					if finishedDraw then
						calculateBlackjackWinnings(gameID)
					end
				end, 2000, 0)
			elseif dealerCardCount == 21 then -- dealer has natural blackjack, 21 in first 2 cards
				local currentPot = getTablePot(gameID)
				outputTableChatBox(gameID, "[BJ] #ff0000El crupier logra Blackjack, #00FF00la casa gana "..currencyCharacter..""..exports["global"]:formatMoney(currentPot)..".", 200, 200, 200, true)
				
				playSoundToTable(gameID, "script", 19, 19) -- house wins
				
				--aaaaaaaaaaaaall cash goes to the casino m8, no reason to calculate anything.
				setTimer(function()
					startBlackjackGame(gameID, 5)
				end, 1500, 1)
				return
			else -- not an automatic win to dealer, so lets go calculate some shit
				--ods("Dealer stands")
				sendTableDataClient(gameID) -- update cards
				
				calculateBlackjackWinnings(gameID)
			end
		end
	end
end

function calculateBlackjackWinnings(gameID)
	if blackjackTables[gameID] then
		if dealerTimers[gameID] and isTimer(dealerTimers[gameID]) then killTimer(dealerTimers[gameID]) dealerTimers[gameID] = nil end -- kill the dealer timer
		
		--ods("calculate the winnings")
		local dealerCardCount = countBlackjackHand("dealer", gameID, 3)
		local dealerWins = true
		local activePlayers = getActivePlayersOnTable(gameID)
		if dealerCardCount > 21 then -- did dealer bust?
			dealerWins = false -- yes
		else -- no
			if activePlayers then
				for k, player in pairs(activePlayers) do
					if player and isElement(player) then
						local playerCardCount = countBlackjackHand(player, gameID, k)
						if playerCardCount > dealerCardCount or playerCardCount == dealerCardCount then
							dealerWins = false
							break
						end
					end
				end
			end
		end
		
		setTimer(function()
			local dealerCardCount = countBlackjackHand("dealer", gameID, 3)
			if dealerWins then
				playSoundToTable(gameID, "script", 19, 19) -- house wins
				
				local currentPot = getTablePot(gameID)
				outputTableChatBox(gameID, "[BJ] El crupier vence a todos los jugadores, #00FF00la casa gana "..currencyCharacter..""..exports["global"]:formatMoney(currentPot)..".", 200, 200, 200, true)
			else
				local activePlayers = getActivePlayersOnTable(gameID)
				if activePlayers then
					for k, player in pairs(activePlayers) do
						if player and isElement(player) then
							local betModifier = false
							local playerCardCount = countBlackjackHand(player, gameID, k)
							local playerBet = blackjackTables[gameID]["playersbets"][k]
							if playerCardCount == 21 and #blackjackTables[gameID]["playerscards"][k] == 2 then
								betModifier = 2.5
								outputChatBox("[BJ] Tienes Blackjack y ganaste "..betModifier.."x de "..currencyCharacter..""..playerBet.." por la apuesta realizada.", player, 0, 255, 0)
							elseif dealerCardCount > 21 then
								betModifier = 2
								outputChatBox("[BJ] #FF0000El crupier ha perdido con "..dealerCardCount..", #00FF00tú tenías "..playerCardCount.." y ganaste "..betModifier.."x tu apuesta de "..currencyCharacter..""..playerBet..".", player, 0, 255, 0, true)
							elseif (playerCardCount > dealerCardCount) then
								betModifier = 2
								outputChatBox("[BJ] Has vencido al crupier con "..dealerCardCount.." a "..playerCardCount.." y ganaste "..betModifier.."x tu apuesta de "..currencyCharacter..""..playerBet..".", player, 0, 255, 0)
							elseif playerCardCount == dealerCardCount then
								betModifier = 1
								outputChatBox("[BJ] Has igualado al crupier con "..dealerCardCount.." a "..playerCardCount.." y recuperaste tu apuesta de "..currencyCharacter..""..playerBet..".", player, 255, 255, 255)
							else
								ods("Algo salió mal con el jugador "..k..". ID del juego: "..gameID)
								ods("Cantidad de cartas del jugador: "..playerCardCount)
								ods("Cantidad de cartas del crupier: "..dealerCardCount)
							end
							
							if betModifier and playerBet then
								exports["global"]:giveMoney(player, math.floor(playerBet * betModifier))
							end
						end
					end
				end
				
				local currentPot = getTablePot(gameID)
				outputTableChatBox(gameID, "[BJ] Todas las ganancias han sido manejadas.", 0, 255, 0, true)
			end
		
			startBlackjackGame(gameID, 5)
		end, 1500, 1)
	end
end