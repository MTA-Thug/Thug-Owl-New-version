-- Misc
local function sortTable( a, b )
	if b[2] < a[2] then
		return true
	end

	if b[2] == a[2] and b[4] > a[4] then
		return true
	end

	return false
end

local function getPlayerScripterRank( player )
	if exports.integration:isPlayerHeadScripter( player ) then
		return "Scripter"
	elseif exports.integration:isPlayerScripter( player ) then
		return "Trial Scripter"
	elseif exports.integration:isPlayerTrialScripter( player ) then
		return "Tester"
	else
		return ""
	end
end
function showStaff(thePlayer, commandName)
    local logged = getElementData(thePlayer, "loggedin")
    local info = {}
    local isOverlayDisabled = getElementData(thePlayer, "hud:isOverlayDisabled")

    -- ADMINISTRADORES --
    if logged == 1 then
        local players = exports.global:getAdmins()
        local counter = 0

        admins = {}

        if isOverlayDisabled then
            outputChatBox("ADMINISTRADORES:", thePlayer, 255, 194, 14)
        else
            table.insert(info, {"Equipo de Administración:", 255, 194, 14, 255, 1, "title"})
            table.insert(info, {""})
        end

        for k, arrayPlayer in ipairs(players) do
            local hiddenAdmin = getElementData(arrayPlayer, "hiddenadmin")
            local logged = getElementData(arrayPlayer, "loggedin")

            if logged == 1 then
                local adminLevel = exports["integration"]:getAdminLevel(arrayPlayer)
                if adminLevel > 0 then
                    if exports.integration:isPlayerTrialAdmin(arrayPlayer) and (hiddenAdmin == 0 or (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer))) then
                        admins[#admins + 1] = {arrayPlayer, adminLevel, getElementData(arrayPlayer, "duty_admin"), exports.global:getPlayerName(arrayPlayer)}
                    end
                end
            end
        end

        table.sort(admins, sortTable)

        for k, v in ipairs(admins) do
            arrayPlayer = v[1]
            local adminTitle = exports.global:getPlayerAdminTitle(arrayPlayer)
            local hiddenAdmin = getElementData(arrayPlayer, "hiddenadmin")
            if hiddenAdmin == 0 or exports.integration:isPlayerTrialAdmin(thePlayer) then
                v[4] = v[4] .. " (" .. tostring(getElementData(arrayPlayer, "account:username")) .. ")"
                local afk = getElementData(arrayPlayer, "afk")
                r, g, b = 0, 200, 10
                r2, g2, b2 = 0, 255, 0
                if afk then
                    r, g, b = 100, 100, 100 -- outputChatBox
                    r2, g2, b2 = 200, 200, 200 -- Overlay
                end

                if not exports.integration:isPlayerTrialAdmin(thePlayer) then -- Los jugadores normales ven todos los administradores sin un estado de deber
                    if isOverlayDisabled then
                        outputChatBox("-    " .. tostring(adminTitle) .. " " .. tostring(v[4]):gsub("_", " ") .. (afk and " - AFK" or ""), thePlayer, r, g, b)
                    else
                        table.insert(info, {"-    " .. tostring(adminTitle) .. " " .. tostring(v[4]):gsub("_", " ") .. (afk and " - AFK" or ""), r2, g2, b2, 255, 1, "default"})
                    end
                else -- Los administradores pueden ver el estado de deber de otros administradores
                    if v[3] == 1 then
                        if isOverlayDisabled then
                            outputChatBox("-    " .. tostring(adminTitle) .. " " .. tostring(v[4]):gsub("_", " ") .. " - En Servicio" .. (afk and " - AFK" or ""), thePlayer, 0, 200, 10)
                        else
                            table.insert(info, {"-    " .. tostring(adminTitle) .. " " .. tostring(v[4]):gsub("_", " ") .. " - En Servicio" .. (afk and " - AFK" or ""), 0, 255, 0, 255, 1, "default"})
                        end
                    else
                        if isOverlayDisabled then
                            outputChatBox("-    " .. tostring(adminTitle) .. " " .. tostring(v[4]):gsub("_", " ") .. " - Fuera de Servicio" .. (afk and " - AFK" or ""), thePlayer, 100, 100, 100)
                        else
                            table.insert(info, {"-    " .. tostring(adminTitle) .. " " .. tostring(v[4]):gsub("_", " ") .. " - Fuera de Servicio" .. (afk and " - AFK" or ""), 200, 200, 200, 255, 1, "default"})
                        end
                    end
                end
            end
        end

        if #admins == 0 then
            if isOverlayDisabled then
                outputChatBox("-    Actualmente no hay administradores en línea.", thePlayer)
            else
                table.insert(info, {"-    Actualmente no hay administradores en línea.", 255, 255, 255, 255, 1, "default"})
            end
        end
        --outputChatBox("Usa /gms para ver una lista de gamemasters.", thePlayer)
    end

    if not isOverlayDisabled then
        table.insert(info, {" ", 100, 100, 100, 255, 1, "default"})
    end

    -- EQUIPO DE SOPORTE --
    if isOverlayDisabled then
        outputChatBox("EQUIPO DE SOPORTE:", thePlayer, 255, 194, 14)
    else
        table.insert(info, {"Equipo de Soporte:", 255, 194, 14, 255, 1, "title"})
        table.insert(info, {""})
    end

    -- VCTs --
    if logged == 1 then
        local players = exports.pool:getPoolElementsByType("player")
        local counter = 0

        for k, arrayPlayer in ipairs(players) do
            local logged = getElementData(arrayPlayer, "loggedin")
            if logged == 1 then
                if exports.integration:isPlayerTrialSupporter(arrayPlayer) then
                    local hiddenAdmin = getElementData(arrayPlayer, "hiddenadmin")
                    local stuffToPrint
                    if hiddenAdmin == 1 then
                        stuffToPrint = "-    " .. (exports.integration:isPlayerHeadSupporter(arrayPlayer) and "Líder" or "Miembro") .. " (Oculto) " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")"
                    else
                        stuffToPrint = "-    " .. (exports.integration:isPlayerHeadSupporter(arrayPlayer) and "Líder" or "Miembro") .. " " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")"
                    end
                    if hiddenAdmin == 0 or (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
                        local r, g, b = 0, 255, 0 -- color HUD
                        local cR, cG, cB = 0, 200, 10 -- color del chatbox
                        if hiddenAdmin == 1 then
                            r, g, b = 200, 200, 200
                            cR, cG, cB = 100, 100, 100
                        end
                        if isOverlayDisabled then
                            outputChatBox(stuffToPrint, thePlayer, cR, cG, cB)
                        else
                            table.insert(info, {stuffToPrint, r, g, b, 255, 1, "default"})
                        end
                        counter = counter + 1
                    end
                end
            end
        end

        if counter == 0 then
            if isOverlayDisabled then
                outputChatBox("-    Actualmente no hay miembros en línea.", thePlayer)
            else
                table.insert(info, {"-    Actualmente no hay miembros en línea.", 255, 255, 255, 255, 1, "default"})
            end
        end

        if not isOverlayDisabled then
            table.insert(info, {" ", 100, 100, 100, 255, 1, "default"})
        end

        local counter = 0

        -- EQUIPO DE VEHÍCULOS --
        if isOverlayDisabled then
            outputChatBox("EQUIPO DE VEHÍCULOS:", thePlayer, 255, 194, 14)
        else
            table.insert(info, {"Equipo de Vehículos:", 255, 194, 14, 255, 1, "title"})
            table.insert(info, {""})
        end

        for k, arrayPlayer in ipairs(players) do
            local logged = getElementData(arrayPlayer, "loggedin")
            local afk = getElementData(arrayPlayer, "afk")
            if logged == 1 then
                if exports.integration:isPlayerTrialVMT(arrayPlayer) then
                    local hiddenAdmin = getElementData(arrayPlayer, "hiddenadmin")
                    local stuffToPrint
                    if hiddenAdmin == 1 then
                        stuffToPrint = "-    " .. (exports.integration:isPlayerHeadVMT(arrayPlayer) and "Líder" or "Miembro") .. " (Oculto) " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")" .. (afk and " - AFK" or "")
                    else
                        stuffToPrint = "-    " .. (exports.integration:isPlayerHeadVMT(arrayPlayer) and "Líder" or "Miembro") .. " " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")" .. (afk and " - AFK" or "")
                    end
                    if hiddenAdmin == 0 or (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
                        local r, g, b = 0, 255, 0 -- color HUD
                        local cR, cG, cB = 0, 200, 10 -- color del chatbox
                        if hiddenAdmin == 1 or afk then
                            r, g, b = 200, 200, 200
                            cR, cG, cB = 100, 100, 100
                        end
                        if isOverlayDisabled then
                            outputChatBox(stuffToPrint, thePlayer, cR, cG, cB)
                        else
                            table.insert(info, {stuffToPrint, r, g, b, 255, 1, "default"})
                        end
                        counter = counter + 1
                    end
                end
            end
        end

        if counter == 0 then
            if isOverlayDisabled then
                outputChatBox("-    Actualmente no hay miembros en línea.", thePlayer)
            else
                table.insert(info, {"-    Actualmente no hay miembros en línea.", 255, 255, 255, 255, 1, "default"})
            end
        end

        if not isOverlayDisabled then
            table.insert(info, {" ", 100, 100, 100, 255, 1, "default"})
        end

        local counter = 0

        -- EQUIPO DE MAPEO --
        if isOverlayDisabled then
            outputChatBox("EQUIPO DE MAPEO:", thePlayer, 255, 194, 14)
        else
            table.insert(info, {"Equipo de Mapeo:", 255, 194, 14, 255, 1, "title"})
            table.insert(info, {""})
        end

        for k, arrayPlayer in ipairs(players) do
            local logged = getElementData(arrayPlayer, "loggedin")
            if logged == 1 then
                if exports.integration:isPlayerTrialMapper(arrayPlayer) then
                    local hiddenAdmin = getElementData(arrayPlayer, "hiddenadmin")
                    local stuffToPrint
                    if hiddenAdmin == 1 then
                        stuffToPrint = "-    " .. (exports.integration:isPlayerMapperLeader(arrayPlayer) and "Líder" or "Miembro") .. " (Oculto) " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")"
                    else
                        stuffToPrint = "-    " .. (exports.integration:isPlayerMapperLeader(arrayPlayer) and "Líder" or "Miembro") .. " " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")"
                    end
                    if hiddenAdmin == 0 or (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
                        local r, g, b = 0, 255, 0 -- color HUD
                        local cR, cG, cB = 0, 200, 10 -- color del chatbox
                        if hiddenAdmin == 1 then
                            r, g, b = 200, 200, 200
                            cR, cG, cB = 100, 100, 100
                        end
                        if isOverlayDisabled then
                            outputChatBox(stuffToPrint, thePlayer, cR, cG, cB)
                        else
                            table.insert(info, {stuffToPrint, r, g, b, 255, 1, "default"})
                        end
                        counter = counter + 1
                    end
                end
            end
        end

        if counter == 0 then
            if isOverlayDisabled then
                outputChatBox("-    Actualmente no hay miembros en línea.", thePlayer)
            else
                table.insert(info, {"-    Actualmente no hay miembros en línea.", 255, 255, 255, 255, 1, "default"})
            end
        end

        if not isOverlayDisabled then
            table.insert(info, {" ", 100, 100, 100, 255, 1, "default"})
        end

        -- SCRIPTERS --
        local counter = 0
        if isOverlayDisabled then
            outputChatBox("SCRIPTERS:", thePlayer, 255, 194, 14)
        else
            table.insert(info, {"Scripters:", 255, 194, 14, 255, 1, "title"})
            table.insert(info, {""})
        end

        for k, arrayPlayer in ipairs(players) do
            local logged = getElementData(arrayPlayer, "loggedin")
            if logged == 1 then
                if exports.integration:isPlayerTrialScripter(arrayPlayer) then
                    local hiddenAdmin = getElementData(arrayPlayer, "hiddenadmin")
                    local adminTitle = getPlayerScripterRank(arrayPlayer)
                    local stuffToPrint
                    if hiddenAdmin == 1 then
                        stuffToPrint = "-    (Oculto) " .. tostring(adminTitle) .. " " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")"
                    else
                        stuffToPrint = "-    " .. tostring(adminTitle) .. " " .. exports.global:getPlayerName(arrayPlayer) .. " (" .. getElementData(arrayPlayer, "account:username") .. ")"
                    end
                    if hiddenAdmin == 0 or (exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer)) then
                        local r, g, b = 0, 255, 0 -- color HUD
                        local cR, cG, cB = 0, 200, 10 -- color del chatbox
                        if hiddenAdmin == 1 then
                            r, g, b = 200, 200, 200
                            cR, cG, cB = 100, 100, 100
                        end
                        if isOverlayDisabled then
                            outputChatBox(stuffToPrint, thePlayer, cR, cG, cB)
                        else
                            table.insert(info, {stuffToPrint, r, g, b, 255, 1, "default"})
                        end
                        counter = counter + 1
                    end
                end
            end
        end

        if counter == 0 then
            if isOverlayDisabled then
                outputChatBox("-    Actualmente no hay scripters en línea.", thePlayer)
            else
                table.insert(info, {"-    Actualmente no hay scripters en línea.", 255, 255, 255, 255, 1, "default"})
            end
        end
    end

    if logged == 1 then
        if not isOverlayDisabled then
            exports.hud:sendTopRightNotification(thePlayer, info, 350)
        end
    end
end
addCommandHandler("admins", showStaff, false, false)
addCommandHandler("gms", showStaff, false, false)
addCommandHandler("staff", showStaff, false, false)


function toggleOverlay(thePlayer, commandName)
    if getElementData(thePlayer, "hud:isOverlayDisabled") then
        setElementData(thePlayer, "hud:isOverlayDisabled", false)
        outputChatBox("Has habilitado los menús de superposición.", thePlayer)
    else
        setElementData(thePlayer, "hud:isOverlayDisabled", true)
        outputChatBox("Has deshabilitado los menús de superposición.", thePlayer)
    end
end
addCommandHandler("toggleOverlay", toggleOverlay, false, false)
addCommandHandler("togOverlay", toggleOverlay, false, false)
addCommandHandler("overlay", toggleOverlay, false, false)
