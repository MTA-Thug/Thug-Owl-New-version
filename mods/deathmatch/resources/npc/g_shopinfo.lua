--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * ***********************************************************************************************************************
 ]]

--- clothe shop skins
asianMales = {1,2,5,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,39,30,33,34,35,36,37,38,39,40,41,42,43,44,45,47,48,49,50,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,115,117,118,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,170,171,173,174,175,292,293,294,295,296,297,298,300,301,302,303,304,305}

blackMales = {1,2,5,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,39,30,33,34,35,36,37,38,39,40,41,42,43,44,45,47,48,49,50,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,115,117,118,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,170,171,173,174,175,292,293,294,295,296,297,298,300,301,302,303,304,305}
whiteMales = {1,2,5,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,39,30,33,34,35,36,37,38,39,40,41,42,43,44,45,47,48,49,50,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,115,117,118,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,170,171,173,174,175,292,293,294,295,296,297,298,300,301,302,303,304,305}
blackFemales = {6,7,8,9,10,11,23,24,31,32,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,72,116,151,152,169,172,306}
whiteFemales = {6,7,8,9,10,11,23,24,31,32,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,72,116,151,152,169,172.306}
asianFemales = {6,7,8,9,10,11,23,24,31,32,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,72,116,151,152,169,172,306}
local fittingskins = {[0] = {[0] = blackMales, [1] = whiteMales, [2] = asianMales}, [1] = {[0] = blackFemales, [1] = whiteFemales, [2] = asianFemales}}
-- Removed 9 as a black female
-- these are all the skins
disabledUpgrades = {
	[1142] = true,
	[1109] = true,
	[1008] = true,
	[1009] = true,
	[1010] = true,
	[1158] = true,
}

local restricted_skins = {
	[0] = true,
 }
 
bandanas = { [122] = true, [123] = true, [124] = true, [136] = true, [168] = true, [125] = true, [158] = true, [135] = true, [237] = true, [238] = true, [239] = true }

function getRestrictedSkins()
	return restricted_skins
end

function getDisabledUpgrades()
	return disabledUpgrades
end
skins = { 1, 2, 268, 269, 270, 271, 272, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 301, 302, 303, 304, 305, 306, 307, 308, 309, 310, 311, 312, 7, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 66, 67, 68, 69, 72, 73, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 178, 179, 180, 181, 182, 183, 184, 185, 186, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 262, 263, 263, 264 }
local wheelPrice = 2500
local priceReduce = 1

-- g_shops[1][1][1]['name'] == "Flowers"

g_shops = {
	{ -- 1
		name = "Tienda General",
		description = "Esta tienda vende todo tipo de artículos de uso general.",
		image = "general.png",

		{
			name = "Artículos Generales",
			--{ name = "Ticket de Lotería", description = "Un ticket que puede hacerte o romperte.", price = 75, itemID = 68, itemValue = nil, minimum_age = 18 },
			{ name = "Flores", description = "Un ramo de flores encantadoras.", price = 150, itemID = 115, itemValue = 14 },
			{ name = "Agenda Telefónica", description = "Una agenda grande con los números de teléfono de todos.", price = 50, itemID = 7 },
			{ name = "Dado", description = "Un dado blanco de seis caras con puntos negros, perfecto para el juego.", price = 25, itemID = 10, itemValue = 1 },
			{ name = "Dado de 20 Caras", description = "Un dado blanco de veinte caras con puntos negros, para ese toque de Dungeons & Dragons.", price = 30, itemID = 10, itemValue = 20 },
			{ name = "Paleta de Golf", description = "Una paleta de golf perfecta para ese hoyo en uno.", price = 60, itemID = 115, itemValue = 2 },
			{ name = "Bate de Béisbol", description = "Dale un jonrón con este.", price = 200, itemID = 115, itemValue = 5 },
			{ name = "Pala", description = "Herramienta perfecta para cavar un agujero.", price = 100, itemID = 115, itemValue = 6 },
			{ name = "Queue de Billar", description = "Para una partida de billar en el pub.", price = 35, itemID = 115, itemValue = 7 },
			{ name = "Bastón", description = "Un bastón nunca ha sido tan elegante.", price = 65, itemID = 115, itemValue = 15 },
			{ name = "Extintor", description = "Nunca hay uno de estos alrededor cuando hay un incendio", price = 900, itemID = 115, itemValue = 42 },
			{ name = "Spray", description = "¡Oye, no taggees con esto, chico!", price = 200, itemID = 115, itemValue = 41 },
			{ name = "Paracaídas", description = "Si no quieres estrellarte contra el suelo, mejor compra uno", price = 1000, itemID = 115, itemValue = 46 },
		--	{ name = "Guía de la Ciudad", description = "Un pequeño folleto de la ciudad.", price = 15, itemID = 18 },
			{ name = "Mochila", description = "Una mochila de tamaño razonable.", price = 90, itemID = 48 },
			{ name = "Caña de Pescar", description = "Una caña de pescar de acero de carbono de 7 pies.", price = 300, itemID = 49 },
			{ name = "Máscara", description = "Una máscara de esquí.", price = 100, itemID = 56 },
			{ name = "Bidón de Combustible", description = "Un pequeño bidón de metal para combustible.", price = 35, itemID = 57, itemValue = 1 },
			{ name = "Maceta", description = "Una maceta pequeña.", price = 100, itemID = 285, itemValue = 0 },
			{ name = "Fertilizante para plantas", description = "Un fertilizante para plantas.", price = 35, itemID = 287, itemValue = 5 },

			{ name = "Lampara de cultivo", description = "Una grande lampara de cultivo.", price = 750, itemID = 288, itemValue = 0 },
			{ name = "Tijeras", description = "Unas tijeras.", price = 25, itemID = 289, itemValue = 0 },

			
			{ name = "Kit de Primeros Auxilios", description = "Un pequeño kit de primeros auxilios", price = 35, itemID = 70, itemValue = 3 },
			{ name = "Papel para Enrollar", description = "Papeles para enrollar tus cigarrillos.", price = 10, itemID = 181, itemValue = 20 },
			--[[
			{ name = "Mini Cuaderno", description = "Un cuaderno vacío, suficiente para escribir 5 notas.", price = 10, itemID = 71, itemValue = 5 },
			{ name = "Cuaderno", description = "Un cuaderno vacío, suficiente para escribir 50 notas.", price = 15, itemID = 71, itemValue = 50 },
			{ name = "Cuaderno XXL", description = "Un cuaderno vacío, suficiente para escribir 125 notas.", price = 20, itemID = 71, itemValue = 125 },
			]]
			{ name = "Juego de química", description = "Un juego de química bastante escaso.", price = 2500, itemID = 44 },
			{ name = "Casco", description = "Un casco comúnmente usado por personas que montan bicicletas.", price = 100, itemID = 90 },
			{ name = "Casco de Motociclista", description = "Un casco comúnmente usado por personas que montan bicicletas.", price = 100, itemID = 171},
			{ name = "Casco Integral", description = "Un casco comúnmente usado por personas que montan bicicletas.", price = 100, itemID = 172},
			{ name = "Paquete de Cigarrillos", description = "Cosas que puedes fumar...", price = 10, itemID = 105, itemValue = 20, minimum_age = 18 },
			{ name = "Mecheros", description = "Para encender tu adicción, ¡un auténtico Zippo!", price = 45, itemID = 107 },
			{ name = "Cuchillo", description = "Para ayudarte en la cocina.", price = 15, itemID = 115, itemValue = 4 },
			{ name = "Baraja de Cartas", description = "¿Quieres jugar una partida?", price = 10, itemID = 77 },
			{ name = "Marco de Foto", description = "¡Puedes usar estos para decorar tu interior!", price = 350, itemID = 147, itemValue = 1 },
			{ name = "Maletín", description = "Un maletín de cuero marrón.", price = 75, itemID = 160},
			{ name = "Bolsa de Deporte", description = "Una gran bolsa cilíndrica hecha de tela con un cierre de cordón en la parte superior.", price = 60, itemID = 163},
			{ name = "Libro en Blanco", description = "Un libro de tapa dura con nada escrito en él.", price = 40, itemID = 178, itemValue = "Nuevo Libro"},
			{ name = "Candado para Bicicleta", description = "Un candado de metal que te permite asegurar tu bicicleta", price = 250, itemID = 275, itemValue = 1},
		},
		{
			name = "Consumibles",
			{ name = "Sándwich", description = "Un delicioso sándwich con queso.", price = 6, itemID = 8 },
			{ name = "Refresco", description = "Una lata de Sprunk.", price = 3, itemID = 9 },
		},
	},
	{ -- 2
		name = "Tienda de Armas y Municiones",
		description = "Todo lo que necesitas en armas desde 1914.",
		image = "gun.png",

		{
			name = "Armas y Municiones",
			{ name = "Pistola Colt-45", description = "Una Colt-45 plateada.", price = 850, itemID = 115, itemValue = 22, license = true },
			{ name = "Pistola Desert Eagle", description = "Una brillante Desert Eagle.", price = 1200, itemID = 115, itemValue = 24, license = true },
			{ name = "Escopeta", description = "Una escopeta plateada.", price = 1049, itemID = 115, itemValue = 25, license = true },
			{ name = "Rifle de Campo", description = "Un rifle de campo.", price = 1599, itemID = 115, itemValue = 33, license = true },
			{ name = "SKS", description = "Un SKS, calibrado en 7.62mm.", price = 2500, itemID = 115, itemValue = 33, license = true, metadata = {["customModel"] = 690016}},
			
			{ name = "Paquete de Munición 9mm", description = "Cartucho: 9mm, Compatible con Colt 45, Silenciado, Uzi, MP5, Tec-9. Estilo de Bala: Expansiva de Punta Flex (FTX), Peso de la Bala: 7.45 gramos, Aplicación: Autodefensa.", price = 100, itemID = 116, itemValue = 1, ammo = 25, license = true },
			{ name = "Paquete de Munición .45 ACP", description = "Cartucho: .45 ACP, Compatible con Deagle. Estilo de Bala: Chaleco Metálico (FMJ), Caja Metálica (MC), Peso de la Bala: 11.99 gramos, Aplicación: Objetivo, Competencia, Entrenamiento.", price = 110, itemID = 116, itemValue = 4, ammo = 20, license = true },
			{ name = "Paquete de Munición de 12 Gauge", description = "Cartucho: 12 Gauge, Compatible con Escopeta, Escopeta Recortada, Escopeta de Combate. Estilo de Bala: Estilo Fábrica, Peso de la Bala: 31.89 gramos, Aplicación: Objetivo, Caza.", price = 90, itemID = 116, itemValue = 5, ammo = 20, license = true },
			{ name = "Paquete de Munición de 7.62mm", description = "Cartucho: 7.62mm, Compatible con AK-47, Rifle, Francotirador, Minigun. Estilo de Bala: Chaleco Metálico (FMJ), Peso de la Bala: 9.66 gramos, Aplicación: Práctica, Objetivo, Entrenamiento.", price = 150, itemID = 116, itemValue = 2, ammo = 30, license = true },
			{ name = "Paquete de Munición de 5.56mm", description = "Cartucho: 5.56mm, Compatible con M4. Estilo de Bala: Chaleco Metálico (FMJ), Peso de la Bala: 4.02 gramos, Aplicación: Cumplimiento de la Ley, Tiro al Blanco.", price = 150, itemID = 116, itemValue = 3, ammo = 30, license = true },
		}
	},
	{ -- 3
		name = "Tienda de Comida",
		description = "La comida y bebidas menos contaminadas del planeta.",
		image = "food.png",

		{
			name = "Comida",
			{ name = "Sándwich", description = "Un delicioso sándwich con queso", price = 5, itemID = 8 },
			{ name = "Taco", description = "Un taco mexicano grasiento", price = 7, itemID = 11 },
			{ name = "Hamburguesa", description = "Una hamburguesa doble con queso y bacon", price = 6, itemID = 12 },
			{ name = "Donut", description = "Donut caliente cubierto de azúcar", price = 3, itemID = 13 },
			{ name = "Galleta", description = "Una lujosa galleta de chispas de chocolate", price = 3, itemID = 14 },
			{ name = "Hotdog", description = "¡Un sabroso hotdog!", price = 5, itemID = 1 },
			{ name = "Panqueque", description = "¡Delicioso, un panqueque!!", price = 2, itemID = 108 },
		},
		{
			name = "Bebida",
			{ name = "Refresco", description = "Una lata fría de Sprunk.", price = 5, itemID = 9 },
			{ name = "Agua", description = "Una botella de agua mineral.", price = 3, itemID = 15 },
		}
	},
	{ -- 4
		name = "Tienda de Sex Shop",
		description = "Todos los artículos que necesitarás para la noche perfecta.",
		image = "sex.png",

		{
			name = "Sexy",
			{ name = "Dildo Largo Morado", description = "Un dildo morado muy grande", price = 20, itemID = 115, itemValue = 10 },
			{ name = "Dildo Corto Beige", description = "Un pequeño dildo beige.", price = 15, itemID = 115, itemValue = 11 },
			{ name = "Vibrador", description = "Un vibrador, ¿qué más se puede decir?", price = 25, itemID = 115, itemValue = 12 },
			{ name = "Flores", description = "Un ramo de flores encantadoras.", price = 5, itemID = 115, itemValue = 14 },
			{ name = "Esposas", description = "Un par de esposas de metal.", price = 90, itemID = 45 },
			{ name = "Cuerda", description = "Una cuerda larga.", price = 15, itemID = 46 },
			{ name = "Antifaz", description = "Un antifaz negro.", price = 15, itemID = 66 },
		},
		{
			name = "Ropa",
			{ name = "Ropa 87", description = "Ropa sexy para personas sexys.", price = 55, itemID = 16, itemValue = 87 },
			{ name = "Ropa 178", description = "Ropa sexy para personas sexys.", price = 55, itemID = 16, itemValue = 178 },
			{ name = "Ropa 244", description = "Ropa sexy para personas sexys.", price = 55, itemID = 16, itemValue = 244 },
			{ name = "Ropa 246", description = "Ropa sexy para personas sexys.", price = 55, itemID = 16, itemValue = 246 },
			{ name = "Ropa 257", description = "Ropa sexy para personas sexys.", price = 55, itemID = 16, itemValue = 257 },
		}
	},
	{ -- 5
		name = "Tienda de Ropa",
		description = "¡No te ves gordo con eso!",
		image = "clothes.png",
		-- Artículos a generar en otro lugar.
		{
			name = "Ropa que te queda bien"
		},
		{
			name = "Otros"
		},
	},
	{ -- 6
		name = "Gimnasio",
		description = "El mejor lugar para aprender sobre combate cuerpo a cuerpo.",
		image = "general.png",

		{
			name = "Estilos de Combate",
			{ name = "Combate Estándar para Novatos", description = "Combate cotidiano estándar.", price = 10, itemID = 20 },
			{ name = "Boxeo para Novatos", description = "Mike Tyson, bajo efectos de drogas.", price = 50, itemID = 21 },
			{ name = "Kung Fu para Novatos", description = "Sé kung-fu, tú también puedes.", price = 50, itemID = 22 },
			-- item ID 23 es solo un libro griego, de todos modos :o
			{ name = "Agarrar y Patear para Novatos", description = "¡Dale una patada en la cabeza!", price = 50, itemID = 24 },
			{ name = "Codos para Novatos", description = "Puedes parecer raro, ¡pero les darás una paliza!", price = 50, itemID = 25 },
		}
	},
	{ -- 7
		name = "Rapid Auto Parts - Viozy",
		description = "Si no es de Viozy, es fraude. Todas las ventas publicadas con un 50% de descuento para miembros exclusivos.",
		image = "viozy-auto.png",
		{
			name = "Aplicación de Tintado",
			{ name = "Película para Ventanas HP Charcoal", description = "Películas para ventanas Viozy ((50 /chance))", price = 305 / priceReduce, itemID = 184, itemValue = "Viozy HP Charcoal Window Tint Film ((50 /chance))" },
			{ name = "Película para Ventanas CXP70", description = "Película para ventanas Viozy CXP70 ((95 /chance))", price = 490 / priceReduce, itemID = 185, itemValue = "Viozy CXP70 Window Film ((95 /chance))" },
			{ name = "Cortador de Bordes (Anodizado Rojo)", description = "Cortador de Bordes para Tintado", price = 180 / priceReduce, itemID = 186, itemValue = "Viozy Border Edge Cutter (Red Anodized)" },
			{ name = "Medidor de Espectro Solar", description = "Medidor de Espectro para probar la película antes de usarla", price = 1000 / priceReduce, itemID = 187, itemValue = "Viozy Solar Spectrum Tranmission Meter" },
			{ name = "Tint Chek 2800", description = "Mide la Transmisión de Luz Visible en cualquier película/vidrio", price = 280 / priceReduce, itemID = 188, itemValue = "Viozy Tint Chek 2800" },
			{ name = "Pistola de Calor Equalizer Heatwave", description = "Fácil de usar, ideal para encoger ventanas traseras", price = 530 / priceReduce, itemID = 189, itemValue = "Viozy Equalizer Heatwave Heat Gun" },
			{ name = "Cubo Cortador Multiusos 36", description = "Ideal para trabajos ligeros de corte mientras aplicas el tintado", price = 120 / priceReduce, itemID = 190, itemValue = "Viozy 36 Multi-Purpose Cutter Bucket" },
			{ name = "Lámpara de Demostración de Tintado", description = "Presentación efectiva de la aplicación de tintado", price = 150 / priceReduce, itemID = 191, itemValue = "Viozy Tint Demonstration Lamp" },
			{ name = "Raspador Angulado Triumph", description = "Raspador angulado de 6 pulgadas para aplicar tintado", price = 100 / priceReduce, itemID = 192, itemValue = "Viozy Triumph Angled Scraper" },
			{ name = "Pulverizador Manual Performax 48oz", description = "Pulverizador manual Performax para la aplicación de tintado", price = 200 / priceReduce, itemID = 193, itemValue = "Viozy Performax 48oz Hand Sprayer" },
			{ name = "Botella de Ammoníaco", description = "Una botella de solución de amoníaco", price = 50 / priceReduce, itemID = 260, itemValue = "Ammonia Bottle" },
		},

		{
			name = "Mecánica",
			{ name = "Encendido de Vehículo - 2010 ((20 /chance))", description = "Encendido de vehículo hecho por Viozy para 2010", price = 196 / priceReduce, itemID = 194, itemValue = "Viozy Vehicle Ignition - 2010 ((20 /chance))" },
			{ name = "Encendido de Vehículo - 2011 ((30 /chance))", description = "Encendido de vehículo hecho por Viozy para 2011", price = 254 / priceReduce, itemID = 195, itemValue = "Viozy Vehicle Ignition - 2011 ((30 /chance))" },
			{ name = "Encendido de Vehículo - 2012 ((40 /chance))", description = "Encendido de vehículo hecho por Viozy para 2012", price = 364 / priceReduce, itemID = 196, itemValue = "Viozy Vehicle Ignition - 2012 ((40 /chance))" },
			{ name = "Encendido de Vehículo - 2013 ((50 /chance))", description = "Encendido de vehículo hecho por Viozy para 2013", price = 546 / priceReduce, itemID = 197, itemValue = "Viozy Vehicle Ignition - 2013 ((50 /chance))" },
			{ name = "Encendido de Vehículo - 2014 ((70 /chance))", description = "Encendido de vehículo hecho por Viozy para 2014", price = 929 / priceReduce, itemID = 198, itemValue = "Viozy Vehicle Ignition - 2014 ((70 /chance))" },
			{ name = "Encendido de Vehículo - 2015 ((90 /chance))", description = "Encendido de vehículo hecho por Viozy para 2015", price = 1765 / priceReduce, itemID = 199, itemValue = "Viozy Vehicle Ignition - 2015 ((90 /chance))" },
			{ name = "HVT 358 Spark Nano 4.0 Portátil ((50 /chance))", description = "GPS HVT 358 Spark Nano 4.0 Portátil ((50 /chance de ser encontrado)), por Viozy", price = 345 / priceReduce, itemID = 205, itemValue = "Viozy HVT 358 Portable Spark Nano 4.0 ((50 /chance))" },
			{ name = "Rastreador de Vehículo Oculto 272 Micro ((30 /chance))", description = "GPS HVT 272 Micro, fácil instalación ((30 /chance de ser encontrado)), por Viozy", price = 840 / priceReduce, itemID = 204, itemValue = "Viozy Hidden Vehicle Tracker 272 Micro ((30 /chance))" },
			{ name = "Rastreador de Vehículo Oculto 315 Pro ((Indetectable))", description = "GPS HVT 315 Pro, fácil instalación ((e indetectable)), por Viozy", price = 2229 / priceReduce, itemID = 203, itemValue = "Viozy Hidden Vehicle Tracker 315 Pro ((Undetectable))" },
		},
	},
	{ -- 8
		name = "Tienda de Electrónica",
		description = "La última tecnología, extremadamente sobrevalorada solo para ti.",
		image = "general.png",

		{
			name = "Electrónica",
			{ name = "Teléfono Móvil", description = "Un teléfono móvil estilizado y delgado.", price = 1200, itemID = 2 },
			{ name = "Linterna", description = "Ilumina el entorno.", price = 25, itemID = 145, itemValue = 300 },
			{ name = "Ghettoblaster", description = "Un ghettoblaster negro.", price = 450, itemID = 54 },
			{ name = "Cámara", description = "Una pequeña cámara analógica negra.", price = 150, itemID = 115, itemValue = 43 },
			{ name = "Radio", description = "Una radio negra.", price = 150, itemID = 6 },
			{ name = "Auricular", description = "Un auricular que se puede usar con una radio.", price = 50, itemID = 88 },
			{ name = "Reloj", description = "¡Decir la hora nunca fue tan sexy!", price = 100, itemID = 17 },
			{ name = "MP3 Player", description = "Un MP3 Player blanco y elegante. La marca es EyePod.", price = 120, itemID = 19 },
			{ name = "Set de Química", description = "Un pequeño set de química.", price = 2000, itemID = 44 },
			{ name = "Caja Fuerte", description = "Una caja fuerte para guardar tus artículos.", price = 5000, itemID = 223, itemValue = "Safe:2332:50" }, -- ID del modelo es la caja fuerte antigua y capacidad es 50kg
			--{ name = "GPS", description = "Un GPS Satnav para un coche.", price = 300, itemID = 67 },
			{ name = "GPS Portátil", description = "Dispositivo de posicionamiento global personal, con mapas recientes.", price = 200, itemID = 111 },
			{ name = "Macbook pro A1286 Core i7", description = "Un Macbook de gama alta para ver correos y navegar por internet.", price = 4500, itemID = 96 },
			{ name = "TV Portátil", description = "Una TV portátil para ver televisión.", price = 850, itemID = 104 },
			{ name = "Pase de Peaje", description = "Para tu coche: te cobra automáticamente al pasar por una barrera de peaje.", price = 400, itemID = 118 },
			{ name = "Sistema de Alarma para Vehículo", description = "Protege tu vehículo con una alarma.", price = 1000, itemID = 130 },
			{ name = "Cargador de Baterías para Coche", description = "Puede cargar rápidamente casi todos los tipos de batería, y es una gran opción para mecánicos caseros y pequeños talleres.", price = 150, itemID = 232, itemValue = 1 },
			{ name = "Gafas de Visión Nocturna", description = "Un sistema de visión nocturna robusto, confiable y de alto rendimiento.", price = 4499, itemID = 115, itemValue = 44 },
			{ name = "Gafas de Infrarrojos", description = "Ligera, robusta y de alto rendimiento, una opción excepcional para el uso manos libres.", price = 7499, itemID = 115, itemValue = 45 },
		}
	},
	{ -- 9
		name = "Tienda de Bebidas Alcohólicas",
		description = "Todo, desde vodka hasta cerveza y viceversa.",
		image = "general.png",

		{
			name = "Bebidas",
			{ name = "Cerveza Ziebrand", description = "La mejor cerveza, importada de Holanda.", price = 25, itemID = 58, minimum_age = 21 },
			{ name = "Vodka Bastradov", description = "Para tus mejores amigos - Vodka Bastradov.", price = 25, itemID = 62, minimum_age = 21 },
			{ name = "Whiskey Escocés", description = "El mejor whiskey escocés, ahora exclusivamente hecho con Haggis.", price = 15, itemID = 63, minimum_age = 21 },
			{ name = "Bebida Refrescante", description = "Una fría lata de Sprunk.", price = 8, itemID = 9 },
		}
	},
	{ -- 10
		name = "Librería",
		description = "¿Nuevas cosas que aprender? ¡Suena... divertido?!",
		image = "general.png",

		{
			name = "Libros",
			{ name = "Guía de la Ciudad", description = "Un pequeño folleto de la ciudad.", price = 15, itemID = 18 },
			{ name = "Código de Carreteras de Los Santos", description = "Un libro en tapa blanda.", price = 10, itemID = 50 },
			{ name = "Química 101", description = "Un libro académico en tapa dura.", price = 20, itemID = 51 },
			{ name = "Libro en Blanco", description = "Un libro en tapa dura sin nada escrito.", price = 40, itemID = 178, itemValue = "New Book" },
		}
	},
	{ -- 11
		name = "Cafetería",
		description = "¿Quieres algo de chocolate en tu borde?",
		image = "food.png",

		{
			name = "Comida",
			{ name = "Donut", description = "Donut caliente cubierto de azúcar pegajosa", price = 9, itemID = 13 },
			{ name = "Galleta", description = "Una lujosa galleta de chispas de chocolate", price = 7, itemID = 14 },
		},
		{
			name = "Bebidas",
			{ name = "Café", description = "Una pequeña taza de café.", price = 10, itemID = 83, itemValue = 2 },
			{ name = "Bebida Refrescante", description = "Una fría lata de Sprunk.", price = 8, itemID = 9, itemValue = 3 },
			{ name = "Agua", description = "Una botella de agua mineral.", price = 6, itemID = 15, itemValue = 2 },
		}
	},
	{ -- 12
		name = "Gruta de Santa",
		description = "Ho-ho-ho, Feliz Navidad.",
		image = "general.png",

		{
			name = "Artículos Navideños",
			{ name = "Regalo de Navidad", description = "¿Qué podría haber dentro?", price = 0, itemID = 94 },
			{ name = "Eggnog", description = "¡Ñam Ñam!", price = 0, itemID = 91 },
			{ name = "Pavo", description = "¡Ñam Ñam!", price = 0, itemID = 92 },
			{ name = "Pudín de Navidad", description = "¡Ñam Ñam!", price = 0, itemID = 93 },
		}
	},
	{ -- 13
		name = "Trabajador de la Prisión",
		description = "Eso parece... vagamente apetitoso.",
		image = "general.png",

		{
			name  = "Cosas Desagradables",
			{ name = "Bandeja de Cena Mixta", description = "Juguemos al juego de adivinanza.", price = 0, itemID = 99 },
			{ name = "Pequeño Cartón de Leche", description = "¡Grumos incluidos!", price = 0, itemID = 100 },
			{ name = "Pequeño Cartón de Jugo", description = "¿Sediento?", price = 0, itemID = 101 },
		}
	},
	{ -- 14
		name = "Tienda de Modificaciones Todo en Uno",
		description = "¡Cualquier pieza que necesites!",
		image = "general.png",

		-- artículos por completar más tarde
		{
			name = "Piezas de Vehículo"
		},
	},
	{ -- 15
		name = "NPC",
		description = "(( Este es solo un NPC, no destinado a tener ningún artículo. ))",
		image = "general.png",

		{
			name = "Sin artículos"
		}
	},
	{ -- 16
		name = "Ferretería",
		description = "¿Necesitas algunas herramientas?!",
		image = "general.png",

		{
			name = "Herramientas Eléctricas",
			{ name = "Taladro Eléctrico", description = "Un taladro operado por batería eléctrica.", price = 50, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Taladro Eléctrico"} },
			{ name = "Sierra Eléctrica", description = "Una sierra eléctrica enchufable.", price = 65, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Sierra Eléctrica"} },
			{ name = "Pistola de Clavos Neumática", description = "Una pistola de clavos operada por aire neumático.", price = 80, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Pistola de Clavos Neumática"} },
			{ name = "Pistola de Pintura Neumática", description = "Una pistola de pintura operada por aire neumático.", price = 90, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Pistola de Pintura Neumática"} },
			{ name = "Llave de Aire", description = "Una llave operada por aire neumático.", price = 80, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Llave de Aire"} },
			{ name = "Antorcha", description = "Un set de antorcha operado por gas natural móvil.", price = 80, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Set de Antorcha Móvil"} },
			{ name = "Soldador Eléctrico", description = "Un soldador eléctrico enchufable móvil.", price = 80, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Soldador Eléctrico Móvil"} },
		},
		{
			name = "Herramientas Manuales",
			{ name = "Martillo", description = "Un martillo de hierro.", price = 25, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Martillo de Hierro"} },
			{ name = "Destornillador Phillips", description = "Un destornillador Phillips.", price = 5, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Destornillador Phillips"} },
			{ name = "Destornillador Plano", description = "Un destornillador plano.", price = 5, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Destornillador Plano"} },
			{ name = "Destornillador Robinson", description = "Un destornillador Robinson.", price = 6, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Destornillador Robinson"} },
			{ name = "Destornillador Torx", description = "Un destornillador Torx.", price = 8, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Destornillador Torx"} },
			{ name = "Alicates de Punta Larga", description = "Alicates.", price = 25, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Alicates de Punta Larga"} },
			{ name = "Palanca", description = "Una palanca de hierro grande.", price = 30, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Palanca de Hierro"} },
			{ name = "Barra de Llenado", description = "Una barra de llenado.", price = 25, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Barra de Llenado"} },
			{ name = "Llave Ajustable", description = "Una llave ajustable.", price = 7, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Llave Ajustable"} },
			{ name = "Llave de Impacto", description = "Una llave de impacto.", price = 200, itemID = 59001, itemValue = 1, metadata = {['item_name'] = "Llave de Impacto"} },
			{ name = "Llave Inglesa", description = "Una llave inglesa grande.", price = 12, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Llave Inglesa"} },
			{ name = "Llave de Codo", description = "Una llave de codo.", price = 8, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Llave de Codo"} },
			{ name = "Llave de Par", description = "Una llave de par grande.", price = 35, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Llave de Par"} },
			{ name = "Agarre de Vise", description = "Un agarre de vise.", price = 12, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Agarre de Vise"} },
			{ name = "Cortadores de Alambre", description = "Usado para cortar alambres.", price = 6, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Cortadores de Alambre"} },
			{ name = "Sierra de Mano", description = "Una sierra de mano.", price = 40, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Sierra de Mano"} },
		},
		{
			name = "Tornillos y Clavos",
			{ name = "Tornillos Phillips", description = "Una caja de tornillos Phillips.", price = 3, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Tornillos Phillips (100)"} },
			{ name = "Tornillos Planos", description = "Una caja de tornillos planos.", price = 3, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Tornillos Planos (100)"} },
			{ name = "Tornillos Robinson", description = "Una caja de tornillos Robinson.", price = 3, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Tornillos Robinson (100)"} },
			{ name = "Tornillos Torx", description = "Una caja de tornillos Torx.", price = 3, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Tornillos Torx (100)"} },
			{ name = "Clavos de Hierro", description = "Una caja de clavos de hierro.", price = 2, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Clavos de Hierro (100)"} },
		},
		{
			name = "Varios",
			{ name = "Compresor de Aire Bosch de 6 Galones", description = "Un compresor de aire Bosch de 6 galones.", price = 300, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Compresor de Aire Bosch de 6 Galones"} },
			{ name = "Guantes", description = "Un par de guantes utilizables.", price = 2, itemID = 270, itemValue = 1 },
			{ name = "Lejía Chlorex", description = "Una botella de lejía Chlorex.", price = 13, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Lejía Chlorex"} },
			{ name = "Lata de Pintura", description = "Una lata de pintura en tu color preferido.", price = 10, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Lata de Pintura"} },
			{ name = "Caja de Herramientas", description = "Una caja de herramientas metálica roja.", price = 20, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Caja de Herramientas Metálica Roja"} },
			{ name = "Bote de Basura de Plástico Rubbermaid", description = "Un bote de basura de plástico Rubbermaid.", price = 25, itemID = 80, itemValue = 1, metadata = {['item_name'] = "Bote de Basura de Plástico Rubbermaid"} },
		}
	},
	{ -- 17
		name = "Tienda Personalizada",
		description = " ",
		image = "general.png",
	},
	{ -- 18
		name = "NPC de Drop de Facción - Artículos Generales",
		description = " ",
		image = "general.png",
	},
	{ -- 19
		name = "NPC de Drop de Facción - Armas",
		description = " ",
		image = "general.png",
	},
	{ -- 20
		name = "Tienda de Ruedas",
		description = "¡Cualquier rueda que necesites!",
		image = "general.png",

		{
			name = "Ruedas",

			{ name = "3 Rayas Separadas", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 1 },
			{ name = "5 Rayas", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 2 },
			{ name = "5 Rayas con Hendidura", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 3 },
			{ name = "Cables 1", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 4 },
			{ name = "Cables 2", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 5 },
			{ name = "Torsiones 1", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 6 },
			{ name = "Radiactivas", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 7 },
			{ name = "Multirayas", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 8 },
			{ name = "Cables 3", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 9 },
			{ name = "5 Rayas 2", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 10 },
			{ name = "10 Rayas", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 11 },
			{ name = "Multirayas 2", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 12 },
			{ name = "10 Rayas Doradas", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 13 },
			{ name = "Carreras de Arrastre", description = "Un set de ruedas.", price = wheelPrice*3, itemID = 78001, itemValue = 14 },
			{ name = "Aero Magnum", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 15 },
			{ name = "BBS", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 16 },
			{ name = "Watanbe Plateado", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 17 },
			{ name = "Watanbe Negro", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 18 },
			{ name = "Watanbe Dorado", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 19 },
			{ name = "Mudder", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 20 },
			{ name = "Offroad", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 21 },
			{ name = "Sombra", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 22 },
			{ name = "Mega", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 23 },
			{ name = "Rimshine", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 24 },
			{ name = "Cables", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 25 },
			{ name = "Clásico", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 26 },
			{ name = "Giro", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 27 },
			{ name = "Cortador", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 28 },
			{ name = "Interruptor", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 29 },
			{ name = "Grove", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 30 },
			{ name = "Importación", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 31 },
			{ name = "Dólar", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 32 },
			{ name = "Trance", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 33 },
			{ name = "Atómico", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 34 },
			{ name = "Ahab", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 35 },
			{ name = "Virtual", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 36 },
			{ name = "Acceso", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 37 },
			{ name = "Drift", description = "Un set de ruedas.", price = wheelPrice, itemID = 78001, itemValue = 38 },
		},
		{
			name = "Herramientas",

			{ name = "Kit de Seguimiento de Ruedas", description = "Un conjunto de herramientas para ajustar el alineamiento de las ruedas en vehículos.", price = 5000, itemID = 78002 },
		}
	},
}

-- some initial updating once you start the resource
function loadLanguages( )
	local shop = g_shops[ 10 ]
	for i = 1, exports['language-system']:getLanguageCount() do
		local ln = exports['language-system']:getLanguageName(i)
		if ln then
			table.insert( shop[1], { name = ln .. " Diccionario", description = "Un diccionario, útil para el aprendizaje " .. ln .. ".", price = 25, itemID = 69, itemValue = i } )
		end
	end
end

addEventHandler( "onResourceStart", resourceRoot, loadLanguages )
addEventHandler( "onClientResourceStart", resourceRoot, loadLanguages )

-- util

function getMetaItemName(item)
	local metaName = type(item.metadata) == 'table' and item.metadata.item_name or nil

	return metaName ~= nil and metaName or ''
end

function checkItemSupplies(shop_type, supplies, itemID, itemValue, itemMetaName)
	if supplies then
		-- regular items
		if (supplies[itemID .. ":" .. (itemValue or 1)] and supplies[itemID .. ":" .. (itemValue or 1)] > 0) then
			return true
		-- generics with meta name
		elseif (supplies[itemID .. ":" .. (itemValue or 1) .. ":" .. itemMetaName] and supplies[itemID .. ":" .. (itemValue or 1) .. ":" .. itemMetaName] > 0) then
			return true
		-- clothes
		elseif (itemID == 16 and supplies[tostring(itemID)] and supplies[tostring(itemID)] > 0) then
			return true
		-- bandanas
		elseif (bandanas[itemID] and supplies["122"] and supplies["122"] > 0) then
			return true
		-- car mods
		elseif (itemID == 114 and vehicle_upgrades[tonumber(itemValue)-999] and vehicle_upgrades[tonumber(itemValue)-999][3] and supplies["114:" .. vehicle_upgrades[tonumber(itemValue)-999][3]] and supplies["114:" .. vehicle_upgrades[tonumber(itemValue)-999][3]] > 0) then
			return true
		end
	end
	return false
end

function getItemFromIndex( shop_type, index, usingStocks, interior )
	local shop = g_shops[ shop_type ]
	if shop then
		if usingStocks and interior then
			local status = getElementData(interior, "status")
			local supplies = fromJSON(status.supplies)
			local govOwned = status.type == 2
			local counter = 1
			for _, category in ipairs(shop) do
				for _, item in ipairs(category) do
					if checkItemSupplies(shop_type, supplies, item.itemID, item.itemValue, getMetaItemName(item)) or govOwned then
						if counter == index then
							return item
						end
						counter = counter + 1
					end
				end
			end
		else
			for _, category in ipairs(shop) do
				if index <= #category then
					return category[index]
				else
					index = index - #category
				end
			end
		end
	end
end

--
--local simplesmallcache = {}
function updateItems( shop_type, race, gender )
	if shop_type == 5 then -- clothes shop
		-- load the shop
		local shop = g_shops[shop_type]

		-- clear all items
		for _, category in ipairs(shop) do
			while #category > 0 do
				table.remove( category, i )
			end
		end

		-- uber complex logic to add skins
		local nat = {}
		local availableskins = fittingskins[gender][race]
		table.sort(availableskins)
		for k, v in ipairs(availableskins) do
			if not restricted_skins[v] then
				table.insert( shop[1], { name = "Colección #" .. v, description = "Click para previsualizar", price = 50, itemID = 16, itemValue = v, fitting = true } )
				nat[v] = true
			end
		end

		local otherSkins = {}
		for gendr = 0, 1 do
			for rac = 0, 2 do
				if gendr ~= gender or rac ~= race then
					for k, v in pairs(fittingskins[gendr][rac]) do
						if not nat[v] and not restricted_skins[v] then
							table.insert(otherSkins, v)
						end
					end
				end
			end
		end
		table.sort(otherSkins)

		for k, v in ipairs(otherSkins) do
			table.insert( shop[2], { name = "Colección #" .. v, description = "Estos no parecen quedarte bien", price = 50, itemID = 16, itemValue = v } )
		end

		shop[3] = {
			name = 'Bandanas',
	{ name = "Bandana Azul Claro", description = "Un trapo azul claro.", price = 5, itemID = 122 },
	{ name = "Bandana Roja", description = "Un trapo rojo.", price = 5, itemID = 123 },
	{ name = "Bandana Amarilla", description = "Un trapo amarillo.", price = 5, itemID = 124 },
	{ name = "Bandana Morada", description = "Un trapo morado.", price = 5, itemID = 125 },
	{ name = "Bandana Azul", description = "Un trapo azul.", price = 5, itemID = 135 },
	{ name = "Bandana Marrón", description = "Un trapo marrón.", price = 5, itemID = 136 },
	{ name = "Bandana Verde", description = "Un trapo verde.", price = 5, itemID = 158 },
	{ name = "Bandana Naranja", description = "Un trapo naranja.", price = 5, itemID = 168 },
	{ name = "Bandana Negra", description = "Un trapo negro.", price = 5, itemID = 237 },
	{ name = "Bandana Gris", description = "Un trapo gris.", price = 5, itemID = 238 },
	{ name = "Bandana Blanca", description = "Un trapo blanco.", price = 5, itemID = 239 },
		}

		-- simplesmallcache[tostring(race) .. "|" .. tostring(gender)] = shop
	elseif shop_type == 14 then
		-- param (race)= vehicle model
		--[[local c = simplesmallcache["vm"]
		if c then
			return
		end]]

		-- remove old data
		for _, category in ipairs(shop) do
			while #category > 0 do
				table.remove( category, i )
			end
		end

		for v = 1000, 1193 do
			if vehicle_upgrades[v-999] then
				local str = exports['item-system']:getItemDescription( 114, v )

				local p = str:find("%(")
				local vehicleName = ""
				if p then
					vehicleName = str:sub(p+1, #str-1) .. " - "
					str = str:sub(1, p-2)
				end
				if not disabledUpgrades[v] then
					table.insert( shop[1], { name = vehicleName .. ( getVehicleUpgradeSlotName(v) or "Lights" ), description = str, price = vehicle_upgrades[v-999][2], itemID = 114, itemValue = v})
				end
			end
		end
		-- bar battery
		table.insert( shop[1], { name = exports['item-system']:getItemName( 232 ), description = exports['item-system']:getItemDescription( 232, 1 ), price = 130*2, itemID = 232, itemValue = 1} )
	end
end

function getFittingSkins()
	return fittingskins
end


function getDiscount( player, shoptype )
	local discount = 1
	if shoptype == 7 then
		discount = discount * 0.5
	elseif shoptype == 14 then
		discount = discount * 0.5
	end

	if exports.donators:hasPlayerPerk( player, 8 ) then
		discount = discount * 0.8
	end
	return discount
end
