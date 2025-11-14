local miVentana = nil
local memoCodigos = nil
local memoProcedimiento = nil
local contenido = {}
local primeraVezCliente = true

function mostrarCodigosPd(contenidoDelServidor)
    cerrarCodigosPd() -- Esto asegura que la GUI no se duplique si escribes el comando dos veces.
    if primeraVezCliente then
        triggerServerEvent("refreshPdCodes", localPlayer)
        primeraVezCliente = false
        return false
    end
    if not exports.factions:isPlayerInFaction(localPlayer, 1) then -- si el jugador no está en PD, detén el script aquí, no hagas nada.
        return false
    end
    
    if contenidoDelServidor and type(contenidoDelServidor) == "table" then -- obtiene una versión actualizada de los datos del servidor si hay.
        outputDebugString("Contenido actualizado desde el servidor.")
        contenido = contenidoDelServidor
    end
    
    miVentana = guiCreateWindow(0.25, 0.25, 0.5, 0.5, "Gobierno de Los Santos - Códigos de Radio y Procedimientos - V2.0", true)
    local panelPestanas = guiCreateTabPanel(0, 0.12, 1, 1, true, miVentana)
    
    -- Códigos de Respuesta y Diez Códigos
    local pestanaCodigos = guiCreateTab("Códigos de Respuesta y Diez Códigos", panelPestanas)
    
    memoCodigos = guiCreateMemo(0.02, 0.02, 0.96, 0.96, contenido.codigos or "Aquí está vacío o el contenido está desactualizado. \n\nPor favor, actualiza..", true, pestanaCodigos)
    guiMemoSetReadOnly(memoCodigos, true)
    
    -- Procedimientos de Radio
    local pestanaProcedimiento = guiCreateTab("Procedimientos de Radio", panelPestanas)
    memoProcedimiento = guiCreateMemo(0.02, 0.02, 0.96, 0.96, contenido.procedimientos or "Aquí está vacío o el contenido está desactualizado. \n\nPor favor, actualiza..", true, pestanaProcedimiento)
    guiMemoSetReadOnly(memoProcedimiento, true)
    
    local btnCerrar = guiCreateButton(0.89, 0.05, 0.1, 0.07, "Cerrar", true, miVentana) -- botón de cerrar
    addEventHandler("onClientGUIClick", btnCerrar, cerrarCodigosPd, false)
    
    -- Actualizar la(s) ventana(s)
    local btnGuardar = guiCreateButton(0.77, 0.05, 0.1, 0.07, "Guardar", true, miVentana) -- botón de guardar, oculto para los jugadores
    addEventHandler("onClientGUIClick", btnGuardar, function()
        local contenidoActualizar = {}
        contenidoActualizar.codigos = guiGetText(memoCodigos)
        contenidoActualizar.procedimientos = guiGetText(memoProcedimiento)
        triggerServerEvent("updatePdCodes", localPlayer, contenidoActualizar)
    end)

    -- Actualizar el contenido / Necesitarás ajustar la posición de este botón, ya que solo lo copié y pegué.
    local btnActualizar = guiCreateButton(0.65, 0.05, 0.1, 0.07, "Actualizar", true, miVentana)
    
    guiSetVisible(btnGuardar, false)
    local estaEnPD, _ = exports.factions:isPlayerInFaction(localPlayer, 1)
    local liderPd = exports.factions:hasMemberPermissionTo(localPlayer, 1, "edit_motd")
    local estaEnHP, _  = exports.factions:isPlayerInFaction(localPlayer, 59)
    local liderHp = exports.factions:hasMemberPermissionTo(localPlayer, 59, "edit_motd")
    if (estaEnPD and liderPd) or (estaEnHP and liderHp) then 
        guiSetVisible(btnGuardar, true)
        guiMemoSetReadOnly(memoProcedimiento, false)
        guiMemoSetReadOnly(memoCodigos, false)
    end -- el botón de guardar es visible y el memo es editable si es líder
    
    addEventHandler("onClientGUIClick", btnActualizar, actualizarCodigosPd)
    showCursor(true)
    guiSetInputEnabled(true)
end
addEvent("displayPdCodes", true)
addEventHandler("displayPdCodes", root, mostrarCodigosPd)
addCommandHandler("codigos", mostrarCodigosPd)

function actualizarCodigosPd()
    triggerServerEvent("refreshPdCodes", localPlayer)
end

function cerrarCodigosPd()
    if miVentana and isElement(miVentana) then
        showCursor(false)
        destroyElement(miVentana)
        btnCerrar = nil
        miVentana = nil
    end
    guiSetInputEnabled(false)
end
