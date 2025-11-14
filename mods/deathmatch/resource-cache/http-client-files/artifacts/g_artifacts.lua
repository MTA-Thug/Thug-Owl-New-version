-- Script: artifacts
-- Description: Handles artifacts (things players can wear that are not clothes)
-- Client and Server
-- Created by Exciter for Owl Gaming, 15.05.2014 (DD/MM/YYYY)
-- Thanks to TMTMTL, iG Scripting Team and RPP Scripting Team for their base work.
-- License: BSD

g_artifacts = {
	--[ID] = {model, bone, x, y, z, rx, ry, rz, scale, doublesided, texture},
	["helmet"]			= {50026, 8, -0.01, -0.06, 0, 0, -90, 70, 1, false},
	["gasmask"]			= {50025, 8,  0, 0, 0, 0, 0, 0, 1, false},
	["rod"]				= {50028, 24, 0.06, 0.037, -0.15, 180, 0, 0, 2, false}, 
	["dufflebag"]		= {50023, 3, 0.1, -0.175, 0, 0, 90, 0, 1, true}, 
	["briefcase"]		= {1210, 24, 0.25, 0.1, 0, 0, -90, 0, 1, false}, 
	["backpack"]		= {3026, 3, -0.15, -0.1, 0, 0, 0, 0, 1, true}, 
	["medicbag"]		= {3915, 3, 0.1, -0.175, 0, 0, 90, 0, 1, true, {"hoodyabase5", ":artifacts/textures/medicbag.png"} }, --texname,texurl
	["bikerhelmet"]		= {50022, 8, -0.03, -0.08, 0, 0, -90, 90, 1, false}, 
	["fullfacehelmet"]	= {50024, 8, -0.03, -0.06, 0, 0, -90, 60, 1, false}, 
	
	["kevlar"]			= {50027, 3,0,0.025,0.075,0,270,0,1.125,true}, -- needs updating
	["christmashat"]	= {954,8, -0.02, -0.1, 0, 0, -90, 20, 1.25}, -- needs updating
	["shield"]			= {1631,4,0,0.1,-0.3,270,0,0,1,false}, -- needs updating
	
	["surfboard"]		= {2406,24,0,0.05,-0.1,0,0,0,1,false},
}

ART_MODEL = 1
ART_BONE = 2
ART_X = 3
ART_Y = 4
ART_Z = 5
ART_RX = 6
ART_RY = 7
ART_RZ = 8
ART_SCALE = 9
ART_DOUBLESIDED = 10
ART_TEXTURE = 11

g_artifacts_mes = {
	--[ID] = {takeOn, takeOff} NOTE! Most items already output a /me in item-system, thus won't need to be added here
	--["helmet"]		= {"puts a helmet over their head.", "takes their helmet off."},
	--["gasmask"]		= {"slides a gasmask over their face.", "pulls a gasmask off their face."},
	--["kevlar"]		= {"puts on a kevlar.", "takes off a kevlar."},
	--["rod"]			= {"takes out a rod.", "removes a rod."},
--	["dufflebag"]		= {"puts a helmet over their head.", "takes their helmet off."},
--	["briefcase"]		= {"puts a helmet over their head.", "takes their helmet off."},
--	["backpack"]		= {"puts a helmet over their head.", "takes their helmet off."},
}

function getArtifacts() --may be useful as an exported function to let other scripts get the table of possible artifacts
	return g_artifacts
end

g_skinSpecifics = { --as skins differ, some skins may need different offsets than most others, thus this allows setting special skin-specific properties for artifacts
--["artifact"] = { }
	["helmet"] = {
	
	},
	["bikerhelmet"] = {

	},
	["fullfacehelmet"] = {

	},
}

function getSkinSpecificArtifactData(artifact, skin)
	--outputDebugString("getSkinSpecificArtifactData")
	if g_skinSpecifics[artifact] then
		--outputDebugString("check 1")
		if g_skinSpecifics[artifact][skin] then
			--outputDebugString("check 2")
			local data = {}
			for k,v in ipairs(g_skinSpecifics[artifact][skin]) do
				--outputDebugString("k="..tostring(k))
				local value
				if(v == nil) then
					value = g_artifacts[artifact][k]
					--outputDebugString("value["..tostring(k).."]="..tostring(value))
				else
					value = v
					--outputDebugString("v["..tostring(k).."]="..tostring(v))
				end
				table.insert(data, value)
			end
			return data
		end
	end
	return false
end