local shopAPIKey = "71a83364aa2e3313d167a0337a5b142b5becb3f4"

productKeyToReward = {
	["mIjrB"] = {name="5 Game Coins", gameCoins = 5},
	["umbtA"] = {name="Stone Package", gameCoins = 50},
	["RHdKy"] = {name="Silver Package", gameCoins = 110},
	["7KH9Z"] = {name="Gold Package", gameCoins = 230},
}

function sendPayHipKeyForAuthFunction(thePlayer, licenseKey, productKey)
	if thePlayer and licenseKey and productKey then
		local licenseKey = tostring(licenseKey):gsub(" ", "")
		local productKey = tostring(productKey):gsub(" ", "")
		local accountID = getElementData(thePlayer, "account:id")
		local accountUsername = getElementData(thePlayer, "account:username")
		
		outputDebugString("("..accountID.." - "..accountUsername..") clave PayHip usada - UN#"..licenseKey.." - PK#"..productKey.."")
		
		local url = "https://payhip.com/api/v1/license/verify?product_link="..productKey.."&license_key="..licenseKey..""
		local request = {
			options = {
				queueName = "PAYHIP_CALL",
				connectionAttempts = 5,
				connectTimeout = 5000,
				method = "GET",
				headers = { ["payhip-api-key"] = shopAPIKey },
			}
		}
		
		if url and request and request["options"] then
			fetchRemote(url, request["options"], receiveFetchedData, {thePlayer})
		end
	end
end
addEvent("sendPayHipKeyForAuth", true)
addEventHandler("sendPayHipKeyForAuth", root, sendPayHipKeyForAuthFunction)

--[[
VJTJC-GZAXY-SNC5S-WPCFX
Product Key: 4wI9K
]]

function receiveFetchedData(returnData, info, thePlayer)
    --outputDebugString(inspect(info))
    if not (info.success == true) then
        return outputDebugString("Failed to receive data for product.")
    end

    returnData = fromJSON(returnData)
    if (not returnData) then
        return outputDebugString("Error converting returned data to JSON")
    end

    local accountID = getElementData(thePlayer, "account:id")
    local accountUsername = getElementData(thePlayer, "account:username")

    if returnData["data"].uses and tonumber(returnData["data"].uses) == 0 then -- SCUMBAG CHECK
        local productID = returnData["data"].product_link

        if productID and productKeyToReward[tostring(productID)] then
            local productData = productKeyToReward[tostring(productID)]

            local mysqlQuery = ""
            if productData.gameCoins then
                mysqlQuery = mysqlQuery.."`credits`=credits+".. tonumber(productData.gameCoins)
            end

            if mysqlQuery ~= "" then
                local query = "UPDATE `accounts` SET " .. mysqlQuery .. " WHERE `id`='" .. tostring(accountID) .. "'"
                outputDebugString(query)  -- Esto imprimirá la consulta completa en la consola para que puedas verificarla

                local donQuery = exports.mysql:query_free(query)
                --local donQuery = true
                if donQuery then
                    exports.global:sendMessageToAdmins(""..getPlayerName(thePlayer):gsub("_", " ").. "("..accountUsername..") ha canjeado "..productData.name..".")
                    exports.hud:sendBottomNotification(thePlayer, "Donacion Payhip", "Has canjeado exitosamente tu "..productData.name.."! Gracias por tu donación.")

                    exports.mysql:query_free("INSERT INTO donations_log SET uses='"..returnData["data"].uses.."', unique_code='"..returnData["data"].license_key.."', product_link='"..returnData["data"].product_link.."', account_id='"..exports.mysql:escape_string(accountID).."' ")

                    -- maybe one day I should move the ^ above stuff to the returnUseOfUniqueCode instead, that'll make it bullet proof.
                    local url = "https://payhip.com/api/v1/license/usage"
                    local request = {
                        options = {
                            queueName = "PAYHIP_CALL2",
                            connectionAttempts = 5,
                            connectTimeout = 5000,
                            method = "PUT",
                            postData = "license_key=".. returnData["data"].license_key .."&product_link="..returnData["data"].product_link.."",
                            headers = { ["payhip-api-key"] = shopAPIKey },
                        }
                    }

                    if url and request and request["options"] then
                        fetchRemote(url, request["options"], returnUseOfUniqueCode)
                    end
                else
                    exports.hud:sendBottomNotification(thePlayer, "Donacion Payhip", "Hubo un problema al canjear su tu código unico, inténtelo nuevamente.")
                    return
                end
            else
                outputDebugString("No valid mysqlQuery to execute.")
            end
        end
    elseif returnData["data"].uses and tonumber(returnData["data"].uses) > 0 then
        exports.hud:sendBottomNotification(thePlayer, "Donacion Payhip", "¡Este código ya ha sido redimido!")
        exports.global:sendMessageToAdmins(""..getPlayerName(thePlayer):gsub("_", " ").. "("..accountUsername..") intentó utilizar un código utilizado "..returnData["data"].uses.." times.")
        return
    else
        exports.hud:sendBottomNotification(thePlayer, "Donacion Payhip", "Hubo un problema al autorizar un producto con ese Código Único o Clave de Producto, inténtelo nuevamente.")
        return
    end
end


function returnUseOfUniqueCode(returnData, info)
	if not (info.success == true) then
		return outputDebugString("Failed to receive data for useage.")
	end
	
	return -- all good 
end