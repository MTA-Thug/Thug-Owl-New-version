-- Datos de vehículos
local vehicles = {
    { txdPath = "autos/policels.txd", dffPath = "autos/policels.dff", model = 596 },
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
    { txdPath = 'skins/312.txd', dffPath = 'skins/312.dff', model = 312 },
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
    { txdPath = 'skins/163.txd', dffPath = 'skins/163.dff', model = 163 },
    { txdPath = 'skins/162.txd', dffPath = 'skins/162.dff', model = 162 },
    { txdPath = 'skins/161.txd', dffPath = 'skins/161.dff', model = 161 },
    { txdPath = 'skins/160.txd', dffPath = 'skins/160.dff', model = 160 },
    { txdPath = 'skins/159.txd', dffPath = 'skins/159.dff', model = 159 },
    { txdPath = 'skins/158.txd', dffPath = 'skins/158.dff', model = 158 },
    { txdPath = 'skins/157.txd', dffPath = 'skins/157.dff', model = 157 },
    { txdPath = 'skins/156.txd', dffPath = 'skins/156.dff', model = 156 },
    { txdPath = 'skins/155.txd', dffPath = 'skins/155.dff', model = 155 },
    { txdPath = 'skins/154.txd', dffPath = 'skins/154.dff', model = 154 },
    { txdPath = 'skins/153.txd', dffPath = 'skins/153.dff', model = 153 },
    { txdPath = 'skins/152.txd', dffPath = 'skins/152.dff', model = 152 },
    { txdPath = 'skins/151.txd', dffPath = 'skins/151.dff', model = 151 },
    { txdPath = 'skins/150.txd', dffPath = 'skins/150.dff', model = 150 },
    { txdPath = 'skins/149.txd', dffPath = 'skins/149.dff', model = 149 },
    { txdPath = 'skins/148.txd', dffPath = 'skins/148.dff', model = 148 },
    { txdPath = 'skins/147.txd', dffPath = 'skins/147.dff', model = 147 },
    { txdPath = 'skins/146.txd', dffPath = 'skins/146.dff', model = 146 },
    { txdPath = 'skins/145.txd', dffPath = 'skins/145.dff', model = 145 },
    { txdPath = 'skins/144.txd', dffPath = 'skins/144.dff', model = 144 },
    { txdPath = 'skins/143.txd', dffPath = 'skins/143.dff', model = 143 },
    { txdPath = 'skins/142.txd', dffPath = 'skins/142.dff', model = 142 },
    { txdPath = 'skins/141.txd', dffPath = 'skins/141.dff', model = 141 },
    { txdPath = 'skins/140.txd', dffPath = 'skins/140.dff', model = 140 },
    { txdPath = 'skins/139.txd', dffPath = 'skins/139.dff', model = 139 },
    { txdPath = 'skins/138.txd', dffPath = 'skins/138.dff', model = 138 },
    { txdPath = 'skins/137.txd', dffPath = 'skins/137.dff', model = 137 },
    { txdPath = 'skins/136.txd', dffPath = 'skins/136.dff', model = 136 },
    { txdPath = 'skins/135.txd', dffPath = 'skins/135.dff', model = 135 },
    { txdPath = 'skins/134.txd', dffPath = 'skins/134.dff', model = 134 },
    { txdPath = 'skins/133.txd', dffPath = 'skins/133.dff', model = 133 },
    { txdPath = 'skins/132.txd', dffPath = 'skins/132.dff', model = 132 },
    { txdPath = 'skins/131.txd', dffPath = 'skins/131.dff', model = 131 },
    { txdPath = 'skins/130.txd', dffPath = 'skins/130.dff', model = 130 },
    { txdPath = 'skins/129.txd', dffPath = 'skins/129.dff', model = 129 },
    { txdPath = 'skins/128.txd', dffPath = 'skins/128.dff', model = 128 },
    { txdPath = 'skins/127.txd', dffPath = 'skins/127.dff', model = 127 },
    { txdPath = 'skins/126.txd', dffPath = 'skins/126.dff', model = 126 },
    { txdPath = 'skins/119.txd', dffPath = 'skins/119.dff', model = 119 },
    { txdPath = 'skins/118.txd', dffPath = 'skins/118.dff', model = 118 },
    { txdPath = 'skins/117.txd', dffPath = 'skins/117.dff', model = 117 },
    { txdPath = 'skins/116.txd', dffPath = 'skins/116.dff', model = 116 },
    { txdPath = 'skins/115.txd', dffPath = 'skins/115.dff', model = 115 },
    { txdPath = 'skins/114.txd', dffPath = 'skins/114.dff', model = 114 },
    { txdPath = 'skins/113.txd', dffPath = 'skins/113.dff', model = 113 },
    { txdPath = 'skins/112.txd', dffPath = 'skins/112.dff', model = 112 },
    { txdPath = 'skins/111.txd', dffPath = 'skins/111.dff', model = 111 },
    { txdPath = 'skins/110.txd', dffPath = 'skins/110.dff', model = 110 },
    { txdPath = 'skins/109.txd', dffPath = 'skins/109.dff', model = 109 },
    { txdPath = 'skins/108.txd', dffPath = 'skins/108.dff', model = 108 },
    { txdPath = 'skins/107.txd', dffPath = 'skins/107.dff', model = 107 },
    { txdPath = 'skins/106.txd', dffPath = 'skins/106.dff', model = 106 },
    { txdPath = 'skins/105.txd', dffPath = 'skins/105.dff', model = 105 },
    { txdPath = 'skins/104.txd', dffPath = 'skins/104.dff', model = 104 },
    { txdPath = 'skins/103.txd', dffPath = 'skins/103.dff', model = 103 },
    { txdPath = 'skins/102.txd', dffPath = 'skins/102.dff', model = 102 },
    { txdPath = 'skins/101.txd', dffPath = 'skins/101.dff', model = 101 },
    { txdPath = 'skins/100.txd', dffPath = 'skins/100.dff', model = 100 },
    { txdPath = 'skins/99.txd', dffPath = 'skins/99.dff', model = 99 },
    { txdPath = 'skins/98.txd', dffPath = 'skins/98.dff', model = 98 },
    { txdPath = 'skins/97.txd', dffPath = 'skins/97.dff', model = 97 },
    { txdPath = 'skins/96.txd', dffPath = 'skins/96.dff', model = 96 },
    { txdPath = 'skins/95.txd', dffPath = 'skins/95.dff', model = 95 },
    { txdPath = 'skins/94.txd', dffPath = 'skins/94.dff', model = 94 },
    { txdPath = 'skins/93.txd', dffPath = 'skins/93.dff', model = 93 },
    { txdPath = 'skins/92.txd', dffPath = 'skins/92.dff', model = 92 },
    { txdPath = 'skins/91.txd', dffPath = 'skins/91.dff', model = 91 },
    { txdPath = 'skins/90.txd', dffPath = 'skins/90.dff', model = 90 },
    { txdPath = 'skins/89.txd', dffPath = 'skins/89.dff', model = 89 },
    { txdPath = 'skins/88.txd', dffPath = 'skins/88.dff', model = 88 },
    { txdPath = 'skins/87.txd', dffPath = 'skins/87.dff', model = 87 },
    { txdPath = 'skins/86.txd', dffPath = 'skins/86.dff', model = 86 },
    { txdPath = 'skins/85.txd', dffPath = 'skins/85.dff', model = 85 },
    { txdPath = 'skins/84.txd', dffPath = 'skins/84.dff', model = 84 },
    { txdPath = 'skins/83.txd', dffPath = 'skins/83.dff', model = 83 },
    { txdPath = 'skins/82.txd', dffPath = 'skins/82.dff', model = 82 },
    { txdPath = 'skins/81.txd', dffPath = 'skins/81.dff', model = 81 },
    { txdPath = 'skins/80.txd', dffPath = 'skins/80.dff', model = 80 },
    { txdPath = 'skins/79.txd', dffPath = 'skins/79.dff', model = 79 },
    { txdPath = 'skins/78.txd', dffPath = 'skins/78.dff', model = 78 },
    { txdPath = 'skins/77.txd', dffPath = 'skins/77.dff', model = 77 },
    { txdPath = 'skins/76.txd', dffPath = 'skins/76.dff', model = 76 },
    { txdPath = 'skins/75.txd', dffPath = 'skins/75.dff', model = 75 },
    { txdPath = 'skins/74.txd', dffPath = 'skins/74.dff', model = 74 },
    { txdPath = 'skins/73.txd', dffPath = 'skins/73.dff', model = 73 },
    { txdPath = 'skins/72.txd', dffPath = 'skins/72.dff', model = 72 },
    { txdPath = 'skins/71.txd', dffPath = 'skins/71.dff', model = 71 },
    { txdPath = 'skins/70.txd', dffPath = 'skins/70.dff', model = 70 },
    { txdPath = 'skins/69.txd', dffPath = 'skins/69.dff', model = 69 },
    { txdPath = 'skins/68.txd', dffPath = 'skins/68.dff', model = 68 },
    { txdPath = 'skins/67.txd', dffPath = 'skins/67.dff', model = 67 },
    { txdPath = 'skins/66.txd', dffPath = 'skins/66.dff', model = 66 },
    { txdPath = 'skins/65.txd', dffPath = 'skins/65.dff', model = 65 },
    { txdPath = 'skins/64.txd', dffPath = 'skins/64.dff', model = 64 },
    { txdPath = 'skins/63.txd', dffPath = 'skins/63.dff', model = 63 },
    { txdPath = 'skins/62.txd', dffPath = 'skins/62.dff', model = 62 },
    { txdPath = 'skins/61.txd', dffPath = 'skins/61.dff', model = 61 },
    { txdPath = 'skins/60.txd', dffPath = 'skins/60.dff', model = 60 },
    { txdPath = 'skins/59.txd', dffPath = 'skins/59.dff', model = 59 },
    { txdPath = 'skins/58.txd', dffPath = 'skins/58.dff', model = 58 },
    { txdPath = 'skins/57.txd', dffPath = 'skins/57.dff', model = 57 },
    { txdPath = 'skins/56.txd', dffPath = 'skins/56.dff', model = 56 },
    { txdPath = 'skins/55.txd', dffPath = 'skins/55.dff', model = 55 },
    { txdPath = 'skins/54.txd', dffPath = 'skins/54.dff', model = 54 },
    { txdPath = 'skins/53.txd', dffPath = 'skins/53.dff', model = 53 },
    { txdPath = 'skins/52.txd', dffPath = 'skins/52.dff', model = 52 },
    { txdPath = 'skins/51.txd', dffPath = 'skins/51.dff', model = 51 },
    { txdPath = 'skins/50.txd', dffPath = 'skins/50.dff', model = 50 },
    { txdPath = 'skins/49.txd', dffPath = 'skins/49.dff', model = 49 },
    { txdPath = 'skins/48.txd', dffPath = 'skins/48.dff', model = 48 },
    { txdPath = 'skins/47.txd', dffPath = 'skins/47.dff', model = 47 },
    { txdPath = 'skins/46.txd', dffPath = 'skins/46.dff', model = 46 },
    { txdPath = 'skins/45.txd', dffPath = 'skins/45.dff', model = 45 },
    { txdPath = 'skins/44.txd', dffPath = 'skins/44.dff', model = 44 },
    { txdPath = 'skins/43.txd', dffPath = 'skins/43.dff', model = 43 },
    { txdPath = 'skins/42.txd', dffPath = 'skins/42.dff', model = 42 },
    { txdPath = 'skins/41.txd', dffPath = 'skins/41.dff', model = 41 },
    { txdPath = 'skins/40.txd', dffPath = 'skins/40.dff', model = 40 },
    { txdPath = 'skins/39.txd', dffPath = 'skins/39.dff', model = 39 },
    { txdPath = 'skins/38.txd', dffPath = 'skins/38.dff', model = 38 },
    { txdPath = 'skins/37.txd', dffPath = 'skins/37.dff', model = 37 },
    { txdPath = 'skins/36.txd', dffPath = 'skins/36.dff', model = 36 },
    { txdPath = 'skins/35.txd', dffPath = 'skins/35.dff', model = 35 },
    { txdPath = 'skins/34.txd', dffPath = 'skins/34.dff', model = 34 },
    { txdPath = 'skins/33.txd', dffPath = 'skins/33.dff', model = 33 },
    { txdPath = 'skins/32.txd', dffPath = 'skins/32.dff', model = 32 },
    { txdPath = 'skins/31.txd', dffPath = 'skins/31.dff', model = 31 },
    { txdPath = 'skins/30.txd', dffPath = 'skins/30.dff', model = 30 },
    { txdPath = 'skins/29.txd', dffPath = 'skins/29.dff', model = 29 },
    { txdPath = 'skins/28.txd', dffPath = 'skins/28.dff', model = 28 },
    { txdPath = 'skins/27.txd', dffPath = 'skins/27.dff', model = 27 },
    { txdPath = 'skins/26.txd', dffPath = 'skins/26.dff', model = 26 },
    { txdPath = 'skins/25.txd', dffPath = 'skins/25.dff', model = 25 },
    { txdPath = 'skins/24.txd', dffPath = 'skins/24.dff', model = 24 },
    { txdPath = 'skins/23.txd', dffPath = 'skins/23.dff', model = 23 },
    { txdPath = 'skins/22.txd', dffPath = 'skins/22.dff', model = 22 },
    { txdPath = 'skins/21.txd', dffPath = 'skins/21.dff', model = 21 },
    { txdPath = 'skins/20.txd', dffPath = 'skins/20.dff', model = 20 },
    { txdPath = 'skins/19.txd', dffPath = 'skins/19.dff', model = 19 },
    { txdPath = 'skins/18.txd', dffPath = 'skins/18.dff', model = 18 },
    { txdPath = 'skins/17.txd', dffPath = 'skins/17.dff', model = 17 },
    { txdPath = 'skins/16.txd', dffPath = 'skins/16.dff', model = 16 },
    { txdPath = 'skins/15.txd', dffPath = 'skins/15.dff', model = 15 },
    { txdPath = 'skins/14.txd', dffPath = 'skins/14.dff', model = 14 },
    { txdPath = 'skins/13.txd', dffPath = 'skins/13.dff', model = 13 },
    { txdPath = 'skins/12.txd', dffPath = 'skins/12.dff', model = 12 },
    { txdPath = 'skins/11.txd', dffPath = 'skins/11.dff', model = 11 },
    { txdPath = 'skins/10.txd', dffPath = 'skins/10.dff', model = 10 },
    { txdPath = 'skins/9.txd', dffPath = 'skins/9.dff', model = 9 },
    { txdPath = 'skins/8.txd', dffPath = 'skins/8.dff', model = 8 },
    { txdPath = 'skins/7.txd', dffPath = 'skins/7.dff', model = 7 },
    { txdPath = 'skins/6.txd', dffPath = 'skins/6.dff', model = 6 },
    { txdPath = 'skins/5.txd', dffPath = 'skins/5.dff', model = 5 },
    { txdPath = 'skins/4.txd', dffPath = 'skins/4.dff', model = 4 },
    { txdPath = 'skins/3.txd', dffPath = 'skins/3.dff', model = 3 },
    { txdPath = 'skins/2.txd', dffPath = 'skins/2.dff', model = 2 },
    { txdPath = 'skins/1.txd', dffPath = 'skins/1.dff', model = 1 },
    { txdPath = 'skins/0.txd', dffPath = 'skins/0.dff', model = 0 },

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
