
--give player license
function givePlayerLicense(thePlayer, commandName, targetPlayerName, licenseType)
    if exports.integration:isPlayerTrialAdmin(thePlayer) then
        if not targetPlayerName or not (licenseType and (licenseType == "1" or licenseType == "2" or licenseType == "3" or licenseType == "4" or licenseType == "5" or licenseType == "6" or licenseType == "7" or licenseType == "8" or licenseType == "9" or licenseType == "10" or licenseType == "11" or licenseType == "12" or licenseType == "13")) then
            outputChatBox("SINTAXIS: /" .. commandName .. " [Nick del Jugador] [Tipo]", thePlayer, 255, 194, 14)
            outputChatBox("Tipo 1 = Licencia de Conducir", thePlayer, 255, 194, 14)
            outputChatBox("Tipo 2 = Licencia de Motocicleta", thePlayer, 255, 194, 14)
            outputChatBox("Tipo 3 = Licencia de Navegación", thePlayer, 255, 194, 14)
            outputChatBox("Tipo 11 = Permiso de Pesca", thePlayer, 255, 194, 14)
            outputChatBox("Tipo 12 = Licencia F/A Nivel 1", thePlayer, 255, 194, 14)
            outputChatBox("Tipo 13 = Licencia F/A Nivel 2", thePlayer, 255, 194, 14)
        else
            local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayerName)
            local username = getPlayerName(thePlayer)
            local user = getElementData(thePlayer, "account:username")

            if targetPlayer then
                local logged = getElementData(targetPlayer, "loggedin")
                local name = getPlayerName(targetPlayer):gsub("_", " ")

                if (logged == 0) then
                    outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
                elseif (logged == 1) then
                    if licenseType == "1" then licenseTypeOutput = "Licencia de Conducir" licenseType = "car" end
                    if licenseType == "2" then licenseTypeOutput = "Licencia de Motocicleta" licenseType = "bike" end
                    if licenseType == "3" then licenseTypeOutput = "Licencia de Navegación" licenseType = "boat" end
                    if licenseType == "11" then licenseTypeOutput = "Permiso de Pesca" licenseType = "fish" end
                    if licenseType == "12" then licenseTypeOutput = "Licencia F/A Nivel 1" licenseType = "gun" end
                    if licenseType == "13" then licenseTypeOutput = "Licencia F/A Nivel 2" licenseType = "gun2" end

                    if getElementData(targetPlayer, "license." .. licenseType) == 1 then
                        outputChatBox(getPlayerName(targetPlayer) .. " ya tiene una licencia de " .. licenseTypeOutput .. ".", thePlayer, 255, 255, 0)
                    else
                        if (licenseType == "car") then -- LICENCIA DE CONDUCIR
                            exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license." .. licenseType, 1, false)
                            mysql:query_free("UPDATE characters SET " .. mysql:escape_string(licenseType) .. "_license='1' WHERE id = " .. mysql:escape_string(getElementData(targetPlayer, "dbid")) .. " LIMIT 1")

                            outputChatBox("El administrador " .. getPlayerName(thePlayer):gsub("_", " ") .. " te da una licencia de " .. licenseTypeOutput .. ".", targetPlayer, 0, 255, 0)
                            exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVELICENSE CAR")
                            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

                            if (hiddenAdmin == 0) then
                                local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
                                exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " le dio a " .. targetPlayerName .. " una licencia de conducir.")
                            else
                                outputChatBox("El jugador " .. targetPlayerName .. " ahora tiene una licencia de " .. licenseTypeOutput .. ".", thePlayer, 0, 255, 0)
                            end
                        elseif (licenseType == "bike") then -- LICENCIA DE MOTOCICLETA
                            exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license." .. licenseType, 1, false)
                            mysql:query_free("UPDATE characters SET " .. mysql:escape_string(licenseType) .. "_license='1' WHERE id = " .. mysql:escape_string(getElementData(targetPlayer, "dbid")) .. " LIMIT 1")

                            outputChatBox("El administrador " .. getPlayerName(thePlayer):gsub("_", " ") .. " te da una licencia de " .. licenseTypeOutput .. ".", targetPlayer, 0, 255, 0)
                            exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVELICENSE BIKE")
                            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

                            if (hiddenAdmin == 0) then
                                local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
                                exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " le dio a " .. targetPlayerName .. " una licencia de motocicleta.")
                            else
                                outputChatBox("El jugador " .. targetPlayerName .. " ahora tiene una licencia de " .. licenseTypeOutput .. ".", thePlayer, 0, 255, 0)
                            end
                        elseif (licenseType == "boat") then -- LICENCIA DE NAVEGACIÓN
                            exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license." .. licenseType, 1, false)
                            mysql:query_free("UPDATE characters SET " .. mysql:escape_string(licenseType) .. "_license='1' WHERE id = " .. mysql:escape_string(getElementData(targetPlayer, "dbid")) .. " LIMIT 1")

                            outputChatBox("El administrador " .. getPlayerName(thePlayer):gsub("_", " ") .. " te da una licencia de " .. licenseTypeOutput .. ".", targetPlayer, 0, 255, 0)
                            exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVELICENSE BOAT")
                            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

                            if (hiddenAdmin == 0) then
                                local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
                                exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " le dio a " .. targetPlayerName .. " una licencia de navegación.")
                            else
                                outputChatBox("El jugador " .. targetPlayerName .. " ahora tiene una licencia de " .. licenseTypeOutput .. ".", thePlayer, 0, 255, 0)
                            end
                        elseif (licenseType == "fish") then -- PERMISO DE PESCA
                            exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license." .. licenseType, 1, false)
                            mysql:query_free("UPDATE characters SET " .. mysql:escape_string(licenseType) .. "_license='1' WHERE id = " .. mysql:escape_string(getElementData(targetPlayer, "dbid")) .. " LIMIT 1")

                            outputChatBox("El administrador " .. getPlayerName(thePlayer):gsub("_", " ") .. " te da un permiso de pesca.", targetPlayer, 0, 255, 0)
                            exports.logs:dbLog(thePlayer, 4, targetPlayer, "GIVELICENSE FISH")
                            local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")

                            if (hiddenAdmin == 0) then
                                local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
                                exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " le dio a " .. targetPlayerName .. " un permiso de pesca.")
                            else
                                outputChatBox("El jugador " .. targetPlayerName .. " ahora tiene un permiso de pesca.", thePlayer, 0, 255, 0)
                            end
                        elseif (licenseType == "gun") then
                            if exports.integration:isPlayerAdmin(thePlayer) then
                                outputChatBox("Por favor, usa /weaponlicenses.", thePlayer)
                            else
                                outputChatBox("No tienes permiso para otorgar licencias de Nivel 1.", thePlayer, 255, 0, 0)
                            end
                        elseif (licenseType == "gun2") then
                            if exports.integration:isPlayerAdmin(thePlayer) then
                                outputChatBox("Por favor, usa /weaponlicenses.", thePlayer)
                            else
                                outputChatBox("No tienes permiso para otorgar licencias de Nivel 2.", thePlayer, 255, 0, 0)
                            end
                        end
                    end
                end
            end
        end
    end
end

addCommandHandler("agivelicense", givePlayerLicense)
addCommandHandler("agl", givePlayerLicense)
addCommandHandler("givelicense", givePlayerLicense)


--take player license
function takePlayerLicense(thePlayer, commandName, dtargetPlayerName, licenseType, hours)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if not dtargetPlayerName or not (licenseType and (licenseType == "1" or licenseType == "2" or licenseType == "3" or licenseType == "4" or licenseType == "5" or licenseType == "6" or licenseType == "7")) then
			outputChatBox("USO: /" .. commandName .. " [Nick del Jugador] [Tipo] (Horas - deja en blanco para indefinidamente)", thePlayer, 255, 194, 14)
			outputChatBox("Tipo 1 = Licencia de Conducir", thePlayer, 255, 194, 14)
			outputChatBox("Tipo 2 = Licencia de Moto", thePlayer, 255, 194, 14)
			outputChatBox("Tipo 3 = Licencia de Navegación", thePlayer, 255, 194, 14)
			--outputChatBox("Tipo 4 = Licencia de Piloto (Cualquiera)", thePlayer, 255, 194, 14)
			outputChatBox("Tipo 5 = Permiso de Pesca", thePlayer, 255, 194, 14)
			outputChatBox("Tipo 6 = Licencia F/A Nivel 1", thePlayer, 255, 194, 14)
			outputChatBox("Tipo 7 = Licencia F/A Nivel 2", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, dtargetPlayerName)
			local username = getPlayerName(thePlayer)
			local hours = tonumber(hours)
			if not hours then hours = 9999 end

			if licenseType == "1" then licenseTypeOutput = "Licencia de Conducir"	licenseType = "car" end
			if licenseType == "2" then licenseTypeOutput = "Licencia de Moto"	licenseType = "bike" end
			if licenseType == "3" then licenseTypeOutput = "Licencia de Navegación"	licenseType = "boat" end
			--if licenseType == "4" then licenseTypeOutput = "Licencia de Piloto"	licenseType = "pilot" end
			if licenseType == "5" then licenseTypeOutput = "Permiso de Pesca"	licenseType = "fish" end
			if licenseType == "6" then licenseTypeOutput = "Licencia F/A Nivel 1"	licenseType = "gun" end
			if licenseType == "7" then licenseTypeOutput = "Licencia F/A Nivel 2"	licenseType = "gun2" end

			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")

				if (logged==0) then
					outputChatBox("El jugador no está conectado.", thePlayer, 255, 0, 0)
				elseif (logged==1) then
					if getElementData(targetPlayer, "license."..licenseType) == 0 then
						outputChatBox(getPlayerName(thePlayer).." no tiene una licencia de "..licenseTypeOutput..".", thePlayer, 255, 255, 0)
					else
						if (licenseType == "car") then
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license."..licenseType, -(hours+1), false)
							mysql:query_free("UPDATE characters SET "..mysql:escape_string(licenseType).."_license='"..mysql:escape_string(-(hours+1)).."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
							outputChatBox("Admin "..getPlayerName(thePlayer):gsub("_"," ").." ha revocado tu licencia de "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", targetPlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKELICENSE CAR FOR"..(hours == 9999 and "SIEMPRE" or tostring(" "..hours.." hora(s)")))

							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
							if (hiddenAdmin==0) then
								local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " revocó la licencia de " .. targetPlayerName .. " "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".")
							end
							outputChatBox("El jugador "..targetPlayerName.." ahora tiene su licencia de "..licenseTypeOutput.." revocada por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", thePlayer, 0, 255, 0)
						elseif (licenseType == "bike") then
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license."..licenseType, -(hours+1), false)
							mysql:query_free("UPDATE characters SET "..mysql:escape_string(licenseType).."_license='"..mysql:escape_string(-(hours+1)).."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
							outputChatBox("Admin "..getPlayerName(thePlayer):gsub("_"," ").." ha revocado tu licencia de "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", targetPlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKELICENSE BIKE FOR"..(hours == 9999 and "SIEMPRE" or tostring(" "..hours.." hora(s)")))

							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
							if (hiddenAdmin==0) then
								local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " revocó la licencia de " .. targetPlayerName .. " "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".")
							end
							outputChatBox("El jugador "..targetPlayerName.." ahora tiene su licencia de "..licenseTypeOutput.." revocada por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", thePlayer, 0, 255, 0)
						elseif (licenseType == "boat") then
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license."..licenseType, -(hours+1), false)
							mysql:query_free("UPDATE characters SET "..mysql:escape_string(licenseType).."_license='"..mysql:escape_string(-(hours+1)).."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
							outputChatBox("Admin "..getPlayerName(thePlayer):gsub("_"," ").." ha revocado tu licencia de "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", targetPlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKELICENSE BOAT FOR"..(hours == 9999 and "SIEMPRE" or tostring(" "..hours.." hora(s)")))

							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
							if (hiddenAdmin==0) then
								local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " revocó la licencia de " .. targetPlayerName .. " "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".")
							end
							outputChatBox("El jugador "..targetPlayerName.." ahora tiene su licencia de "..licenseTypeOutput.." revocada por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", thePlayer, 0, 255, 0)
						elseif (licenseType == "fish") then
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license."..licenseType, -(hours+1), false)
							mysql:query_free("UPDATE characters SET "..mysql:escape_string(licenseType).."_license='"..mysql:escape_string(-(hours+1)).."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
							outputChatBox("Admin "..getPlayerName(thePlayer):gsub("_"," ").." ha revocado tu licencia de "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", targetPlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKELICENSE FISH FOR"..(hours == 9999 and "SIEMPRE" or tostring(" "..hours.." hora(s)")))

							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
							if (hiddenAdmin==0) then
								local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " revocó la licencia de " .. targetPlayerName .. " "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".")
							end
							outputChatBox("El jugador "..targetPlayerName.." ahora tiene su licencia de "..licenseTypeOutput.." revocada por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", thePlayer, 0, 255, 0)
						elseif (licenseType == "gun") then
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license."..licenseType, -(hours+1), false)
							mysql:query_free("UPDATE characters SET "..mysql:escape_string(licenseType).."_license='"..mysql:escape_string(-(hours+1)).."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
							outputChatBox("Admin "..getPlayerName(thePlayer):gsub("_"," ").." ha revocado tu licencia de "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", targetPlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKELICENSE GUN FOR"..(hours == 9999 and "SIEMPRE" or tostring(" "..hours.." hora(s)")))

							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
							if (hiddenAdmin==0) then
								local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " revocó la licencia de " .. targetPlayerName .. " "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".")
							end
							outputChatBox("El jugador "..targetPlayerName.." ahora tiene su licencia de "..licenseTypeOutput.." revocada por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", thePlayer, 0, 255, 0)
						elseif (licenseType == "gun2") then
							exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license."..licenseType, -(hours+1), false)
							mysql:query_free("UPDATE characters SET "..mysql:escape_string(licenseType).."_license='"..mysql:escape_string(-(hours+1)).."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
							outputChatBox("Admin "..getPlayerName(thePlayer):gsub("_"," ").." ha revocado tu licencia de "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", targetPlayer, 0, 255, 0)
							exports.logs:dbLog(thePlayer, 4, targetPlayer, "TAKELICENSE GUN2 FOR"..(hours == 9999 and "SIEMPRE" or tostring(" "..hours.." hora(s)")))

							local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
							if (hiddenAdmin==0) then
								local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)
								exports.global:sendMessageToAdmins("AdmCmd: " .. tostring(adminTitle) .. " " .. getPlayerName(thePlayer) .. " revocó la licencia de " .. targetPlayerName .. " "..licenseTypeOutput.." por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".")
							end
							outputChatBox("El jugador "..targetPlayerName.." ahora tiene su licencia de "..licenseTypeOutput.." revocada por"..(hours == 9999 and "siempre" or tostring(" "..hours.." hora(s)"))..".", thePlayer, 0, 255, 0)
						end
					end
				end
			end
		end
	end
end
addCommandHandler("takeplayerlicense", takePlayerLicense)


--LSIA: Issue pilot certificate (for leaders of faction ID 47)
local pilotLicenseNames = {"ROT", "SER", "ROT+SER", "MER", "TER", "ROT+MER", "ROT+TER"}
function issuePilotCertificate(thePlayer, commandName, targetPlayer, pilotLevel)
	local isMember, _ = exports.factions:isPlayerInFaction(thePlayer, 47)
	local leader = exports.factions:hasMemberPermissionTo(thePlayer, 47, "add_member")
	if (isMember and leader) or exports.integration:isPlayerLeadAdmin(thePlayer) then
		outputChatBox("This cmd is depreceated. Use MDC with a FAA account to issue licenses.", thePlayer, 255, 0, 0)
		--[[
		pilotLevel = tonumber(pilotLevel)
		if not (targetPlayer) or not pilotLevel or (pilotLevel < 0) or (pilotLevel > 7) then
			outputChatBox("SYNTAX: /" .. commandName .. " [player] [level]", thePlayer, 255, 194, 14)
			outputChatBox("  Level 0: No license (revoke)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 1: ROT (Helicopters)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 2: SER (Small planes)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 3: ROT+SER (Helicopters + small planes)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 4: MER (Medium planes)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 5: TER (Big planes)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 6: ROT+MER (Helicopters + med planes)", thePlayer, 255, 194, 14)
			outputChatBox("  Level 7: ROT+TER (Helicopters + big planes)", thePlayer, 255, 194, 14)
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
			if targetPlayer then -- is the player online?
				local logged = getElementData(targetPlayer, "loggedin")
				if (logged==0) then -- Are they logged in?
					outputChatBox("Player is not logged in.", thePlayer, 255, 0, 0)
				else
					if(pilotLevel > 0) then
						outputChatBox("You have issued a "..pilotLicenseNames[tonumber(pilotLevel)].." pilot certificate to " .. targetPlayerName .. ".", thePlayer, 0, 158, 0)
						outputChatBox("You have been issued a "..pilotLicenseNames[tonumber(pilotLevel)].." pilot certificate by " .. getPlayerName(thePlayer):gsub("_", " ") .. ".", targetPlayer, 0, 158, 0)

						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license.pilot", pilotLevel, false)
						mysql:query_free("UPDATE characters SET pilot_license='"..pilotLevel.."' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")

					elseif(pilotLevel == 0) then
						outputChatBox("You have revoked the pilot certificate of " .. tostring(targetPlayerName) .. ".", thePlayer, 0, 158, 0)
						outputChatBox("Your pilot certificate was revoked by " .. getPlayerName(thePlayer):gsub("_", " ") .. ".", targetPlayer, 255, 0, 0)
						exports.anticheat:changeProtectedElementDataEx(targetPlayer, "license.pilot", 0, false)
						mysql:query_free("UPDATE characters SET pilot_license='0' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
					end
				end
			else
				outputChatBox("Player not found.", thePlayer, 255, 0, 0)
			end
		end
		--]]
	end
end
addCommandHandler("issuepilotcertificate", issuePilotCertificate, false, false)
addCommandHandler("issuepilotcert", issuePilotCertificate, false, false)
addCommandHandler("issuepc", issuePilotCertificate, false, false)
addCommandHandler("issuepilot", issuePilotCertificate, false, false)

function getOldPilotLicense(thePlayer, commandName, targetPlayer)
	if not targetPlayer then
		outputChatBox("SYNTAX: /" .. commandName .. " [Partial Player Nick]", thePlayer, 255, 194, 14)
		return
	end
	local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayer)
	if targetPlayer then
		local isMember, _ = exports.factions:isPlayerInFaction(thePlayer, 47)
		local leader = exports.factions:hasMemberPermissionTo(thePlayer, 47, "add_member")
		if (isMember and leader) or exports.integration:isPlayerTrialAdmin(thePlayer) or (targetPlayer == thePlayer) then
			local oldLicense = tonumber(getElementData(targetPlayer, "license.pilot")) or 0
			local licenseName
			if oldLicense == 0 then
				licenseName = "None"
			else
				licenseName = pilotLicenseNames[oldLicense]
			end
			outputChatBox("Pre-FAA pilot license for "..tostring(targetPlayerName)..":  (no longer valid)", thePlayer, 255, 194, 14)
		else
			outputChatBox("No access.", thePlayer, 255, 0, 0)
		end
	end
end
addCommandHandler("oldpilot", getOldPilotLicense, false, false)
