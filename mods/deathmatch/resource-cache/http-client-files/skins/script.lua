function replaceModel()
    outputDebugString("Iniciando reemplazo de modelos...")

    local models = {
        { txd = '40072.txd', dff = '40072.dff', id = 311 },
        { txd = '40073.txd', dff = '40073.dff', id = 310 },
        { txd = '40074.txd', dff = '40074.dff', id = 309 },
        { txd = '40075.txd', dff = '40075.dff', id = 308 },
        { txd = '40076.txd', dff = '40076.dff', id = 307 },
        { txd = '40077.txd', dff = '40077.dff', id = 306 },
        { txd = '40078.txd', dff = '40078.dff', id = 305 },
        { txd = '40079.txd', dff = '40079.dff', id = 304 },
        { txd = '40080.txd', dff = '40080.dff', id = 303 },
        { txd = '40081.txd', dff = '40081.dff', id = 302 },
        { txd = '40082.txd', dff = '40082.dff', id = 301 },
        { txd = '40083.txd', dff = '40083.dff', id = 300 },
        { txd = '40084.txd', dff = '40084.dff', id = 299 },
        { txd = '40085.txd', dff = '40085.dff', id = 298 },
        { txd = '40086.txd', dff = '40086.dff', id = 297 },
        { txd = '40087.txd', dff = '40087.dff', id = 296 },
        { txd = '40088.txd', dff = '40088.dff', id = 295 },
        { txd = '40089.txd', dff = '40089.dff', id = 294 },
        { txd = '40090.txd', dff = '40090.dff', id = 293 },
        { txd = '40091.txd', dff = '40091.dff', id = 292 },
    }

    for _, model in ipairs(models) do
        outputDebugString("Cargando TXD: " .. model.txd .. " para el modelo ID: " .. model.id)
        local txd = engineLoadTXD(model.txd, model.id)
        if txd then
            engineImportTXD(txd, model.id)
            outputDebugString("TXD cargado y importado exitosamente para el modelo ID: " .. model.id)
            
            outputDebugString("Cargando DFF: " .. model.dff .. " para el modelo ID: " .. model.id)
            local dff = engineLoadDFF(model.dff, model.id)
            if dff then
                engineReplaceModel(dff, model.id)
                outputDebugString("DFF reemplazado exitosamente para el modelo ID: " .. model.id)
            else
                outputDebugString("Error al cargar DFF para el modelo ID: " .. model.id)
            end
        else
            outputDebugString("Error al cargar TXD para el modelo ID: " .. model.id)
        end
    end
end

addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()), replaceModel)
