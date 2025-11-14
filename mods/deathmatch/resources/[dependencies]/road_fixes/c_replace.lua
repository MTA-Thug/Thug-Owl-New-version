-- Nando
-- 27/12/2022

local REPLACE_LIST = {
    { model_id = 4831, list = { "models/roads/airpurt2_las.dff", "models/roads/airpurt2_las.col" }},
    { model_id = 5021, list = { "models/roads/LAroadsbrk_05_LAs.col" }},
    { model_id = 6118, list = { "models/roads/lawroads_law01.dff", "models/roads/lawroads_law01.col" }},
    { model_id = 4107, list = { "models/roads/roads01_lan.dff" }},
    { model_id = 5036, list = { "models/roads/BTOLAND1ct_LAS.dff", "models/roads/BTOLAND1ct_LAS.col" }},
    --{ model_id = 4848, list = { "models/roads/road05_lan2.dff" }},
    { model_id = 4108, list = { "models/roads/Roads01b_LAn.dff", "models/roads/Roads01b_LAn.col" }},
    { model_id = 6127, list = { "models/roads/lawroads_law21.dff", "models/roads/lawroads_law21.col" }},
    { model_id = 4182, list = { "models/roads/Roads22_LAn.txd", "models/roads/Roads22_LAn.dff", "models/roads/Roads22_LAn.col" }},
    { model_id = 6046, list = { "models/roads/hedge01_law.dff", "models/roads/hedge01_law.col" }},
    { model_id = 6309, list = { "models/roads/Roads29_LAw2.dff", "models/roads/Roads29_LAw2.col" }},
    { model_id = 5124, list = { "models/roads/NWCSTRD2_las2.dff", "models/roads/NWCSTRD2_las2.col" }},
    { model_id = 6508, list = { "models/roads/Roads10_LAw2.dff" }},
    { model_id = 6310, list = { "models/roads/Roads08_LAw2.dff", "models/roads/Roads08_LAw2.col" }},
    { model_id = 6035, list = { "models/roads/lawroads_law12.txd", "models/roads/lawroads_law12.dff", "models/roads/lawroads_law12.col" }},
    { model_id = 6122, list = { "models/roads/lawroads_law16.dff", "models/roads/lawroads_law16.col" }},
    { model_id = 5799, list = { "models/roads/road_lawn29.dff" }},
    { model_id = 5750, list = { "models/roads/road_lawn11.dff" }},
    { model_id = 4846, list = { "models/roads/LAcityped1_LAs.dff", "models/roads/LAcityped1_LAs.col" }},
    { model_id = 6116, list = { "models/roads/lawroads_law10.dff", "models/roads/lawroads_law10.col" }},
}

-- The reason it's like this is because I converted from another script that would insert this data into DB
local ADDITIONAL_MAPPING = {
    
    -- ROADS [27/12/2022] .......................................................................................................... START
    { "removal", nil, nil, nil, nil, nil, nil, nil, 6.6149273, 1226, nil, nil, 0, nil, 1771.0206, -2189.1726, 12.96098, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 917.46149, -1780.6136, 12.94914, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 2273.8445, -2290.0493, 13.27091, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 1053.0665, -1842.644, 12.98758, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 1019.9224, -1804.0781, 13.21368, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 445.9364, -1711.9778, 9.8662, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 1304.8682, -1702.6146, 12.6445, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 1304.8722, -1562.552, 13.04955, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 8.8853035, 1290, nil, nil, 0, nil, 1304.8298, -1582.0677, 12.97443, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 6, 1290, nil, nil, 0, nil, 1176.99, -1732.7822, 13.487, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 142.47179, 4831, nil, nil, 0, nil, 1756.0859, -2286.5, 16.39844, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 142.47179, 4950, nil, nil, 0, nil, 1756.0859, -2286.5, 16.39844, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 147.6082, 4846, nil, nil, 0, nil, 1827.1328, -2158.8594, 14.51563, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 147.6082, 4953, nil, nil, 0, nil, 1827.1328, -2158.8594, 14.51563, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 162.15332, 6122, nil, nil, 0, nil, 798.09375, -1763.1016, 12.69531, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 162.15332, 6182, nil, nil, 0, nil, 798.09375, -1763.1016, 12.69531, nil, nil, nil },
    { "removal", nil, nil, nil, nil, nil, nil, nil, 150, 6253, nil, nil, 0, nil, 1306.2021484375, -1618.8935546875, 13.54, nil, nil, nil },

    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1290, 0, nil, 0, 0, 2264.9004, -2299.2998, 18.6, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 4831, 0, nil, 0, 0, 1756.0898, -2286.5, 16.3984, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 4846, 0, nil, 0, 0, 1827.1299, -2158.8604, 14.5156, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1226, 0, nil, 0, 0, 1777, -2181.2, 16.4, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1226, 0, nil, 0, 0, 1762.5, -2181, 16.4, 0, 0, 180 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 6122, 0, nil, 0, 0, 798.08984, -1763.0996, 12.6953, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1290, 0, nil, 0, 0, 1047.9, -1828, 18.6, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1290, 0, nil, 0, 0, 442.5, -1711.4004, 15.4, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1290, 0, nil, 0, 0, 1305.2, -1560, 18.6, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 13752, 0, nil, 0, 0, 1210.7, -625.62, 78.7109, 0, 0, 10.448 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 1290, 0, nil, 0, 0, 1177.433, -1730.8994, 18.5, 0, 0, 0 },

    -- LODs
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 4831, 1, nil, 0, 0, 1756.0898, -2286.5, 16.3984, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 4846, 1, nil, 0, 0, 1827.1299, -2158.8604, 14.5156, 0, 0, 0 },
    { "object", 1, 0, 1, 0, 1, 255, nil, nil, 6122, 1, nil, 0, 0, 798.08984, -1763.0996, 12.6953, 0, 0, 0 },
    -- ........................................................................................................................................... END
}

-- newmodels IDs SUPPORTED
function createObjectNew(id,x,y,z,rx,ry,rz, isLOD)
	local baseModel
	local isCustom, mod = exports.newmodels:isCustomModID(id)
	if isCustom then
		baseModel = mod.base_id
	else
		baseModel = id
	end
	local object = createObject(baseModel,x,y,z,rx,ry,rz, isLOD)
	if not object then return end
	if isCustom then
		setElementData(object, "objectID", id)
	end
	return object
end

function loadAdditionalMapping()
    for k, content in ipairs(ADDITIONAL_MAPPING) do
        local t, collisions, breakable, frozen, doublesided, scale, alpha, distance, radius, model, isLod, textures, interior, dimension, x,y,z,rx,ry,rz = unpack(content)
        if t == "object" then
            local obj = createObjectNew(model, x, y, z, rx, ry, rz, isLod==1)
            if obj then
                setElementCollisionsEnabled(obj, collisions == 1)
                setObjectBreakable(obj, breakable == 1)
                setElementFrozen(obj, frozen == 1)
                setElementDoubleSided(obj, doublesided == 1)
                setObjectScale(obj, scale or 1)
                setElementAlpha(obj, alpha or 255)
                setElementInterior(obj, interior or 0)
                setElementDimension(obj, dimension or 0)

                if distance then
                    engineSetModelLODDistance(model, distance)
                end

                -- Todo textures support if needed
            else
                outputDebugString("[replace_models] OBJ - Failed to create object " .. model, 1)
            end
        elseif t == "removal" then
            local custom, mod, mt = exports.newmodels:isCustomModID(model)
            if custom then
                outputDebugString("[replace_models] REM - Invalid default model ID "..model, 1)
            else
                removeWorldModel(model, radius, x,y,z, interior)
            end
        end
    end
end

local cache = {
    txd = {},
    dff = {},
    col = {}
}

function replaceWorldModel(id, list)
    if not id or not list then
        return false, "Invalid arguments"
    end

    local txdpath, dffpath, colpath
    for k, v in ipairs(list) do
        if string.find(v, ".txd") then
            txdpath = v
        elseif string.find(v, ".dff") then
            dffpath = v
        elseif string.find(v, ".col") then
            colpath = v
        end
    end
    
    if txdpath then
        if not cache.txd[txdpath] then
            local txd = engineLoadTXD(txdpath)
            if not txd then
                return false, "Failed to load TXD"
            end
            cache.txd[txdpath] = txd
        end
        if not engineImportTXD(cache.txd[txdpath], id) then
            return false, "Failed to import TXD"
        end
    end

    if dffpath then
        if not cache.dff[dffpath] then
            local dff = engineLoadDFF(dffpath)
            if not dff then
                return false, "Failed to load DFF"
            end
            cache.dff[dffpath] = dff
        end
        if not engineReplaceModel(cache.dff[dffpath], id) then
            return false, "Failed to replace model"
        end
    end

    if colpath then
        if not cache.col[colpath] then
            local col = engineLoadCOL(colpath)
            if not col then
                return false, "Failed to load COL"
            end
            cache.col[colpath] = col
        end
        if not engineReplaceCOL(cache.col[colpath], id) then
            return false, "Failed to replace COL"
        end
    end

    return true
end

function replaceWorldModels()

    loadAdditionalMapping()

    for k, v in ipairs(REPLACE_LIST) do

        -- TEMP: so you can add to meta.xml :D
        -- for k2, v2 in ipairs(v.list) do
        --     outputConsole('<file src="'..v2..'"/>')
        -- end

        local result, reason = replaceWorldModel(v.model_id, v.list)
        if not result then
            outputDebugString("[replace_models] Failed to replace model " .. v.model_id .. " (" .. reason .. ")", 1)
        -- else
            -- outputDebugString("[replace_models] Replaced model " .. v.model_id .. " with " .. table.concat(v.list, ", "), 3)
        end
    end

end
addEventHandler("onClientResourceStart", resourceRoot, replaceWorldModels)