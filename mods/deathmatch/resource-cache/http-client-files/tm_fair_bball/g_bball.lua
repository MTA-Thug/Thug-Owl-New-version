function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

amountOfBalls = 5
local currencyCharacter = exports["global"]:getCurrencyCharacter()
machineNameText = "Juego de Baloncesto"
yesText = "Sí"
noText = "No"
insertMoney = "Inserta "..currencyCharacter.."1 para jugar al juego de baloncesto."
dontHaveMoney = "¡No tienes "..currencyCharacter.."1!"
weaponText = "¡No puedes usar esto mientras tienes un arma equipada!"
resettingText = "¡Esta máquina se está reiniciando!"
inUseText = "¡Esta máquina está actualmente en uso!"
amePlayText = "inserta "..currencyCharacter.."1 en el juego de baloncesto."
