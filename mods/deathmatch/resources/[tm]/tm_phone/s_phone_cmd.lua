-- New ---------------------------------------------------------------------------------------

function removeColorCodes(str)
	str = string.gsub(str, "#%x%x%x%x%x%x", "") -- Remove colour codes
	return str
end

function pairsByKeys(t)
    local a = {}
    for n in pairs(t) do
        table.insert(a, n)
    end
    table.sort(a, f)
    local i = 0
    local iter = function()
        i = i + 1
        if a[i] == nil then
            return nil
        else
            return a[i], t[a[i]]
        end
    end
    return iter
end

function getNumberFromContactName(thePlayer, number, contactName, outputChat)
	-- get contacts from DB for number
	local result = mysql:query_fetch_assoc("SELECT contacts FROM cellphones WHERE number = " .. number)
	if result then
		local contacts = fromJSON(result["contacts"])
		if contacts then
			for contactNumber, v in pairs(contacts) do
				if (v.name):gsub(" ", "_") == (contactName):gsub(" ", "_") then
					return tonumber(contactNumber)
				end
			end
		end
	end
	if outputChat then
		outputChatBox("The contact '" .. contactName .. "' does not exist.", thePlayer, 255, 0, 0)
	end
	return false
end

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

local function sendSmsCommand(thePlayer, number, targetNumber, message)
	triggerEvent("phoneSendTextMessage", thePlayer, thePlayer, number, targetNumber, message)
end

local function resolveNumberOrContactName(thePlayer, cmd, target, number)
	if tonumber(target) then
		target = tonumber(target)
		if target ~= math.floor(target) then
			return phoneSmsCommand(thePlayer, cmd)
		end
	else
		local targetNumber = getNumberFromContactName(thePlayer, number, target, true)
		if not targetNumber then
			return false
		end
		target = targetNumber
	end
	return target
end

function phoneSmsCommand(thePlayer, cmd, ...)
	if getElementData(thePlayer, "loggedin") ~= 1 then return end
	if isPedDead(thePlayer) or getElementData(thePlayer, "injuriedanimation") then return end

	local items = exports["item-system"]:getItems(thePlayer)
	local foundPhones = {}
	for slot, v in pairsByKeys(items) do
		if v[1] == 2 then
			local number = tonumber(v[2])
			if number then
				foundPhones[#foundPhones+1] = number
			end
		end
	end
	if #foundPhones == 0 then
		return outputChatBox("No tienes un teléfono.", thePlayer, 255, 0, 0)
	end
	local number
	local target
	local message
	if #foundPhones == 1 then
		number = foundPhones[1]
		local args = {...}
		target = args[1]
		message = table.concat(args, " ", 2)
		if (not target) or (not message) then
			return outputChatBox("USAGE: /".. cmd.. " [número telefonico / contacto (sin espacios)] [mensaje]", thePlayer, 255, 194, 14)
		end
	else
		local args = {...}
		local phoneSel = tonumber(args[1])
		target = args[2]
		message = table.concat(args, " ", 3)
		if (not phoneSel) or (not target) or (not message) then
			outputChatBox("Tienes varios teléfonos contigo, por favor elige cuál quieres usar.", thePlayer, 255, 0, 0)
			outputChatBox("USAGE: /".. cmd.. " [Slot de telefono] [número telefonico / contacto (sin espacios)] [mensaje]", thePlayer, 255, 194, 14)
			for i, number in ipairs(foundPhones) do
				outputChatBox(" - (".. i.. ") ".. number, thePlayer, 255, 194, 14)
			end
			return
		end
		number = foundPhones[phoneSel]
	end
	if not number then
		return phoneSmsCommand(thePlayer, cmd)
	end
	target = resolveNumberOrContactName(thePlayer, cmd, target, number)
	if not target then
		return
	end
	sendSmsCommand(thePlayer, number, target, message)
end
addCommandHandler("sms", phoneSmsCommand, false, false)

local function callNumberCommand(thePlayer, number, phoneItemMetadata, targetNumber)
	triggerEvent("requestPhoneDetails", thePlayer, thePlayer, number, phoneItemMetadata, targetNumber)
end

function phoneCallCommand(thePlayer, cmd, ...)
	if getElementData(thePlayer, "loggedin") ~= 1 then return end
	if isPedDead(thePlayer) or getElementData(thePlayer, "injuriedanimation") then return end

	local items = exports["item-system"]:getItems(thePlayer)
	local foundPhones = {}
	for slot, v in pairsByKeys(items) do
		if v[1] == 2 then
			local number = tonumber(v[2])
			if number then
				local metadata = v[5]
				foundPhones[#foundPhones+1] = {number, metadata}
			end
		end
	end
	if #foundPhones == 0 then
		return outputChatBox("No tienes un telefono.", thePlayer, 255, 0, 0)
	end
	local phoneSel
	local number
	local phoneItemMetadata
	local target
	if #foundPhones == 1 then
		phoneSel = 1
		local args = {...}
		target = args[1]
		if (not target) then
			return outputChatBox("USAGE: /".. cmd.. " [numeros / contacto (sin espacios)]", thePlayer, 255, 194, 14)
		end
	else
		local args = {...}
		phoneSel = tonumber(args[1])
		target = args[2]
		if (not phoneSel) or (not target) then
outputChatBox("Tienes varios teléfonos contigo, elige cuál quieres usar.", thePlayer, 255, 0, 0)
outputChatBox("USO: /".. cmd.. " [Ranura del Teléfono] [Número / Contacto (sin espacios)]", thePlayer, 255, 194, 14)
			for i, v in ipairs(foundPhones) do
				outputChatBox(" - (".. i.. ") ".. v[1], thePlayer, 255, 194, 14)
			end
			return
		end
	end
	number = foundPhones[phoneSel]
	if not number then
		return phoneSmsCommand(thePlayer, cmd)
	end
	number = foundPhones[phoneSel][1]
	phoneItemMetadata = foundPhones[phoneSel][2]
	target = resolveNumberOrContactName(thePlayer, cmd, target, number)
	if not target then
		return
	end
	callNumberCommand(thePlayer, number, phoneItemMetadata, target)
end
addCommandHandler("call", phoneCallCommand, false, false)
addCommandHandler("llamar", phoneCallCommand, false, false)

function phoneEndCallCommand(thePlayer, cmd)
	if getElementData(thePlayer, "loggedin") ~= 1 then return end
	if isPedDead(thePlayer) or getElementData(thePlayer, "injuriedanimation") then return end

	local usingPhoneNumber = tonumber(getElementData(thePlayer, "using:phone"))
	local callingWith = tonumber(getElementData(thePlayer, "phonecall:number"))
	if not (usingPhoneNumber and callingWith) then
		outputChatBox("No estás llamando a nadie.", thePlayer, 255, 0, 0)
	end
	triggerEvent("endPhoneCall", thePlayer, thePlayer, usingPhoneNumber, callingWith)
end
addCommandHandler("endcall", phoneEndCallCommand, false, false)

function phoneCallTalk(thePlayer, cmd, ...)
	if getElementData(thePlayer, "loggedin") ~= 1 then return end
	if isPedDead(thePlayer) or getElementData(thePlayer, "injuriedanimation") then return end
	
	if not (...) then
		return outputChatBox("USAGE: /".. cmd.. " [Mensaje]", thePlayer, 255, 194, 14)
	end
	local message = table.concat({...}, " ")

	-- Nando: format message
	message = exports["chat-system"]:trunklateText(thePlayer, message)

	local calledPlayer = getElementData(thePlayer, "phonecall")
	local hotlineNumber = getElementData(thePlayer, "calling")
	if calledPlayer and getElementData(calledPlayer, "phonecalling") then
		if isElement(calledPlayer) and getElementType(calledPlayer) == "player" then
			for _, nearbyPlayer in pairs(exports.global:getNearbyElements(thePlayer, "player"), phoneSpeakDistance) do
				outputPhoneCallText(thePlayer, nearbyPlayer, ""..exports["global"]:getPlayerName(thePlayer).."", ""..message.."", 255, 255, 255)
			end
			
			outputPhoneCallText(thePlayer, calledPlayer, ""..exports["global"]:getPlayerName(thePlayer).."", ""..message.."", 255, 255, 255)
		end
	elseif hotlineNumber then
		for _, nearbyPlayer in pairs(exports.global:getNearbyElements(thePlayer, "player"), phoneSpeakDistance) do
			outputPhoneCallText(thePlayer, nearbyPlayer, ""..exports["global"]:getPlayerName(thePlayer).."", ""..message.."", 255, 255, 255)
		end
		
		local currentNumber = tonumber(getElementData(thePlayer, "using:phone"))
		routeHotlineCall(thePlayer, tonumber(hotlineNumber), currentNumber, false, message)
	end
end
addCommandHandler("p", phoneCallTalk, false, false)

function phoneCallMe(thePlayer, cmd, ...)
	if getElementData(thePlayer, "loggedin") ~= 1 then return end
	if isPedDead(thePlayer) or getElementData(thePlayer, "injuriedanimation") then return end
	
	if not (...) then
		return outputChatBox("USAGE: /".. cmd.. " [Action]", thePlayer, 255, 194, 14)
	end
	local message = table.concat({...}, " ")

	local calledPlayer = getElementData(thePlayer, "phonecall")
	local hotlineNumber = getElementData(thePlayer, "calling")
	if calledPlayer and getElementData(calledPlayer, "phonecalling") then
		if isElement(calledPlayer) and getElementType(calledPlayer) == "player" then
			for _, nearbyPlayer in pairs(exports.global:getNearbyElements(thePlayer, "player"), phoneSpeakDistance) do
				outputPhoneCallActionText(thePlayer, nearbyPlayer, ""..exports["global"]:getPlayerName(thePlayer).." "..message.."", 209, 105, 183)
			end
			
			outputPhoneCallActionText(thePlayer, calledPlayer, ""..exports["global"]:getPlayerName(thePlayer).." "..message.."", 209, 105, 183)
		end
	elseif hotlineNumber then
		outputChatBox("No puedes usar esto en llamadas a la línea directa.", thePlayer, 255, 0, 0)
		return
	end
end
addCommandHandler("pme", phoneCallMe, false, false)

function phoneCallDo(thePlayer, cmd, ...)
	if getElementData(thePlayer, "loggedin") ~= 1 then return end
	if isPedDead(thePlayer) or getElementData(thePlayer, "injuriedanimation") then return end
	
	if not (...) then
		return outputChatBox("USAGE: /".. cmd.. " [Action]", thePlayer, 255, 194, 14)
	end
	local message = table.concat({...}, " ")

	local calledPlayer = getElementData(thePlayer, "phonecall")
	local hotlineNumber = getElementData(thePlayer, "calling")
	if calledPlayer and getElementData(calledPlayer, "phonecalling") then
		if isElement(calledPlayer) and getElementType(calledPlayer) == "player" then
			for _, nearbyPlayer in pairs(exports.global:getNearbyElements(thePlayer, "player"), phoneSpeakDistance) do
				outputPhoneCallActionText(thePlayer, nearbyPlayer, ""..message.." (("..exports["global"]:getPlayerName(thePlayer).."))", 209, 105, 183)
			end
			
			outputPhoneCallActionText(thePlayer, calledPlayer, ""..message.." (("..exports["global"]:getPlayerName(thePlayer).."))", 209, 105, 183)
		end
	elseif hotlineNumber then
		outputChatBox("No puedes usar esto en llamadas a la línea directa.", thePlayer, 255, 0, 0)
		return
	end
end
addCommandHandler("pdo", phoneCallDo, false, false)