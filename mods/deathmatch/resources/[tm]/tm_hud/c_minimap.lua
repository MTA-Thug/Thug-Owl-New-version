Display = {};
Display.Width, Display.Height = guiGetScreenSize();

Minimap = {};
Minimap.Width = 265;
Minimap.Height = 150;
Minimap.PosX = 10;
Minimap.PosY = (Display.Height - 10) - Minimap.Height;

Minimap.IsVisible = true;
Minimap.TextureSize = radarSettings['mapTextureSize'];
Minimap.NormalTargetSize, Minimap.BiggerTargetSize = Minimap.Width, Minimap.Width * 2;
Minimap.MapTarget = dxCreateRenderTarget(Minimap.BiggerTargetSize, Minimap.BiggerTargetSize, true);
Minimap.RenderTarget = dxCreateRenderTarget(Minimap.NormalTargetSize * 3, Minimap.NormalTargetSize * 3, true);
Minimap.MapTexture = dxCreateTexture(radarSettings['mapTexture']);

Minimap.CurrentZoom = 2; -- disabled zoom, bcus idk why but if you zoom out it makes the map go black, annoying

Minimap.WaterColor = radarSettings['mapWaterColor'];
Minimap.Alpha = radarSettings['alpha'];
Minimap.PlayerInVehicle = false;
Minimap.LostRotation = 0;
Minimap.MapUnit = Minimap.TextureSize / 6000;

Fonts = {};
Fonts.Roboto = dxCreateFont('fonts/controlfont.ttf', 25, false, 'antialiased');
Fonts.Icons = dxCreateFont('fonts/icons.ttf', 25, false, 'antialiased');

Stats = {};
Stats.Bar = {};
Stats.Bar.Width = Minimap.Width;
Stats.Bar.Height = 10;

local playerX, playerY, playerZ = 0, 0, 0;
local mapOffsetX, mapOffsetY, mapIsMoving = 0, 0, false;

local serverColour = false
local serverColourHEX = false
local loadedBlips = false
local maxBlipDistance = 200

addEventHandler('onClientResourceStart', resourceRoot,
	function()
		setPlayerHudComponentVisible('radar', false);
		
		serverColour = exports["global"]:getServerColour()
		serverColourHEX = exports["global"]:getServerColour(true)
		
		if (Minimap.MapTexture) then
			dxSetTextureEdge(Minimap.MapTexture, 'border', tocolor(Minimap.WaterColor[1], Minimap.WaterColor[2], Minimap.WaterColor[3], 255));
		end
		
		getBlipsAndSort()
	
		setTimer(function()
			getBlipsAndSort()
		end, 1000, 0)
	end
);

function getBlipsAndSort()
	loadedBlips = getElementsByType("blip")
	for k, v in pairs(loadedBlips) do
		if v and isElement(v) then
			local x, y, z = getElementPosition(v)
			local px, py, pz = getElementPosition(localPlayer)
			
			if x and y and px and py then
				local job = tonumber(getElementData(localPlayer, "job")) or 0
				
				if (getDistanceBetweenPoints2D(x, y, px, py) > maxBlipDistance) or (getElementData(v, "busstop") and job ~= 3) then
					loadedBlips[k] = nil
				end
			end
		end
	end
	
	if loadedBlips then
		table.sort(loadedBlips,
			function(b1, b2)
				if b1 and isElement(b1) and b2 and isElement(b2) then
					return getBlipOrdering(b1) < getBlipOrdering(b2)
				end
			end
		)
	end
end

addEventHandler('onClientRender', root,
	function()
		local loggedin = getElementData(localPlayer, "loggedin")
		if not loggedin or loggedin == 0 then return end
		if exports["tm_controls"]:areControlsShowing() then return end
		if not exports["item-system"]:getGPSShowingState() then return end
		-- add a check if controls are showing
		
		if (Minimap.IsVisible) then
			if (radarSettings['showStats']) then
				Minimap.PosY = ((Display.Height - 20) - Stats.Bar.Height) - Minimap.Height;
			else
				Minimap.PosY = (Display.Height - 20) - Minimap.Height;
			end
			
			dxDrawLine(Minimap.PosX, Minimap.PosY-2, Minimap.PosX+Minimap.Width, Minimap.PosY-2, tocolor(serverColour[1], serverColour[2], serverColour[3]), 2)
			--dxDrawBorder(Minimap.PosX, Minimap.PosY, Minimap.Width, Minimap.Height, 2, tocolor(0, 0, 0, 200));
			
			if (getElementInterior(localPlayer) == 0) then
				Minimap.PlayerInVehicle = getPedOccupiedVehicle(localPlayer);
				playerX, playerY, playerZ = getElementPosition(localPlayer);
				
				--> Calculate positions
				local playerRotation = getPedRotation(localPlayer);
				local playerMapX, playerMapY = (3000 + playerX) / 6000 * Minimap.TextureSize, (3000 - playerY) / 6000 * Minimap.TextureSize;
				local streamDistance, pRotation = getRadarRadius(), getRotation();
				local mapRadius = streamDistance / 6000 * Minimap.TextureSize * Minimap.CurrentZoom;
				local mapX, mapY, mapWidth, mapHeight = playerMapX - mapRadius, playerMapY - mapRadius, mapRadius * 2, mapRadius * 2;
				
				--> Set world
				dxSetRenderTarget(Minimap.MapTarget, true);
				dxDrawRectangle(0, 0, Minimap.BiggerTargetSize, Minimap.BiggerTargetSize, tocolor(Minimap.WaterColor[1], Minimap.WaterColor[2], Minimap.WaterColor[3], Minimap.Alpha), false);
				dxDrawImageSection(0, 0, Minimap.BiggerTargetSize, Minimap.BiggerTargetSize, mapX, mapY, mapWidth, mapHeight, Minimap.MapTexture, 0, 0, 0, tocolor(255, 255, 255, Minimap.Alpha), false);
				
				--> Draw radar areas
				--[[for _, area in ipairs(getElementsByType('radararea')) do
					local areaX, areaY = getElementPosition(area);
					local areaWidth, areaHeight = getRadarAreaSize(area);
					local areaMapX, areaMapY, areaMapWidth, areaMapHeight = (3000 + areaX) / 6000 * Minimap.TextureSize, (3000 - areaY) / 6000 * Minimap.TextureSize, areaWidth / 6000 * Minimap.TextureSize, -(areaHeight / 6000 * Minimap.TextureSize);
					
					if (doesCollide(playerMapX - mapRadius, playerMapY - mapRadius, mapRadius * 2, mapRadius * 2, areaMapX, areaMapY, areaMapWidth, areaMapHeight)) then
						local areaR, areaG, areaB, areaA = getRadarAreaColor(area);
						
						if (isRadarAreaFlashing(area)) then
							areaA = areaA * math.abs(getTickCount() % 1000 - 500) / 500;
						end
						
						local mapRatio = Minimap.BiggerTargetSize / (mapRadius * 2);
						local areaMapX, areaMapY, areaMapWidth, areaMapHeight = (areaMapX - (playerMapX - mapRadius)) * mapRatio, (areaMapY - (playerMapY - mapRadius)) * mapRatio, areaMapWidth * mapRatio, areaMapHeight * mapRatio;
						
						dxSetBlendMode('modulate_add');
						dxDrawRectangle(areaMapX, areaMapY, areaMapWidth, areaMapHeight, tocolor(areaR, areaG, areaB, areaA), false);
						dxSetBlendMode('blend');
					end
				end]]
				
				--> Draw blip
				dxSetRenderTarget(Minimap.RenderTarget, true);
				dxDrawImage(Minimap.NormalTargetSize / 2, Minimap.NormalTargetSize / 2, Minimap.BiggerTargetSize, Minimap.BiggerTargetSize, Minimap.MapTarget, math.deg(-pRotation), 0, 0, tocolor(255, 255, 255, 255), false);
				
				if loadedBlips then
					for _, blip in pairs(loadedBlips) do
						if blip and isElement(blip) then
							local blipX, blipY, blipZ = getElementPosition(blip);
							
							if (getElementInterior(localPlayer) == getElementInterior(blip) and getElementDimension(localPlayer) == getElementDimension(blip)) then
								local blipDistance = getDistanceBetweenPoints2D(blipX, blipY, playerX, playerY);
								local blipRotation = math.deg(-getVectorRotation(playerX, playerY, blipX, blipY) - (-pRotation)) - 180;
								local blipRadius = math.min((blipDistance / (streamDistance * Minimap.CurrentZoom)) * Minimap.NormalTargetSize, Minimap.NormalTargetSize);
								local distanceX, distanceY = getPointFromDistanceRotation(0, 0, blipRadius, blipRotation);
								
								local blipr, blipg, blipb = getBlipColor(blip)
								
								local blipSettings = {
									['color'] = {255, 255, 255, 255},
									['size'] = 20,
									['icon'] = getElementData(blip, 'blipIcon') or getBlipIcon(blip) or 'target'
								};
								
								local blipX, blipY = Minimap.NormalTargetSize * 1.5 + (distanceX - (blipSettings['size'] / 2)), Minimap.NormalTargetSize * 1.5 + (distanceY - (blipSettings['size'] / 2));
								local calculatedX, calculatedY = ((Minimap.PosX + (Minimap.Width / 2)) - (blipSettings['size'] / 2)) + (blipX - (Minimap.NormalTargetSize * 1.5) + (blipSettings['size'] / 2)), (((Minimap.PosY + (Minimap.Height / 2)) - (blipSettings['size'] / 2)) + (blipY - (Minimap.NormalTargetSize * 1.5) + (blipSettings['size'] / 2)));
								
								if (blipSettings['icon'] == 'target' or blipSettings['icon'] == 'waypoint' or blipSettings['icon'] == 0) then
									blipSettings['color'] = {getBlipColor(blip)};
								end
								
								dxDrawImage(blipX, blipY, blipSettings['size'], blipSettings['size'], 'images/blips/' .. blipSettings['icon'] .. '.png', 0, 0, 0, tocolor(blipSettings['color'][1], blipSettings['color'][2], blipSettings['color'][3], blipSettings['color'][4]), false);
							end
						end
					end
				end
				
				--[[for _, player in ipairs(getElementsByType('player')) do
					local otherPlayerX, otherPlayerY, otherPlayerZ = getElementPosition(player);
					
					if (localPlayer ~= player and streamDistance * Minimap.CurrentZoom) then
						local playerDistance = getDistanceBetweenPoints2D(otherPlayerX, otherPlayerY, playerX, playerY);
						local playerRotation = math.deg(-getVectorRotation(playerX, playerY, otherPlayerX, otherPlayerY) - (-pRotation)) - 180;
						local playerRadius = math.min((playerDistance / (streamDistance * Minimap.CurrentZoom)) * Minimap.NormalTargetSize, Minimap.NormalTargetSize);
						local distanceX, distanceY = getPointFromDistanceRotation(0, 0, playerRadius, playerRotation);
						
						local otherPlayerX, otherPlayerY = Minimap.NormalTargetSize * 1.5 + (distanceX - 10), Minimap.NormalTargetSize * 1.5 + (distanceY - 10);
						local calculatedX, calculatedY = ((Minimap.PosX + (Minimap.Width / 2)) - 10) + (otherPlayerX - (Minimap.NormalTargetSize * 1.5) + 10), (((Minimap.PosY + (Minimap.Height / 2)) - 10) + (otherPlayerY - (Minimap.NormalTargetSize * 1.5) + 10));
						local playerR, playerG, playerB = getPlayerNametagColor(player);
						
						otherPlayerX = math.max(otherPlayerX + (Minimap.PosX - calculatedX), math.min(otherPlayerX + (Minimap.PosX + Minimap.Width - 20 - calculatedX), otherPlayerX));
						otherPlayerY = math.max(otherPlayerY + (Minimap.PosY - calculatedY), math.min(otherPlayerY + (Minimap.PosY + Minimap.Height - 20 - calculatedY), otherPlayerY));
						
						dxSetBlendMode('modulate_add');
						dxDrawImage(otherPlayerX, otherPlayerY, 20, 20, 'images/blips/player.png', 0, 0, 0, tocolor(playerR, playerG, playerB, 255), false);
						dxSetBlendMode('blend');
					end
				end]]
				
				--> Draw fully minimap
				dxSetRenderTarget();
				dxDrawImageSection(Minimap.PosX, Minimap.PosY, Minimap.Width, Minimap.Height, Minimap.NormalTargetSize / 2 + (Minimap.BiggerTargetSize / 2) - (Minimap.Width / 2), Minimap.NormalTargetSize / 2 + (Minimap.BiggerTargetSize / 2) - (Minimap.Height / 2), Minimap.Width, Minimap.Height, Minimap.RenderTarget, 0, -90, 0, tocolor(255, 255, 255, 255));
				
				--> Local player
				dxDrawImage((Minimap.PosX + (Minimap.Width / 2)) - 10, (Minimap.PosY + (Minimap.Height / 2)) - 10, 20, 20, 'images/arrow.png', math.deg(-pRotation) - playerRotation);
			
				--> GPS
				dxDrawRectangle(Minimap.PosX, Minimap.PosY + Minimap.Height - 25, Minimap.Width, 25, tocolor(0, 0, 0, 150));
				dxDrawText(getZoneName(playerX, playerY, playerZ), Minimap.PosX + 5, (Minimap.PosY + Minimap.Height - 25), Minimap.PosX + 5 + Minimap.Width - 10, Minimap.PosY + Minimap.Height, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), 0.40, Fonts.Roboto, 'right', 'center', true, false, false, true, true);
			else
				dxDrawRectangle(Minimap.PosX, Minimap.PosY, Minimap.Width, Minimap.Height, tocolor(0, 0, 0, 150));
				dxDrawText('GPS lost connection...', Minimap.PosX, Minimap.PosY + 20, Minimap.PosX + Minimap.Width, Minimap.PosY + 20 + Minimap.Height, tocolor(255, 255, 255, 255 * math.abs(getTickCount() % 2000 - 1000) / 1000), 0.40, Fonts.Roboto, 'center', 'center', false, false, false, true, true);
				dxDrawText('', Minimap.PosX, Minimap.PosY - 20, Minimap.PosX + Minimap.Width, Minimap.PosY - 20 + Minimap.Height, tocolor(255, 255, 255, 255 * math.abs(getTickCount() % 2000 - 1000) / 1000), 1.00, Fonts.Icons, 'center', 'center', false, false, false, true, true);
				
				if (Minimap.LostRotation > 360) then
					Minimap.LostRotation = 0;
				end
				
				dxDrawText('', (Minimap.PosX + Minimap.Width - 25), Minimap.PosY, (Minimap.PosX + Minimap.Width - 25) + 25, Minimap.PosY + 25, tocolor(255, 255, 255, 100), 0.50, Fonts.Icons, 'center', 'center', false, false, false, true, true, Minimap.LostRotation);
				Minimap.LostRotation = Minimap.LostRotation + 1;
			end
		end
	end
);

function doesCollide(x1, y1, w1, h1, x2, y2, w2, h2)
	local horizontal = (x1 < x2) ~= (x1 + w1 < x2) or (x1 > x2) ~= (x1 > x2 + w2);
	local vertical = (y1 < y2) ~= (y1 + h1 < y2) or (y1 > y2) ~= (y1 > y2 + h2);
	
	return (horizontal and vertical);
end

function getRadarRadius()
	if (not Minimap.PlayerInVehicle) then
		return 180;
	else
		local vehicleX, vehicleY, vehicleZ = getElementVelocity(Minimap.PlayerInVehicle);
		local currentSpeed = (1 + (vehicleX ^ 2 + vehicleY ^ 2 + vehicleZ ^ 2) ^ (0.5)) / 2;
	
		if (currentSpeed <= 0.5) then
			return 180;
		elseif (currentSpeed >= 1) then
			return 360;
		end
		
		local distance = currentSpeed - 0.5;
		local ratio = 180 / 0.5;
		
		return math.ceil((distance * ratio) + 180);
	end
end

function getPointFromDistanceRotation(x, y, dist, angle)
	local a = math.rad(90 - angle);
	local dx = math.cos(a) * dist;
	local dy = math.sin(a) * dist;
	
	return x + dx, y + dy;
end

function getRotation()
	local cameraX, cameraY, _, rotateX, rotateY = getCameraMatrix();
	local camRotation = getVectorRotation(cameraX, cameraY, rotateX, rotateY);
	
	return camRotation;
end

function getVectorRotation(X, Y, X2, Y2)
	local rotation = 6.2831853071796 - math.atan2(X2 - X, Y2 - Y) % 6.2831853071796;
	
	return -rotation;
end

function dxDrawBorder(x, y, w, h, size, color, postGUI)
	size = size or 2;
	
	dxDrawRectangle(x - size, y, size, h, color or tocolor(0, 0, 0, 180), postGUI);
	dxDrawRectangle(x + w, y, size, h, color or tocolor(0, 0, 0, 180), postGUI);
	dxDrawRectangle(x - size, y - size, w + (size * 2), size, color or tocolor(0, 0, 0, 180), postGUI);
	dxDrawRectangle(x - size, y + h, w + (size * 2), size, color or tocolor(0, 0, 0, 180), postGUI);
end

function getMinimapState()
	return Minimap.IsVisible;
end
