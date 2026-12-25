local p_skills = {}

function OpenSpecialResearchDialog(selected_item_id)
	if GetInGameInterfaceMode() == "IModeExpedition" then return end
	SelectObj()
	CloseBuildMenu()
	Msg("CloseInGameDialogs", "research")
	local igi = GetInGameInterface()
	local dlg = OpenDialog("ResearchDialog", igi, SubContext(UIPlayer.research_center, {selected_item_id = selected_item_id}))
	Msg("OpenInGameDialog", "research", dlg)
end

PlaceObj('SkillInclinationDef', {
	DisplayPostfix = T(255718155973, --[[SkillInclinationDef conditions_not_met DisplayPostfix]] "<negative>(Conditions Not Met)</negative>"),
	DisplayText = T(625436140443, --[[SkillInclinationDef conditions_not_met DisplayText]] "<negative><skill.DisplayName> (Unable)</negative>"),
	ExperienceMod = 0,
	SortKey = 5,
	display_name = T(839347288985, --[[SkillInclinationDef conditions_not_met display_name]] "Prestige Not Met"),
	group = "Default",
	id = "conditions_not_met",
})

function build_p_skills()
	for id in pairs(Skills) do
		if Skills[id].Prestige then
			p_skills[#p_skills+1]=id
		end
	end
end

function pass_prest_conds(unit,skill)
	local def = Skills[skill]
	if not def or not IsKindOf(unit,"Human") then return end
	for _,cond in ipairs(def.forbidden_until or empty_table) do
		if not cond:Evaluate(unit) then
			return false
		end
	end
	return true
end

function UnitSkill:InitSkills(unit_def)
	table.clear(self.skill_levels)
	table.clear(self.skill_xp)
	table.clear(self.skill_inclination)
	for skill, inclination in pairs(unit_def and unit_def.SkillInclinations) do
		self:SetSkillInclination(skill, inclination)
	end
	for skill, level in pairs(unit_def and unit_def.Skills) do
		self:SetSkillLevel(skill, level, "silent")
	end
	self:SetPrestigeInclinations()
end

function UnitSkill:SetPrestigeInclinations()
	-- Set prestige skills to be conditions not met inclination if the inclination is still the default one
	for _,skill in ipairs(GetPrestigeSkillsSorted()) do
		if not self.skill_inclination[skill.id] and not pass_prest_conds(self,skill.id) then
			self:SetSkillInclination(skill.id, 'conditions_not_met')
		end
	end
end


AppendClass.Skill = {
	properties = {
		{ id = "Prestige", name = "Is a Prestige Skill", editor = "bool", default = false, },
		{ id = "forbidden_until", name = "Conditions before skill is not forbidden",	editor = "nested_list", default = false, base_class = "Condition", },
		{ id = "PrestigeReqs", name = "Human text explaining the conditions to gain XP", editor = "text", default = false, translate = true, },
	}
}

function UnitActivity:IsActivityAllowed(activity_id)
	--print("Activity allowed override")
	local s = ActivityTypes[activity_id.id]
	if s then
		s = s.Skill
	end
	if s and Skills[s].Prestige and not pass_prest_conds(self,s) then
		--print("Activity is linked to a prestige skill and the unit fails the conditions!")
		return false
	end
	if ActivitiesRequiringClass[activity_id] and not self.IsActivityClassRequirementMet(activity_id) then
		return
	end
	local activity_forbidden_reasons = self.activity_forbidden_reasons
	if not activity_forbidden_reasons then
		return true
	end
	if type(activity_id) ~= "string" then
		activity_id = activity_id.id
	end
	return not activity_forbidden_reasons[activity_id]
end

function Split_skills(flag)
	flag = flag or false
	local all_skills = table.copy(Presets.Skill.Default)
	local non_prestige_table = {}
	local prestige_table = {}
	local count = #all_skills
	for i=1,#all_skills do
		if all_skills[i] then
			if not all_skills[i].Prestige then
				non_prestige_table[#non_prestige_table+1] = all_skills[i]
			else
				prestige_table[#prestige_table+1] = all_skills[i]
			end
		end
	end
	if flag then
		table.sort(prestige_table, function(a, b) return CmpLower(a.id, b.id) end)
		return prestige_table
	elseif #non_prestige_table > 1 then
		table.sort(non_prestige_table, function(a, b) return CmpLower(a.id, b.id) end)
		return non_prestige_table
	else
		return false
	end
end

function GetSkillsSorted()
	local sorted_skills = Split_skills(false) --table.copy(Presets.Skill.Default)
	return sorted_skills
end

function GetPrestigeSkillsSorted()
	local sorted_skills = Split_skills(true) --table.copy(Presets.Skill.Default)
	return sorted_skills
end

function P_Skill_Enabled()
	local P_skills = Split_skills(true)
	for _,skill in ipairs(P_skills) do
		if not skill.Obsolete then return true end
	end
	return false
end