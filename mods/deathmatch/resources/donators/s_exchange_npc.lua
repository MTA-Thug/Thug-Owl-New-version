mysql = exports.mysql

function buyDonCoinFromMaxime(thePlayer)
	if thePlayer then
		local gameAccountID = getElementData(thePlayer, "account:id")
		local currentDonCoins = getElementData(thePlayer, "account:credits")
		if exports["global"]:hasMoney(thePlayer, 5000) then
			if exports.mysql:query_free("UPDATE `accounts` SET `credits`=credits+1 WHERE `id`='".. tostring(gameAccountID) .."'") then
				exports['anticheat']:changeProtectedElementDataEx(thePlayer, "account:credits", currentDonCoins+1, true)
				exports["global"]:takeMoney(thePlayer, 5000)
				
				outputChatBox("You have purchased a DonCoin with $5,000 cash. You now have ".. currentDonCoins+1 .." DonCoins.", thePlayer, 0, 255, 0)
			end
		else
			outputChatBox("You do not have enough money to buy a DonCoin!", thePlayer, 255, 0, 0)
		end
	end
end
addEvent("buyDonCoinFromMaxime", true)
addEventHandler("buyDonCoinFromMaxime", root, buyDonCoinFromMaxime)