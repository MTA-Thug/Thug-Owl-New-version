--[[
    health-addon | An injury system that affects the conditions of a player
    Copyright © 2014 Mittell Buurman (http://prospect-gaming.com)

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <http://www.gnu.org/licenses/>.
]]
local sub = string.sub
local match = string.match
local len = string.len
local random = math.random

_G["BODY"] = {"", "cabeza", "torso", "abdomen", "brazo_izq", "brazo_der", "mano_izq", "mano_der", "ingle", "pierna_izq", "pierna_der", "pie_izq", "pie_der"}
list_body_injury= {
	--<flags de lesiones> <exclusión de tratamiento>
	cabeza =	{"abcdefghijklmnoABCDEFGHIJKMNOPQRSTUVWXYZp", "t"},
	torso = {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", "tz"},
	abdomen = {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", "tz"},
	brazo_izq = {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", "t"},
	brazo_der = {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", "t"},
	mano_izq= {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", "t"},
	mano_der= {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", "t"},
	ingle= {"abcdehijklmnoABCDEFGMNOPQRSTUVWXYZp", "tz"},
	pierna_izq= {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", ""},
	pierna_der= {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", ""},
	pie_izq= {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", ""},
	pie_der= {"abcdefghijklmnoABCDEFGMNOPQRSTUVWXYZp", ""}
}
local flags = "abcdefghijklmnorstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZp"
--LESIONES GLOBAL
_G['list_flags']={
-- <nombre>, <tratamiento>
a={"Hinchazón mayor", "rsuy", 75},
b={"Hinchazón menor", "rsuy", 50},
c={"Tejido roto", "rw", 30},
--FLAGS DE LESIONES EXTERNAS
d={"Perdido", "rxy", 750},
e={"Deteriorado", "x", 100},
--FLAGS DE LESIONES INTERNAS
f={"Fractura superpuesta", "rxz", 120},
g={"Fractura compuesta", "rxz", 200},
h={"Tendón desgarrado", "w", 120},
i={"Esguince de tendón", "y", 75},
j={"Moretón en tendón", "y", 25},
k={"Músculo desgarrado", "w", 270},
l={"Esguince muscular", "y", 120},
m={"Moretón muscular", "y", 50},
n={"Daño en arteria", "w", 320},
o={"Daño mayor en arteria", "r", 620},
-- FLAGS DE TRATAMIENTO
r={"Se requiere cirugía", "", 80},
s={"Se requiere medicina", "", 60},
t={"Se requiere muleta", "", 30},
u={"Solicitud de diagnóstico", "", 25},
v={"Solicitud de limpieza", "", 25},
w={"Solicitud de sutura", "", 70},
x={"Solicitud de ajuste", "", 50},
y={"Solicitud de vendaje", "", 20},
z={"Solicitud de inmovilización", "", 90},
--FLAGS DE sintomas GLOBAL
A={"Sangrado", "y", 0},
B={"Sangrado abundante", "y", 0},
C={"Pérdida severa de sangre", "sy", 0},
D={"Dolor leve", "s", 0},
E={"Dolor moderado", "s", 0},
F={"Dolor extremo", "s", 0},
--FLAGS DE sintomas EXTERNOS
G={"Infección", "rs", 40},
H={"Fiebre grave", "s", 40},
I={"Fiebre moderada", "s", 30},
J={"Fiebre leve", "s", 20},
K={"Mareado", "s", 20},
L={"Aturdido", "s", 20},
M={"Sobrecargado", "y", 0},
N={"Exhausto", "y", 10},
O={"Cansado", "y", 0},
P={"Desmayado", "sy", 0},
Q={"Paralizado", "rsz", 30},
R={"Parcialmente paralizado", "rs", 15},
S={"Lento", "s", 20},
T={"Completamente entumecido", "r", 15},
U={"Parcialmente entumecido", "r", 10},
V={"Levemente entumecido", "s", 5},

--FLAGS DE sintomas INTERNOS
W={"Función perdida", "r", 50},
X={"Función deteriorada", "rz", 30},
Y={"Derramado", "rw", 50},
Z={"Daño en nervio motor", "rs", 100},
p={"Daño en nervio sensorial", "rs", 150}
}

_G['EXT_LIST_MAIN']={
	lesiones = "abcde",
	sintomas = "ABCDEFGHIJKLMNOPQRSTUV"
}

_G['INT_LIST_MAIN']={
	lesiones = "abcfghijklmno",
	sintomas = "ABCDEFGWXYZp"
}

--ROMPIMIENTO
BL_GUARANTEE = "aD"
BL_LIGHT= "bAE"
BL_LIGHT_EXT ="KLMOPRSV"
BL_LIGHT_INT ="fgilpEXZ"

BL_HEAVY= "acepAEFZWX"
BL_HEAVY_EXT="FKLNPQT"
BL_HEAVY_INT="ghjm"
--AFILADO
SH_GUARANTEE = "cAD"
SH_LIGHT= "E"
SH_LIGHT_INT="hknpGJXZ"
SH_LIGHT_EXT="eIJSV"

SH_HEAVY= "ABGEF"
SH_HEAVY_INT="hknoCWXY"
SH_HEAVY_EXT="deHIPQTU"

function flag_string_add(theString, theChar)
	local length = len(theString)
	for i=1, length do
		local subChar = sub(theString, i, i)
		local check = match(subChar, theChar)
		if check then
			return false
		end
	end
	return theChar
end

function flag_guarantee (weap)
	if weap == 'blunt' then
		return BL_GUARANTEE
	elseif weap == 'sharp' then
		return SH_GUARANTEE
	end
end
function get_weapon_damage(weap, dmg)
	if weap == 'blunt' and dmg == 'light' then
		return BL_LIGHT
	elseif weap == 'blunt' and dmg == 'heavy' then
		return BL_HEAVY
	elseif weap == 'sharp' and dmg == 'light' then
		return SH_LIGHT
	elseif weap == 'sharp' and dmg == 'heavy' then
		return SH_HEAVY
	end
end

function flag_body_damage(body, wpn, dmg, dice)
	local part = list_body_injury[body][1]
	local flag = ""
	
	if wpn == 'blunt' then
		if dmg == 'light' then
			if dice <= 5 then
				flag = BL_LIGHT_EXT
			elseif dice >= 6 then
				flag = BL_LIGHT_INT
			end
		elseif dmg=='heavy' then
			if dice <= 5 then
				flag = BL_HEAVY_EXT
			elseif dice >= 6 then
				flag = BL_HEAVY_INT
			end
		end
	elseif wpn == 'sharp' then
		if dmg == 'light' then
			if dice <= 5 then
				flag = SH_LIGHT_EXT
			elseif dice >= 6 then
				flag = SH_LIGHT_INT
			end
		elseif dmg=='heavy' then
			if dice <= 5 then
				flag = SH_HEAVY_EXT
			elseif dice >= 6 then
				flag = SH_HEAVY_INT
			end
		end
	end
	local length = len(flag)
	local rnd = random(1, length)
	local char = sub(flag, rnd, rnd)
	return char
end

--¿Deberíamos estar creando funciones funcionales mejor y más genéricas?
--Sí ... sí deberíamos

function tbl_index_getValue(name, num)
	if _G[name] then
		if _G[name][num] then
			return _G[name][num]
		else
			outputDebugString("[ERROR]: Índice Especificado "..num.." no encontrado en la tabla: "..name)
			return false
		end
	else
		outputDebugString("[ERROR]: Tabla: "..name.." no existe")
		return false
	end
end

function tbl_getIndex(name, num)
	if _G[name] then
		if num then
			return num
		else
			outputDebugString("[ERROR]: Índice Especificado "..num.." no encontrado en la tabla: "..name)
			return false
		end
	else
		outputDebugString("[ERROR]: Tabla: "..name.." no existe")
		return false
	end
end

--manejadores de tratamiento
function get_treatFlags(char)
	if _G['list_flags'][char] then
		return _G['list_flags'][char][2]
	end
end

function list_treatments(char)
	if char then
		local flag = get_treatFlags(char)
		if flag then
			local length = len(flag)
			local cache = {}
			for i=1, length do
				local check = sub(flag, i, i)
				local result = tbl_index_getValue('list_flags', check)
				if result then
					table.insert(cache, flag)
				end
			end
			return cache
		end
	end
end

function cl_getInfo(dbid)
	local int, ext = getInfo(dbid)
	return int, ext
end
