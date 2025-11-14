goldWeights = {
	[1] = {name="Barra de Oro 24K de 10 gramos", weight = 10},
	[2] = {name="Barra de Oro 24K de 25 gramos", weight = 25},
	[3] = {name="Barra de Oro 24K de 50 gramos", weight = 50},
	[4] = {name="Barra de Oro 24K de 100 gramos", weight = 100},
	[5] = {name="Barra de Oro 24K de 250 gramos", weight = 250},
	[6] = {name="Barra de Oro 24K de 500 gramos", weight = 500},
	[7] = {name="Barra de Oro 24K de 1000 gramos", weight = 1000},
}


function roundto(num, decimals)
    decimals = math.pow(10, decimals or 0)
    num = num * decimals
    if num >= 0 then num = math.floor(num + 0.5) else num = math.ceil(num - 0.5) end
    return num / decimals
end

goldTaxFee = 5
goldSellTaxFee = 2.5