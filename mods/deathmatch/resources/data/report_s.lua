mysql = exports.mysql
reports = { }

function guardarInformes(informes1)
    if informes1 and type(informes1) == "table" then
        informes = informes1
        outputDebugString("Se han guardado " .. #informes1 .. " informes.")
        return true
    else
        outputDebugString("Nada que guardar.")
        return false
    end
end

function cargarInformes()
    if informes and type(informes) == "table" then
        outputDebugString("Se han cargado " .. #informes .. " informes.")
        return informes
    else
        outputDebugString("Nada que cargar.")
        return false
    end
end
