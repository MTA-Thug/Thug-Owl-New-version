--[[
	server.lua
	Allows server administrators to create banner annoucements
]]

mysql = exports.mysql
integration = exports.integration
pool = exports.pool
local serverColour = exports["global"]:getServerColour()

-- Admin announcement
addCommandHandler("ann",
    function(player, commandName, ...)
        local isLoggedIn = getElementData(player, "loggedin") == 1

        if isLoggedIn and (integration:isPlayerTrialAdmin(player)) then
            if not serverColour then
                serverColour = exports["global"]:getServerColour()
            end

            if not (...) then
                outputChatBox("SINTAXIS: /" .. commandName .. " [Mensaje]", player, 255, 194, 14)
                return
            end

            local message = table.concat({ ... }, " ")
            local players = exports.pool:getPoolElementsByType("player")
            local username = getPlayerName(player)

            for _, arrayPlayer in ipairs(players) do
                if integration:isPlayerTrialAdmin(player) then
                    triggerClientEvent(arrayPlayer, "announcement:post", arrayPlayer, "Anuncio de Administrador: " .. message, serverColour[1], serverColour[2], serverColour[3], 1)
                end
            end
            outputConsole("Adm/SUPCmd: " .. message)
            exports.global:sendMessageToAdmins("Adm/SUPCmd: " .. username .. " hizo un anuncio")
            exports.logs:dbLog(player, 4, player, "ANN " .. message)
        end
    end,
    false,
    false
)
