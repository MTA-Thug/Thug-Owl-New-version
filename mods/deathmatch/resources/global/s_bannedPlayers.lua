local IPs = { }
local serials = { }

function fillBans(res)
	if res == getThisResource() then
		local ipCounter = 0
		local serialCounter = 0
		local result = exports.mysql:query("SELECT * FROM bannedIPs")
		if result then
			while true do
				local row = exports.mysql:fetch_assoc(result)
				if not row then break end
				table.insert(IPs, row["ip"])
				ipCounter = ipCounter + 1
			end
        end
		result = exports.mysql:query("SELECT * FROM bannedSerials")
		if result then
			while true do
				local row = exports.mysql:fetch_assoc(result)
				if not row then break end
				table.insert(serials, row["serial"])
				serialCounter = serialCounter + 1
			end
        end
		outputDebugString(ipCounter .. " prohibiciones de IP han sido cargadas")
		outputDebugString(serialCounter .. " prohibiciones de serial han sido cargadas")
    end
end

--addEventHandler("onResourceStart", root, fillBans)

function fetchIPs()
	return IPs
end

function fetchSerials()
	return serials
end

function updateBans()
	IPs = { }
	serials = { }
	fillBans(getThisReasource())
end