---------- LOYALTY PRESETS ----------

function GetInclinations()
	local to_return = {}
	for i=1, #Presets.LoyaltyInclinationDef.Default do
		if Presets.LoyaltyInclinationDef.Default[i] and Presets.LoyaltyInclinationDef.Default[i].DisplayText then
			to_return[#to_return+1] = Presets.LoyaltyInclinationDef.Default[i].id
		end
	end
	return to_return
end

DefineClass.LoyaltyInclinationDef = {
	__parents = { "DisplayPreset", },

	properties = {
		{ category = "Loyalty", id = "DisplayText", name = "Display text", help = "Used to describe details into this inclination.", editor = "text", default = "", translate = true, },
		{ category = "Loyalty", id = "DisplayName", name = "Display name only", help = "Used to show if the unit is susceptible to a faction(s) propoganda.", editor = "text", default = "", translate = true, },
		{ category = "Loyalty", id = "Happiness", name = "Happiness effect when the colony/colonist is allied with an aligned faction", editor = "preset_id", default = 'SkillInterested', preset_class = "HappinessFactor", },
		{ category = "Loyalty", id = "Sadness", name = "Happiness when the colony/colonist is not with an aligned faction", editor = "preset_id", default = 'SkillInterested', preset_class = "HappinessFactor", },
	},
	HasGroups = false,
	HasSortKey = true,
	GlobalMap = "LoyaltyInclinationDef",
	EditorMenubarName = "Loyalty inclinations",
	EditorMenubar = "Editors.Humans",
}

PlaceObj('LoyaltyInclinationDef', {
	id = "Authoritarian",
	Happiness = "SkillInterested",
	Sadness = "SkillInterested",
	DisplayText = T(1977978123419, --[[SkillInclinationDef Authoritarian DisplayText]] "Is easily swayed by arguments that let a strong, competent leader make decisions."),
	DisplayName = T(812341234164894075, --[[SkillInclinationDef Authoritarian display_name]] "Authoritarian"),
	group = "Default",
	SortKey = 1,
})

PlaceObj('LoyaltyInclinationDef', {
	id = "Libertarian",
	Happiness = "SkillInterested",
	Sadness = "SkillInterested",
	DisplayText = T(1977978123419, --[[SkillInclinationDef Libertarian DisplayText]] "Wants each intelligent and conscious person to make their own choices in ."),
	DisplayName = T(812341234164894075, --[[SkillInclinationDef Libertarian display_name]] "Libertarian"),
	group = "Default",
	SortKey = 2,
})

PlaceObj('LoyaltyInclinationDef', {
	id = "Purist",
	Happiness = "SkillInterested",
	Sadness = "SkillInterested",
	DisplayText = T(1977978123419, --[[SkillInclinationDef Purist DisplayText]] "Is easily swayed by arguments that let a strong, competent leader make their own decisions in their lives."),
	DisplayName = T(812341234164894075, --[[SkillInclinationDef Purist display_name]] "Purist"),
	group = "Default",
	SortKey = 3,
})

PlaceObj('LoyaltyInclinationDef', {
	id = "Egalitarian",
	Happiness = "SkillInterested",
	Sadness = "SkillInterested",
	DisplayText = T(1977978123419, --[[SkillInclinationDef Egalitarian DisplayText]] "Believes in an overall government that ensures all citizens are treated equitably."),
	DisplayName = T(812341234164894075, --[[SkillInclinationDef Egalitarian display_name]] "Law Egalitarian"),
	group = "Default",
	SortKey = 4,
})

DefineClass.UnitLoyalty = {
	__parents = { "UnitComponent" },
	properties = {
		{ category = "Loyalty", id = "Inclination", name = "Who is this unit always loyal too",  editor = "preset_id", default = false, preset_class = "LoyaltyInclinationDef" },
		loyalty_log = false,
	},

	loyal_init = false,
	Current_loyalty = {},
	Fealty = false
}

function UnitLoyalty:Init()
	self:InitLoyalty()
end

function UnitLoyalty:InitLoyalty()
	self.Current_loyalty = {}
	self.Fealty = false
	self.Loyalty_log = {}
	if self.loyal_init then return end
	self:InitLoyaltyLog()
	if self.id == 'Hope' then
		self:ForceLoyalty('Rebellion')
		self.loyal_init = true
		return
	end
	self:RandomizeLoyalty()
	self.loyal_init = true
end

function UnitLoyalty:InitLoyaltyLog()
	if not self.Loyalty_log then return end
	RecentItemsAdd(self.Loyalty_log, {}, const.Human.SkillXPLogMemory / const.HourDuration)
end

function UnitLoyalty:ChangeEnemyLoyalty(faction,amount,reason)
	if amount <= 0 then return end
	local now = self.Current_loyalty
	local enemies = get_enemy_factions(faction)
	for _, enemy in ipairs(enemies) do
		if now[enemy] and now[enemy] > 0 then
			local old = now[enemy]
			local new = Max(0,old-amount)
			now[enemy] = new
			UnitLoyalty:LogLoyaltyChange(faction, old - new, reason)
		end
	end
end

function CheckIfInjectLoyalty()
	local who_needs_init = {}
	for i = 0, #AllSurvivors do
		local surv = AllSurvivors[i]
		if not surv.loyal_init and IsGameRuleActive('px_faction_content') then
			who_needs_init[#who_needs_init+1] = i
		end
	end
	for _,index_no in ipairs(who_needs_init) do
		AllSurvivors[index_no]:InitLoyalty()
	end
	if #who_needs_init > 0 then
		MassInitLoyalty()
	end
end

function MassInitLoyalty()
	local scenario = Game['scenario']
	local needed = {}
	local politics = IsGameRuleActive('px_faction_content')
	if politics then
		if scenario == 'CrashLanding' then
			-- do nothing
		elseif scenario == 'Trading' then
			needed[#needed+1] = 'Rebellion'
			needed[#needed+1] = 'Galactican'
		elseif scenario == 'MilitaryOutpost' then
			needed[#needed+1] = 'Galactican'
			needed[#needed+1] = 'Galactican'
		elseif scenario == 'Robots' then
			needed[#needed+1] = 'Rebellion'
			needed[#needed+1] = 'Rebellion'
		elseif scenario == 'ProjectXScenario' then
			needed[#needed+1] = 'Rebellion'
			needed[#needed+1] = 'Galactican'
			needed[#needed+1] = 'Purist'
		end
	end
	while #needed > #AllSurvivors or #needed < #AllSurvivors do
		if #needed > #AllSurvivors then table.remove(needed, #needed)
		else needed[#needed+1] = false end
	end
	table.shuffle(needed, InteractionRand(nil, "RandomLoyalty"))
	for i = 1, #AllSurvivors do
		if AllSurvivors[i].id == 'Hope' then
			--ignore Hope
		elseif needed[i] then
			AllSurvivors[i]:ForceLoyalty(needed[i])
		end
	end
end

-- Randomly set any faction aligned with their inclination to a # between 2-30
function UnitLoyalty:RandomizeLoyalty()
	for _,fact in ipairs({}) do
		if Is_faction_inclined(fact,self.inclination) then
			local init_loyalty = AsyncRand(5,30)
			self:ChangeLoyalty(fact,init_loyalty,'Prior experiences',false)
		end
	end
end

function UnitLoyalty:ForceLoyalty(faction)
	if not faction then return end
	self.Fealty = faction
	self:ChangeLoyalty(faction,200,'Prior experiences',false)
end

function UnitLoyalty:ChangeLoyalty(faction,amount,reason,cascade_flag)
	cascade_flag = cascade_flag or false
	local now = self.Current_loyalty
	if not now.faction then
		now[faction] = 0
	end
	local old = now[faction]
	local changed = false
	local aligned = Is_faction_inclined(fact,self.inclination)
	-- 1.5x gains if it is with a faction that aligns with the colonists affinity
	if aligned then
		amount = MulDivRound(amount*3,1,2)
	end
	local fin_loyalty = old + amount
	if fin_loyalty < 0 then
		 now[faction] = 0
	elseif fin_loyalty > 100 then
		now[faction] = 100
	else
		now[faction] = fin_loyalty
	end
	if not (old == now[faction]) and cascade_flag then
		changed = now[faction] - old
		UnitLoyalty:LogLoyaltyChange(faction, changed, reason)
		self:ChangeEnemyLoyalty(faction,MulDivRound(changed,1,2),reason)
	end
	return true
end

function UnitLoyalty:LogLoyaltyChange(faction, amount,reason)
	-- only log newly acquired xp
	if amount <= 0 then return end
	if not self.Loyalty_log then return end
	local log = self.Loyalty_log
	if not log[faction] then
		log[faction] = {}
	end
	local max_entries = const.Human.SkillXPLogMemory / const.HourDuration
	RecentItemsAdd(log,{faction=faction,no=amount,from=reason},max_entries)
end

OnMsg.GameStarted = MassInitLoyalty
OnMsg.GameLoaded = CheckIfInjectLoyalty