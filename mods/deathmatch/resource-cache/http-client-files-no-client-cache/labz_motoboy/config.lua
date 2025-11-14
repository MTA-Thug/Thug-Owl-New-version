config = {
    startService = {
        marker = Vector3(373.68, -118.80, 1001.49, 5, 9);

        vehicle = {
            model = 468;

            position = Vector3(2101.07959, -1772.89258, 13.40080);
            rotation = Vector3(0, 0, 270);
        };
    };
    for i, pos in ipairs(Positions) do
    local x, y, z = pos.x, pos.y, pos.z
    local interior = pos.interior
    local dimension = pos.dimension

    setElementInterior(element, interior)
    setElementDimension(element, dimension)
    setElementPosition(element, x, y, z)
end


    peds = {
        {{0,51,52,53}, Vector3(2065.12, -1703.732, 14.148), Vector3(-0, 0, 274.374)};
        {{0, 51, 52, 53}, Vector3(2066.834, -1656.587, 14.133), Vector3(-0, 0, 267.356)};
        {{0, 51, 52, 53}, Vector3(2015.186, -1732.625, 14.234), Vector3(-0, 0, 89.506)};
        {{0, 51, 52, 53}, Vector3(1804.259, -2124.531, 13.942), Vector3(-0, 0, 356.511)};
        {{0, 51, 52, 53}, Vector3(1781.496, -2101.271, 14.057), Vector3(-0, 0, 177.273)};
        {{0, 51, 52, 53}, Vector3(1673.565, -2122.345, 14.146), Vector3(-0, 0, 308.798)};
        {{0, 51, 52, 53}, Vector3(1851.945, -2070.454, 15.481), Vector3(-0, 0, 0.483)};
        {{0, 51, 52, 53}, Vector3(1891.745, -1914.398, 15.257), Vector3(-0, 0, 177.977)};
        {{0, 51, 52, 53}, Vector3(2090.566, -1235.179, 26.019), Vector3(-0, 0, 1.907)};
        {{0, 51, 52, 53}, Vector3(2150.326, -1285.044, 24.527), Vector3(-0, 0, 180.19)};
        {{0, 51, 52, 53}, Vector3(2126.578, -1320.863, 26.624), Vector3(-0, 0, 2.997)};
        {{0, 51, 52, 53}, Vector3(2092.243, -1166.452, 26.586), Vector3(-0, 0, 90.847)};
        {{0, 51, 52, 53}, Vector3(2050.782, -1065.639, 25.784), Vector3(-0, 0, 242.232)};
        {{0, 51, 52, 53}, Vector3(1955.128, -1115.152, 27.83), Vector3(-0, 0, 267.823)};
        {{0, 51, 52, 53}, Vector3(1885.884, -1113.876, 26.276), Vector3(-0, 0, 269.733)};
        {{0, 51, 52, 53}, Vector3(776.319, -1036.202, 24.273 ), Vector3(-0, 0, 194.418)};
        {{0, 51, 52, 53}, Vector3(352.384, -1197.956, 76.516), Vector3(-0, 0, 40.973)};
        {{0, 51, 52, 53}, Vector3(254.282, -1366.984, 53.109), Vector3(-0, 0, 313.792)};
        {{0, 51, 52, 53}, Vector3(2488.168, 11.76, 28.442), Vector3(-0, 0, 180.81)};
        {{0, 51, 52, 53}, Vector3(2415.78, -52.281, 28.154), Vector3(-0, 0, 356.427)};
        {{0, 51, 52, 53}, Vector3(2293.585, -124.962, 28.154), Vector3(-0, 0, 355.874)};
        {{0, 51, 52, 53}, Vector3(2323.849, 136.249, 28.442), Vector3(-0, 0, 269.281)};
        {{0, 51, 52, 53}, Vector3(2462.857, 134.778, 27.676), Vector3(-0, 0, 179.52)};
        {{0, 51, 52, 53}, Vector3(2488.551, 11.762, 28.442), Vector3(-0, 0, 180.727)};
        {{0, 51, 52, 53}, Vector3(2013.921, 775.193, 11.461), Vector3(-0, 0, 178.263)};
        {{0, 51, 52, 53}, Vector3(2205.751, 736.636, 11.468), Vector3(-0, 0, 178.448)};
        {{0, 51, 52, 53}, Vector3(2123.375, 651.316, 11.461), Vector3(-0, 0, 4.055)};
        {{0, 51, 52, 53}, Vector3(1035.004, -813.112, 101.852), Vector3(-0, 0, 20.143)};
    };

    requestProducts = {
        ['foods'] = {
            ['PIZZA DE PEPERONI PEQUEÑA'] = 25,
            ['PIZZA DE PEPERONI GRANDE'] = 50,
            ['PIZZA DE POLLO PEQUEÑO'] = 25,
            ['PIZZA GRANDE DE POLLO'] = 50,
            ['XENSALADA'] = 20,
            ['XTOCINO'] = 30,
            ['XTUDO'] = 30,
            ['Xarena'] = 50,
            ['CAJA DE COMIDA GRANDE'] = 50,
            ['CAJA DE COMIDA MEDIANA'] = 40,
            ['CAJA DE COMIDA PEQUEÑA'] = 30,
        };

        ['drinks'] = {
            ['COCA COLA 1.5L'] = 8,
            ['COCA COLA 2L'] = 10,
            ['MINERAL 1.5L'] = 7,
            ['MINERAL 2L'] = 9,
            ['KUAT 2L'] = 9,
            ['FANTA NARANJA 2L'] = 10,
            ['LATA FANTA UVA 2L'] = 5,
            ['SPRITE 1.5L'] = 7,
            ['BEBIDA ENERGETICA 1.5L'] = 15,
            ['JUGO DE NARANJA 1.5L'] = 15,
        };
    },
}

function addNotification(player, type, message)
    if isElement(player) and type and message then
        local types = {
            ['success'] = 'success',
            ['erro'] = 'error',
            ['info'] = 'info'
        }
        if types[type] then
            exports['FR_DxMessages']:addBox(player, message, types[type])
        end
    end
end

function giveMoneyForPlayer(player, quanty)
    if (isElement(player) and getElementType(player) == 'player' and tonumber(quanty)) then
        exports.global:giveMoney(player, quanty)
    end
end

function createCustomMarker(pos)
    return exports["labz_marker"]:createMarker("jobs", Vector3 {pos.x, pos.y, (pos.z - 1)})
    --return createMarker(pos.x, pos.y, (pos.z - 1), 'cylinder', 1.2, 255, 255, 255, 50)
end