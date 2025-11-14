--MAXIME
local mysql = exports.mysql
local buriedCharacters = {}
local refreshRate = 5 --hours
function fetchBuriedCharacters()
	local preparedQ = "SELECT `charactername`, DATE_FORMAT(`death_date`,'%M %D, %Y') AS `dead`, DATE_FORMAT(`date_of_birth`,'%M %D, %Y') AS `born` FROM `characters` WHERE `cked`='2' AND `death_date` IS NOT NULL ORDER BY `death_date` DESC LIMIT "..(#tombs).."; "
	local mQuery = mysql:query(preparedQ)
	local buriedCharacters1 = {}
	while true do
		local row = mysql:fetch_assoc(mQuery)
		if not row then break end
		table.insert(buriedCharacters1, {
				["charactername"] = row.charactername,
				["born"] = row.born,
				["dead"] = row.dead,
			} )
	end
	mysql:free_result(mQuery)
	
	if #buriedCharacters1 > 0 then
		outputDebugString("[MUERTE] "..#buriedCharacters1.." personajes fallecidos han sido cargados y enviados al cementerio.")
	end

	buriedCharacters = buriedCharacters1
end

function sendburiedCharactersToClient()
	if source then
		client = source
	end
	triggerClientEvent(client, "receiveBuriedCharactersFromServer", client, buriedCharacters)
end
addEvent("sendburiedCharactersToClient", true)
addEventHandler("sendburiedCharactersToClient", root, sendburiedCharactersToClient)

function initiation()
	fetchBuriedCharacters()
	setTimer(function()
		fetchBuriedCharacters()
	end, refreshRate*1000*60*60, 0)
end
addEventHandler("onResourceStart", resourceRoot, initiation)

function getMonthShortName(month)
	if not month or not tonumber(month) then
		return "Ene"
	end

	month = tonumber(month)

	if month == 1 then
		return "Ene"
	elseif month == 2 then
		return "Feb"
	elseif month == 3 then
		return "Mar"
	elseif month == 4 then
		return "Abr"
	elseif month == 5 then
		return "May"
	elseif month == 6 then
		return "Jun"
	elseif month == 7 then
		return "Jul"
	elseif month == 8 then
		return "Ago"
	elseif month == 9 then
		return "Sep"
	elseif month == 10 then
		return "Oct"
	elseif month == 11 then
		return "Nov"
	elseif month == 12 then
		return "Dic"
	else
		return "Ene"
	end
end
