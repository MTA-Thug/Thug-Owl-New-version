defaultControlFontSize = 16 -- 8 is good, change at your own risk.
fontFileName = "controlfont.ttf" -- make sure to use the extension.

serverColour = exports["global"]:getServerColour()
serverColourHEX = exports["global"]:getServerColour(true)

hudBackgroundColour = tocolor(0, 0, 0, 100)
hudDropArrowColourInactive = tocolor(serverColour[1], serverColour[2], serverColour[3], 255)
hudDropArrowColourHover = tocolor(serverColour[1], serverColour[2], serverColour[3], 150)

tooltipTextColour = tocolor(serverColour[1], serverColour[2], serverColour[3], 255)
tooltipAccentColour = tocolor(serverColour[1], serverColour[2], serverColour[3], 255)
tooltipBoxColour = tocolor(0, 0, 0, 100)

topHUDSize = 1.25 -- Using text size for comparison
topHUDTextSize = 0.5
titleTextColour = tocolor(serverColour[1], serverColour[2], serverColour[3], 255)