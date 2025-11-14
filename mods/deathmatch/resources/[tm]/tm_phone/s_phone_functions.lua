mysql = exports.mysql

function getContactNameFromNumber(number, contactNumber)
	-- get contacts from DB for number
	local result = mysql:query_fetch_assoc("SELECT contacts FROM cellphones WHERE number = " .. number)
	if result then
		local contacts = fromJSON(result["contacts"])
		if contacts then
			for contactNumber2, v in pairs(contacts) do
				if tonumber(contactNumber2) == contactNumber then
					return v.name
				end
			end
		end
	end
	return false
end

phoneNames = {}

function resetPhoneStates()
	local players = getElementsByType("player")
	if players then
		for k, v in pairs(players) do
			setElementData(v, "using:phone", nil, true)
			setElementData(v, "phone:loudspeaker", 0, true)
			setElementData(v, "phonecalling", false, true)
		end
	end
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), resetPhoneStates)