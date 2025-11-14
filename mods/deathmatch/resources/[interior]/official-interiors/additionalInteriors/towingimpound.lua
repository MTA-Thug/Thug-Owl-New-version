local objects = 
{
	--m,x,y,z,a,b,c,i,d,e,sx,sy,sz,col,brea,customid
	createObject(1853, 1542.056640625, 1590.7666015625, 9.92,0.0000000,0.0000000,0.0000000, 177, false, false, false, false, false, false, false, 50039), --object(pkr_chp_hi04) (1)
	createObject(1620,1576.0000000,1620.0000000,15.6000000,0.0000000,0.0000000,0.000, 177), --object(nt_vent2_01) (1)
	createObject(1620,1576.0000000,1576.0996000,15.6000000,0.0000000,0.0000000,0.000, 177), --object(nt_vent2_01) (2)
	createObject(1615,1572.6000000,1575.0000000,13.5000000,0.0000000,0.0000000,270.000, 177), --object(nt_alarm2_01) (1)
	createObject(1616,1541.8000000,1574.0000000,15.0000000,0.0000000,0.0000000,0.000, 177), --object(nt_securecam1_01) (1)
	createObject(1616,1561.7002000,1575.0000000,15.0000000,0.0000000,0.0000000,270.000, 177), --object(nt_securecam1_01) (2)
	createObject(1778,1576.0000000,1575.2340000,9.9000000,0.0000000,0.0000000,270.000, 177), --object(cj_mop_pail) (1)
	createObject(2836,1573.6000000,1575.2500000,10.0000000,0.0000000,0.0000000,0.000, 177), --object(gb_livingrug05) (1)
	createObject(1437,1509.0200000,1575.4000000,9.9000000,0.0000000,0.0000000,90.000, 177), --object(dyn_ladder_2) (1)
	createObject(3633,1508.8000000,1576.7000000,10.4000000,0.0000000,0.0000000,0.000, 177), --object(imoildrum4_las) (1)
	createObject(1221,1508.7000000,1577.9000000,10.3000000,0.0000000,0.0000000,0.000, 177), --object(cardboardbox4) (1)
	createObject(1330,1508.6000000,1578.8000000,10.3300000,0.0000000,0.0000000,0.000, 177), --object(binnt14_la) (1)
	createObject(1616,1508.1000000,1620.5000000,15.0000000,0.0000000,0.0000000,180.000, 177), --object(nt_securecam1_01) (3)
	createObject(1617,1541.8000000,1561.5000000,15.8000000,0.0000000,0.0000000,0.000, 177), --object(nt_aircon1_01) (2)
}

local col = createColSphere(1542.056640625, 1590.7666015625, 10.8203125, 125)
local function watchChanges( )
	if getElementDimension( getLocalPlayer( ) ) > 0 and getElementDimension( getLocalPlayer( ) ) ~= getElementDimension( objects[1] ) and getElementInterior( getLocalPlayer( ) ) == getElementInterior( objects[1] ) then
		for key, value in pairs( objects ) do
			setElementDimension( value, getElementDimension( getLocalPlayer( ) ) )
		end
	elseif getElementDimension( getLocalPlayer( ) ) == 0 and getElementDimension( objects[1] ) ~= 65535 then
		for key, value in pairs( objects ) do
			setElementDimension( value, 65535 )
		end
	end
end
addEventHandler( "onClientColShapeHit", col,
	function( element )
		if element == getLocalPlayer( ) then
			addEventHandler( "onClientRender", root, watchChanges )
		end
	end
)
addEventHandler( "onClientColShapeLeave", col,
	function( element )
		if element == getLocalPlayer( ) then
			removeEventHandler( "onClientRender", root, watchChanges )
		end
	end
)
-- Put them standby for now.
for key, value in pairs( objects ) do
	setElementDimension( value, 65535 )
end
