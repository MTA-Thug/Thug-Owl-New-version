foodItems = {

	[1] = {food=10,health=5,water=0,stamina=0},
	[8] = {food=10,health=5,water=0,stamina=0},
	[11] = {food=10,health=5,water=0,stamina=0},
	[12] = {food=10,health=5,water=0,stamina=0},
	[13] = {food=10,health=5,water=0,stamina=0},
	[14] = {food=10,health=5,water=0,stamina=0},
	[92] = {food=10,health=5,water=0,stamina=0},
	[93] = {food=10,health=5,water=0,stamina=0},
	[99] = {food=10,health=5,water=0,stamina=0},
	[102] = {food=10,health=5,water=0,stamina=0},
	[108] = {food=10,health=5,water=0,stamina=0},
	[109] = {food=10,health=5,water=0,stamina=0},
	[110] = {food=10,health=5,water=0,stamina=0},
	[213] = {food=10,health=5,water=0,stamina=0},
}

drinkItems = {
	[9] = {food=0,health=5,water=10,stamina=5},
	[15] = {food=0,health=5,water=10,stamina=5},
	[58] = {food=0,health=5,water=10,stamina=5},
	[62] = {food=0,health=5,water=10,stamina=5},
	[63] = {food=0,health=5,water=10,stamina=5},
	[83] = {food=0,health=5,water=10,stamina=5},
	[91] = {food=0,health=5,water=10,stamina=5},
	[95] = {food=0,health=5,water=10,stamina=5},
	[100] = {food=0,health=5,water=10,stamina=5},
	[101] = {food=0,health=5,water=10,stamina=5},
	[210] = {food=0,health=5,water=10,stamina=5},
}

currencyCharacter = exports["global"]:getCurrencyCharacter()

g_items = {
    [1] = { "Hotdog", "Un hotdog caliente, bien presentado y sabroso.", 1, 2215, 205, 205, 0, 0.01, weight = 0.1 },
    [2] = { "Teléfono móvil", "Un teléfono móvil elegante, parece nuevo también.", 7, 330, 90, 90, 0, 0, weight = 0.3, metadata = { item_name = { type = 'string', rank = 'player' } } },
    [3] = { "Llave de vehículo", "Una llave de vehículo con un pequeño emblema del fabricante.", 2, 1581, 270, 270, 0, 0, weight = 0.1, metadata = { key_name = { type = 'string', rank = 'player' } }, ooc_item_value = true },
    [4] = { "Llave de casa", "Una llave verde de casa.", 2, 1581, 270, 270, 0, 0, weight = 0.1, metadata = { key_name = { type = 'string', rank = 'player' } }, ooc_item_value = true },
    [5] = { "Llave de negocio", "Una llave azul de negocio.", 2, 1581, 270, 270, 0, 0, weight = 0.1, metadata = { key_name = { type = 'string', rank = 'player' } }, ooc_item_value = true },
    [6] = { "Radio", "Una radio negra.", 7, 330, 90, 90, 0, -0.05, weight = 0.2 },
    [7] = { "Guía telefónica", "Una guía telefónica rota.", 5, 2824, 0, 0, 0, -0.01, weight = 2 },
    [8] = { "Sándwich", "Un delicioso sándwich con queso.", 1, 2355, 205, 205, 0, 0.06, weight = 0.3 },
    [9] = { "Refresco", "Una lata de Sprunk.", 1, 2647, 0, 0, 0, 0.12, weight = 0.2 },
    [10] = { "Dados", "Un dado rojo con puntos blancos en #v caras.", 4, 1271, 0, 0, 0, 0.285, weight = 0.1 },
    [11] = { "Taco", "Un taco mexicano grasoso.", 1, 2215, 205, 205, 0, 0.06, weight = 0.1 },
    [12] = { "Hamburguesa", "Una hamburguesa doble con queso y tocino.", 1, 2703, 265, 0, 0, 0.06, weight = 0.3 },
    [13] = { "Donut", "Un donut caliente cubierto de azúcar pegajoso.", 1, 2222, 0, 0, 0, 0.07, weight = 0.2 },
    [14] = { "Galleta", "Una galleta de lujo con trozos de chocolate.", 1, 2222, 0, 0, 0, 0.07, weight = 0.1 },
    [15] = { "Agua", "Una botella de agua mineral.", 1, 1484, -15, 30, 0, 0.2, weight = 1 },
    [16] = { "Ropa", "Un conjunto de ropa limpia. (( ID de piel ##v ))", 6, 2386, 0, 0, 0, 0.1, weight = 1, metadata = { item_name = { type = 'string', rank = 'player', max_length = 50 } } },
    [17] = { "Reloj", "Un reloj para decir la hora.", 6, 1271, 0, 0, 0, 0.285, weight = 0.1, metadata = { item_name = { type = 'string', rank = 'staff' } } },
    [18] = { "Guía de la ciudad", "Un pequeño folleto guía de la ciudad.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [19] = { "Reproductor de MP3", "Un reproductor de MP3 blanco y elegante. La marca dice EyePod.", 7, 1210, 270, 0, 0, 0.1, weight = 0.1 },
    [20] = { "Lucha estándar para tontos", "Un libro sobre cómo pelear estándar.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [21] = { "Boxeo para tontos", "Un libro sobre cómo hacer boxeo.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [22] = { "Kung Fu para tontos", "Un libro sobre cómo hacer kung fu.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [23] = { "Lucha de rodilla para tontos", "Un libro sobre cómo luchar con patadas.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [24] = { "Lucha de empuje para tontos", "Un libro sobre cómo luchar con codos.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [25] = { "Lucha de codo para tontos", "Un libro sobre cómo luchar con codos.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [26] = { "Máscara de gas", "Una máscara de gas negra, bloquea los efectos de gas y flashbangs.", 6, 2386, 0, 0, 0, 0.1, weight = 0.5 },
    [27] = { "Granada aturdidora", "Un pequeño cilindro de granada con FB escrito en el lado.", 4, 343, 0, 0, 0, 0.1, weight = 0.2 },
    [28] = { "Bastón luminoso", "Un bastón luminoso verde.", 4, 343, 0, 0, 0, 0.1, weight = 0.2 },
    [29] = { "Ariete de puerta", "Un ariete rojo de metal para puertas.", 4, 1587, 90, 0, 0, 0.05, weight = 3 },
	--DROGAS
    [30] = { "Cannabis Sativa", "Cannabis Sativa, cuando se mezcla puede crear algunas drogas fuertes.", 3, 1279, 0, 0, 0, 0, weight = 0.1 },
    [31] = { "Alcaloide de cocaina", "Alcaloide de cocaína, cuando se mezcla puede crear algunas drogas fuertes.", 3, 1279, 0, 0, 0, 0, weight = 0.1 },
    [32] = { "Acido lisergico", "Ácido lisérgico, cuando se mezcla puede crear algunas drogas fuertes.", 3, 1279, 0, 0, 0, 0, weight = 0.1 },
    [33] = { "PCP no procesado", "PCP no procesado, cuando se mezcla puede crear algunas drogas fuertes.", 3, 1279, 0, 0, 0, 0, weight = 0.1 },
    [34] = { "Cocaina", "#v gramo(s) de cocaína.", 3, 1575, 0, 0, 0, 0, weight = 0.1 },
    [35] = { "Morfina", "Una píldora o sustancia líquida con efectos fuertes.", 3, 1578, 0, 0, 0, -0.02, weight = 0.1 },
    [36] = { "Extasis", "#v pastillas de éxtasis.", 3, 1576, 0, 0, 0, 0.07, weight = 0.1 },
    [37] = { "Heroina", "#v gramo(s) de heroína.", 3, 1579, 0, 0, 0, 0, weight = 0.1 },
    [38] = { "Marihuana", "#v gramo(s) de marihuana.", 3, 3044, 0, 0, 0, 0.04, weight = 0.1 },
    [39] = { "Metanfetamina", "#v gramo(s) de metanfetamina.", 3, 1580, 0, 0, 0, 0, weight = 0.1 },
    [40] = { "Epinefrina (Adrenalina)", "Epinefrina, una sustancia líquida que aumenta la adrenalina.", 3, 1575, 0, 0, 0, -0.02, weight = 0.1 },
    [41] = { "LSD", "#v gramo(s) de LSD.", 3, 1576, 0, 0, 0, 0, weight = 0.1 },
    [42] = { "Hongos psicodélicos", "#v gramo(s) de hongos.", 3, 1577, 0, 0, 0, 0, weight = 0.1 },
    [43] = { "PCP", "#v gramo(s) de PCP.", 3, 1578, 0, 0, 0, 0, weight = 0.1 },
	--DROGAS
    [44] = { "Juego de quimica", "Un pequeño juego de química.", 4, 1210, 90, 0, 0, 0.1, weight = 3 },
    [45] = { "Esposas", "Un par de esposas metálicas.", 4, 2386, 0, 0, 0, 0.1, weight = 0.4 },
    [46] = { "Cuerda", "Una cuerda larga.", 4, 1271, 0, 0, 0, 0.285, weight = 0.3 },
    [47] = { "Llaves de esposas", "Un par pequeño de llaves de esposas.", 4, 2386, 0, 0, 0, 0.1, weight = 0.05 },
    [48] = { "Mochila", "Una mochila de tamaño razonable.", 4, 3026, 270, 0, 0, 0, weight = 1 },
    [49] = { "Caña de pescar", "Una caña de pescar de acero al carbono de 7 pies.", 4, 338, 80, 0, 0, -0.02, weight = 1.5 },
    [50] = { "Código de carretera de Los Santos", "El Código de carretera de Los Santos.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [51] = { "Química 101",  "Una introducción a la química útil.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [52] = { "Manual del oficial de policía", "El Manual del oficial de policía.", 5, 2824, 0, 0, 0, -0.01, weight = 0.3 },
    [53] = { "Alcoholímetro", "Un pequeño alcoholímetro negro.", 4, 1271, 0, 0, 0, 0.285, weight = 0.2 },
    [54] = { "Ghettoblaster", "Un Ghettoblaster negro.", 7, 2226, 0, 0, 0, 0, weight = 3 },
    --[55] = { "Unused Item", "Unused Item", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
    [56] = { "Pasamontañas", "Un pasamontañas.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 },
    [57] = { "Bidón de combustible", "Un pequeño bidón de combustible metálico.", 4, 1650, 0, 0, 0, 0.30, weight = 1 }, -- probablemente tenga más sentido hacerlo más pesado si está lleno
    [58] = { "Cerveza Ziebrand", "La mejor cerveza, importada de Holanda.", 1, 1520, 0, 0, 0, 0.15, weight = 1 },
	--[59] = { "Mudkip", "So i herd u liek mudkips? mabako's Favorite.", 1, 1579, 0, 0, 0, 0, weight = 0 },
	[60] = { "Caja Fuerte", "Una caja fuerte para guardar tus objetos.", 4, 2332, 0, 0, 0, 0, weight = 5 },
	[61] = { "Luces de Emergencia Estroboscópicas", "Una luz estroboscópica de emergencia que puedes poner en tu coche.", 7, 1210, 270, 0, 0, 0.1, weight = 0.1 },
	[62] = { "Vodka Bastradov", "Para tus mejores amigos - Vodka Bastradov.", 1, 1512, 0, 0, 0, 0.25, weight = 1 },
	[63] = { "Whisky Escocés", "El mejor whisky escocés, ahora exclusivamente hecho con haggis.", 1, 1512, 0, 0, 0, 0.25, weight = 1 },
	[64] = { "Placa LSPD", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[65] = { "Placa LSFD", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[66] = { "Venda", "Una venda negra.", 6, 2386, 0, 0, 0, 0.1, weight = 0.1 },
	--[67] = { "GPS", "(( Este ítem está actualmente deshabilitado. ))", 6, 1210, 270, 0, 0, 0.1, weight = 0.8 },
	[68] = { "Boleto de Lotería", "Un boleto de lotería de Los Santos.", 6, 2894, 0, 0, 0, -0.01, weight = 0.1 },
	[69] = { "Diccionario", "Un diccionario.", 5, 2824, 0, 0, 0, -0.01, weight = 1.5 },
	[70] = { "Kit de Primeros Auxilios", "Salva vidas. Puede usarse #v veces.", 4, 1240, 90, 0, 0, 0.05, weight = function(v) return v/3 end },
	[71] = { "Cuaderno", "Una pequeña colección de papeles en blanco, útil para escribir notas. Quedan #v páginas. ((/writenote))", 4, 2894, 0, 0, 0, -0.01, weight = function(v) return v*0.01 end },
	[72] = { "Nota", "La nota dice: #v", 4, 2894, 0, 0, 0, 0.01, weight = 0.01 },
	[73] = { "Control Remoto de Ascensor", "Un pequeño control remoto para cambiar el modo de un ascensor.", 2, 364, 0, 0, 0, 0.05, weight = 0.3, metadata = { key_name = { type = 'string', rank = 'player' } }, ooc_item_value = true },
	--[74] = { "Bomba", "¿Qué podría pasar cuando uses esto?", 4, 363, 270, 0, 0, 0.05, weight = 2 },
	--[75] = { "Control Remoto de Bomba", "Tiene un botón rojo divertido.", 4, 364, 0, 0, 0, 0.05, weight = 100000 },
	[76] = { "Escudo Antidisturbios", "Un escudo antidisturbios pesado.", 4, 1631, -90, 0, 0, 0.1, weight = 5 },
	[77] = { "Baraja de Cartas", "Una baraja de cartas para jugar algunos juegos.", 4, 2824, 0, 0, 0, -0.01, weight = 0.1 },
	[78] = { "Certificado de Piloto de San Andreas", "Una autorización oficial para volar aviones y helicópteros.", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[79] = { "Cinta Porno", "Una cinta porno, #v", 4, 2824, 0, 0, 0, -0.01, weight = 0.2 },
	[80] = { "Ítem Genérico", "#v", 4, 1271, 0, 0, 0, 0, weight = 1, newPickupMethod = true, metadata = { 
			item_name = { type = 'string', rank = 'staff:once' }, model = { type = 'integer', rank = 'staff:once' }, scale = { type = 'string', rank = 'staff:once' },
			url = { type = 'string', rank = 'staff' }, texture = { type = 'string', rank = 'staff' }, weight = { type = 'string', rank = 'staff:once' },
		}
	}, --itemValue= name:model:scale:texUrl:texName --Do not use http:// in URL (since the : is divider), script will add http:// for this item.
	[81] = { "Nevera", "Una nevera para almacenar comida y bebidas.", 7, 2147, 0, 0, 0, 0, weight = 0.1, storage = true, capacity = 50, acceptItems = {[-1] = true} },
	[82] = { "Identificación de Remolque Metro", "Esta identificación de Remolque Metro ha sido emitida a #v.", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[83] = { "Café", "Una pequeña taza de café.", 1, 2647, 0, 0, 0, 0.12, weight = 0.25 },
	[84] = { "Detector de Radar Escort 9500ci", "Detecta Policía dentro de media milla.", 7, 330, 90, 90, 0, -0.05, weight = 1 },
	[85] = { "Sirena de Emergencia (Policía)", "Una sirena de emergencia para poner en tu coche.", 7, 330, 90, 90, 0, -0.05, weight = 0.2 },
	[86] = { "Identificación de SAN", "#v.", 10, 330, 90, 90, 0, -0.05, weight = 0.3 },
	[87] = { "Placa del Gobierno de LS", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.5 },
	[88] = { "Auricular", "Un pequeño auricular, puede conectarse a una radio.", 7, 1581, 270, 270, 0, 0, weight = 0.15 },
	[89] = { "Comida Genérica", "#v", 1, 2222, 0, 0, 0, 0.07, weight = 0.5, newPickupMethod = true },
	[90] = { "Casco de Motocross", "Ideal para montar en bicicleta.", 6, 2799, 0, 0, 0, 0.2, weight = 1.5, scale = 1, hideItemValue = true, metadata = { url = { type = 'string', rank = 'player', max_length = 50 } } },
	[91] = { "Eggnog", "Yum Yum.", 1, 2647, 0, 0, 0, 0.1, weight = 0.5 }, --91
	[92] = { "Pavo", "Yum Yum.", 1, 2222, 0, 0, 0, 0.1, weight = 3.8 },
	[93] = { "Pudín de Navidad", "Yum Yum.", 1, 2222, 0, 0, 0, 0.1, weight = 0.4 },
	[94] = { "Regalo de Navidad", "Sé que quieres uno.", 4, 1220, 0, 0, 0, 0.1, weight = 1 },
	[95] = { "Bebida Genérica", "#v", 1, 1455, 0, 0, 0, 0, weight = 0.5, newPickupMethod = true }, --[95] = { "Drink", "", 1, 1484, -15, 30, 0, 0.2, weight = 1 },
	[96] = { "Macbook Pro A1286 Core i7", "Un Macbook de última generación para ver correos electrónicos y navegar por Internet.", 6, 2886, 0, 0, 180, 0.1, weight = function(v) return v == 1 and 0.2 or 1.5 end },
	[97] = { "Manual de Procedimientos LSFD", "El manual de procedimientos del Servicio de Emergencias de Los Santos.", 5, 2824, 0, 0, 0, -0.01, weight = 0.5 },
	[98] = { "Control Remoto de Garaje", "Un pequeño control remoto para abrir o cerrar un garaje.", 2, 364, 0, 0, 0, 0.05, weight = 0.3, metadata = { key_name = { type = 'string', rank = 'player' } }, ooc_item_value = true },
	[99] = { "Bandeja de Cena Mixta", "Juguemos al juego de adivinanzas.", 1, 2355, 205, 205, 0, 0.06, weight = 0.4 },
	[100] = { "Cartón de Leche Pequeño", "¡Incluye grumos!", 1, 2856, 0, 0, 0, 0, weight = 0.2 },
	[101] = { "Cartón de Jugo Pequeño", "¿Sed?", 1, 2647, 0, 0, 0, 0.12, weight = 0.2 },
	[102] = { "Repollo", "Para los amantes de las verduras.", 1, 1271, 0, 0, 0, 0.1, weight = 0.4 },
	[103] = { "Estante", "Un estante grande para almacenar cosas.", 4, 3761, -0.15, 0, 85, 1.95, weight = 0.1, storage = true, capacity = 100 },
	[104] = { "TV Portátil", "Un televisor portátil para ver programas de televisión.", 6, 1518, 0, 0, 0, 0.29, weight = 1 },
	[105] = { "Paquete de Cigarrillos", "Paquete con #v cigarrillos dentro.", 6, 3044 , 270, 0, 0, 0.1, weight = function(v) return 0.1 + v*0.03 end }, -- 105
	[106] = { "Cigarrillo", "Algo que puedes fumar.", 6, 3044 , 270, 0, 0, 0.1, weight = 0.03 }, -- 106
	[107] = { "Encendedor", "Hace fuego si se usa correctamente.", 6, 1210, 270, 0, 0, 0.1, weight = 0.05 }, -- 107
	[108] = { "Panqueque", "¡Qué rico, un panqueque!", 1, 2222, 0, 0, 0, 0.07, weight = 0.5 }, -- 108
	[109] = { "Fruta", "¡Delicioso, comida saludable!", 1, 2222, 0, 0, 0, 0.07, weight = 0.35 }, -- 109
	[110] = { "Vegetal", "¡Delicioso, comida saludable!", 1, 2222, 0, 0, 0, 0.07, weight = 0.35  }, -- 110
	[111] = { "GPS Portátil", "Un GPS que también contiene mapas recientes.", 6, 1210, 270, 0, 0, 0.1, weight = 0.3 }, -- 111
	[112] = { "Placa de la Patrulla de Carreteras de San Andreas", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, -- 142
	[113] = { "Paquete de Palos Luminosos", "Paquete con #v palos luminosos, de la marca 'Friday'.", 6, 1210, 270, 0, 0, 0.1, weight = function(v) return v * 0.2 end }, -- 113
	[114] = { "Vehicle Upgrade", "#v", 4, 1271, 0, 0, 0, 0.285, weight = 1.5 }, -- 114
	[115] = { "Weapon", "#v ", 8, 2886, 270, 0, 1, 0.1, 2, weight = function( v )
																		local weaponID = tonumber( explode(":", v)[1] )
																		return weaponID and weaponweights[ weaponID ] or 1
																	end, 
			metadata = { 
				customModel = { type = 'integer', rank = 'never' },
		}
	}, -- 115
	[116] = { "Paquete de munición", "Paquete de munición con #v balas dentro.", 9, 2040, 0, 1, 0, 0.1, 3,
		weight = function( v )
			local packs = explode(":", v)
			local ammo_id = tonumber( packs[1] )
			local bullets = tonumber( packs[2] )
			if ammo_id and bullets then
				local ammunition = exports.weapon:getAmmo(ammo_id)
				return ammunition and exports.global:round(ammunition.bullet_weight*bullets, 3)
			end
			return 0.2
		end
	}, -- 2886 / 116
	[117] = { "Rampa", "Útil para cargar DFT-30s.", 4, 1210, 270, 1, 0, 0.1, 3, weight = 5 }, -- 117
	[118] = { "Pase de Peaje", "Colócalo en tu coche, te cobra cada vez que pasas por una cabina de peaje.", 6, 1210, 270, 0, 0, 0.1, weight = 0.3 }, -- 118
	[119] = { "Identificación de Sanitary Andreas", "Una tarjeta de identificación de Sanitary Andreas.", 10, 1210, 270, 0, 0, 0.1, weight = 0.2 }, -- 119
	[120] = { "Equipo de Buceo", "Permite permanecer bajo el agua durante bastante tiempo.", 6, 1271, 0, 0, 0, 0.285, weight = 4 }, --120
	[121] = { "Caja con Suministros", "Una caja bastante grande llena de suministros.", 4, 1271, 0, 0, 0, 0.285, weight = function(v) return tonumber(v) and tonumber(v) or 50 end }, --121
	[122] = { "Bandana Azul Claro", "Un trapo azul claro.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 122
	[123] = { "Bandana Roja", "Un trapo rojo.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 123
	[124] = { "Bandana Amarilla", "Un trapo amarillo.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 124
	[125] = { "Bandana Morada", "Un trapo morado.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 125
	[126] = { "Cinturón de Servicio", "Un elegante cinturón de servicio de cuero negro, con muchos portaherramientas.", 4, 2386, 270, 0, 0, 0, weight = 1 }, -- 126
	[127] = { "Identificación de LSIA", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --127
	[128] = { "INSIGNIA SIN USAR", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --128 | AGREGAR INSIGNIA DE FACCIÓN TTR | 24.1.14
	[129] = { "Identificación de Importaciones Directas", "Una identificación de Importaciones Directas.", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --129
	[130] = { "Sistema de Alarma para Vehículos", "Un sistema de alarma para vehículos.", 6, 1210, 270, 0, 0, 0.1, weight = 0.3 }, -- 130
	[131] = { "Insignia de LSCSD", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, -- 131
	[132] = { "Botella de Prescripción", "Una botella de prescripción, contiene medicamentos recetados.", 3, 1575, 0, 0, 0, 0.04, weight = 0.1 }, --132
	[133] = { "Licencia de Conducir - Automovilística", "Una licencia de conducir de Los Santos.", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[134] = { "Dinero", "Moneda de los Estados Unidos.", 10, 1212, 0, 0, 0, 0.04, weight = 0.3 }, -- 134
	[135] = { "Bandana Azul", "Un trapo azul.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 135
	[136] = { "Bandana Marrón", "Un trapo marrón.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 136
	[137] = { "Cámara Serpiente", "Una cámara serpiente, usada en operaciones SWAT.", 7, 330, 90, 90, 0, -0.05, weight = 0.3 }, -- 137
	[138] = { "Receptor de Vehículo Cebo", "Un dispositivo usado en operaciones policiales (Vehículo).", 4, 1271, 0, 0, 0, 0.285, weight = 0.5 }, -- 138
	[139] = { "Rastreador de Vehículos", "Un dispositivo usado para rastrear la posición de los vehículos.", 7, 1271, 0, 0, 0, 0.285, weight = 0.2 }, --139
	[140] = { "Luces Estroboscópicas Naranjas", "Un estrobo de luz naranja que puedes poner en tu coche.", 7, 1210, 270, 0, 0, 0.1, weight = 0.1 }, --140
	[141] = { "Megáfono", "Un dispositivo en forma de cono usado para intensificar o dirigir tu voz.", 7, 1210, 270, 0, 0, 0.1, weight = 0.1 }, --141
	[142] = { "Identificación de Los Santos Cab & Bus", "Una tarjeta de identificación de Los Santos Cab & Bus.", 10, 1210, 270, 0, 0, 0.1, weight = 0.3 }, -- 142
	[143] = { "Terminal de Datos Móvil", "Un terminal de datos móvil.", 7, 2886, 0, 0, 180, 0.1, weight = 0.1 }, -- 143
	[144] = { "Estrobo Amarillo", "Un estrobo amarillo para poner en tu coche.", 7, 2886, 270, 0, 0, 0.1, weight = 0.1 }, -- 144
	[145] = { "Linterna", "Batería: #v%", 7, 15060, 0, 90, 0, 0.05, weight = 0.3 },
	[146] = { "Tarjeta de Identificación del Tribunal del Distrito de Los Santos", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[147] = { "Papel Tapiz", "Para retexturar tu interior.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01 }, --147
	[148] = { "Licencia de Arma de Porte Abierto", "Un permiso de armas que permite a una persona llevar abiertamente un arma de fuego.", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[149] = { "Licencia de Arma de Porte Oculto - LSPD", "Un permiso de armas que permite el porte oculto de un arma, emitido por el LSPD.", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
	[150] = { "Tarjeta de débito", "Una tarjeta plástica usada para hacer transacciones con una cantidad muy limitada por día desde un cajero automático (ATM).", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[151] = { "Control Remoto de Elevador", "Un dispositivo remoto para un elevador de vehículos.", 2, 364, 0, 0, 0, 0.05, weight = 0.3 },
	[152] = { "Tarjeta de Identificación de San Andreas", "Una elegante tarjeta de identificación de plástico.", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[153] = { "Licencia de Conducir - Motocicleta", "Una licencia de conducir de Los Santos.", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[154] = { "Permiso de Pesca", "Un permiso de pesca de Los Santos.", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[155] = { "Licencia de Conducir - Barco", "Una licencia de conducir de Los Santos.", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[156] = { "Identificación del Tribunal Superior de San Andreas", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.1 },
	[157] = { "Caja de Herramientas", "Una caja de herramientas metálica roja que contiene varias herramientas.", 4, 1271, 0, 0, 0, 0, weight = 0.5 },
	[158] = { "Bandana Verde", "Un trapo verde.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 }, -- 158
	[159] = { "Identificación de Sparta Inc.", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, -- 159 | Identificación de Sparta Incorporated
	[160] = { "Maletín", "Un maletín.", 6, 1210, 90, 0, 0, 0.1, weight = 0.4}, -- Exciter
	[161] = { "Identificación de Fleming Architecture and Construction", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, -- 161 | Identificación de Fleming Architecture and Construction
	[162] = { "Chaleco Antibalas", "Chaleco antibalas.", 6, 3916, 90, 0, 0, 0.1, weight = 4}, -- Exciter
	[163] = { "Bolsa de Viaje", "Una bolsa de viaje.", 6, 3915, 90, 0, 0, 0.2, weight = 0.4}, -- Exciter
	[164] = { "Bolsa Médica", "Bolsa con equipo médico avanzado.", 6, 3915, 0, 0, 0, 0.2, weight = 1, texture = {{":artifacts/textures/medicbag.png", "hoodyabase5"}} }, -- Exciter
	[165] = { "DVD", "Un disco de video.", 4, 2894, 0, 0, 0, -0.01, weight = 0.1 }, -- Exciter
	[166] = { "Sistema de Video ClubTec VS1000", "Sistema de video.", 4, 3388, 0, 0, 90, -0.01, weight = 5, scale = 0.6, preventSpawn = true, newPickupMethod = true }, -- Exciter
	[167] = { "Cuadro enmarcado (Marco Dorado)", "Coloca tu imagen y cuélgala en tu pared.", 4, 2287, 0, 0, 0, 0, weight = 1, doubleSided = true, newPickupMethod = true }, -- Exciter
	[168] = { "Bandana Naranja", "Un trapo naranja.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2 },
	[169] = { "Cerradura de Puerta Digital Sin Llave", "Este sistema de seguridad de alta gama es mucho más seguro que una cerradura tradicional porque no se puede abrir con ganzúas o golpes.", 6, 2922, 0, 0, 180, 0.2, weight = 0.5 }, --Maxime
	[170] = { "Tarjeta de Acceso", "Una tarjeta de acceso para #v", 2, 1581, 270, 270, 0, 0, weight = 0.1 }, -- Exciter
	[171] = { "Casco de Motociclista", "Ideal para montar en moto.", 6, 3911, 0, 0, 0, 0.2, weight = 1.5, scale = 1, hideItemValue = true, metadata = { url = { type = 'string', rank = 'player', max_length = 50 } } },
	[172] = { "Casco Integral", "Ideal para montar en moto.", 6, 3917, 0, 0, 0, 0.2, weight = 1.5, scale = 1, hideItemValue = true, metadata = { url = { type = 'string', rank = 'player', max_length = 50 } } },
	[173] = { "Transferencia de Propiedad de Vehículo del DMV", "Documento necesario para vender un vehículo a otra persona.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01 }, -- Anumaz
	[174] = { "Libro Electrónico de Mapas de la FAA", "Dispositivo electrónico que muestra información y mapas de todo San Andreas.", 4, 1271, 0, 0, 0, -0.01, weight = 0.01 }, -- Anumaz
	[175] = { "Póster", "Un póster publicitario.", 4, 2717, 0, 0, 0, 0.7, weight = 0.01, hideItemValue = true }, -- Exciter
	[176] = { "Altavoz", "Altavoz negro grande que produce un sonido potente, ofrece un sonido claro a cualquier volumen.", 7, 2232, 0, 0, 0, 0.6, weight = 3 }, -- anumaz
	[177] = { "Dispositivo de Despacho Remoto", "Un dispositivo de despacho remoto conectado al Centro de Despacho.", 7, 1581, 0, 0, 0, 0.6, weight = 0.01 }, -- anumaz
    [178] = { "Libro", "#v", 5, 2824, 0, 0, 0, -0.1, weight = 0.1}, -- Chaos
    [179] = { "Motivo para Auto", "Un motivo para decorar tu coche.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01 }, -- Exciter
[180] = { "ID SAPT", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, -- Exciter
[181] = { "Paquete de Papeles para Fumar", "Papeles de enrollar transparentes. El paquete contiene #v papeles.", 4, 3044 , 270, 0, 0, 0.1, weight = function(v) return 0.1 + v*0.03 end },
[182] = { "Cigarro Enrollado", "Un cigarro enrollado de marihuana pura.", 4, 1485, 270, 0, 0, 0.1, weight = 0.03 },
[183] = { "Tarjeta de Membresía Viozy", "Membresía exclusiva para negocios Viozy", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, -- Chase
[184] = { "Película para Ventanas HP Charcoal", "Película para ventanas HP Charcoal ((50 /probabilidad))", 4, 1271, 0, 0, 0, 0, weight = 0.6 }, -- Chase
[185] = { "Película para Ventanas CXP70", "Película para ventanas CXP70 ((95 /probabilidad))", 4, 1271, 0, 0, 0, 0, weight = 0.3 }, -- Chase
[186] = { "Cortador de Borde Viozy (Anodizado Rojo)", "Cortador de borde para aplicar película", 4, 1271, 0, 0, 0, 0, weight = 0.05 }, -- Chase
[187] = { "Medidor de Espectro Viozy", "Medidor de espectro para probar la película antes de usarla", 7, 1271, 0, 0, 0, 0, weight = 2 }, -- Chase
[188] = { "Viozy Tint Chek 2800", "Mide la Transmisión de Luz Visible en cualquier película/vidrio", 7, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase
[189] = { "Viozy Equalizer Heatwave Pistola de Calor", "Pistola de calor fácil de usar, perfecta para encoger las ventanas traseras", 7, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase
[190] = { "Cubo Multiusos Viozy 36", "Ideal para trabajos de corte ligeros mientras se aplica la película", 4, 1271, 0, 0, 0, 0, weight = 0.5 }, -- Chase
[191] = { "Lámpara de Demostración Viozy Tint", "Presentación efectiva de la aplicación de la película", 7, 1271, 0, 0, 0, 0, weight = 0.5 }, -- Chase
[192] = { "Raspador Angulado Viozy Triumph", "Raspador angulado de 6 pulgadas para aplicar la película", 4, 1271, 0, 0, 0, 0, weight = 0.3 }, -- Chase
[193] = { "Pulverizador Manual Viozy Performax 48oz", "Pulverizador manual Performax para la aplicación de la película", 4, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase
[194] = { "Encendido de Vehículo Viozy - 2010 ((20 /probabilidad))", "Encendido de vehículo fabricado por Viozy para 2010", 4, 1271, 0, 0, 0, 0, weight = 1.5 }, -- Chase
[195] = { "Encendido de Vehículo Viozy - 2011 ((30 /probabilidad))", "Encendido de vehículo fabricado por Viozy para 2011", 4, 1271, 0, 0, 0, 0, weight = 1.3 }, -- Chase
[196] = { "Encendido de Vehículo Viozy - 2012 ((40 /probabilidad))", "Encendido de vehículo fabricado por Viozy para 2012", 4, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase
[197] = { "Encendido de Vehículo Viozy - 2013 ((50 /probabilidad))", "Encendido de vehículo fabricado por Viozy para 2013", 4, 1271, 0, 0, 0, 0, weight = 0.8 }, -- Chase
[198] = { "Encendido de Vehículo Viozy - 2014 ((70 /probabilidad))", "Encendido de vehículo fabricado por Viozy para 2014", 4, 1271, 0, 0, 0, 0, weight = 0.6 }, -- Chase
[199] = { "Encendido de Vehículo Viozy - 2015 ((90 /probabilidad))", "Encendido de vehículo fabricado por Viozy para 2015", 4, 1271, 0, 0, 0, 0, weight = 0.4 }, -- Chase

    --[200] = { "Viozy Vehicle Ignition - 2016", "Vehicle Ignition not yet in production", 4, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase (not to be used)
    --[201] = { "Viozy Vehicle Ignition - 2017", "Vehicle Ignition not yet in production", 4, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase (not to be used)
    --[202] = { "Viozy Vehicle Ignition - 2018", "Vehicle Ignition not yet in production", 4, 1271, 0, 0, 0, 0, weight = 1 }, -- Chase (not to be used)
[203] = { "Rastreador Oculto de Vehículos Viozy 315 Pro ((Indetectable))", "GPS HVT 315 Pro, instalación fácil ((e indetectable)), por Viozy", 7, 1271, 0, 0, 0, 0, weight = 3 }, -- Chase
[204] = { "Rastreador Oculto de Vehículos Viozy 272 Micro ((30 /probabilidad))", "GPS HVT 272 Micro, instalación fácil ((30 /probabilidad de ser encontrado)), por Viozy", 7, 1271, 0, 0, 0, 0, weight = 0.5 }, -- Chase
[205] = { "Viozy HVT 358 Spark Nano 4.0 Portátil ((50 /probabilidad))", "GPS HVT 358 Spark Nano 4.0 Portátil ((50 /probabilidad de ser encontrado)), por Viozy", 7, 1271, 0, 0, 0, 0, weight = 0.2 }, -- Chase

	--[206] = { "Wheat Seed", "A nice seed with potential", 7, 1271, 0, 0, 0, 0, weight = 0.1 }, -- Chaos
	--[207] = { "Barley Seed", "A nice seed with potential", 7, 1271, 0, 0, 0, 0, weight = 0.1 }, -- Chaos
	--[208] = { "Oat Seed", "A nice seed with potential", 7, 1271, 0, 0, 0, 0, weight = 0.1 }, -- Chaos
[209] = { "Dispositivo FLU", "Un dispositivo electrónico de la Unidad de Licencias de Armas", 7, 1271, 0, 0, 0, 0, weight = 0.1}, -- anumaz
[210] = { "Coca-Cola Navidad", "Una botella de coca cola, edición navideña.", 1, 2880, 180, 0, 0, 0, weight = 0.2}, -- Exciter
[211] = { "Un Ticket de Lotería Navideña", "Del Santa de Coca-Cola.", 10, 1581, 270, 270, 0, 0, weight = 0.1, preventSpawn = true}, -- Exciter
[212] = { "Neumáticos para Nieve", "¡Se adhieren al suelo como velcro!", 4, 1098, 0, 0, 0, 0, weight = 1}, -- Exciter
[213] = { "Pinnekjøtt", "El favorito navideño de Exciter.", 1, 2215, 205, 205, 0, 0.06, weight = 0.1, preventSpawn = true}, -- Exciter
[214] = { "Droga Genérica", "#v", 3, 1576, 0, 0, 0, 0.07, weight = 0.1}, -- Chaos
[215] = { "Licencia de Armas Ocultas - SAHP", "Un permiso de armas que permite la ocultación de un arma, emitido por SAHP.", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
[216] = { "Licencia de Armas de Nivel 3 - SAN ANDREAS", "Un permiso de armas que permite el manejo de armamento de Nivel 3, emitido por la oficina de ATF.", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
[217] = { "Beeper", "Un beeper electrónico utilizado en frecuencias específicas.", 7, 1271, 0, 0, 0, 0, weight = 0.1}, -- anumaz, actualmente usado para lsfd /alarm
[219] = { "Armadura Corporal Delgada (TIPO 2)", "Oculta y protectora.", 6, 1581, 270, 270, 0, 0, weight = 2 },

[220] = { "Armadura de Kevlar (TIPO 3)", "Visible y de buena calidad.", 6, 1581, 270, 270, 0, 0, weight = 2 },
[221] = { "Armadura de Kevlar de Alta Gama (TIPO 4)", "Armadura de grado militar.", 6, 1581, 270, 270, 0, 0, weight = 2 },
[222] = { "ID de SACMA", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, -- Chaos
[223] = { "Almacenamiento Genérico", "#v", 4, 3761, -0.15, 0, 85, 0.2, weight = 2, storage = true, capacity = 10 }, -- Chaos --value= Name:ModelID:Capacity
[224] = { "Crack", "#v gramo(s) de Crack Cocaína.", 3, 1575, 0, 0, 0, 0, weight = 0.1 },
[225] = { "Ketamina", "Una sustancia en polvo que produce una experiencia fuera del cuerpo cuando se inyecta, y un breve impulso de energía y euforia cuando se inhala.", 3, 1576, 0, 0, 0, 0, weight = 0.1 },
[226] = { "Oxycodona", "Un analgésico de prescripción que se utiliza a menudo para el dolor moderado a severo.", 3, 1576, 0, 0, 0, 0, weight = 0.1 },
[227] = { "Rohypnol", "Una sustancia en forma de pastilla, a menudo triturada en polvo; también conocida como la droga 'Date-rape'. Los usuarios suelen experimentar pérdida de control muscular, confusión, somnolencia y amnesia.", 3, 1576, 0, 0, 0, 0, weight = 0.1 },
[228] = { "Xanax", "Una sustancia en forma de pastilla comúnmente prescrita para aliviar los síntomas de ansiedad y pánico.", 3, 1576, 0, 0, 0, 0, weight = 0.1 },
[229] = { "ID de JGC", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, --Exciter
[230] = { "ID de RPMF Incorporated", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, --Exciter
[231] = { "Contenedor de Envío", "Un gran contenedor de carga.", 4, 2934, 0, 0, 0, 1.44, weight = 0.1, hideItemValue = true, storage = true, capacity = 200 }, --Exciter --preventSpawn = true --value= registration;textureSides;textureDoors
[232] = { "Cargador de Batería de Coche", "Puede cargar rápidamente casi cualquier tipo de batería, y es una excelente opción para mecánicos caseros y pequeños talleres.", 7, 2040, 0, 1, 0, 0.1, 3, weight = 4.3 },
[233] = { "Insignia de DOC", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
[234] = { "ID de USMCR", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
[235] = { "ID de Dinoco", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
[236] = { "ID del Servicio de Parques Nacionales", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 },
[237] = { "Bandana Negra", "Un trapo negro.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2}, -- George
[238] = { "Bandana Gris", "Un trapo gris.", 6, 2386, 0, 0, 0, 0.1, weight = 0.2}, -- George
[239] = { "Bandana Blanca", "Un trapo blanco.", 6, 2386, 0, 0, 0, 0.1, weight = 0.1}, -- George
[240] = { "Sombrero de Navidad", "Un sombrero festivo.", 6, 954, 0, 0, 0, 0.1, weight = 0.1, preventSpawn = true}, -- Chaos

	--{ "Armor", "Kevlar-made armor.", 6, 373, 90, 90, 0, -0.05, weight = 1 }, -- 138
	--{ "Dufflebag", "LOL", 10, 2462, 0, 0, 0, 0.04, weight = 0.1 }, -- 135
[241] = { "ID de Red Rose Funeral Home", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[242] = { "Banco de Trabajo", "Un banco para construir cosas.", 4, 936, 0, 0, 0, 0, weight = 4, storage = true, capacity = 20 }, --Exciter, factory system --preventSpawn = true
[243] = { "Máquina de Fábrica", "Una máquina para producir cosas.", 4, 14584, 0, 0, 0, 0, weight = 5, storage = true, capacity = 50 }, --Exciter, factory system --preventSpawn = true
[244] = { "Horno", "Un horno para cocinar y hornear.", 4, 2417, 0, 0, 0, 0, weight = 4, storage = true, capacity = 10 }, --Exciter, factory system --preventSpawn = true
[245] = { "ID de Corporación Legal", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[246] = { "ID del Banco de Los Santos", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[247] = { "ID de Astro Corporation", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[248] = { "Control Remoto del Proyector", "Un pequeño control remoto para controlar el proyector ##v.", 2, 364, 0, 0, 0, 0.05, weight = 0.3, ooc_item_value = true },
[249] = { "ID de Western Solutions", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Unitts
[250] = { "ID de St John Ambulance", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[251] = { "ID de Pizza Stack", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[252] = { "Contenedor de Basura", "Un contenedor de basura.", 4, 1344, 0, 0, 0, 0, weight = 4, hideItemValue = true, storage = true, capacity = 200 }, --Exciter
[253] = { "Cubo de Basura", "Un cubo de basura.", 4, 1344, 270, 270, 0, 0, weight = 3, hideItemValue = true, storage = true, capacity = 50 }, --Exciter
[254] = { "Desecho", "#vkg de desecho.", 4, 1344, 270, 270, 0, 0, weight = function(v) return v end }, --Exciter --math.floor((v/50)*(10^2)+0.5)/(10^2)
[255] = { "Residuos", "#vkg de residuos.", 4, 1344, 270, 270, 0, 0, weight = function(v) return v end }, --Exciter
[256] = { "Blu-Ray", "Un disco de video.", 4, 2894, 0, 0, 0, -0.01, weight = 0.1 }, --Exciter
[257] = { "ClubTec VS2000", "Sistema de Video.", 4, 3388, 0, 0, 90, -0.01, weight = 6, preventSpawn = true, newPickupMethod = true, image = 166 }, --Exciter

[258] = { "ID de Lamborghini Automotive", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3, image = 129 }, --Exciter
[259] = { "ID de SL Incorporated", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3, image = 129 }, --Exciter
[260] = { "Botella de Amoníaco", "Una botella de amoníaco.", 1, 1484, -15, 30, 0, 0.2, weight = 1 }, --Chaos
[261] = { "Sirena de Emergencia (Camión de Bomberos)", "Una sirena de emergencia para poner en tu coche.", 7, 330, 90, 90, 0, -0.05, weight = 0.2, image = 85 }, -- Chaos
[262] = { "Token (( Token de Casa ))", "Un pequeño token de plástico. (( Utilizado para comprar una nueva casa de < "..currencyCharacter.."40,000 valor ))", 4, 2894, 0, 0, 0, -0.01, weight = 0.1 }, --Chaos
[263] = { "Token (( Token de Vehículo ))", "Un pequeño token de plástico. (( Utilizado para comprar un nuevo vehículo de < "..currencyCharacter.."40,000 valor ))", 4, 2894, 0, 0, 0, -0.01, weight = 0.1 }, --Chaos
[264] = { "VMAT ADS-B", "Unidad de seguimiento de vehículos terrestres en el aeropuerto.", 6, 2886, 0, 0, 180, 0.1, weight = 0.9, preventSpawn = true }, --Exciter
[265] = { "ID del Personal del Centro Médico Saint Ernest", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3 }, --Exciter
[266] = { "ID del Personal de SAAN", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3, image = 129 },
[267] = { "Multa", "Un ticket emitido por las autoridades.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01 },
[268] = { "Tabla de Surf", "Una tabla de surf.", 4, 2406, 0, 0, 0, 1.2, weight = 2 }, --Exciter
[269] = { "Sirena de Emergencia (Ambulancia)", "Una sirena de emergencia para poner en tu coche.", 7, 330, 90, 90, 0, -0.05, weight = 0.2, image = 85 }, -- Hurley
[270] = { "Guantes", "Un par de guantes que puedes usar.", 6, 2386, 0, 0, 0, 0.1, weight = 0.1, hideItemValue = true, metadata = { item_name = { type = 'string', rank = 'player', max_length = 50 } } }, -- Hurley
[271] = { "Cáscara de Bala", "#v", 4, 2061, 90, 0, 0, 0, weight = 0.1, scale = 0.2 }, 
[272] = { "Labrador", "#v", 4, 2351, 0, 0, 0, 0.9, weight = 5 }, -- (Perro) Yannick

	--[273] = { "Unused Item", "Unused Item", 4, 1604, 0, 90, 0, 0.07, weight = 0.1, preventSpawn = true}, -- was generic fish
[274] = { "Patines de Hielo", "¡Perfectos para patinar sobre hielo!", 6, 1852, 0, 0, 0, 1, weight = 0.1},
[275] = { "Candado para Bicicleta", "Candado para bicicleta.", 4, 1271, 0, 0, 0, 0, weight = 0.1}, -- SjoerdPSV 
[284] = { "Sistema ANPR", "Reconocimiento Automático de Matrículas.", 4, 367, 270, 270, 0, 0, weight = 0.1},
	
[285] = { "Maceta", "Una maceta vacía.", 4, 50011, 270, 270, 0, 0, weight = 0.1}, -- cambia esto por el valor de potModelID en el sistema de marihuana
[286] = { "Semilla de Marihuana", "Una sola semilla de marihuana.", 4, 1271, 270, 270, 0, 0, weight = 0.1},
[287] = { "Fertilizante para Plantas", "Una botella de alimento para plantas con #v usos.", 4, 1271, 270, 270, 0, 0, weight = 0.1},
[288] = { "Lámpara de Cultivo", "Una lámpara de cultivo para plantas.", 4, 50014, 0, 0, 0, 0, weight = 0.1}, -- cambia esto por el valor de growLightModelID en el sistema de marihuana
[289] = { "Tijeras", "Un par de tijeras.", 4, 1271, 0, 0, 0, 0, weight = 0.1}, -- cambia esto por el valor de growLightModelID en el sistema de marihuana
	
[290] = { "Control Remoto Hidráulico", "Un control remoto para hidráulicos.", 4, 50018, 0, 0, 0, 0, weight = 0.1},
[291] = { "Drone R/C", "Un drone controlado a distancia.", 4, 50007, 0, 0, 0, 0, weight = 0.1},

	
[292] = { "Resultados de Carreras de Arrastre", "Un ticket de resultados de carreras de arrastre. Haz clic para leer más...", 10, 2894, 0, 0, 0, 0, weight = 0, hideItemValue=true},
[293] = { "Ticket de Hill Top Raceway", "Un ticket para entrar en HSRW el #v", 10, 2894, 0, 0, 0, 0, weight = 0, hideItemValue=true},
[294] = { "Ticket de Drift", "Un ticket para conducir en la pista de drift en HSRW el #v", 10, 2894, 0, 0, 0, 0, weight = 0, hideItemValue=true},
[295] = { "Ticket de Arrastre", "Un ticket para conducir en la pista de arrastre en HSRW el #v", 10, 2894, 0, 0, 0, 0, weight = 0, hideItemValue=true},
[296] = { "ID de Hill Top Raceway", "#v", 10, 1581, 270, 270, 0, 0, weight = 0.3}, -- Exciter
[297] = { "Traba de Rueda", "Una traba de rueda para un vehículo.", 4, 50021, 270, 0, 1, 0.1, 2, weight = 1,},
	
[298] = { "Rope Rápido", "Un kit de cuerda rápida, cuerda, anclaje, etc.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01, hideItemValue = true },
[299] = { "Grappling Hook", "Un kit de gancho de agarre, cuerda, anclaje, etc.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01, hideItemValue = true },
[300] = { "Escáner de Huellas Dactilares", "Un escáner de huellas dactilares, utilizado para verificar las huellas de alguien.", 4, 2894, 0, 0, 0, -0.01, weight = 0.01, hideItemValue = true },
[301] = { "Transmisor de Cebo para Vehículos", "Un dispositivo utilizado en operaciones policiales (Persona) - ID #v.", 4, 1271, 0, 0, 0, 0.285, weight = 0.5 },
[302] = { "Mejora de Inyector de Diesel", "Una mejora para inyectores de diesel para motores diesel.", 4, 1271, 0, 0, 0, 0.285, weight = 0.5 },

	
[303] = { "Paquete de Cebos para Pesca", "Un paquete de #v cebos para pesca.", 4, 1271, 0, 0, 0, 0.285, weight = 1 },
[304] = { "Cebo para Pesca", "Un cebo para pesca.", 4, 1271, 0, 0, 0, 0.285, weight = 0.05 },
[305] = { "Carpa Común", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[306] = { "Carpa de Hierba", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[307] = { "Perche Amarillo", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[308] = { "Bluegill", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[309] = { "Pez Gato Canal", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[310] = { "Pez Blanco", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[311] = { "Barracuda", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[312] = { "Pez Croaker Spotfin", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true}, 
[313] = { "Rockfish del Pacífico", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[314] = { "Halibut de San Andreas", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[315] = { "Amberjack de Cola Amarilla", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[316] = { "Croaker de Cola Amarilla", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[317] = { "Surfperch Walleye", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[318] = { "Surfperch Barrado", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[319] = { "Corbina de San Andreas", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[320] = { "Tiburón Leopardo", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[321] = { "Raya", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true}, 
[322] = { "Pez Vela", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[323] = { "Esturión Blanco", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},
[324] = { "Atún", "(Descripción real mostrada en el juego)", 6, 19630, 270, 0, 0, 0.1, weight = function(v) return tonumber(v) and tonumber(v)/2.2 or 1 end, hideItemValue = true, preventSpawn = true},

[325] = { "Palanca", "Una palanca, usada para abrir cosas...", 6, 1271, 270, 0, 0, 0.1, weight = 2, hideItemValue = true, preventSpawn = true},
[326] = { "Dinero Sucio", ""..currencyCharacter.."#v de Dinero Sucio", 10, 1212, 270, 0, 0, 0.1, weight = 2, hideItemValue = true, preventSpawn = true},

[327] = { "Paquete de Tarjetas de Visita", "Un paquete de tarjetas de visita.", 10, 2894, 270, 0, 0, 0.1, weight = 0.5, hideItemValue = true, preventSpawn = true},
[328] = { "Tarjeta de Visita", "Una tarjeta de visita.", 10, 2894, 270, 0, 0, 0.1, weight = 0.1, hideItemValue = true, preventSpawn = true},

[329] = { "Kit de Barricadas", "Un kit para barricadas.", 4, 1271, 270, 0, 0, 0.1, weight = 2, hideItemValue = true, preventSpawn = true},

[330] = { "Lingote de Oro Sellado", "Un lingote de oro sólido de 24K, pesando #v gramos. Sellado en la bolsa.", 5, 19941, 0, 0, 0, -0.01, weight = function(v) return v * 0.001 end, hideItemValue = true },
[331] = { "Recibo de Lingote de Oro", "Un recibo de compra no identificable para un lingote de oro de 24K.", 10, 2894, 0, 0, 0, 0.04, weight = 0, hideItemValue=true}, 
[332] = { "Lingote de Oro", "Un lingote de oro sólido de 24K, pesando #v gramos.", 5, 19941, 0, 0, 0, -0.01, weight = function(v) return v * 0.001 end, hideItemValue = true },

[333] = { "Pieza de Vehículo", "Una pieza personalizada para un vehículo.", 4, 1271, 0, 0, 0, -0.01, weight=2, hideItemValue = true },
[334] = { "Etiqueta VIN", "Una etiqueta VIN con la lectura: #v", 4, 1271, 0, 0, 0, -0.01, weight=0, hideItemValue = true },
[335] = { "Placa de Matrícula", "Una placa de matrícula con la lectura: #v", 4, 1271, 0, 0, 0, -0.01, weight=0, hideItemValue = true },

[337] = { "Pico", "Un pico para minar rocas.", 6, 1271, 270, 0, 0, 0.1, weight = 2, hideItemValue = true  },


[58001] = { "Pulimento para Vehículos", "Un tarro de pulimento para hacer brillar un coche limpio.", 4, 1484, -15, 30, 0, 0.2, weight = 0.1},
[58002] = { "Herramienta Personalizada", "Una herramienta personalizada para el mantenimiento de vehículos de TM (Descripción real mostrada en el juego).", 4, 1271, 0, 0, 0, 0, weight = 0.5, hideItemValue=true},
[58003] = { "Piezas de Reparación de Mantenimiento", "Una caja de piezas de reparación de mantenimiento para TM (Descripción real mostrada en el juego).", 4, 1271, 0, 0, 0, 0, weight = 1, hideItemValue=true},
[58004] = { "Piezas de Repuesto de Mantenimiento", "Una caja de piezas de repuesto de mantenimiento para TM (Descripción real mostrada en el juego).", 4, 1271, 0, 0, 0, 0, weight = 1, hideItemValue=true},

[59001] = { "Llave de Impacto", "Una llave de impacto operada con batería.", 4, 1271, 270, 270, 0, 0, weight = 0.1},

[78001] = { "Ruedas Personalizadas", "Un juego de ruedas personalizadas.", 4, 1271, 0, 0, 0, 0.285, weight = 1.5, hideItemValue=true},
[78002] = { "Kit de Alineación de Ruedas", "Un kit de herramientas para configurar el seguimiento de vehículos.", 4, 1271, 0, 0, 0, 0.285, weight = 1.5},

}

	-- name, description, category, model, rx, ry, rz, zoffset, weight

	-- categories:
	-- 1 = Food & Drink
	-- 2 = Keys
	-- 3 = Drugs
	-- 4 = Other
	-- 5 = Books
	-- 6 = Clothing & Accessories
	-- 7 = Electronics
	-- 8 = guns
	-- 9 = bullets
	-- 10 = wallet

weaponmodels = {
	[1]=331, [2]=333, [3]=326, [4]=335, [5]=336, [6]=337, [7]=338, [8]=339, [9]=341,
	[15]=326, [22]=346, [23]=347, [24]=348, [25]=349, [26]=350, [27]=351, [28]=352,
	[29]=353, [32]=372, [30]=355, [31]=356, [33]=357, [34]=358, [35]=359, [36]=360,
	[37]=361, [38]=362, [16]=342, [17]=343, [18]=344, [39]=363, [41]=365, [42]=366,
	[43]=367, [10]=321, [11]=322, [12]=323, [14]=325, [44]=368, [45]=369, [46]=371,
	[40]=364, [100]=373
}

-- other melee weapons?
weaponweights = {
	[22] = 1.14, [23] = 1.24, [24] = 2, [25] = 3.1, [26] = 2.1, [27] = 4.2, [28] = 3.6, [29] = 2.640, [30] = 4.3, [31] = 2.68, [32] = 3.6, [33] = 4.0, [34] = 4.3
}

--
-- Vehicle upgrades as names
--
vehicleupgrades = {
	"Pro Spoiler", "Win Spoiler", "Drag Spoiler", "Alpha Spoiler", "Champ Scoop Hood",
	"Fury Scoop Hood", "Roof Scoop", "Right Sideskirt", "5x Nitro", "2x Nitro",
	"10x Nitro", "Race Scoop Hood", "Worx Scoop Hood", "Round Fog Lights", "Champ Spoiler",
	"Race Spoiler", "Worx Spoiler", "Left Sideskirt", "Upswept Exhaust", "Twin Exhaust",
	"Large Exhaust", "Medium Exhaust", "Small Exhaust", "Fury Spoiler", "Square Fog Lights",
	"Offroad Wheels", "Right Alien Sideskirt (Sultan)", "Left Alien Sideskirt (Sultan)",
	"Alien Exhaust (Sultan)", "X-Flow Exhaust (Sultan)", "Left X-Flow Sideskirt (Sultan)",
	"Right X-Flow Sideskirt (Sultan)", "Alien Roof Vent (Sultan)", "X-Flow Roof Vent (Sultan)",
	"Alien Exhaust (Elegy)", "X-Flow Roof Vent (Elegy)", "Right Alien Sideskirt (Elegy)",
	"X-Flow Exhaust (Elegy)", "Alien Roof Vent (Elegy)", "Left X-Flow Sideskirt (Elegy)",
	"Left Alien Sideskirt (Elegy)", "Right X-Flow Sideskirt (Elegy)", "Right Chrome Sideskirt (Broadway)",
	"Slamin Exhaust (Chrome)", "Chrome Exhaust (Broadway)", "X-Flow Exhaust (Flash)", "Alien Exhaust (Flash)",
	"Right Alien Sideskirt (Flash)", "Right X-Flow Sideskirt (Flash)", "Alien Spoiler (Flash)",
	"X-Flow Spoiler (Flash)", "Left Alien Sideskirt (Flash)", "Left X-Flow Sideskirt (Flash)",
	"X-Flow Roof (Flash)", "Alien Roof (Flash)", "Alien Roof (Stratum)", "Right Alien Sideskirt (Stratum)",
	"Right X-Flow Sideskirt (Stratum)", "Alien Spoiler (Stratum)", "X-Flow Exhaust (Stratum)",
	"X-Flow Spoiler (Stratum)", "X-Flow Roof (Stratum)", "Left Alien Sideskirt (Stratum)",
	"Left X-Flow Sideskirt (Stratum)", "Alien Exhaust (Stratum)", "Alien Exhaust (Jester)",
	"X-FLow Exhaust (Jester)", "Alien Roof (Jester)", "X-Flow Roof (Jester)", "Right Alien Sideskirt (Jester)",
	"Right X-Flow Sideskirt (Jester)", "Left Alien Sideskirt (Jester)", "Left X-Flow Sideskirt (Jester)",
	"Shadow Wheels", "Mega Wheels", "Rimshine Wheels", "Wires Wheels", "Classic Wheels", "Twist Wheels",
	"Cutter Wheels", "Switch Wheels", "Grove Wheels", "Import Wheels", "Dollar Wheels", "Trance Wheels",
	"Atomic Wheels", "Stereo System", "Hydraulics", "Alien Roof (Uranus)", "X-Flow Exhaust (Uranus)",
	"Right Alien Sideskirt (Uranus)", "X-Flow Roof (Uranus)", "Alien Exhaust (Uranus)",
	"Right X-Flow Sideskirt (Uranus)", "Left Alien Sideskirt (Uranus)", "Left X-Flow Sideskirt (Uranus)",
	"Ahab Wheels", "Virtual Wheels", "Access Wheels", "Left Chrome Sideskirt (Broadway)",
	"Chrome Grill (Remington)", "Left 'Chrome Flames' Sideskirt (Remington)",
	"Left 'Chrome Strip' Sideskirt (Savanna)", "Covertible (Blade)", "Chrome Exhaust (Blade)",
	"Slamin Exhaust (Blade)", "Right 'Chrome Arches' Sideskirt (Remington)",
	"Left 'Chrome Strip' Sideskirt (Blade)", "Right 'Chrome Strip' Sideskirt (Blade)",
	"Chrome Rear Bullbars (Slamvan)", "Slamin Rear Bullbars (Slamvan)", false, false, "Chrome Exhaust (Slamvan)",
	"Slamin Exhaust (Slamvan)", "Chrome Front Bullbars (Slamvan)", "Slamin Front Bullbars (Slamvan)",
	"Chrome Front Bumper (Slamvan)", "Right 'Chrome Trim' Sideskirt (Slamvan)",
	"Right 'Wheelcovers' Sideskirt (Slamvan)", "Left 'Chrome Trim' Sideskirt (Slamvan)",
	"Left 'Wheelcovers' Sideskirt (Slamvan)", "Right 'Chrome Flames' Sideskirt (Remington)",
	"Bullbar Chrome Bars (Remington)", "Left 'Chrome Arches' Sideskirt (Remington)", "Bullbar Chrome Lights (Remington)",
	"Chrome Exhaust (Remington)", "Slamin Exhaust (Remington)", "Vinyl Hardtop (Blade)", "Chrome Exhaust (Savanna)",
	"Hardtop (Savanna)", "Softtop (Savanna)", "Slamin Exhaust (Savanna)", "Right 'Chrome Strip' Sideskirt (Savanna)",
	"Right 'Chrome Strip' Sideskirt (Tornado)", "Slamin Exhaust (Tornado)", "Chrome Exhaust (Tornado)",
	"Left 'Chrome Strip' Sideskirt (Tornado)", "Alien Spoiler (Sultan)", "X-Flow Spoiler (Sultan)",
	"X-Flow Rear Bumper (Sultan)", "Alien Rear Bumper (Sultan)", "Left Oval Vents", "Right Oval Vents",
	"Left Square Vents", "Right Square Vents", "X-Flow Spoiler (Elegy)", "Alien Spoiler (Elegy)",
	"X-Flow Rear Bumper (Elegy)", "Alien Rear Bumper (Elegy)", "Alien Rear Bumper (Flash)",
	"X-Flow Rear Bumper (Flash)", "X-Flow Front Bumper (Flash)", "Alien Front Bumper (Flash)",
	"Alien Rear Bumper (Stratum)", "Alien Front Bumper (Stratum)", "X-Flow Rear Bumper (Stratum)",
	"X-Flow Front Bumper (Stratum)", "X-Flow Spoiler (Jester)", "Alien Rear Bumper (Jester)",
	"Alien Front Bumper (Jester)", "X-Flow Rear Bumper (Jester)", "Alien Spoiler (Jester)",
	"X-Flow Spoiler (Uranus)", "Alien Spoiler (Uranus)", "X-Flow Front Bumper (Uranus)",
	"Alien Front Bumper (Uranus)", "X-Flow Rear Bumper (Uranus)", "Alien Rear Bumper (Uranus)",
	"Alien Front Bumper (Sultan)", "X-Flow Front Bumper (Sultan)", "Alien Front Bumper (Elegy)",
	"X-Flow Front Bumper (Elegy)", "X-Flow Front Bumper (Jester)", "Chrome Front Bumper (Broadway)",
	"Slamin Front Bumper (Broadway)", "Chrome Rear Bumper (Broadway)", "Slamin Rear Bumper (Broadway)",
	"Slamin Rear Bumper (Remington)", "Chrome Front Bumper (Remington)", "Chrome Rear Bumper (Remington)",
	"Slamin Front Bumper (Blade)", "Chrome Front Bumper (Blade)", "Slamin Rear Bumper (Blade)",
	"Chrome Rear Bumper (Blade)", "Slamin Front Bumper (Remington)", "Slamin Rear Bumper (Savanna)",
	"Chrome Rear Bumper (Savanna)", "Slamin Front Bumper (Savanna)", "Chrome Front Bumper (Savanna)",
	"Slamin Front Bumper (Tornado)", "Chrome Front Bumper (Tornado)", "Chrome Rear Bumper (Tornado)",
	"Slamin Rear Bumper (Tornado)"
}

--
-- Badges
--

function getBadges( )
	return {
		-- [itemID] = {elementData, name, factionIDs, color, iconID} iconID 1 = ID, 2 = badge
		-- Antiguas insignias de facciones que existen desde que fueron inscritas en tablillas de piedra hace miles de años
		[156]  = { "Identificación del Tribunal Superior de San Andreas", 		"una identificación del Tribunal Superior de San Andreas",			{[50] = true},				 	 {0, 102, 255}, 2},
		[64]  = { "Placa del LSPD", 		"una placa del LSPD",			{[1] = true},				 	{0,100,255, true},	2},
		--[112]  = { "Placa del SAHP", 		"una placa del SAHP",			{[59] = true},				 	{222, 184, 135, true},	2}, -- Departamento del Sheriff
		[65]  = { "Placa del LSFD", 		"una placa del LSFD", {[2] = true},	    {175, 50, 50},	1},
		[86]  = { "Identificación del SAN",		"una identificación del SAN",				{[20] = true},					{150,150,255},	1},
		[87]  = { "Placa del Gobierno",		"una placa del Gobierno",		{[3] = true},					{0, 80, 0},	1},

		-- Bandanas
		[122] = { "Bandana azul claro", "una bandana azul claro",				{[-1] = true},					{0,185,200},	122, bandana = true},
		[123] = { "Bandana roja", "una bandana roja",				{[-1] = true},					{190,0,0},	123, bandana = true},
		[124] = { "Bandana amarilla", "una bandana amarilla",				{[-1] = true},					{255,250,0},	124, bandana = true},
		[125] = { "Bandana morada", "una bandana morada",				{[-1] = true},					{220,0,255},	125, bandana = true},
		[135] = { "Bandana azul", "una bandana azul",				{[-1] = true},					{0,100,255},	135, bandana = true},
		[136] = { "Bandana marrón", "una bandana marrón",				{[-1] = true},					{125,63,50},	136, bandana = true},
		[158] = { "Bandana verde", "una bandana verde",				{[-1] = true},					{50,150,50},	158, bandana = true},
		[168] = { "Bandana naranja", "una bandana naranja",				{[-1] = true},					{210,105,30},	168, bandana = true},
		[237] = { "Bandana negra", "una bandana negra", {[-1] = true}, {0,0,0}, 215, bandana = true},
		[238] = { "Bandana gris", "una bandana gris", {[-1] = true}, {255,255,255}, 216, bandana = true},
		[239] = { "Bandana blanca", "una bandana blanca", {[-1] = true}, {100,100,100}, 217, bandana = true},
		-- newer faction badges
		[127] = { "Identificación del LSIA",		"una tarjeta de identificación del LSIA",	{[47] = true},	{255,140,0},	1},
		[82] = { "Identificación de Metro Towing", "una identificación de Metro Towing",	{[4] = true},	{255,136,0},	1}, --MAXIME | AGREGAR INSIGNIA DE FACCIÓN TTR | 24.1.14
		[159] = { "Identificación de Sparta Inc.", "una identificación de Sparta Inc.", {[212] = true},  {52, 152, 219}, 1}, -- anumaz, Identificación del grupo de carga
		[180] = { "Identificación de SAPT", "una identificación de San Andreas Public Transport", {[64] = true},  {73, 136, 245}, 1}, -- Exciter
		[296] = { "Identificación de Hill Top Raceway", "una identificación para el equipo de Hill Top Raceway", {[64] = true},  {88, 160, 222}, 1},
		[222] = { "Identificación de LSMA", "una identificación de LSMA", {[130] = true}, {143, 52, 173}, 1},
		[229] = { "Identificación de JGC", "una identificación de JGC", {[74] = true}, {178, 0, 0}, 1},
		[230] = { "Identificación de RPMF Incorporated", "una identificación de RPMF Incorporated", {[78] = true}, {0, 69, 156}, 1},
		[233] = { "Tarjeta de identificación del Departamento de Correcciones", "Insignia del DOC", {[84] = true}, {11, 97, 11}, 2},
		[234] = { "Tarjeta de identificación del Cuerpo de Marines de los Estados Unidos", "Identificación del USMCR", {[81] = true}, {41, 57, 8}, 2},
		[235] = { "Tarjeta de identificación de Dinoco", "una identificación de Dinoco", {[147] = true}, {0, 240, 255}, 1},
		[236] = { "Tarjeta de identificación del Servicio de Parques Nacionales", "Identificación del National Park Serv.", {[86] = true}, {45, 74, 31}, 1},
		[241] = { "Identificación de Sharp Towing", "una identificación de Sharp Towing", {[101] = true}, {189, 189, 189}, 1},
		[245] = { "Identificación de Legal Corporation", "una identificación de Legal Corporation", {[99] = true}, {255, 127, 0}, 1},
		[246] = { "Identificación del Banco de Los Santos", "una identificación del Banco de Los Santos", {[17] = true}, {144, 195, 212}, 1},
		[247] = { "Identificación de Astro Corporation", "una identificación de Astro Corporation", {[91] = true}, {173, 151, 64}, 1},

		--[131] = { "LSCSD Badge", "a Los Santos County Sheriff's Deparment badge", {[1] = true, [142] = true}, {222, 184, 135, true},	2},
		[249] = { "Identificación de Western Solutions", "una tarjeta de identificación de Western Solutions", {[159] = true}, {255,215,0}, 1},
		[250] = { "Identificación de St John Ambulance", "una tarjeta de identificación de St John Ambulance", {[134] = true}, {0, 171, 23}, 1},
		[251] = { "Identificación de Pizza Stack", "una tarjeta de identificación de Pizza Stack", {[172] = true}, {255, 173, 51}, 1},
		[258] = { "Identificación de Lamborghini Automotive", "una tarjeta de identificación de Lamborghini Automotive", {[93] = true}, {10, 10, 10}, 1},
		[259] = { "Identificación de SL Incorporated", "una tarjeta de identificación de SL Incorporated", {[104] = true}, {66, 66, 66}, 1},
		[265] = { "Identificación del personal del Saint Ernest Medical Center", "una tarjeta de identificación del personal del Saint Ernest Medical Center", {[164] = true}, {255, 112, 229}, 1},
		[266] = { "Identificación del personal de San Andreas Action News", "una tarjeta de identificación de San Andreas Action News", {[145] = true}, {255, 156, 51}, 1},
		[241] = { "Identificación de Red Rose Funeral Home", "una tarjeta de identificación de Red Rose Funeral Home", {[210] = true}, {255, 153, 153}, 1}

	}
end

-- badges/IDs should generally be in the wallet.
for k, v in pairs(getBadges()) do
	if not v[3][-1] and g_items[k][3] ~= 10 then
		outputDebugString('Placa/ID' .. k .. ' no está en tu billetera.')
	end
end

--
-- Mask Data
--
function getMasks( )
	return {
		-- [itemID] = { elementData, textWhenPuttingOn, textWhentakingOff, hideIdentity }
		[26]  = {"gasmask",			"se coloca una máscara antigás negra en su rostro",	"se quita una máscara antigás negra de su rostro",	true},
		[56]  = {"mask",			"se coloca una máscara en su rostro",				"se quita una máscara de su rostro",				true},
		[90]  = {"helmet",			"pone un #name en su cabeza",				"quita un #name de su cabeza",				false},
		[120] = {"scuba",			"pone equipo de buceo",						"quita equipo de buceo",						true},
		[171] = {"bikerhelmet",		"pone un #name en su cabeza",				"quita un #name de su cabeza",				false},
		[172] = {"fullfacehelmet",	"pone un #name en su cabeza",				"quita un #name de su cabeza",				true},
		[240] = {"christmashat",	"pone un #name en su cabeza",				"quita un #name de su cabeza",				false},
	}
end

replacedModelsWithWrongCollisionCheck = { [3915] = true }
