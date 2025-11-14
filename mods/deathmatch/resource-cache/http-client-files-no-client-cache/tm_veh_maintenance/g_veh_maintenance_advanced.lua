defaultMaintenanceTables = {
	-- toolIDs = the tools required the repair/replace the part
	-- repairID = the item required to repair the part
	--- Parts can be "repaired" if they are less than 50% worn, if under 50% condition(ie; 49%, they must be "replaced")
	-- replaceID = the item required to replace the part
	-- majorPart = if it's health is 0, the vehicle won't start
	
	["Automovil"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 6}, repairID=1, replaceID=6},
		[2] = {name="Embrague", category="Motor", health = 30000, toolIDs={8, 3, 6}, replaceID=3},
		[3] = {name="Transmisión", category="Motor", health = 150000, toolIDs={2, 6}, repairID=2, replaceID=5},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1}, -- el aceite sí requiere porque tienes que drenar el cárter
		
		-- Chasis
		[6] = {name="Resortes", category="Chasis", health = 100000, toolIDs={3, 6, 7}, replaceID=8},
		[7] = {name="Amortiguadores", category="Chasis", health = 1250000, toolIDs={3, 6, 7}, repairID=5, replaceID=4},
		[8] = {name="Barra Anti-Rodadura Delantera", category="Chasis", health = 200000, toolIDs={2, 6}, repairID=6, replaceID=9},
		[9] = {name="Barra Anti-Rodadura Trasera", category="Chasis", health = 200000, toolIDs={2, 6}, repairID=6, replaceID=10},
		[10] = {name="Pastillas de Freno Delanteras", category="Chasis", health = 50000, toolIDs={2, 4}, replaceID=11},
		[11] = {name="Pastillas de Freno Traseras", category="Chasis", health = 50000, toolIDs={2, 4}, replaceID=12},

		
		-- electrical
		[12] = {name="ECU", category="Eléctrico", health = 100000, majorPart=true, toolIDs={1, 5}, repairID=4, replaceID=13},
		[13] = {name="Batería", category="Eléctrico", majorPart=true, health = 75000, toolIDs={1, 5}, replaceID=14},
		
		--[[
		-- how to add other stuff, you can re-enable this to add turbo parts to vehicle shop IDs, by puttign them in the shopIDs table
		[14] = {name="Turbo", category="Engine", majorPart=true, health=40000, toolIDs={3, 2}, repairID=7, replaceID=15,
			shopIDs = {
				[447] = true,
			}
		},
		[15] = {name="Intercooler", category="Engine", health=90000, toolIDs={3, 2}, replaceID=16,
			shopIDs = {
				[447] = true,
			}
		},]]
	},
	
	["Motocicleta"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 3}, repairID=1, replaceID=7},
		[2] = {name="Embrague", category="Motor", health = 30000, toolIDs={8, 3, 6, 2}, replaceID=17},
		[3] = {name="Transmisión", category="Motor", health = 150000, toolIDs={2, 6, 1, 4, 8}, repairID=3, replaceID=18},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1},
		
		-- Chasis
		[6] = {name="Resortes de Horquilla", category="Chasis", toolIDs={8, 6}, health = 10000, replaceID=19},
		[7] = {name="Amortiguador Trasero", category="Chasis", toolIDs={3, 2}, health = 125000, replaceID=20, repairID=9},
		[8] = {name="Rodamientos de Dirección", category="Chasis", toolIDs={6, 8, 3, 1}, health = 200000, replaceID=21},
		[9] = {name="Bujes Traseros", category="Chasis", toolIDs={3, 2, 6}, health = 200000, replaceID=22},
		[10] = {name="Pastillas de Freno Delanteras", category="Chasis", toolIDs={1}, health = 50000, replaceID=23},
		[11] = {name="Pastillas de Freno Traseras", category="Chasis", toolIDs={1}, health = 50000, replaceID=24},
		
		-- Eléctrico
		[12] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1}, repairID=4, replaceID=25},
		[13] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2}, health = 75000, replaceID=26},

	},
	
	["Quad"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 3}, repairID=1, replaceID=27},
		[2] = {name="Embrague", category="Motor", health = 30000, toolIDs={8, 3, 6, 2}, replaceID=28},
		[3] = {name="Transmisión", category="Motor", health = 150000, toolIDs={2, 6, 1, 4, 8}, replaceID=29},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1},
		
		-- Chasis
		[6] = {name="Amortiguadores Delanteros", category="Chasis", toolIDs={8, 6}, health = 10000, replaceID=30},
		[7] = {name="Amortiguador Trasero", category="Chasis", toolIDs={3, 2}, health = 125000, replaceID=31},
		[8] = {name="Bujes de Dirección", category="Chasis", toolIDs={6, 8, 3, 1}, health = 200000, replaceID=32},
		[9] = {name="Bujes del Eje Trasero", category="Chasis", toolIDs={3, 2, 6}, health = 200000, replaceID=33},
		[10] = {name="Pastillas de Freno Delanteras", category="Chasis", toolIDs={1}, health = 50000, replaceID=34},
		[11] = {name="Pastillas de Freno Traseras", category="Chasis", toolIDs={1}, health = 50000, replaceID=35},
		
		-- Eléctrico
		[12] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1}, repairID=4, replaceID=36},
		[13] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2}, health = 75000, replaceID=37},

	},
	
	["Barco"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 30000, toolIDs={2, 3}, repairID=1, replaceID=38},
		[2] = {name="Hélice", category="Motor", majorPart=true, health = 30000, toolIDs={8, 3, 6, 2}, replaceID=39},
		[3] = {name="Bomba de Sentina", category="Motor", health = 75000, toolIDs={2, 6, 1, 4, 8}, replaceID=40, repairID=10},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1},
		
		-- Chasis
		[6] = {name="Refuerzos del Casco", category="Chasis", toolIDs={9, 5}, health = 100000, repairID=8, replaceID=41},
		[7] = {name="Soporte del Motor", category="Chasis", toolIDs={8, 6}, health = 50000, replaceID=42},
		
		-- Eléctrico
		[8] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1}, repairID=4, replaceID=43},
		[9] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2}, health = 75000, replaceID=44},

	},
	
	-- no "repair" parts for aircraft because of their delicacy irl.
	["Helicoptero"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 3}, replaceID=47},
		[2] = {name="Rotor Principal", category="Motor", majorPart=true, health = 30000, toolIDs={8, 3, 6, 2}, replaceID=45},
		[3] = {name="Rotor de Cola", category="Motor", majorPart=true, health = 30000, toolIDs={2, 6, 1, 4, 8}, replaceID=46},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4, 2}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8, 6}, replaceID=1},
		
		-- Chasis
		
		-- Eléctrico
		[6] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1, 4, 5, 2}, replaceID=48},
		[7] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2, 4, 5}, health = 75000, replaceID=49},

	},
	
	["Avion"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 30000, toolIDs={2, 3, 4, 5, 6}, replaceID=50},
		[2] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4, 6}, replaceID=2},
		[3] = {name="Aceite", category="Motor", health = 50000, toolIDs={8, 6}, replaceID=1},
		
		-- Chasis
		-- no sabía qué agregar aquí, siéntete libre de expandirlo
		
		-- Eléctrico
		[4] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1, 4, 5, 2}, replaceID=51},
		[5] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2, 4, 5}, health = 75000, replaceID=52},

	},
}

defaultMaintenanceTablesING = {
	-- toolIDs = the tools required the repair/replace the part
	-- repairID = the item required to repair the part
	--- Parts can be "repaired" if they are less than 50% worn, if under 50% condition(ie; 49%, they must be "replaced")
	-- replaceID = the item required to replace the part
	-- majorPart = if it's health is 0, the vehicle won't start
	
	["Automobile"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 6}, repairID=1, replaceID=6},
		[2] = {name="Embrague", category="Motor", health = 30000, toolIDs={8, 3, 6}, replaceID=3},
		[3] = {name="Transmisión", category="Motor", health = 150000, toolIDs={2, 6}, repairID=2, replaceID=5},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1}, -- el aceite sí requiere porque tienes que drenar el cárter
		
		-- Chasis
		[6] = {name="Resortes", category="Chasis", health = 100000, toolIDs={3, 6, 7}, replaceID=8},
		[7] = {name="Amortiguadores", category="Chasis", health = 1250000, toolIDs={3, 6, 7}, repairID=5, replaceID=4},
		[8] = {name="Barra Anti-Rodadura Delantera", category="Chasis", health = 200000, toolIDs={2, 6}, repairID=6, replaceID=9},
		[9] = {name="Barra Anti-Rodadura Trasera", category="Chasis", health = 200000, toolIDs={2, 6}, repairID=6, replaceID=10},
		[10] = {name="Pastillas de Freno Delanteras", category="Chasis", health = 50000, toolIDs={2, 4}, replaceID=11},
		[11] = {name="Pastillas de Freno Traseras", category="Chasis", health = 50000, toolIDs={2, 4}, replaceID=12},

		
		-- electrical
		[12] = {name="ECU", category="Eléctrico", health = 100000, majorPart=true, toolIDs={1, 5}, repairID=4, replaceID=13},
		[13] = {name="Batería", category="Eléctrico", majorPart=true, health = 75000, toolIDs={1, 5}, replaceID=14},
		
		--[[
		-- how to add other stuff, you can re-enable this to add turbo parts to vehicle shop IDs, by puttign them in the shopIDs table
		[14] = {name="Turbo", category="Engine", majorPart=true, health=40000, toolIDs={3, 2}, repairID=7, replaceID=15,
			shopIDs = {
				[447] = true,
			}
		},
		[15] = {name="Intercooler", category="Engine", health=90000, toolIDs={3, 2}, replaceID=16,
			shopIDs = {
				[447] = true,
			}
		},]]
	},
	
	["Bike"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 3}, repairID=1, replaceID=7},
		[2] = {name="Embrague", category="Motor", health = 30000, toolIDs={8, 3, 6, 2}, replaceID=17},
		[3] = {name="Transmisión", category="Motor", health = 150000, toolIDs={2, 6, 1, 4, 8}, repairID=3, replaceID=18},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1},
		
		-- Chasis
		[6] = {name="Resortes de Horquilla", category="Chasis", toolIDs={8, 6}, health = 10000, replaceID=19},
		[7] = {name="Amortiguador Trasero", category="Chasis", toolIDs={3, 2}, health = 125000, replaceID=20, repairID=9},
		[8] = {name="Rodamientos de Dirección", category="Chasis", toolIDs={6, 8, 3, 1}, health = 200000, replaceID=21},
		[9] = {name="Bujes Traseros", category="Chasis", toolIDs={3, 2, 6}, health = 200000, replaceID=22},
		[10] = {name="Pastillas de Freno Delanteras", category="Chasis", toolIDs={1}, health = 50000, replaceID=23},
		[11] = {name="Pastillas de Freno Traseras", category="Chasis", toolIDs={1}, health = 50000, replaceID=24},
		
		-- Eléctrico
		[12] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1}, repairID=4, replaceID=25},
		[13] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2}, health = 75000, replaceID=26},

	},
	
	["Quad"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 3}, repairID=1, replaceID=27},
		[2] = {name="Embrague", category="Motor", health = 30000, toolIDs={8, 3, 6, 2}, replaceID=28},
		[3] = {name="Transmisión", category="Motor", health = 150000, toolIDs={2, 6, 1, 4, 8}, replaceID=29},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1},
		
		-- Chasis
		[6] = {name="Amortiguadores Delanteros", category="Chasis", toolIDs={8, 6}, health = 10000, replaceID=30},
		[7] = {name="Amortiguador Trasero", category="Chasis", toolIDs={3, 2}, health = 125000, replaceID=31},
		[8] = {name="Bujes de Dirección", category="Chasis", toolIDs={6, 8, 3, 1}, health = 200000, replaceID=32},
		[9] = {name="Bujes del Eje Trasero", category="Chasis", toolIDs={3, 2, 6}, health = 200000, replaceID=33},
		[10] = {name="Pastillas de Freno Delanteras", category="Chasis", toolIDs={1}, health = 50000, replaceID=34},
		[11] = {name="Pastillas de Freno Traseras", category="Chasis", toolIDs={1}, health = 50000, replaceID=35},
		
		-- Eléctrico
		[12] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1}, repairID=4, replaceID=36},
		[13] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2}, health = 75000, replaceID=37},

	},
	
	["Boat"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 30000, toolIDs={2, 3}, repairID=1, replaceID=38},
		[2] = {name="Hélice", category="Motor", majorPart=true, health = 30000, toolIDs={8, 3, 6, 2}, replaceID=39},
		[3] = {name="Bomba de Sentina", category="Motor", health = 75000, toolIDs={2, 6, 1, 4, 8}, replaceID=40, repairID=10},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8}, replaceID=1},
		
		-- Chasis
		[6] = {name="Refuerzos del Casco", category="Chasis", toolIDs={9, 5}, health = 100000, repairID=8, replaceID=41},
		[7] = {name="Soporte del Motor", category="Chasis", toolIDs={8, 6}, health = 50000, replaceID=42},
		
		-- Eléctrico
		[8] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1}, repairID=4, replaceID=43},
		[9] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2}, health = 75000, replaceID=44},

	},
	
	-- no "repair" parts for aircraft because of their delicacy irl.
	["Helicopter"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 50000, toolIDs={2, 3}, replaceID=47},
		[2] = {name="Rotor Principal", category="Motor", majorPart=true, health = 30000, toolIDs={8, 3, 6, 2}, replaceID=45},
		[3] = {name="Rotor de Cola", category="Motor", majorPart=true, health = 30000, toolIDs={2, 6, 1, 4, 8}, replaceID=46},
		[4] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4, 2}, replaceID=2},
		[5] = {name="Aceite", category="Motor", health = 50000, toolIDs={8, 6}, replaceID=1},
		
		-- Chasis
		
		-- Eléctrico
		[6] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1, 4, 5, 2}, replaceID=48},
		[7] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2, 4, 5}, health = 75000, replaceID=49},

	},
	
	["Plane"] = {
		-- engine parts
		[1] = {name="Motor de Arranque", category="Motor", majorPart=true, health = 30000, toolIDs={2, 3, 4, 5, 6}, replaceID=50},
		[2] = {name="Refrigerante", category="Motor", health = 30000, toolIDs={4, 6}, replaceID=2},
		[3] = {name="Aceite", category="Motor", health = 50000, toolIDs={8, 6}, replaceID=1},
		
		-- Chasis
		-- no sabía qué agregar aquí, siéntete libre de expandirlo
		
		-- Eléctrico
		[4] = {name="ECU", category="Eléctrico", majorPart=true, health = 100000, toolIDs={1, 4, 5, 2}, replaceID=51},
		[5] = {name="Batería", category="Eléctrico", majorPart=true, toolIDs={1, 2, 4, 5}, health = 75000, replaceID=52},

	},
}

toolItems = {
	[1] = {name="Llave de 10mm", description="Una llave de 10mm, con un extremo de anillo y un extremo abierto.", cost=50},
	[2] = {name="Llave de 12mm", description="Una llave de 12mm, con un extremo de anillo y un extremo abierto.", cost=50},
	[3] = {name="Llave de 14mm", description="Una llave de 14mm, con un extremo de anillo y un extremo abierto.", cost=50},
	[4] = {name="Destornillador Plano", description="Un destornillador plano.", cost=30},
	[5] = {name="Destornillador Philips", description="Un destornillador philips.", cost=30},
	[6] = {name="Llave Dinamométrica", description="Una llave dinamométrica, para evitar que hagas algo de lo que te arrepentirás.", cost=250},
	[7] = {name="Compresores de Resortes", description="Un juego de compresores de resortes, la herramienta perfecta para perder tus dientes.", cost=150},
	[8] = {name="Llave de 17mm", description="Una llave de 17mm, con un extremo de anillo y un extremo abierto.", cost=50},
	[9] = {name="Kit de Fibra de Vidrio", description="Un kit de fibra de vidrio para reparar cascos de barcos.", cost=75},
}

repairParts = {
	[1] = {name="Kit de Reparación de Motor de Arranque", description="Un kit de reparación para cualquier motor de arranque genérico.", cost=200},
	[2] = {name="Kit de Reparación de Transmisión para Automóvil", description="Un kit de reparación para una transmisión de Automóvil.", cost=500},
	[3] = {name="Kit de Reparación de Transmisión para Motocicleta", description="Un kit de reparación para una transmisión de Motocicleta.", cost=400},
	[4] = {name="Kit de Reparación de ECU", description="Un kit de reparación para una ECU.", cost=650},
	[5] = {name="Kit de Reparación de Amortiguadores para Automóvil", description="Un kit de reparación para amortiguadores de Automóvil.", cost=300},
	[6] = {name="Kit de Reparación de Barras Estabilizadoras para Automóvil", description="Un kit de reparación para barras estabilizadoras de Automóvil.", cost=200},
	[7] = {name="Kit de Reparación de Turbo para Automóvil", description="Un kit de reparación para un turbo de Automóvil.", cost=750},
	[8] = {name="Kit de Reparación de Casco de Barco", description="Un kit de reparación para un casco de Barco.", cost=500},
	[9] = {name="Kit de Reparación de Amortiguador para Motocicleta", description="Un kit de reparación para un amortiguador trasero de Motocicleta.", cost=250},
	[10] = {name="Kit de Reparación de Bomba de Achique para Barco", description="Un kit de reparación para una bomba de achique de Barco.", cost=500},
}


replacementParts = {
	-- artículos universales
	[1] = {name="Aceite de Motor", description="Una botella de aceite de motor.", cost=150},
	[2] = {name="Refrigerante de Motor", description="Una botella de refrigerante de motor.", cost=100},
	
	[3] = {name="Kit de Embrague para Automóvil", description="Un kit de embrague para un Automóvil.", cost=1250},
	[4] = {name="Amortiguadores para Automóvil", description="Un juego de amortiguadores de repuesto para un Automóvil.", cost=1500},
	[5] = {name="Transmisión para Automóvil", description="Una transmisión de repuesto para un Automóvil.", cost=3500},
	[6] = {name="Motor de Arranque para Automóvil", description="Un motor de arranque de repuesto para un Automóvil.", cost=500},
	
	-- ¿por qué puse motocicleta aquí? No lo sé, pero ya está hecho, lo siento lol.
	[7] = {name="Motor de Arranque para Motocicleta", description="Un motor de arranque de repuesto para una Motocicleta.", cost=300},
	
	[8] = {name="Resortes para Automóvil", description="Un juego de resortes de repuesto para un Automóvil.", cost=1000},
	[9] = {name="Barra Estabilizadora Delantera para Automóvil", description="Un juego de barras estabilizadoras delanteras de repuesto para un Automóvil.", cost=500},
	[10] = {name="Barra Estabilizadora Trasera para Automóvil", description="Un juego de barras estabilizadoras traseras de repuesto para un Automóvil.", cost=500},
	[11] = {name="Pastillas de Freno Delanteras para Automóvil", description="Un juego de pastillas de freno delanteras de repuesto para un Automóvil.", cost=300},
	[12] = {name="Pastillas de Freno Traseras para Automóvil", description="Un juego de pastillas de freno traseras de repuesto para un Automóvil.", cost=300},
	[13] = {name="ECU para Automóvil", description="Una ECU de repuesto para un Automóvil.", cost=3000},
	[14] = {name="Batería para Automóvil", description="Una batería de repuesto para un Automóvil.", cost=400},
	[15] = {name="Turbo para Automóvil", description="Un turbo de repuesto para un Automóvil.", cost=4000},
	[16] = {name="Intercooler para Automóvil", description="Un intercooler de repuesto para un Automóvil.", cost=2000},
	
	[17] = {name="Kit de Embrague para Motocicleta", description="Un kit de embrague para una Motocicleta.", cost=500},
	[18] = {name="Transmisión para Motocicleta", description="Una transmisión de repuesto para una Motocicleta.", cost=1250},
	[19] = {name="Resortes de Horquilla para Motocicleta", description="Un juego de resortes de horquilla de repuesto para una Motocicleta.", cost=450},
	[20] = {name="Amortiguador Trasero para Motocicleta", description="Un amortiguador trasero de repuesto para una Motocicleta.", cost=500},
	[21] = {name="Rodamientos de Dirección para Motocicleta", description="Un juego de rodamientos de dirección de repuesto para una Motocicleta.", cost=250},
	[22] = {name="Bujes Traseros para Motocicleta", description="Un juego de bujes traseros de repuesto para una Motocicleta.", cost=250},
	[23] = {name="Pastillas de Freno Delanteras para Motocicleta", description="Un juego de pastillas de freno delanteras de repuesto para una Motocicleta.", cost=175},
	[24] = {name="Pastillas de Freno Traseras para Motocicleta", description="Un juego de pastillas de freno traseras de repuesto para una Motocicleta.", cost=175},
	[25] = {name="ECU para Motocicleta", description="Una ECU de repuesto para una Motocicleta.", cost=1000},
	[26] = {name="Batería para Motocicleta", description="Una batería de repuesto para una Motocicleta.", cost=200},
	
	[27] = {name="Motor de Arranque para Quad", description="Un motor de arranque de repuesto para un Quad.", cost=350},
	[28] = {name="Kit de Embrague para Quad", description="Un kit de embrague para un Quad.", cost=500},
	[29] = {name="Transmisión para Quad", description="Una transmisión de repuesto para un Quad.", cost=1500},
	[30] = {name="Amortiguadores Delanteros para Quad", description="Un juego de amortiguadores delanteros de repuesto para un Quad.", cost=1000},
	[31] = {name="Amortiguador Trasero para Quad", description="Un amortiguador trasero de repuesto para un Quad.", cost=650},
	[32] = {name="Rodamientos de Dirección para Quad", description="Un juego de rodamientos de dirección de repuesto para un Quad.", cost=400},
	[33] = {name="Bujes de Eje para Quad", description="Un juego de bujes de eje de repuesto para un Quad.", cost=400},
	[34] = {name="Pastillas de Freno Delanteras para Quad", description="Un juego de pastillas de freno delanteras de repuesto para un Quad.", cost=275},
	[35] = {name="Pastillas de Freno Traseras para Quad", description="Un juego de pastillas de freno traseras de repuesto para un Quad.", cost=275},
	[36] = {name="ECU para Quad", description="Una ECU de repuesto para un Quad.", cost=1250},
	[37] = {name="Batería para Quad", description="Una batería de repuesto para un Quad.", cost=250},
	
	[38] = {name="Motor de Arranque para Barco", description="Un motor de arranque de repuesto para un Barco.", cost=500},
	[39] = {name="Hélice para Barco", description="Una hélice de repuesto para un Barco.", cost=2500},
	[40] = {name="Bomba de Achique para Barco", description="Una bomba de achique de repuesto para un Barco.", cost=1500},
	[41] = {name="Kit de Refuerzos para Barco", description="Un surtido de piezas para reemplazar los refuerzos del casco de un Barco.", cost=1000},
	[42] = {name="Soporte del Motor para Barco", description="Un soporte del motor de repuesto para un Barco.", cost=500},
	[43] = {name="ECU para Barco", description="Una ECU de repuesto para un Barco.", cost=1000},
	[44] = {name="Batería para Barco", description="Una batería de repuesto para un Barco.", cost=650},
	
	[45] = {name="Rotor Principal para Helicóptero", description="Un rotor principal de repuesto para un Helicóptero.", cost=17500},
	[46] = {name="Rotor de Cola para Helicóptero", description="Un rotor principal de repuesto para un Helicóptero.", cost=15000},
	[47] = {name="Motor de Arranque para Helicóptero", description="Un motor de arranque de repuesto para un Helicóptero.", cost=8500},
	[48] = {name="ECU para Helicóptero", description="Una ECU de repuesto para un Helicóptero.", cost=15000},
	[49] = {name="Batería para Helicóptero", description="Una batería de repuesto para un Helicóptero.", cost=5000},
	
	[50] = {name="Motor de Arranque para Avión", description="Un motor de arranque de repuesto para un Helicóptero.", cost=35000},
	[51] = {name="ECU para Avión", description="Una ECU de repuesto para un Helicóptero.", cost=45000},
	[52] = {name="Batería para Avión", description="Una batería de repuesto para un Helicóptero.", cost=25000},
}


function getToolInfo(toolID)
	local toolTable = {name="Herramienta rota", description="Una herramienta rota."}
	
	if toolID and tonumber(toolID) and toolItems[tonumber(toolID)] then
		toolTable = toolItems[tonumber(toolID)]
	end
	
	return toolTable
end

function getRepairPartInfo(partID)
	local repairPartTable = {name="Parte rota", description="Una pieza rota."}
	
	if partID and tonumber(partID) and repairParts[tonumber(partID)] then
		repairPartTable = repairParts[tonumber(partID)]
	end
	
	return repairPartTable
end

function getReplacePartInfo(partID)
	local repairPartTable = {name="Parte rota", description="Una pieza rota."}
	
	if partID and tonumber(partID) and replacementParts[tonumber(partID)] then
		replacePartTable = replacementParts[tonumber(partID)]
	end
	
	return replacePartTable
end

function getMaintenanceImage(picType, picID)
	local imageStr = ":tm_veh_maintenance/images/none.png"
	
	if picType == toolItemID then
		if fileExists(":tm_veh_maintenance/images/Tools/"..picID..".png") then
			imageStr = ":tm_veh_maintenance/images/Tools/"..picID..".png"
		end
	elseif picType == repairPartItemID then
		if fileExists(":tm_veh_maintenance/images/Repairs/"..picID..".png") then
			imageStr = ":tm_veh_maintenance/images/Repairs/"..picID..".png"
		end
	elseif picType == replacePartItemID then
		if fileExists(":tm_veh_maintenance/images/Replacements/"..picID..".png") then
			imageStr = ":tm_veh_maintenance/images/Replacements/"..picID..".png"
		end
	end
	
	return imageStr
end