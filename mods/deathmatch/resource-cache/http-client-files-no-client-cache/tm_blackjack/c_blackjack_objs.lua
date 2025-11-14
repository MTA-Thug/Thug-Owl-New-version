-- card textures
local blackjackTextures = {}

function loadblackjackTextures()
	local cards = {
{name="As de Espadas"},
{name="Rey de Espadas"},
{name="Reina de Espadas"},
{name="Sota de Espadas"},
{name="10 de Espadas"},
{name="9 de Espadas"},
{name="8 de Espadas"},
{name="7 de Espadas"},
{name="6 de Espadas"},
{name="5 de Espadas"},
{name="4 de Espadas"},
{name="3 de Espadas"},
{name="2 de Espadas"},
{name="As de Diamantes"},
{name="Rey de Diamantes"},
{name="Reina de Diamantes"},
{name="Sota de Diamantes"},
{name="10 de Diamantes"},
{name="9 de Diamantes"},
{name="8 de Diamantes"},
{name="7 de Diamantes"},
{name="6 de Diamantes"},
{name="5 de Diamantes"},
{name="4 de Diamantes"},
{name="3 de Diamantes"},
{name="2 de Diamantes"},
{name="As de Corazones"},
{name="Rey de Corazones"},
{name="Reina de Corazones"},
{name="Sota de Corazones"},
{name="10 de Corazones"},
{name="9 de Corazones"},
{name="8 de Corazones"},
{name="7 de Corazones"},
{name="6 de Corazones"},
{name="5 de Corazones"},
{name="4 de Corazones"},
{name="3 de Corazones"},
{name="2 de Corazones"},
{name="As de Treboles"},
{name="Rey de Treboles"},
{name="Reina de Treboles"},
{name="Sota de Treboles"},
{name="10 de Treboles"},
{name="9 de Treboles"},
{name="8 de Treboles"},
{name="7 de Treboles"},
{name="6 de Treboles"},
{name="5 de Treboles"},
{name="4 de Treboles"},
{name="3 de Treboles"},
{name="2 de Treboles"},
		{name="back"},
		
		--level 3 table
		{name="table3tex1"},
		{name="table3tex2"},
		{name="table3tex3"},
		
		--lavel 2 table
		{name="table2tex3"},
	}
	
	--setTimer(function()
		for k, v in pairs(cards) do
			if string.find(v.name, "table") then
				blackjackTextures[v.name] = {tex=dxCreateTexture("files/images/"..v.name..".png"), shader=dxCreateShader("shader.fx")}
				dxSetShaderValue(blackjackTextures[v.name].shader, "gTexture", blackjackTextures[v.name].tex)
			else
				local safeName = string.lower((v.name):gsub(" ", "_"))
				blackjackTextures[safeName] = {tex=dxCreateTexture("files/images/"..safeName..".png"), shader=dxCreateShader("shader.fx")}
				dxSetShaderValue(blackjackTextures[safeName].shader, "gTexture", blackjackTextures[safeName].tex)
			end
		end
	--end, 2000, 1) -- not sure we need to time it anymore?
end
addEventHandler("onClientResourceStart", resourceRoot, loadblackjackTextures)

local loadedBlackjackTable = {
	id = false,
	objs = {
		playercards = {},
		dealercards = {},
	},
}

function receiveBlackjackTableContents(theTable, tableData)
	if theTable and tableData then
		clearBlackjackTableContents()
	
		loadedBlackjackTable.id = tableData.id

		for i=1, 3 do
			if tableData["playerscards"][i] and tableData["players"][i] then
				for k, v in pairs(tableData["playerscards"][i]) do
					if not loadedBlackjackTable["objs"]["playercards"][i] then loadedBlackjackTable["objs"]["playercards"][i] = {} end
					
					local newCardID = #loadedBlackjackTable["objs"]["playercards"][i]+1
					local x, y, z = getPositionFromElementOffset(tableData["players"][i], -0.35+(newCardID*0.1), 0.65, -0.67)
					local _, _, rz = getElementRotation(tableData["players"][i])
					loadedBlackjackTable["objs"]["playercards"][i][newCardID] = createObject(2687, x, y, z, -90, 0, rz)
					setObjectScale(loadedBlackjackTable["objs"]["playercards"][i][newCardID], 0.25)
					setElementInterior(loadedBlackjackTable["objs"]["playercards"][i][newCardID], getElementInterior(theTable))
					setElementDimension(loadedBlackjackTable["objs"]["playercards"][i][newCardID], getElementDimension(theTable))
					
					local safeName = string.lower((v.name):gsub(" ", "_"))
					engineApplyShaderToWorldTexture(blackjackTextures[safeName].shader, "CJ_CERT_3", loadedBlackjackTable["objs"]["playercards"][i][newCardID])
				end
			end
		end
		
		if tableData["dealercards"] then
			for k, v in pairs(tableData["dealercards"]) do
				if not loadedBlackjackTable["objs"]["dealercards"] then loadedBlackjackTable["objs"]["dealercards"] = {} end
				
				local newCardID = #loadedBlackjackTable["objs"]["dealercards"]+1
				local _, _, rz = getElementRotation(tableData["dealer"])
				loadedBlackjackTable["objs"]["dealercards"][newCardID] = createObject(2687, 0, 0, 0)
				setObjectScale(loadedBlackjackTable["objs"]["dealercards"][newCardID], 0.25)
				setElementInterior(loadedBlackjackTable["objs"]["dealercards"][newCardID], getElementInterior(theTable))
				setElementDimension(loadedBlackjackTable["objs"]["dealercards"][newCardID], getElementDimension(theTable))
				attachElements(loadedBlackjackTable["objs"]["dealercards"][newCardID], theTable, -0.3+(newCardID*0.1), -0.6, 0.02, -90, 0, 180)

				local safeName = string.lower((v.name):gsub(" ", "_"))
				if v.hidden then
					engineApplyShaderToWorldTexture(blackjackTextures["back"].shader, "CJ_CERT_3", loadedBlackjackTable["objs"]["dealercards"][newCardID])
				else
					engineApplyShaderToWorldTexture(blackjackTextures[safeName].shader, "CJ_CERT_3", loadedBlackjackTable["objs"]["dealercards"][newCardID])
				end
			end
		end
	end
end
addEvent("receiveBlackjackTableContentsEv", true)
addEventHandler("receiveBlackjackTableContentsEv", root, receiveBlackjackTableContents)

function clearBlackjackTableContents()
	if loadedBlackjackTable and loadedBlackjackTable.id then
		for i=1, 3 do 
			if loadedBlackjackTable.objs.playercards[i] then
				for k, v in pairs(loadedBlackjackTable.objs.playercards[i]) do
					destroyElement(v)
				end
			end
			loadedBlackjackTable.objs.playercards[i] = nil
		end
		
		for k, v in pairs(loadedBlackjackTable["objs"]["dealercards"]) do
			destroyElement(v)
		end
		loadedBlackjackTable.objs.dealercards = {}
		
		return true
	end
end
addEvent("clearBlackjackTableContentsEv", true)
addEventHandler("clearBlackjackTableContentsEv", root, clearBlackjackTableContents)

addEventHandler( "onClientElementStreamIn", resourceRoot,
    function ()
        if getElementType( source ) == "object" and getElementModel(source) == 2188 then
			local tableLevel = getElementData(source, "blackjack:level")
			if tableLevel then
				if tableLevel == 3 then
					engineApplyShaderToWorldTexture(blackjackTextures["table3tex1"].shader, "roulette_6_256", source)
					engineApplyShaderToWorldTexture(blackjackTextures["table3tex3"].shader, "roulette_4_256", source)
					engineApplyShaderToWorldTexture(blackjackTextures["table3tex2"].shader, "roulette_wood", source)
				elseif tableLevel == 2 then
					engineApplyShaderToWorldTexture(blackjackTextures["table2tex3"].shader, "roulette_4_256", source)
				end
			end
        end
    end
)