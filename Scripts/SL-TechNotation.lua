-- Chart tech in the format ITL Gains and ArrowCloud use: libparity's two-letter
-- codes, the most widespread first, the rarer ones fainter.
-- Needs the engine's Steps:GetTechProfile (ITGmania with libparity).

-- Jumps are in nearly every chart and say little about its tech.
local NotTech = { JU = true }

-- Stepjumps are shown as jumps. libparity labels a row one or the other, never both.
local MergeInto = { SJ = "JU" }

local function MergedProfile(profile)
	local merged = {}
	for code, bins in pairs(profile) do
		local into = MergeInto[code] or code
		local byMeasure = merged[into] or {}
		for _, bin in ipairs(bins) do
			byMeasure[bin[1]] = (byMeasure[bin[1]] or 0) + bin[2]
		end
		merged[into] = byMeasure
	end
	for code, byMeasure in pairs(merged) do
		local bins = {}
		for measure, n in pairs(byMeasure) do bins[#bins+1] = {measure, n} end
		table.sort(bins, function(a, b) return a[1] < b[1] end)
		merged[code] = bins
	end
	return merged
end

SLTechAvailable = function(steps)
	return steps ~= nil and steps.GetTechProfile ~= nil
end

--- A chart's techs by the measures they are in, then by how often they occur, stepjumps counted as jumps:
--- { {code=, count=, measures=, share=, bins={ {measure, n}, ... }}, ... }.
--- `share` is `measures` over the measures with steps; bins' measures are 1-based.
--- nil while the engine is still analyzing the chart; with queue = false it is
--- only looked up, not queued for analysis.
SLTechItems = function(steps, player, withJumps, queue)
	if not SLTechAvailable(steps) then return {} end
	local profile = steps:GetTechProfile(player, queue ~= false)
	if not profile then return nil end
	local played = 0
	for _, n in ipairs(steps:GetNotesPerMeasure(player)) do
		if n > 0 then played = played + 1 end
	end
	played = math.max(played, 1)

	local items = {}
	for code, bins in pairs(MergedProfile(profile)) do
		if #bins > 0 and (withJumps or not NotTech[code]) then
			local count = 0
			for _, bin in ipairs(bins) do count = count + bin[2] end
			items[#items+1] = { code=code, count=count, measures=#bins, share=#bins / played, bins=bins }
		end
	end
	table.sort(items, function(a, b)
		if a.measures ~= b.measures then return a.measures > b.measures end
		if a.count ~= b.count then return a.count > b.count end
		return a.code < b.code
	end)
	return items
end

-- Same cut-offs as ArrowCloud: about a third of the techs of ITL charts in each step.
SLTechOpacity = function(share)
	return share >= 0.2 and 1 or share >= 0.06 and 0.65 or 0.35
end

--- Sets a BitmapText to the tech line ("XO FS BR"), each code at its opacity.
SLTechLine_Set = function(bmt, items)
	bmt:ClearAttributes()
	local codes = {}
	for i, item in ipairs(items) do codes[i] = item.code end
	bmt:settext(table.concat(codes, " "))
	for i, item in ipairs(items) do
		bmt:AddAttribute((i - 1) * 3, { Length=2, Diffuse={1, 1, 1, SLTechOpacity(item.share)} })
	end
end
