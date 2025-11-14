-- Datos de vehículos
local vehicles = {
    { txdPath = "autos/policeranger.txd", dffPath = "autos/policeranger.dff", model = 599 },
    { txdPath = "autos/hpv1000.txd", dffPath = "autos/hpv1000.dff", model = 523 },
    { txdPath = "autos/policesf.txd", dffPath = "autos/policesf.dff", model = 597 },
    { txdPath = "autos/policelv.txd", dffPath = "autos/policelv.dff", model = 598 },
    { txdPath = "autos/rumpo.txd", dffPath = "autos/rumpo.dff", model = 440 },
    { txdPath = "autos/mule.txd", dffPath = "autos/mule.dff", model = 414 },
    { txdPath = "autos/benson.txd", dffPath = "autos/benson.dff", model = 499 },
    { txdPath = "autos/yankee.txd", dffPath = "autos/yankee.dff", model = 456 },
    { txdPath = "autos/fbitruck.txd", dffPath = "autos/fbitruck.dff", model = 528 },
    { txdPath = "autos/ambulan.txd", dffPath = "autos/ambulan.dff", model = 416 },
    { txdPath = "autos/firetruk.txd", dffPath = "autos/firetruk.dff", model = 407 },
    -- Añade más vehículos aquí
}

local skins = {
    { txdPath = 'skins/40072.txd', dffPath = 'skins/40072.dff', model = 311 },
    { txdPath = 'skins/40073.txd', dffPath = 'skins/40073.dff', model = 310 },
    { txdPath = 'skins/40074.txd', dffPath = 'skins/40074.dff', model = 309 },
    { txdPath = 'skins/40075.txd', dffPath = 'skins/40075.dff', model = 308 },
    { txdPath = 'skins/40076.txd', dffPath = 'skins/40076.dff', model = 307 },
    { txdPath = 'skins/40077.txd', dffPath = 'skins/40077.dff', model = 306 },
    { txdPath = 'skins/40078.txd', dffPath = 'skins/40078.dff', model = 305 },
    { txdPath = 'skins/40079.txd', dffPath = 'skins/40079.dff', model = 304 },
    { txdPath = 'skins/40080.txd', dffPath = 'skins/40080.dff', model = 303 },
    { txdPath = 'skins/40081.txd', dffPath = 'skins/40081.dff', model = 302 },
    { txdPath = 'skins/40082.txd', dffPath = 'skins/40082.dff', model = 301 },
    { txdPath = 'skins/40083.txd', dffPath = 'skins/40083.dff', model = 300 },
    { txdPath = 'skins/40084.txd', dffPath = 'skins/40084.dff', model = 299 },
    { txdPath = 'skins/40085.txd', dffPath = 'skins/40085.dff', model = 298 },
    { txdPath = 'skins/40086.txd', dffPath = 'skins/40086.dff', model = 297 },
    { txdPath = 'skins/40087.txd', dffPath = 'skins/40087.dff', model = 296 },
    { txdPath = 'skins/40088.txd', dffPath = 'skins/40088.dff', model = 295 },
    { txdPath = 'skins/40089.txd', dffPath = 'skins/40089.dff', model = 294 },
    { txdPath = 'skins/40090.txd', dffPath = 'skins/40090.dff', model = 293 },
    { txdPath = 'skins/40091.txd', dffPath = 'skins/40091.dff', model = 292 },
}

-- Función para reemplazar vehículos
function replaceVehicles()
    outputDebugString("Reemplazando vehículos...")

    for _, vehicle in ipairs(vehicles) do
        outputDebugString("Cargando TXD: " .. vehicle.txdPath .. " para el modelo ID: " .. vehicle.model)
        local txd = engineLoadTXD(vehicle.txdPath, vehicle.model)
        if txd then
            engineImportTXD(txd, vehicle.model)
            outputDebugString("TXD cargado e importado exitosamente para el modelo ID: " .. vehicle.model)
        else
            outputDebugString("Error al cargar TXD para el modelo ID: " .. vehicle.model)
        end
        
        outputDebugString("Cargando DFF: " .. vehicle.dffPath .. " para el modelo ID: " .. vehicle.model)
        local dff = engineLoadDFF(vehicle.dffPath, vehicle.model)
        if dff then
            engineReplaceModel(dff, vehicle.model)
            outputDebugString("DFF reemplazado exitosamente para el modelo ID: " .. vehicle.model)
        else
            outputDebugString("Error al cargar DFF para el modelo ID: " .. vehicle.model)
        end
    end
end

-- Función para reemplazar skins
function replaceSkins()
    outputDebugString("Reemplazando skins...")

    for _, skin in ipairs(skins) do
        outputDebugString("Cargando TXD: " .. skin.txdPath .. " para el modelo ID: " .. skin.model)
        local txd = engineLoadTXD(skin.txdPath, skin.model)
        if txd then
            engineImportTXD(txd, skin.model)
            outputDebugString("TXD cargado e importado exitosamente para el modelo ID: " .. skin.model)
        else
            outputDebugString("Error al cargar TXD para el modelo ID: " .. skin.model)
        end
        
        outputDebugString("Cargando DFF: " .. skin.dffPath .. " para el modelo ID: " .. skin.model)
        local dff = engineLoadDFF(skin.dffPath, skin.model)
        if dff then
            engineReplaceModel(dff, skin.model)
            outputDebugString("DFF reemplazado exitosamente para el modelo ID: " .. skin.model)
        else
            outputDebugString("Error al cargar DFF para el modelo ID: " .. skin.model)
        end
    end
end

-- Función para reemplazar todos los modelos (vehículos y skins)
function replaceAllModels()
    replaceVehicles()
    replaceSkins()
end

-- Maneja la carga del recurso
addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()), replaceAllModels)

-- Maneja los comandos para recargar modelos y skins
addCommandHandler("reloadcar", replaceVehicles)
addCommandHandler("reloadskins", replaceSkins)
addCommandHandler("reloadall", replaceAllModels)
