_tSE = triggerServerEvent
function triggerServerEvent(name, theElement, ...)
    return _tSE(getResourceName(getThisResource())..' > '..name, theElement, ...)
end

_tCE = triggerClientEvent
function triggerClientEvent(sendTo, name, sourceElement, ...)
    return _tCE(sendTo, getResourceName(getThisResource())..' > '..name, sourceElement, ...)
end

_tE = triggerEvent
function triggerEvent(name, ...)
    return _tE(getResourceName(getThisResource())..' > '..name, ...)
end

function addCustomEventHandler(name, func, getPropagated, priority)
    addEvent(getResourceName(getThisResource())..' > '..name, true)
    return addEventHandler(getResourceName(getThisResource())..' > '..name, root, func, getPropagated, priority)
end