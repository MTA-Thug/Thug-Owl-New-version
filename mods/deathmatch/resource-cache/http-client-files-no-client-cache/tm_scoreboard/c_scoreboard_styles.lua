scoreboardStyles = {
	["grayscale"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(0, 0, 0, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(255, 255, 255), -- mainTextColor
		tocolor(255, 255, 255, 255), -- accentTextColor
		tocolor(193, 183, 142, 255), -- footerHeadColor
	},
	--PAID STYLES
	--[[["green"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(0, 0, 0, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(220, 220, 220), -- mainTextColor
		tocolor(28, 176, 29, 255), -- accentTextColor
		tocolor(28, 176, 29, 255), -- footerHeadColor
	},
	["pink"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(0, 0, 0, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(220, 220, 220), -- mainTextColor
		tocolor(205, 83, 213, 255), -- accentTextColor
		tocolor(205, 83, 213, 255), -- footerHeadColor
	},
	["yellow"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(0, 0, 0, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(220, 220, 220), -- mainTextColor
		tocolor(248, 193, 15, 255), -- accentTextColor
		tocolor(248, 193, 15, 255), -- footerHeadColor
	},
	["cyan"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(0, 0, 0, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(220, 220, 220), -- mainTextColor
		tocolor(15, 231, 248, 255), -- accentTextColor
		tocolor(15, 231, 248, 255), -- footerHeadColor
	},
	["purple"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(0, 0, 0, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(220, 220, 220), -- mainTextColor
		tocolor(117, 58, 207, 255), -- accentTextColor
		tocolor(117, 58, 207, 255), -- footerHeadColor
	},
	["image"] = {
		tocolor(0, 0, 0, 200), -- subHeaderColor
		tocolor(255, 255, 255, 150), -- bodyColor
		{100, 100, 100}, -- playerBgColor
		tocolor(255, 255, 255), -- mainTextColor
		tocolor(0, 230, 0, 255), -- accentTextColor
		tocolor(255, 255, 255, 255), -- footerHeadColor
	},]]
}

function setScoreboardStyle()
	if selectedStyle and scoreboardStyles[selectedStyle] then
		subHeaderColor = scoreboardStyles[selectedStyle][1]
		bodyColor = scoreboardStyles[selectedStyle][2]
		playerBgColor = scoreboardStyles[selectedStyle][3]
		mainTextColor = scoreboardStyles[selectedStyle][4]
		accentTextColor = scoreboardStyles[selectedStyle][5]
		footerHeadColor = scoreboardStyles[selectedStyle][6]
	end
end
addEventHandler("onClientResourceStart", resourceRoot, setScoreboardStyle)