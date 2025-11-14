raceFactionID = 8
raceFactionBadgeItemID = 296

entranceTicketPrice = 250
dragTicketPrice = 1500
driftTicketPrice = 1000

dragRacingPeds = {
	[1] = {xyz={-1066.626953125, -929.98828125, 129.234375}, rot=270, int=0, dim=0, skin=30, name="Juan Garcia", pedType="dragresults", chair=true},
	[2] = {xyz={-1134.662109375, -1013.2109375, 129.21875}, rot=165, int=0, dim=0, skin=305, name="Bill Burner", pedType="dragtickets", chair=true},
	[3] = {xyz={-1105, -1327.8134765625, 129.23733520508}, rot=229, int=0, dim=0, skin=305, name="Bill Burner", pedType="maintickets", chair=true},
	[4] = {xyz={-1139.4, -1152, 129.23013305664}, rot=303, int=0, dim=0, skin=50, name="Drift Ticket Ped", pedType="drifttickets", chair=true},
}

raceTrackGates = {
	[1] = {model=2920, posX=-1128.2002, posY=-1020.5996, posZ=128.95, rotX=-90, openRotX=90, openTime=2000, rotY=0, rotZ=0, state=false, itemID=295, gateType="drag"},
	[2] = {model=2920, posX=-1142.5996, posY=-1136.5, posZ=128.95, rotX=90, openRotX=-90, openTime=2000, rotY=0, rotZ=0, state=false, itemID=294, gateType="drift"}, -- drift gate out
	[3] = {model=2920, posX=-1142.5996, posY=-1151.9004, posZ=128.95, rotX=-90, openRotX=90, openTime=2000, rotY=0, rotZ=0, state=false, itemID=294, gateType="drift"}, -- drift gate in
	[4] = {model=2920, posX=-1104.6, posY=-1325.5, posZ=128.95, rotX=90, openRotX=-90, openTime=2000, rotY=0, rotZ=71, state=false, itemID=293, gateType="main"},
}