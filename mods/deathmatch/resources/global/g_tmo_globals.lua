fullName = "Hispanos Roleplay"
shortName = "HRP"
webLink = "hispanosroleplay.com"
discordLink = "discord.gg/cmtMn7Dtcz"
scriptVersion = "v1.4"
globalSpeedType = "kmh" -- use "mph" or "kmh"
globalCurrencyCharacter = "$" -- Could be $, €, £ etc
globalCurrencyName = "dólares" -- Could be $, €, £ etc
starterMoneyAmount = 500
starterBankMoneyAmount = 4000
--[[accentColorRGB = {138,110,190} -- purple
accentColorHEX = "#8a6ebe" -- purple]]
accentColorRGB = {222,85,31} -- orange
accentColorHEX = "#de551f" -- orange
--accentColorRGB = {55,162,23} -- green
--accentColorHEX = "#00A217" -- green

function getCurrencyCharacter()
	return globalCurrencyCharacter
end

function getCurrencyName()
	return globalCurrencyName
end

function getStarterMoney()
	return starterMoneyAmount, starterBankMoneyAmount
end

function getGlobalSpeedType()
	return globalSpeedType
end

function getServerFullName()
	return fullName
end

function getServerShortName()
	return shortName
end

function getServerWebLink()
	return webLink
end

function getScriptVersion()
	return scriptVersion
end

function getServerDiscordLink()
	return discordLink
end

function getServerColour(hex)
	if hex then return accentColorHEX end
	
	return accentColorRGB
end