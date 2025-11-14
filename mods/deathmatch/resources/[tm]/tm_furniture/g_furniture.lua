furnitureItemID = 100
newModelsEnabled = true -- are you using nandos newmodels?
SAMPModelsEnabled = true -- are you using sampobj-reloaded with newmodels?
defaultFurnitureObjectLimit = 15
windowFadeTime = 1000 -- set it to false if you don't want the window to fade in/out, or use milliseconds
furnitureSellRatio = 0.66 -- the amount of the value received when selling a furniture object, 1 = full amount, 0.5 = half, 0.75 = 3/4th, 0.66 = 2/3rd

odsEnabled = true

furnitureCategories = {
	{"Limpieza"},
	{"Basura"},
	{"Oficina"},
	{"Casa"},
	{"Baño"},
	{"Cocina"},
	{"Seguridad"},
	{"Lujo"},
	{"Garaje"},
	{"Estudio"},
	{"Otros"},
}

furnitureObjectsTable = {
	-- Estudio
[19609] = {name="Batería", category="Estudio", price=500, SAMPModel=true},
[19610] = {name="Micrófono", category="Estudio", price=100, SAMPModel=true},
[19611] = {name="Soporte de Micrófono", category="Estudio", price=100, SAMPModel=true},
[19612] = {name="Amplificador de Guitarra 1", category="Estudio", price=250, SAMPModel=true},
[19613] = {name="Amplificador de Guitarra 2", category="Estudio", price=400, SAMPModel=true},
[19614] = {name="Amplificador de Guitarra 3", category="Estudio", price=600, SAMPModel=true},
[19615] = {name="Amplificador de Guitarra 4", category="Estudio", price=400, SAMPModel=true},
[19616] = {name="Amplificador de Guitarra 5", category="Estudio", price=750, SAMPModel=true},
[19617] = {name="Disco de Oro", category="Estudio", price=10000, SAMPModel=true},

-- Limpieza
[1778] = {name="Cubo de Fregar", category="Limpieza", price=25},
[19622] = {name="Escoba", category="Limpieza", price=25, SAMPModel=true},

-- trash
-- don't put trash in here, use trash commands
[1337] = {name="Bote de Basura", category="Basura", price=25},
[1328] = {name="Bote de Basura Metálico", category="Basura", price=25},

-- Oficina
[2604] = {name="Escritorio de Computadora", category="Oficina", price=150},
[1671] = {name="Silla de Computadora Negra", category="Oficina", price=100},

-- house
[1432] = {name="Mesa Redonda y Sillas", category="Casa", price=150},
[1594] = {name="Mesa Cuadrada y Sillas", category="Casa", price=150},
[1510] = {name="Cenicero", category="Casa", price=5},
[1665] = {name="Cenicero con Puro", category="Casa", price=10},
[1736] = {name="Cabeza de Ciervo", category="Casa", price=750},
[11745] = {name="Bolso de Cuero Negro", category="Casa", price=150, SAMPModel=true},
[2102] = {name="Altavoz Triple", category="Casa", price=125},
[2101] = {name="Hi-Fi", category="Casa", price=150},
[1839] = {name="Hi-Fi 2", category="Casa", price=150},
[2238] = {name="Lámpara de Lava", category="Casa", price=50},
[2103] = {name="Estéreo Pequeño", category="Casa", price=50},
[1729] = {name="Sillón Marrón", category="Casa", price=100},
[1711] = {name="Sillón Marrón 2", category="Casa", price=100},
[1702] = {name="Sofá Marrón", category="Casa", price=1000},
[1707] = {name="Sofá de Coche", category="Casa", price=500},
[941] = {name="Mesa Plegable", category="Casa", price=250},
[2964] = {name="Mesa de Billar", category="Casa", price=2500},
[14651] = {name="Mesa de Billar 2", category="Casa", price=3000},
[1771] = {name="Cama Sucia", category="Casa", price=50},
[14446] = {name="Cama de Cebra", category="Casa", price=1500},
[1416] = {name="Unidad de Madera", category="Casa", price=100},
[1814] = {name="Mesa de Café de Madera", category="Casa", price=150},
[2023] = {name="Lámpara de Pie", category="Casa", price=75},
[2205] = {name="Escritorio de Roble Oscuro", category="Casa", price=700},
[2025] = {name="Armario Marrón", category="Casa", price=500},

-- bathroom
[19874] = {name="Jabón en Barra", category="Baño", price=5, SAMPModel=true},
[19873] = {name="Papel Higiénico", category="Baño", price=2, SAMPModel=true},
[2524] = {name="Lavabo de Baño", category="Baño", price=250},
[2525] = {name="Inodoro Blanco", category="Baño", price=450},
[2528] = {name="Inodoro Blanco 2", category="Baño", price=650},
[2517] = {name="Cabina de Ducha", category="Baño", price=1000},

-- garage
[19627] = {name="Llave Inglesa", category="Garaje", price=10, SAMPModel=true},
[19621] = {name="Aceitera", category="Garaje", price=15, SAMPModel=true},
[18635] = {name="Martillo", category="Garaje", price=25, SAMPModel=true},
[19900] = {name="Gabinete de Herramientas", category="Garaje", price=1650, SAMPModel=true},
[19903] = {name="Computadora de Garaje", category="Garaje", price=3500, SAMPModel=true},
[19921] = {name="Caja de Herramientas de Escena", category="Garaje", price=400, SAMPModel=true},
[19899] = {name="Gabinete de Herramientas Grande", category="Garaje", price=2500, SAMPModel=true},
[19815] = {name="Estante de Herramientas", category="Garaje", price=750, SAMPModel=true},
[2063] = {name="Estantes Metálicos", category="Garaje", price=500},

-- kitchen
[19581] = {name="Sartén", category="Cocina", price=50, SAMPModel=true},
[11719] = {name="Cazo", category="Cocina", price=50, SAMPModel=true},
[19586] = {name="Espátula", category="Cocina", price=25, SAMPModel=true},
[19583] = {name="Cuchillo de Cocina", category="Cocina", price=35, SAMPModel=true},
[11716] = {name="Cuchillo de Cubiertos", category="Cocina", price=10, SAMPModel=true},
[11715] = {name="Tenedor de Cubiertos", category="Cocina", price=10, SAMPModel=true},
[11744] = {name="Plato de Cubiertos", category="Cocina", price=25, SAMPModel=true},
[2849] = {name="Lavado (Platos, etc.)", category="Cocina", price=10},
[2832] = {name="Lavado (Platos, etc.) 2", category="Cocina", price=10},
[2149] = {name="Microondas", category="Cocina", price=100},
[11706] = {name="Cubo de Basura Gris", category="Cocina", price=25, SAMPModel=true},
[2424] = {name="Mostrador de Cocina", category="Cocina", price=250},
[2132] = {name="Fregadero de Cocina", category="Cocina", price=250},
[2341] = {name="Esquina del Mostrador de Cocina", category="Cocina", price=250},
[2133] = {name="Cajones de Cocina", category="Cocina", price=250},
[2134] = {name="Cajón y Armario de Cocina", category="Cocina", price=250},
[2417] = {name="Horno", category="Cocina", price=1000},
[19924] = {name="Campana Extractora", category="Cocina", price=500, SAMPModel=true},

-- Lujo
[1828] = {name="Alfombra de Tigre", category="Lujo", price=4500},
[14705] = {name="Jarrón Elegante", category="Lujo", price=750},
[2118] = {name="Mesa de Comedor de Mármol", category="Lujo", price=3000},
[11717] = {name="Sofá Rojo", category="Lujo", price=2500, SAMPModel=true},

-- Otros
[2114] = {name="Balón de Baloncesto", category="Otros", price=50},
[2711] = {name="Máquina de Tatuajes", category="Otros", price=150},
[2749] = {name="Botella de Spray", category="Otros", price=15},
[1486] = {name="Botella de Cerveza", category="Otros", price=5},
[1670] = {name="Botellas de Utilería", category="Otros", price=15},
[2737] = {name="Pizarra", category="Otros", price=100},
[3533] = {name="Columna de Triada", category="Otros", price=500},
[11725] = {name="Chimenea", category="Otros", price=500, SAMPModel=true},

	
	-- newmodel example
	--[60001] = {name="Engine Hoist", category="Garaje", price=1500, newModel=true},
}

function getFurnitureObjectName(objectID)
	if objectID and tonumber(objectID) and furnitureObjectsTable[tonumber(objectID)] then
		return furnitureObjectsTable[tonumber(objectiD)].name
	end
	
	return "?"
end

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

function ods(message)
	if odsEnabled then
		outputDebugString("[FURN.]"..message.."", 4, 31, 133, 222)
	end
end

function getPlayerFurnitureObjectLimit(thePlayer)
	return defaultFurnitureObjectLimit
end

function convertFurnitureTable(furnitureTable)
	if type(furnitureTable) ~= "table" then 
		if fromJSON(furnitureTable) then
			furnitureTable = fromJSON(furnitureTable)
		else
			return false
		end
	end
	
	local realTable = {}
	
	if furnitureTable then
		for k, v in pairs(furnitureTable) do
			local nextSlot = #realTable+1
			
			realTable[nextSlot] = {
				objectID = v.objectID,
				x = v.x,
				y = v.y,
				z = v.z,
				rotx = v.rotx,
				roty = v.roty,
				rotz = v.rotz,
				slot = nextSlot
			}
		end
	end
	
	return realTable
end