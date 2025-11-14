--MAXIME
local logs = nil

function guardarRegistrosDeCompra(logs1)
    if logs1 and type(logs1) == "table" then
        logs = logs1
        outputDebugString("[DATOS] Registros de NPC de Facción guardados.")
    end
end

function cargarRegistrosDeCompra()
    if logs and type(logs) == "table" then
        outputDebugString("[DATOS] Registros de NPC de Facción cargados.")
        return logs
    else
        return {}
    end
end
