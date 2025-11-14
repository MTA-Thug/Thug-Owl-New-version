local handling = {
	["mass"] = 350,
	["turnMass"] = 50,
	["dragCoeff"] = 7,
	["centerOfMass"] = {[1] = 0, [2] = 0, [3] = 0},
	["percentSubmerged"] = 103,
	["tractionMultiplier"] = 1.8,
	["tractionLoss"] = 1,
	["tractionBias"] = 0.5,
	["numberOfGears"] = 1,
	["maxVelocity"] = 50,
	["engineAcceleration"] = 50,
	["engineInertia"] = 5,
	["driveType"] = "awd",
	["engineType"] = "electric",
	["brakeDeceleration"] = 20,
	["brakeBias"] = 0,
	["steeringLock"] = 50,
	["suspensionForceLevel"] = 1,
	["suspensionDamping"] = 0.15,
	["suspensionHighSpeedDamping"] = 0,
	["suspensionUpperLimit"] = 0.12,
	["suspensionLowerLimit"] = -0.17,
	["suspensionFrontRearBias"] = 0.15,
	["suspensionAntiDiveMultiplier"] = 0,
	["collisionDamageMultiplier"] = 0,
	["headLight"] = "small",
	["tailLight"] = "small",
	["animGroup"] = 5,

	["modelFlags"] = 0x1001000,
	["modelFlags"] = 0x1001100,

	["handlingFlags"] = 0x1000000,
	["handlingFlags"] = 0x1000001,
}

for property, value in pairs(handling) do
	setModelHandling(448, property, value)
end