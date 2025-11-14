local loggedin = {}

for i,v in pairs(getElementsByType("player")) do
	if getElementData(v,"loggedin") then
		local accountid = tonumber(getElementData(v,"account:id"))
		if accountid then
			loggedin[accountid] = v
		end
	end
end

function getPlayerByAccountID(accountid)
	return loggedin[accountid] or false
end

addEventHandler("accounts:login:success",root,function()
	local accountid = tonumber(getElementData(source,"account:id"))
	if accountid then
		loggedin[accountid] = source
	end
end)

addEventHandler("onPlayerQuit",root,function()
	local accountid = getElementData(source,"account:id")
	if accountid and loggedin[accountid] then
		loggedin[accountid] = nil
	end
end)