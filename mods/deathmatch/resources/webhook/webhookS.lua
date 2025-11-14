-- created by zsenel

local discordWebhookURL = "https://discord.com/api/webhooks/1261091898840453270/EhVuW8VLa3853VmBVevR2AU5LhEh4xU5u6scRZb16wEIH8OOz_3Exntwn7mVAcS2KucU"

function sendDiscordMessage(message)
sendOptions = {
    formFields = {
        content="```"..message.."```"
    },
}
fetchRemote ( discordWebhookURL, sendOptions, WebhookCallback )
end

-- 2 arguments (responseData gives back the response or "ERROR" )
function WebhookCallback(responseData) 
end

-- SendDiscordTestMessage (deletable, it's a sample function)
function SendDiscordTestMessage(player, command, ...)
local msg = table.concat({...}," ") -- for multiple words
sendDiscordMessage(msg)
end
addCommandHandler("dcmessage", SendDiscordTestMessage)
