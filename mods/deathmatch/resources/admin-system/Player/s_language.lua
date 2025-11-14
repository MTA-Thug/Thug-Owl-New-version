-- Language commands
function getLanguageByName(language)
	for i = 1, call(getResourceFromName("language-system"), "getLanguageCount") do
		if language:lower() == call(getResourceFromName("language-system"), "getLanguageName", i):lower() then
			return i
		end
	end
	return false
end

function setLanguage(thePlayer, commandName, targetPlayerName, language, skill1)
	local skill = skill1
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if not targetPlayerName or not language then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Idioma] [Habilidad]", thePlayer, 255, 194, 14)
		else
			if not tonumber(skill) then
				skill = 100
			end
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayerName)
			if not targetPlayer then
				-- Aquí puedes agregar un mensaje de error si el jugador no se encuentra.
			elseif getElementData(targetPlayer, "loggedin") ~= 1 then
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			else
				local lang = tonumber(language) or getLanguageByName(language)
				local skill = tonumber(skill)
				if not lang then
					outputChatBox(language .. " no es un idioma válido.", thePlayer, 255, 0, 0)
				else
					local langname = call(getResourceFromName("language-system"), "getLanguageName", lang)
					local success, reason = call(getResourceFromName("language-system"), "learnLanguage", targetPlayer, lang, false, skill)
					if success then
						outputChatBox(targetPlayerName .. " aprendió " .. langname .. ".", thePlayer, 0, 255, 0)
						outputChatBox(targetPlayerName .. " aprendió " .. langname .. ".", targetPlayer, 0, 255, 0)
					else
						outputChatBox(targetPlayerName .. " no pudo aprender " .. langname .. ": " .. tostring(reason), thePlayer, 255, 0, 0)
						outputChatBox(targetPlayerName .. " no pudo aprender " .. langname .. ": " .. tostring(reason), targetPlayer, 255, 0, 0)
					end
					exports.logs:dbLog(thePlayer, 4, targetPlayer, "SETLANGUAGE "..langname.." "..tostring(skill))
				end
			end
		end
	end
end
addCommandHandler("setlanguage", setLanguage)
addCommandHandler("setlang", setLanguage)

function deleteLanguage(thePlayer, commandName, targetPlayerName, language)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if not targetPlayerName or not language then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Nick Parcial del Jugador] [Idioma]", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayerName)
			if not targetPlayer then
				-- Aquí puedes agregar un mensaje de error si el jugador no se encuentra.
			elseif getElementData(targetPlayer, "loggedin") ~= 1 then
				outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
			else
				local lang = tonumber(language) or getLanguageByName(language)
				if not lang then
					outputChatBox(language .. " no es un idioma válido.", thePlayer, 255, 0, 0)
				else
					local langname = call(getResourceFromName("language-system"), "getLanguageName", lang)
					if call(getResourceFromName("language-system"), "removeLanguage", targetPlayer, lang) then
						outputChatBox(targetPlayerName .. " olvidó " .. langname .. ".", thePlayer, 0, 255, 0)
						outputChatBox(targetPlayerName .. " olvidó " .. langname .. ".", targetPlayer, 0, 255, 0)
					else
						outputChatBox(targetPlayerName .. " no habla " .. langname, thePlayer, 255, 0, 0)
						outputChatBox(targetPlayerName .. " olvidó " .. langname .. ".", targetPlayer, 0, 255, 0)
					end
				end
			end
		end
	end
end
addCommandHandler("dellanguage", deleteLanguage)
