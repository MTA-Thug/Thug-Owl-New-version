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
	
	{ txdPath = 'skins/291.txd', dffPath = 'skins/291.dff', model = 291 },
    { txdPath = 'skins/290.txd', dffPath = 'skins/290.dff', model = 290 },
    { txdPath = 'skins/289.txd', dffPath = 'skins/289.dff', model = 289 },
    { txdPath = 'skins/288.txd', dffPath = 'skins/288.dff', model = 288 },
    { txdPath = 'skins/287.txd', dffPath = 'skins/287.dff', model = 287 },
    { txdPath = 'skins/286.txd', dffPath = 'skins/286.dff', model = 286 },
    { txdPath = 'skins/285.txd', dffPath = 'skins/285.dff', model = 285 },
    { txdPath = 'skins/284.txd', dffPath = 'skins/284.dff', model = 284 },
    { txdPath = 'skins/283.txd', dffPath = 'skins/283.dff', model = 283 },
    { txdPath = 'skins/282.txd', dffPath = 'skins/282.dff', model = 282 },
    { txdPath = 'skins/281.txd', dffPath = 'skins/281.dff', model = 281 },
    { txdPath = 'skins/280.txd', dffPath = 'skins/280.dff', model = 280 },
    { txdPath = 'skins/279.txd', dffPath = 'skins/279.dff', model = 279 },
    { txdPath = 'skins/278.txd', dffPath = 'skins/278.dff', model = 278 },
    { txdPath = 'skins/277.txd', dffPath = 'skins/277.dff', model = 277 },
    { txdPath = 'skins/276.txd', dffPath = 'skins/276.dff', model = 276 },
    { txdPath = 'skins/275.txd', dffPath = 'skins/275.dff', model = 275 },
    { txdPath = 'skins/274.txd', dffPath = 'skins/274.dff', model = 274 },
    { txdPath = 'skins/273.txd', dffPath = 'skins/273.dff', model = 273 },
    { txdPath = 'skins/272.txd', dffPath = 'skins/272.dff', model = 272 },
    { txdPath = 'skins/271.txd', dffPath = 'skins/271.dff', model = 271 },
    { txdPath = 'skins/270.txd', dffPath = 'skins/270.dff', model = 270 },
    { txdPath = 'skins/269.txd', dffPath = 'skins/269.dff', model = 269 },
    { txdPath = 'skins/268.txd', dffPath = 'skins/268.dff', model = 268 },
    { txdPath = 'skins/267.txd', dffPath = 'skins/267.dff', model = 267 },
    { txdPath = 'skins/266.txd', dffPath = 'skins/266.dff', model = 266 },
    { txdPath = 'skins/265.txd', dffPath = 'skins/265.dff', model = 265 },
    { txdPath = 'skins/264.txd', dffPath = 'skins/264.dff', model = 264 },
    { txdPath = 'skins/263.txd', dffPath = 'skins/263.dff', model = 263 },
    { txdPath = 'skins/262.txd', dffPath = 'skins/262.dff', model = 262 },
    { txdPath = 'skins/261.txd', dffPath = 'skins/261.dff', model = 261 },
    { txdPath = 'skins/260.txd', dffPath = 'skins/260.dff', model = 260 },
    { txdPath = 'skins/259.txd', dffPath = 'skins/259.dff', model = 259 },
    { txdPath = 'skins/258.txd', dffPath = 'skins/258.dff', model = 258 },
    { txdPath = 'skins/257.txd', dffPath = 'skins/257.dff', model = 257 },
    { txdPath = 'skins/256.txd', dffPath = 'skins/256.dff', model = 256 },
    { txdPath = 'skins/255.txd', dffPath = 'skins/255.dff', model = 255 },
    { txdPath = 'skins/254.txd', dffPath = 'skins/254.dff', model = 254 },
    { txdPath = 'skins/253.txd', dffPath = 'skins/253.dff', model = 253 },
    { txdPath = 'skins/252.txd', dffPath = 'skins/252.dff', model = 252 },
    { txdPath = 'skins/251.txd', dffPath = 'skins/251.dff', model = 251 },
    { txdPath = 'skins/250.txd', dffPath = 'skins/250.dff', model = 250 },
    { txdPath = 'skins/249.txd', dffPath = 'skins/249.dff', model = 249 },
    { txdPath = 'skins/248.txd', dffPath = 'skins/248.dff', model = 248 },
    { txdPath = 'skins/247.txd', dffPath = 'skins/247.dff', model = 247 },
    { txdPath = 'skins/246.txd', dffPath = 'skins/246.dff', model = 246 },
    { txdPath = 'skins/245.txd', dffPath = 'skins/245.dff', model = 245 },
    { txdPath = 'skins/244.txd', dffPath = 'skins/244.dff', model = 244 },
    { txdPath = 'skins/243.txd', dffPath = 'skins/243.dff', model = 243 },
    { txdPath = 'skins/242.txd', dffPath = 'skins/242.dff', model = 242 },
    { txdPath = 'skins/241.txd', dffPath = 'skins/241.dff', model = 241 },
    { txdPath = 'skins/240.txd', dffPath = 'skins/240.dff', model = 240 },
    { txdPath = 'skins/239.txd', dffPath = 'skins/239.dff', model = 239 },
    { txdPath = 'skins/238.txd', dffPath = 'skins/238.dff', model = 238 },
    { txdPath = 'skins/237.txd', dffPath = 'skins/237.dff', model = 237 },
    { txdPath = 'skins/236.txd', dffPath = 'skins/236.dff', model = 236 },
    { txdPath = 'skins/235.txd', dffPath = 'skins/235.dff', model = 235 },
    { txdPath = 'skins/234.txd', dffPath = 'skins/234.dff', model = 234 },
    { txdPath = 'skins/233.txd', dffPath = 'skins/233.dff', model = 233 },
    { txdPath = 'skins/232.txd', dffPath = 'skins/232.dff', model = 232 },
    { txdPath = 'skins/231.txd', dffPath = 'skins/231.dff', model = 231 },
    { txdPath = 'skins/230.txd', dffPath = 'skins/230.dff', model = 230 },
    { txdPath = 'skins/229.txd', dffPath = 'skins/229.dff', model = 229 },
    { txdPath = 'skins/228.txd', dffPath = 'skins/228.dff', model = 228 },
    { txdPath = 'skins/227.txd', dffPath = 'skins/227.dff', model = 227 },
    { txdPath = 'skins/226.txd', dffPath = 'skins/226.dff', model = 226 },
    { txdPath = 'skins/225.txd', dffPath = 'skins/225.dff', model = 225 },
    { txdPath = 'skins/224.txd', dffPath = 'skins/224.dff', model = 224 },
    { txdPath = 'skins/223.txd', dffPath = 'skins/223.dff', model = 223 },
    { txdPath = 'skins/222.txd', dffPath = 'skins/222.dff', model = 222 },
    { txdPath = 'skins/221.txd', dffPath = 'skins/221.dff', model = 221 },
    { txdPath = 'skins/220.txd', dffPath = 'skins/220.dff', model = 220 },
    { txdPath = 'skins/219.txd', dffPath = 'skins/219.dff', model = 219 },
    { txdPath = 'skins/218.txd', dffPath = 'skins/218.dff', model = 218 },
    { txdPath = 'skins/217.txd', dffPath = 'skins/217.dff', model = 217 },
    { txdPath = 'skins/216.txd', dffPath = 'skins/216.dff', model = 216 },
    { txdPath = 'skins/215.txd', dffPath = 'skins/215.dff', model = 215 },
    { txdPath = 'skins/214.txd', dffPath = 'skins/214.dff', model = 214 },
    { txdPath = 'skins/213.txd', dffPath = 'skins/213.dff', model = 213 },
    { txdPath = 'skins/212.txd', dffPath = 'skins/212.dff', model = 212 },
    { txdPath = 'skins/211.txd', dffPath = 'skins/211.dff', model = 211 },
    { txdPath = 'skins/210.txd', dffPath = 'skins/210.dff', model = 210 },
    { txdPath = 'skins/209.txd', dffPath = 'skins/209.dff', model = 209 },
    { txdPath = 'skins/208.txd', dffPath = 'skins/208.dff', model = 208 },
    { txdPath = 'skins/207.txd', dffPath = 'skins/207.dff', model = 207 },
    { txdPath = 'skins/206.txd', dffPath = 'skins/206.dff', model = 206 },
    { txdPath = 'skins/205.txd', dffPath = 'skins/205.dff', model = 205 },
    { txdPath = 'skins/204.txd', dffPath = 'skins/204.dff', model = 204 },
    { txdPath = 'skins/203.txd', dffPath = 'skins/203.dff', model = 203 },
    { txdPath = 'skins/202.txd', dffPath = 'skins/202.dff', model = 202 },
    { txdPath = 'skins/201.txd', dffPath = 'skins/201.dff', model = 201 },
    { txdPath = 'skins/200.txd', dffPath = 'skins/200.dff', model = 200 },
    { txdPath = 'skins/199.txd', dffPath = 'skins/199.dff', model = 199 },
    { txdPath = 'skins/198.txd', dffPath = 'skins/198.dff', model = 198 },
    { txdPath = 'skins/197.txd', dffPath = 'skins/197.dff', model = 197 },
    { txdPath = 'skins/196.txd', dffPath = 'skins/196.dff', model = 196 },
    { txdPath = 'skins/195.txd', dffPath = 'skins/195.dff', model = 195 },
    { txdPath = 'skins/194.txd', dffPath = 'skins/194.dff', model = 194 },
    { txdPath = 'skins/193.txd', dffPath = 'skins/193.dff', model = 193 },
    { txdPath = 'skins/192.txd', dffPath = 'skins/192.dff', model = 192 },
    { txdPath = 'skins/191.txd', dffPath = 'skins/191.dff', model = 191 },
    { txdPath = 'skins/190.txd', dffPath = 'skins/190.dff', model = 190 },
    { txdPath = 'skins/189.txd', dffPath = 'skins/189.dff', model = 189 },
    { txdPath = 'skins/188.txd', dffPath = 'skins/188.dff', model = 188 },
    { txdPath = 'skins/187.txd', dffPath = 'skins/187.dff', model = 187 },
    { txdPath = 'skins/186.txd', dffPath = 'skins/186.dff', model = 186 },
    { txdPath = 'skins/185.txd', dffPath = 'skins/185.dff', model = 185 },
    { txdPath = 'skins/184.txd', dffPath = 'skins/184.dff', model = 184 },
    { txdPath = 'skins/183.txd', dffPath = 'skins/183.dff', model = 183 },
    { txdPath = 'skins/182.txd', dffPath = 'skins/182.dff', model = 182 },
    { txdPath = 'skins/181.txd', dffPath = 'skins/181.dff', model = 181 },
    { txdPath = 'skins/180.txd', dffPath = 'skins/180.dff', model = 180 },
    { txdPath = 'skins/179.txd', dffPath = 'skins/179.dff', model = 179 },
    { txdPath = 'skins/178.txd', dffPath = 'skins/178.dff', model = 178 },
    { txdPath = 'skins/177.txd', dffPath = 'skins/177.dff', model = 177 },
    { txdPath = 'skins/176.txd', dffPath = 'skins/176.dff', model = 176 },
    { txdPath = 'skins/175.txd', dffPath = 'skins/175.dff', model = 175 },
    { txdPath = 'skins/174.txd', dffPath = 'skins/174.dff', model = 174 },
    { txdPath = 'skins/173.txd', dffPath = 'skins/173.dff', model = 173 },
    { txdPath = 'skins/172.txd', dffPath = 'skins/172.dff', model = 172 },
    { txdPath = 'skins/171.txd', dffPath = 'skins/171.dff', model = 171 },
    { txdPath = 'skins/170.txd', dffPath = 'skins/170.dff', model = 170 },
    { txdPath = 'skins/169.txd', dffPath = 'skins/169.dff', model = 169 },
    { txdPath = 'skins/168.txd', dffPath = 'skins/168.dff', model = 168 },
    { txdPath = 'skins/167.txd', dffPath = 'skins/167.dff', model = 167 },
    { txdPath = 'skins/166.txd', dffPath = 'skins/166.dff', model = 166 },
    { txdPath = 'skins/165.txd', dffPath = 'skins/165.dff', model = 165 },
    { txdPath = 'skins/164.txd', dffPath = 'skins/164.dff', model = 164 },
    { txdPath = 'skins/163.txd', dffPath = 'skins/163.dff', model = 163 },
    { txdPath = 'skins/312.txd', dffPath = 'skins/312.dff', model = 312 },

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
