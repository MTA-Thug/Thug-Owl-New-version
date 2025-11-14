function givePlayerHealthStats(thePlayer, amounts)
	if thePlayer and isElement(thePlayer) and amounts and type(amounts) == "table" then
		local healthStats = getElementData(thePlayer, "character:health")
		
		if healthStats.hunger then
			healthStats.hunger = healthStats.hunger + amounts.food
			
			if healthStats.hunger > 100 then
				healthStats.hunger = 100
			end
			
			healthStats.thirst = healthStats.thirst + amounts.water
			
			if healthStats.thirst > 100 then
				healthStats.thirst = 100
			end
			
			healthStats.stamina = healthStats.stamina + amounts.stamina
			
			if healthStats.stamina > 100 then
				healthStats.stamina = 100
			end
			
			if amounts.health > 0 then
				local currentHealth = getElementHealth(thePlayer)
				local newHealth = currentHealth + amounts.health
				
				if newHealth > 100 then
					newHealth = 100
				end
				
				setElementHealth(thePlayer, newHealth)
			end
			
			setElementData(thePlayer, "character:health", healthStats, true)
		end
	end
end

function setPlayerHealthStats(thePlayer, amounts)
	if thePlayer and isElement(thePlayer) and amounts and type(amounts) == "table" then
		local healthStats = getElementData(thePlayer, "character:health")
		
		if healthStats.hunger and amounts.food then
			healthStats.hunger = tonumber(amounts.food) or 0
			
			if healthStats.hunger > 100 then
				healthStats.hunger = 100
			end
		end
		
		if healthStats.thirst and amounts.water then
			healthStats.thirst = tonumber(amounts.water) or 0
			
			if healthStats.thirst > 100 then
				healthStats.thirst = 100
			end
		end
		
		if healthStats.stamina and amounts.stamina then
			healthStats.stamina = tonumber(amounts.stamina) or 0
			
			if healthStats.stamina > 100 then
				healthStats.stamina = 100
			end
		end
			
		if healthStats.health and amounts.health then
			if amounts.health > 0 then
				local currentHealth = getElementHealth(thePlayer)
				local newHealth = tonumber(amounts.health) or 0
				
				if newHealth > 100 then
					newHealth = 100
				end
				
				setElementHealth(thePlayer, newHealth)
			end
		end
			
		setElementData(thePlayer, "character:health", healthStats, true)
	end
end

function setPlayerThirstCmd(thePlayer, commandName, targetPlayer, thirst)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not tonumber(thirst) or not (targetPlayer) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Player Partial Nick / ID] [Thirst]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if tonumber(thirst) < 0 or tonumber(thirst) > 100 then
					outputChatBox("Invalid thirst value.", thePlayer, 255, 0, 0)
				else
					outputChatBox("Player " .. targetPlayerName .. " has received " .. thirst .. " Thirst.", thePlayer, 0, 255, 0)

					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETTHIRST "..thirst)
					
					setPlayerHealthStats(targetPlayer, {water=thirst})
				end
			end
		end
	end
end
addCommandHandler("setthirst", setPlayerThirstCmd, false, false)

function setPlayerHungerCmd(thePlayer, commandName, targetPlayer, hunger)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not tonumber(hunger) or not (targetPlayer) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Player Partial Nick / ID] [Hunger]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if tonumber(hunger) < 0 or tonumber(hunger) > 100 then
					outputChatBox("Invalid hunger value.", thePlayer, 255, 0, 0)
				else
					outputChatBox("Player " .. targetPlayerName .. " has received " .. hunger .. " Hunger.", thePlayer, 0, 255, 0)

					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETHUNGER "..hunger)
					
					setPlayerHealthStats(targetPlayer, {food=hunger})
				end
			end
		end
	end
end
addCommandHandler("sethunger", setPlayerHungerCmd, false, false)

function setPlayerStaminaCmd(thePlayer, commandName, targetPlayer, stamina)
	if (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
		if not tonumber(stamina) or not (targetPlayer) then
			outputChatBox("SYNTAX: /" .. commandName .. " [Player Partial Nick / ID] [Stamina]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)

			if targetPlayer then
				if tonumber(stamina) < 0 or tonumber(stamina) > 100 then
					outputChatBox("Invalid stamina value.", thePlayer, 255, 0, 0)
				else
					outputChatBox("Player " .. targetPlayerName .. " has received " .. stamina .. " Stamina.", thePlayer, 0, 255, 0)

					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETSTAMINA "..stamina)
					
					setPlayerHealthStats(targetPlayer, {stamina=stamina})
				end
			end
		end
	end
end
addCommandHandler("setstamina", setPlayerStaminaCmd, false, false)