-- Song wheel tech notation
local player = ...
local pn = ToEnumShortString(player)

local function Draw(self, song, steps)
	if not GAMESTATE:IsHumanPlayer(player) then return end

	local scoreOnRight = MusicWheelScoreOnRight() or (not SLMusicWheelScoreEnabled() and IsItlSong(song, player))
	if type(Golf) == "table" and Golf.GetPar(song, steps) then
		-- Left of the Golf PAR
		self:x(_screen.w / 2 - 78 - WideScale(28, 33))
	else
		self:x(_screen.w / WideScale(2.15, 2.14) - (scoreOnRight and 60 or 10))
	end
	if GAMESTATE:GetNumSidesJoined() == 2 then
		self:y(player == PLAYER_1 and -6 or 6)
	else
		self:y(0)
	end

	self.TechSong, self.TechSteps = song, steps
	self:stoptweening()
	local items = SLTechItems(steps, player, false, false)
	SLTechLine_Set(self, items or {})
	-- Queue the chart only once the wheel has stopped here, then wait for it.
	if not items then self:sleep(0.3):queuecommand("TechPoll") end
	self:visible(true)
end

return MusicWheelItem(player, Def.BitmapText {
	Font = "Common Normal",
	Text = "",
	InitCommand = function(self)
		self:visible(false):horizalign(right):zoom(0.6):maxwidth(WideScale(150, 200) / 0.6)
		if DarkUI() then self:diffuse(0, 0, 0, 1) end
	end,
	Draw = Draw,
	TechPollCommand = function(self)
		if self.LatestSong ~= self.TechSong then return end
		local items = SLTechItems(self.TechSteps, player, false)
		if items then
			SLTechLine_Set(self, items)
		else
			self:sleep(0.25):queuecommand("TechPoll")
		end
	end,
})
