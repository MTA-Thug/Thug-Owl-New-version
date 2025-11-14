texShader44 = dxCreateShader ( "shader/texreplace.fx" )

replacements = {}
replacements[1] = {filename = "files/justpizzas1.png", toreplace = "homies_1"}
replacements[2] = {filename = "files/justpizzas2.png", toreplace = "diderSachs01"}
replacements[3] = {filename = "files/pdbill.png", toreplace = "hardon_1"}
replacements[4] = {filename = "files/alpha.png", toreplace = "ganggraf03_la"}

for i=1,#replacements do
	local shader = dxCreateTexture(replacements[i].filename)
	dxSetShaderValue(texShader44, "gTexture", shader)
	engineApplyShaderToWorldTexture(texShader44,replacements[i].toreplace)
end

billboard1 = dxCreateShader("shader/texreplace.fx" )
shader = dxCreateTexture("files/justpizzas1.png")
dxSetShaderValue(billboard1, "gTexture", shader)
engineApplyShaderToWorldTexture(billboard1, "homies_1")

billboard1 = dxCreateShader("shader/texreplace.fx" )
shader = dxCreateTexture("files/justpizzas2.png")
dxSetShaderValue(billboard1, "gTexture", shader)
engineApplyShaderToWorldTexture(billboard1, "diderSachs01")

billboard1 = dxCreateShader("shader/texreplace.fx" )
shader = dxCreateTexture("files/pdbill.png")
dxSetShaderValue(billboard1, "gTexture", shader)
engineApplyShaderToWorldTexture(billboard1, "hardon_1")

billboard1 = dxCreateShader("shader/texreplace.fx" )
shader = dxCreateTexture("files/pdbill.png")
dxSetShaderValue(billboard1, "gTexture", shader)
engineApplyShaderToWorldTexture(billboard1, "homies_2")

billboard1 = dxCreateShader("shader/texreplace.fx" )
shader = dxCreateTexture("files/alpha.png")
dxSetShaderValue(billboard1, "gTexture", shader)
engineApplyShaderToWorldTexture(billboard1, "ganggraf03_la")