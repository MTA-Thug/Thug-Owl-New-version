local MARKER_VIEW_DISTANCE = 15

-- Nando: When reconning someone, the admin's position should be the reconned player's position
local getElementPosition_ = getElementPosition
function getElementPosition(player)
	if player == localPlayer and getElementData(player, "reconx") then
		local cameraTarget = getCameraTarget()
		return getElementPosition_(cameraTarget)
	else
		return getElementPosition_(player)
	end
end

function objectNeverBreak() -- tm 1/7/23
	if getElementType(source) == "object" and isObjectBreakable(source) then
		setObjectBreakable(source, false)
	end
end
addEventHandler("onClientElementStreamIn", resourceRoot, objectNeverBreak)

-- Interior Markers & Descriptions
-- by Nando
-- 25/12/2022

function isHudDisabled()
	return getElementData(localPlayer, "hud:disabled") or false
end

local descShowing = false
--[[function toggleInteriorDescriptions(key, state)
    if state == "down" then
        descShowing = true
    elseif state == "up" then
		descShowing = false
    end
end
bindKey("lalt", "both", toggleInteriorDescriptions)]]

local sX, sY = guiGetScreenSize ()

local paths = {
	arrow = "img/adown.png",
	car = "img/car.png",
	cross = "img/cross.png",
	shop="img/shop.png",
	house="img/house.png",
	rent="img/rent.png",
	garage="img/garage.png",
	business="img/business.png",
}

local image = {
	size = 55,

	off = 0.2,
	alpha = 200,
}

local mtypes = {
	['normal'] = {
		rgb = {255,255,255},
		img = paths.arrow,
	},
	['car'] = {
		rgb = {255,255,255},
		img = paths.car,
	},
	['garage'] = {
		rgb = {255,255,255},
		img = paths.garage,
	},
	['disabled'] = {
		rgb = {255,0,0},
		img = paths.cross,
	},
	['bizfs'] = {
		rgb = {0, 208, 255},
		img = paths.shop,
	},
	['resfs'] = {
		rgb = {0,255,0},
		img = paths.house,
	},
	['rent'] = {
		rgb = {255,255,0},
		img = paths.rent,
	},
	['business'] = {
		rgb = {128,212,111},
		img = paths.business,
	},
}

function drawInteriorMarkers()
	for name, path in pairs(paths) do
		if not fileExists(path) then
			outputDebugString("Interior-system: ERROR loading a marker image", 1)
			removeEventHandler ("onClientRender", root, drawInteriorMarkers)
			return
		end
	end

    if isHudDisabled() then
        return
    end

    local r,g,b = 100, 100, 100

    local px,py,pz = getElementPosition(localPlayer)
    local int,dim = getElementInterior(localPlayer), getElementDimension(localPlayer)
    local lx, ly, lz = getCameraMatrix()

	local markers = getElementsWithinRange(px,py,pz, MARKER_VIEW_DISTANCE, "colshape") or {}
    for k, shape in ipairs(markers) do
        if isElement(shape) then
            local i,d = getElementInterior(shape), getElementDimension(shape)
            if d == dim and i == int then
                local parent = getElementParent(shape)
                if parent then
                    local et = getElementType(parent)
                    if et == "interior" or et == "elevator" or et == "vehicle" or et == "business" then
                        local x,y,z = getElementPosition(shape)

						if not descShowing then
							-- Show only marker

							local collision, cx, cy, cz = processLineOfSight(lx, ly, lz, x,y,z+image.off,
								true, true, true, true, false, false, true, false)

							if not collision then

								local onScreenX, onScreenY, distance = getScreenFromWorldPosition(x,y,z+image.off)
								if onScreenX and onScreenY then
									local mtype = getElementData(shape, "intmarker:type")
									if mtype then
										mtype = mtypes[mtype]
										if mtype then

											local col = {r,g,b}
											local col_ = mtype.rgb
											if col_ then
												col = {col_[1],col_[2], col_[3]}
											end
											col = tocolor(col[1], col[2], col[3], image.alpha)

											local path = mtype.img


											local width,height = image.size, image.size
											local factor = 1/distance * 6
											width,height = width * factor, height * factor

											local ix, iy = onScreenX - width/2, onScreenY - height/2

											dxDrawImage(ix,iy, width,height, path, 0, 0, 0, col)
										end
									end
								end
							end
						end
                    end
                end
            end
        end
    end
end
addEventHandler ("onClientRender", root, drawInteriorMarkers)


--[[

	processLineOfSight (

		float startX, float startY, float startZ,
		float endX, float endY, float endZ,
		[ bool checkBuildings = true,
		bool checkVehicles = true,
		bool checkPlayers = true,
		bool checkObjects = true,
		bool checkDummies = true,
		bool seeThroughStuff = false,
		bool ignoreSomeObjectsForCamera = false,
		bool shootThroughStuff = false,
		element ignoredElement = nil,
		bool includeWorldModelInformation = false,
		bool bIncludeCarTyres ]
	)

]]
