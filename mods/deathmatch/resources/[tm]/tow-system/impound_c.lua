loadstring(exports.dgs:dgsImportFunction())() --Import functions before

-- outside
local skin1 = 50
local Impounder = createPed( skin1, 1760.4833984375, -2053.8330078125, 13.546101570129)
setElementData(Impounder, "skinID", skin1)
setElementRotation(Impounder, 0, 0, 180, "default", true)
setElementDimension( Impounder, 0)
setElementInterior( Impounder , 0 )
setElementData( Impounder, "Hablar", 1, true )
setElementData( Impounder, "name", "Jacob Garcia", true )
setElementFrozen(Impounder, true)


-- inside towing hq
local skin2 = 240
local ReleasePed = createPed(skin2, 251.2734375, 66.32421875, 1003.640625)
setElementData(ReleasePed, "skinID", skin2)
setElementInterior(ReleasePed, 6)
setElementDimension(ReleasePed, 24)
setElementRotation(ReleasePed, 0, 0, 90, "default", true)
setElementData( ReleasePed, "talk", 1, true )
setElementData( ReleasePed, "name", "Mattie Mccarron", true )
setElementData( ReleasePed, "rpp.npc.type", "impoundrelease", true )
setElementFrozen(ReleasePed, true)

car, wImpound, bClose, bRelease, gCars, lCost, IDcolumn = nil

DGS = exports["dgs"]

local towingGUI = {
    edit = {},
    button = {},
    window = {},
    label = {},
    memo = {}
}

local timerClose = nil

local defaultAdditional = "1. Enlace a imágenes que muestran las infracciones cometidas\n2. Descripción detallada de las infracciones especificadas anteriormente\nIngrese 'N/A' si no se necesita información adicional."

function openImpGui(pedName, iscop, vehid, first, last, vehName, plate, vin, laneData, factionRank)
	closeImpGui()
	showCursor(true)
	triggerEvent("f_toggleCursor", localPlayer, true)
	
	towingGUI.window[1] = dgsCreateWindow(642, 140, 804, 405, impName.." ((Vehicle ID "..vehid.."))", false)
	dgsWindowSetCloseButtonEnabled(towingGUI.window[1], false)
	dgsWindowSetSizable(towingGUI.window[1], false)
	dgsCenterElement(towingGUI.window[1])

	towingGUI.label[1] = dgsCreateLabel(14, 29, 365, 18, (not iscop) and TOWING_NAME.." | Información del incautador" or POLICE_NAME.." | Información del incautador", false, towingGUI.window[1])
	dgsSetFont(towingGUI.label[1], "default-bold")
	towingGUI.label[2] = dgsCreateLabel(31, 58, 82, 25, "Nombre:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[2], "center")
	towingGUI.edit[1] = dgsCreateEdit(113, 57, 266, 26, first or "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[1], 200)
	towingGUI.label[3] = dgsCreateLabel(31, 87, 82, 25, "Apellido:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[3], "center")
	towingGUI.edit[2] = dgsCreateEdit(113, 87, 266, 26, last or "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[2], 200)


	towingGUI.label[4] = dgsCreateLabel(31, 117, 82, 25, "Insignia #: ", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[4], "center")
	towingGUI.edit[3] = dgsCreateEdit(113, 117, 266, 26, "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[3], 200)

	towingGUI.label[5] = dgsCreateLabel(31, 147, 82, 25, "Rango:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[5], "center")
	towingGUI.edit[4] = dgsCreateEdit(113, 147, 266, 26, factionRank, false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[4], 200)


	towingGUI.label[6] = dgsCreateLabel(14, 191, 365, 18, "Información del vehículo", false, towingGUI.window[1])
	dgsSetFont(towingGUI.label[6], "default-bold")
	towingGUI.edit[5] = dgsCreateEdit(113, 219, 266, 26, vehName or "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[5], 200)
	towingGUI.label[7] = dgsCreateLabel(31, 219, 82, 25, "Modelo:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[7], "center")
	towingGUI.edit[6] = dgsCreateEdit(113, 249, 266, 26, plate or "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[6], 200)
	towingGUI.label[8] = dgsCreateLabel(31, 249, 82, 25, "Placa:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[8], "center")
	towingGUI.label[9] = dgsCreateLabel(31, 279, 82, 25, "VIN:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[9], "center")
	towingGUI.edit[7] = dgsCreateEdit(113, 279, 266, 26, vin or "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[7], 200)


	dgsSetEnabled(towingGUI.edit[1], false)
	dgsSetEnabled(towingGUI.edit[2], false)
	dgsSetEnabled(towingGUI.edit[4], false)
	dgsSetEnabled(towingGUI.edit[5], false)
	dgsSetEnabled(towingGUI.edit[6], false)
	dgsSetEnabled(towingGUI.edit[7], false)


	towingGUI.label[10] = dgsCreateLabel(406, 29, 365, 18, "Información confiscada", false, towingGUI.window[1])
	dgsSetFont(towingGUI.label[10], "default-bold")
	towingGUI.edit[8] = dgsCreateEdit(505, 57, 266, 26, "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[8], 200)
	towingGUI.label[11] = dgsCreateLabel(423, 57, 82, 25, "Infraccion(es):", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[11], "center")
	towingGUI.edit[9] = dgsCreateEdit(505, 87, 266, 26, "", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[9], 200)
	towingGUI.label[12] = dgsCreateLabel(423, 88, 82, 25, "Ubicación del remolque:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[12], "center")
	towingGUI.label[1] = dgsCreateLabel(423, 118, 119, 25, "Número:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[1], "center")
	towingGUI.edit[10] = dgsCreateEdit(542, 118, 142/2, 25, laneData[1].lane, false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[10], 200)
	towingGUI.label[2] = dgsCreateLabel(694 - 142/2, 118, 100, 25, "Capacidad: "..laneData[2].."/"..laneData[3], false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[2], "center")


	towingGUI.label[13] = dgsCreateLabel(423, 148, 119, 25, "Está disponible para su lanzamiento en:", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[13], "center")
	towingGUI.edit[11] = dgsCreateEdit(542, 148, 142/2, 25, "-1", false, towingGUI.window[1])
	dgsEditSetMaxLength(towingGUI.edit[11], 200)

	towingGUI.label[14] = dgsCreateLabel(694 - 142/2, 148, 120, 25, "-1: ahora | 0: incautado", false, towingGUI.window[1])
	dgsLabelSetVerticalAlign(towingGUI.label[14], "center")


	towingGUI.label[15] = dgsCreateLabel(413, 217, 365, 18, "Detalles adicionales", false, towingGUI.window[1])
	dgsSetFont(towingGUI.label[15], "default-bold")
	towingGUI.memo[1] = dgsCreateMemo(423, 242, 348, 63, defaultAdditional, false, towingGUI.window[1])

	towingGUI.button[1] = dgsCreateButton(21, 338, 368, 41, "Cancelar", false, towingGUI.window[1])
	towingGUI.button[2] = dgsCreateButton(413, 338, 368, 41, "Confiscar", false, towingGUI.window[1])

	if iscop then
		towingGUI.label[3] = dgsCreateLabel(423, 178, 119, 25, "Precio ($):", false, towingGUI.window[1])
		dgsLabelSetVerticalAlign(towingGUI.label[3], "center")
		towingGUI.edit[12] = dgsCreateEdit(542, 178, 142/2, 25, "0", false, towingGUI.window[1])
		dgsEditSetMaxLength(towingGUI.edit[1], 200)


		towingGUI.label[669] = dgsCreateLabel(694 - 142/2, 178, 120, 25, "Pagado al momento", false, towingGUI.window[1])
		dgsLabelSetVerticalAlign(towingGUI.label[669], "center")
	end


	dgsSetEnabled(towingGUI.edit[10], false)

	addEventHandler("onDgsMouseClickDown", towingGUI.window[1], function ()
		if source == towingGUI.button[1] then
			closeImpGui()
		elseif source == towingGUI.button[2] then

			local other = dgsGetText(towingGUI.memo[1])
			local laneNumber = dgsGetText(towingGUI.edit[10])
			if not laneNumber or not tonumber(laneNumber) or tonumber(laneNumber) < 1 then
				return triggerServerEvent("tow:pedSay", localPlayer, pedName, "invalid_lanes")
			end
			local days = tonumber(dgsGetText(towingGUI.edit[11])) or -1
			if (not days or not tonumber(days) or tonumber(days) < -1 or tonumber(days) > 7) then
				return triggerServerEvent("tow:pedSay", localPlayer, pedName, "invalid_days")
			end

			-- if (not iscop) and (days == 0) then
			-- 	return triggerServerEvent("tow:pedSay", localPlayer, pedName, "invalid_days")
			-- end

			if string.len(other) > 1000 then
				return triggerServerEvent("tow:pedSay", localPlayer, pedName, "too_long_info")
			end
			local fine = (iscop and dgsGetText(towingGUI.edit[12]) or 0)
			if iscop and (not fine or not tonumber(fine) or tonumber(fine) < 0 or tonumber(fine) > 50000) then--iscop and
				return triggerServerEvent("tow:pedSay", localPlayer, pedName, "invalid_fine")
			end
			fine = exports.global:roundNumber(tonumber(fine) or 0)

			local first = dgsGetText(towingGUI.edit[1])
			local last = dgsGetText(towingGUI.edit[2])
			local badge = dgsGetText(towingGUI.edit[3]) or "N/A"
			local rank = dgsGetText(towingGUI.edit[4])
			local vehName = dgsGetText(towingGUI.edit[5])
			local plate = dgsGetText(towingGUI.edit[6])
			local vin = dgsGetText(towingGUI.edit[7])
			local violations = dgsGetText(towingGUI.edit[8])
			local location = dgsGetText(towingGUI.edit[9])

			if string.len(first) == 0 or string.len(last) == 0 or string.len(badge) == 0 or string.len(vehName) == 0 or string.len(plate) == 0 or string.len(vin) == 0 or string.len(violations) == 0 or string.len(location) == 0 then
				return outputChatBox("Please fill out the missing information.",255,0,0)
			end
			if ((string.len(other) <= 5) and (string.lower(other) ~= 'n/a')) or (other == defaultAdditional) then
				return outputChatBox("Please fill out more additional details or enter 'N/A'",255,0,0)
			end
			triggerServerEvent("tow:leoStartImpounding", localPlayer, pedName, iscop, vehid, laneNumber, days, fine, first, last, badge, rank, vehName, plate, vin, violations, location, other)

			dgsSetText(towingGUI.button[2], "Impounding")
			dgsSetEnabled(towingGUI.window[1], false)
			if timerClose and isTimer(timerClose) then
				killTimer(timerClose)
			end
			timerClose = setTimer(closeImpGui, 1000*10, 1) -- 10 seconds
		end
	end)
end
addEvent("tow:openImpGui", true)
addEventHandler("tow:openImpGui", root, openImpGui)

function closeImpGui()
	if towingGUI.window[1] and isElement(towingGUI.window[1]) then
		destroyElement(towingGUI.window[1])
		triggerEvent("f_toggleCursor", localPlayer, false)
		
		if timerClose and isTimer(timerClose) then
			killTimer(timerClose)
		end
		
		showCursor(false)
	end
end

function reEnableImpGui(justCloseGUI)
	if towingGUI.window[1] and isElement(towingGUI.window[1]) then
		if timerClose and isTimer(timerClose) then
			killTimer(timerClose)
		end
		if justCloseGUI then
			closeImpGui()
			playSFX("script", 20, 2, false)
		else
			dgsSetText(towingGUI.button[2], "Impound")
			dgsSetEnabled(towingGUI.window[1], true)
		end
	end
end
addEvent("tow:reEnableImpGui", true)
addEventHandler("tow:reEnableImpGui", root, reEnableImpGui)

local daGUI = {}
local SCREEN_X, SCREEN_Y = dgsGetScreenSize()
function showIRs(imps, id, modelname, daysago)
	local text = ""
	for i, report in pairs(imps) do
		imps[i].content = report.content
		imps[i].reporter = report.reporter

		text = imps[i].content
	end

	local width = 500
	local height = 520
	local x = SCREEN_X / 2 - width / 2
	local y = SCREEN_Y / 2 - height / 2
	daGUI.window = dgsCreateWindow( x, y, width, height, "Last Impound Report (( Vehicle ID "..id.." ))", false )
	dgsWindowSetCloseButtonEnabled(daGUI.window, false)
	triggerEvent("f_toggleCursor", localPlayer, true)
	if text~="" then
		local btnH = 40
		daGUI.reportdetails = dgsCreateMemo( 20, 10, width - 40, height - 90, text,false, daGUI.window )
		dgsMemoSetReadOnly(daGUI.reportdetails, true)
		daGUI.back = dgsCreateButton( 20, height - 70, width - 40, btnH, "Close" ,false, daGUI.window )
		addEventHandler( "onDgsMouseClickDown", daGUI.back,
			function ( )
				if source == daGUI.back then
					destroyElement(daGUI.reportdetails)
					destroyElement(daGUI.back)

					destroyElement(daGUI.window )
					daGUI = {}

					dgsSetEnabled(releaseGUI.window[1], true)
				end
			end
		, false )
	end
end
addEvent("impound:showReports", true)
addEventHandler("impound:showReports", root, showIRs)

releaseGUI = {
    gridlist = {},
    window = {},
    button = {},
    label = {}
}

function openReleaseGUI(vehs, laneData, powers)
	closeReleaseGUI()
	
	showCursor(true)
	triggerEvent("f_toggleCursor", localPlayer, true)

	local confirmationRelease = false
	local confirmationClaim = false

	local pedName = "Mattie Mccarron"

	local cost = 0

	if powers["perms"]["view_reports"] then
		releaseGUI.window[1] = dgsCreateWindow(587, 315, 749, 326, impName.."  -  Total Capacity: "..laneData[1].."/"..laneData[2].."", false)
	else
		releaseGUI.window[1] = dgsCreateWindow(587, 315, 749, 326, impName.." | Release a Vehicle", false)
	end
	dgsWindowSetCloseButtonEnabled(releaseGUI.window[1], false)
	dgsWindowSetSizable(releaseGUI.window[1], false)
	dgsCenterElement(releaseGUI.window[1])

	if not powers["perms"]["view_reports"] then
		releaseGUI.label[1] = dgsCreateLabel(27, 20, 696, 35, "To release your vehicle, you will have to pay for the tow and daily storage fees of $"..exports.global:formatMoney(costPerDay).." a day. You may also have to pay in extra if there are any fine issued on your vehicle.", false, releaseGUI.window[1])
	else
		releaseGUI.label[1] = dgsCreateLabel(27, 20, 696, 35, "Double click a vehicle to view its latest impound report.", false, releaseGUI.window[1])
	end
	dgsLabelSetHorizontalAlign(releaseGUI.label[1], "left", true)
	releaseGUI.gridlist[1] = dgsCreateGridList(27, 50, 696, 162, false, releaseGUI.window[1])


	if powers["perms"]["view_reports"] then
		releaseGUI.col_vin = dgsGridListAddColumn(releaseGUI.gridlist[1], "ID", 0.1)
		releaseGUI.col_mod = dgsGridListAddColumn(releaseGUI.gridlist[1], "Model", 0.3)
		releaseGUI.col_imp = dgsGridListAddColumn(releaseGUI.gridlist[1], "Impounder", 0.1)
		releaseGUI.col_days = dgsGridListAddColumn(releaseGUI.gridlist[1], "Impounded", 0.15)
		releaseGUI.col_fine = dgsGridListAddColumn(releaseGUI.gridlist[1], "Fine ($)", 0.1)
		releaseGUI.col_date = dgsGridListAddColumn(releaseGUI.gridlist[1], "Release Date", 0.2)
	else
		releaseGUI.col_vin = dgsGridListAddColumn(releaseGUI.gridlist[1], "ID", 0.1)
		releaseGUI.col_mod = dgsGridListAddColumn(releaseGUI.gridlist[1], "Model", 0.4)
		releaseGUI.col_days = dgsGridListAddColumn(releaseGUI.gridlist[1], "Impounded", 0.15)
		releaseGUI.col_fine = dgsGridListAddColumn(releaseGUI.gridlist[1], "Fine ($)", 0.1)
		releaseGUI.col_date = dgsGridListAddColumn(releaseGUI.gridlist[1], "Release Date", 0.2)
	end


	for vin, veh in pairs(vehs) do
		local row = dgsGridListAddRow ( releaseGUI.gridlist[1] )
		dgsGridListSetItemText( releaseGUI.gridlist[1], row, releaseGUI.col_vin, vin, false, true )
		dgsGridListSetItemText( releaseGUI.gridlist[1], row, releaseGUI.col_mod, veh.model, false, false )
		dgsGridListSetItemText( releaseGUI.gridlist[1], row, releaseGUI.col_days, formatDays(veh.impounded), false, true )
		dgsGridListSetItemText( releaseGUI.gridlist[1], row, releaseGUI.col_fine, veh.lane and veh.lane.fine or 0, false, true )
		local releasteDate = (veh.lane and veh.lane.release_date) and veh.lane.release_date or "Seized"
		dgsGridListSetItemText( releaseGUI.gridlist[1], row, releaseGUI.col_date, releasteDate , false, false )

		if releaseGUI.col_imp then
			local factionShort = TOWING_NAME
			if veh.impounder == pdID then
				factionShort = POLICE_NAME
			end
			dgsGridListSetItemText( releaseGUI.gridlist[1], row, releaseGUI.col_imp, factionShort, false, false )
		end
	end

	releaseGUI.label[2] = dgsCreateLabel(37, 260, 188, 34, "Total to Pay: --", false, releaseGUI.window[1])
	dgsSetFont(releaseGUI.label[2], "default-bold")
	dgsLabelSetColor(releaseGUI.label[2], 0, 255, 0)
	dgsLabelSetVerticalAlign(releaseGUI.label[2], "center")

	if not powers["perms"]["free_release"] then
		releaseGUI.button[1] = dgsCreateButton(621, 245, 102, 31, "Pay & Release", false, releaseGUI.window[1])
	else
		releaseGUI.button[1] = dgsCreateButton(621, 245, 102, 31, "Force Release", false, releaseGUI.window[1])

		if powers["perms"]["claim_ownership"] then
			releaseGUI.button[3] = dgsCreateButton(407, 245, 102, 31, "Claim Ownership", false, releaseGUI.window[1])
		end
	end
	releaseGUI.button[2] = dgsCreateButton(514, 245, 102, 31, "Close", false, releaseGUI.window[1])
	dgsSetEnabled(releaseGUI.button[1], false)
	if isElement(releaseGUI.button[3]) then
		dgsSetEnabled(releaseGUI.button[3], false)
	end

	addEventHandler("onDgsMouseClickDown", releaseGUI.window[1], function()
		local selectedRow, selectedCol = dgsGridListGetSelectedItem( releaseGUI.gridlist[1] )
		if source == releaseGUI.button[1] then
			if selectedRow == -1 or selectedCol == -1 then
				triggerServerEvent("tow:pedSay", localPlayer, pedName, "select_to_release")
			else
				local selectedvin = tonumber(dgsGridListGetItemText( releaseGUI.gridlist[1], selectedRow, releaseGUI.col_vin ))
				if exports.global:hasMoney(localPlayer, cost) or powers["perms"]["free_release"] then
					if powers["perms"]["free_release"] then

						local data = dgsGridListGetItemData(releaseGUI.gridlist[1], selectedRow, 1)
						if data and tostring(data) == "processed" then return outputChatBox("This vehicle has already been released.", 187,187,187) end

						if not confirmationRelease then
							outputChatBox("Are you sure you want to release vehicle VIN "..selectedvin.."? Click again to confirm.")
							dgsSetEnabled(releaseGUI.button[1], false)
							setTimer(function()
								dgsSetEnabled(releaseGUI.button[1], true)
								confirmationRelease = true
							end, 1500, 1)
						else
							--free release
							triggerServerEvent("tow:release", localPlayer, pedName, selectedvin, cost, true, false, powers["faction"])
							
							confirmationRelease = false
						end
					else
						-- normal owner release
						triggerServerEvent("tow:release", localPlayer, pedName, selectedvin, cost)
						closeReleaseGUI()
						
					end
				else
					triggerServerEvent("tow:pedSay", localPlayer, pedName, "May I have $"..exports.global:formatMoney(cost).." please?")
				end
			end
		elseif source == releaseGUI.button[3] then
			if selectedRow == -1 or selectedCol == -1 then
				triggerServerEvent("tow:pedSay", localPlayer, pedName, "select_to_release")
			else
				if powers["perms"]["claim_ownership"] then
					local selectedvin = tonumber(dgsGridListGetItemText( releaseGUI.gridlist[1], selectedRow, releaseGUI.col_vin ))
					local data = dgsGridListGetItemData(releaseGUI.gridlist[1], selectedRow, 1)
					if data and tostring(data) == "processed" then return outputChatBox("This vehicle has already been released.", 187,187,187) end

					if not confirmationClaim then
						outputChatBox("Are you sure you want to claim vehicle VIN "..selectedvin.." for your faction? Click again to confirm.")
						dgsSetEnabled(releaseGUI.button[3], false)
						setTimer(function()
							dgsSetEnabled(releaseGUI.button[3], true)
							confirmationClaim = true
						end, 1500, 1)
					else
						-- claim release
						triggerServerEvent("tow:release", localPlayer, pedName, selectedvin, cost, true, true, powers["faction"])
						
						confirmationClaim = false
					end
				end
			end
		elseif source == releaseGUI.button[2] then
			closeReleaseGUI()
		elseif source == releaseGUI.gridlist[1] then
			if selectedRow and selectedRow == -1 or selectedCol and selectedCol == -1 then

			else
				local selectedvin = tonumber(dgsGridListGetItemText( releaseGUI.gridlist[1], selectedRow, releaseGUI.col_vin ))
				if selectedvin then
					local veh = vehs[selectedvin]
					cost = 0
					cost = costOneDay + tonumber(veh.impounded)*costPerDay
					if cost == 0 then cost = costOneDay end
					cost = cost + tonumber(veh.lane and veh.lane.fine or 0)
					dgsSetText(releaseGUI.label[2], "Total to Pay: $"..exports.global:formatMoney(cost))
					dgsSetEnabled(releaseGUI.button[1], true)
					if isElement(releaseGUI.button[3]) then
						dgsSetEnabled(releaseGUI.button[3], true)
					end
				else
					dgsSetEnabled(releaseGUI.button[1], false)
					if isElement(releaseGUI.button[3]) then
						dgsSetEnabled(releaseGUI.button[3], false)
					end
				end
			end
		end
	end)

	if powers["perms"]["view_reports"] then
		addEventHandler("onDgsMouseDoubleClickDown", releaseGUI.window[1], function()
			local selectedRow, selectedCol = dgsGridListGetSelectedItem( releaseGUI.gridlist[1] )
			if selectedRow ~= -1 then
				local selectedvin = tonumber(dgsGridListGetItemText( releaseGUI.gridlist[1], selectedRow, releaseGUI.col_vin ))
				local selectedmodel = dgsGridListGetItemText( releaseGUI.gridlist[1], selectedRow, releaseGUI.col_mod )
				local selecteddays = dgsGridListGetItemText( releaseGUI.gridlist[1], selectedRow, releaseGUI.col_days )
				dgsSetEnabled(releaseGUI.window[1], false)
				triggerServerEvent( 'impound:showIRs', getLocalPlayer(), selectedvin, selectedmodel, selecteddays )
			end
		end)
	end
end
addEvent("tow:openReleaseGUI", true)
addEventHandler("tow:openReleaseGUI", root, openReleaseGUI)

function disableVehicleEntryFromGUI(vehID)
	local grid = releaseGUI.gridlist[1]
	if grid and isElement(grid) then
		local totalVehs = dgsGridListGetRowCount(grid)
		for i = 1, totalVehs do
			local vehID_ = dgsGridListGetItemText(grid, (i), 1)

			if tonumber(vehID_) == vehID then
				for k = 1, 6 do
					dgsGridListSetItemColor(grid, (i), k, 100,100,100)
				end
				dgsGridListSetItemData(grid, (i), 1, "processed")
				break
			end
		end
	end
end
addEvent("tow:disableVehicleEntryFromGUI", true)
addEventHandler("tow:disableVehicleEntryFromGUI", root, disableVehicleEntryFromGUI)

function closeReleaseGUI()
	if releaseGUI.window[1] and isElement(releaseGUI.window[1]) then
		destroyElement(releaseGUI.window[1])
		showCursor(false)
		triggerEvent("f_toggleCursor", localPlayer, false)
	end
end
