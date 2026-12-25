-- Input is not garunteed, sometimes it is a tech / tech.id
function OpenSpecialResearchDialog(tech_or_tree)
	local center
	local dialogue = "CustomResearchDialog"
	if tech_or_tree == 'All' then
		dialogue = "AllResearchDialog"
		center = UIPlayer.research_center
	elseif Techs[tech_or_tree] then
		center = find_research_center_for_tech(tech_or_tree)
		--tech = tech_or_tree
	-- we got gunk input aaaaa
	elseif not tech_or_tree or not Presets.TechTree.Default[tech_or_tree] then
		center = UIPlayer.research_center
	else
		for i=1,#UIPlayer.special_research_centers do
			if UIPlayer.special_research_centers[i] and UIPlayer.special_research_centers[i].TechTree and UIPlayer.special_research_centers[i].TechTree.id == tech_or_tree then
				center = UIPlayer.special_research_centers[i]
			end
		end
		if not center then
			center = UIPlayer.research_center
		end
	 end
	if GetInGameInterfaceMode() == "IModeExpedition" then return end
	SelectObj()
	CloseBuildMenu()
	Msg("CloseInGameDialogs", "research")
	local igi = GetInGameInterface()
	--local sub = SubContext(center, {selected_item_id = tech})
	--print(sub)
	local dlg = OpenDialog(dialogue, igi, center)
	Msg("OpenInGameDialog", "research", dlg)
end

function Tech_to_center()
	local def = Techs[tech_id]
	if not def then return false end
	local group = def.group
	if not techtree_id or not Presets.TechTree.Default[techtree_id] then return UIPlayer.research_center end
	if Presets.TechTree.Default[techtree_id] then
		for _,v in ipairs(UIPlayer.special_research_centers) do
			if v.TechTree and v.TechTree.id == techtree_id then return v end
		end
	end
	-- in case we **** a brick
	return UIPlayer.research_center
end

function Tech_group_to_center()
end


function TechTree_to_exact_center(techtree_id)
	techtree_id = techtree_id or false
	if not techtree_id or not Presets.TechTree.Default[techtree_id] then return UIPlayer.research_center end
	if Presets.TechTree.Default[techtree_id] then
		for _,v in ipairs(UIPlayer.special_research_centers) do
			if v.TechTree and v.TechTree.id == techtree_id then return v end
		end
	end
	-- in case we **** a brick
	return UIPlayer.research_center
end

function Get_center_from_tech_id(tech_id)
	local def = Techs[tech_id]
	if not def then return false end
	local group = def.group
	if Get_unclaimed_research_groups(true)[group] then return UIPlayer.research_center end
	for i=1, #UIPlayer.special_research_centers do
		local center = UIPlayer.special_research_centers[i]
		if center.TechTree then
			for _,gr in ipairs(center.TechTree.linked_groups) do
				if gr == group then return center end
			end
		end
	end
	-- in case we **** a brick
	return UIPlayer.research_center
end

AppendClass.ResearchCenter = {
	properties = {
		{ category = "Tech Tree", id = "TechTree", default = false },
	}
}

local TechTreeHelp = [[Steps to create a workable tech tree:
	1. Create research groups
	2. Document this ModItem, add link the above research groups
	3. Create a Build Menu Category that has a special OnActivate:
		3a. OpenSpecialResearchDialog('<Your TechTree.id here>')
	4. Create a research bench building
		4a. Change it's Research -> linked_tree to your TechTree ID
	5. Research ModItems just need to be saved in the right group, no changes needed]]

DefineClass.TechTree = {
	__parents = {"ListPreset", "MsgReactionsPreset", },
	properties = {
		{ category = "Help", name = "Guidance", id = "TechTreeHelp", editor = "help", template = true, help = TechTreeHelp},
		{ category = "Tech Tree", name = "Title in UI",id = "title", editor = "text", translate = true, default = T{6544658764578,"Special Tech Tree"} },
		{ category = "Tech Tree", name = "Linked Research Groups", id = "linked_groups", editor = "preset_id_list", default = {}, preset_class = "ResearchGroup", item_default = "",},
		{ category = "UI Overrides", name = "Tech Background Override",
			id = "sc_background_override", editor = "ui_image", default = "UI/Hud/sc_background", },
		{ category = "UI Overrides", name = "Top Banner Override",
			id = "sc_header_override", editor = "ui_image", default = "UI/Hud/sc_header" },
		{ category = "UI Overrides", name = "Research Icon Override",
			id = "re_button_override", editor = "ui_image", default = "UI/Hud/re_button" },
		{ category = "UI Overrides", name = "Finished Icon Override",
			id = "re_button_finished_override", editor = "ui_image", default = "UI/Hud/re_button_finished" },
	}
}

DefineModItemPreset("TechTree", { EditorName = "Tech Tree", EditorSubmenu = "Gameplay" })

function PlayerResearch:CreateResearchCenter()
	self.special_research_centers = {}
	self.research_center = PlaceObject("ResearchCenter", {player = self})
	for i=1,#Presets.TechTree.Default do
		if Presets.TechTree.Default[i] then
			self.special_research_centers[i]=  PlaceObject("ResearchCenter", {player = self, TechTree = Presets.TechTree.Default[i]})
		end
	end
end

function ResearchCenter:IsTechWithThisCenter(tech_id)
	if not tech_id or not Techs[tech_id] then return false end
	local group = Techs[tech_id].group
	local unclaimed = Get_unclaimed_research_groups(true)
	if not self.TechTree and unclaimed[group] then return true
	elseif self.TechTree then
		for _,v in ipairs(self.TechTree.linked_groups) do
			if group == v then return true end
		end
	end
	return false
end


function ResearchCenter:valid_group(group_def)
	if not self.TechTree and Get_unclaimed_research_groups(true)[group_def.id] then return true
	elseif self.TechTree then
		for _, group in ipairs(self.TechTree.linked_groups) do
			if group == group_def.id then return true end
		end
		-- we are in a custom research center, but this group is not controlled by it
		return false
	else
		-- should not be hit, but returning false in case
		return false
	end
end

function Check_sc_header_override(res_center)
	if not res_center then return false end
	if res_center.TechTree and res_center.TechTree.sc_header_override ~= 'UI/Hud/sc_header' then
	
		return res_center.TechTree.sc_header_override
	end
	return false
end

function Check_sc_background_override(res_center)
	if not res_center then return false end
	if res_center.TechTree and res_center.TechTree.sc_background_override ~= 'UI/Hud/sc_background' then
		return res_center.TechTree.sc_background_override
	end
	return false
end

function Check_title_override(res_center)
	if not res_center then return false end
	if res_center.TechTree then
		return res_center.TechTree.title
	end
	return false
end

function ResearchGroupArray(group_id)
	local to_return = {}
	local all_techs = PresetArray("Tech")
	for _,v in ipairs(all_techs) do
		if v.group == group_id then
			to_return[#to_return+1] = v
		end
	end
	return to_return
end

function Get_unclaimed_research_groups(flag)
	flag = flag or false
	local to_return = {}
	local claimed = {}
	local unclaimed = {}
	for i=1,#Presets.TechTree.Default do
		if Presets.TechTree.Default[i] then
			for _,v in ipairs(Presets.TechTree.Default[i].linked_groups) do
				claimed[v]=true
			end
		end
	end
	for x=1,#Presets.ResearchGroup.Default do
		if Presets.ResearchGroup.Default[x] then
			if not claimed[Presets.ResearchGroup.Default[x].id] then
				to_return[#to_return+1] = Presets.ResearchGroup.Default[x]
				unclaimed[Presets.ResearchGroup.Default[x].id] = true
			end
		end
	end
	if flag then return unclaimed else return to_return end
end

function Get_research_groups(res_center)
	if res_center.TechTree then
		local to_return = {}
		for _,v in ipairs(res_center.TechTree.linked_groups) do
			to_return[#to_return+1] = Presets.ResearchGroup.Default[v]
		end
		return to_return
	else
		return Get_unclaimed_research_groups()
	end
end
function Tech_column_no_tech_left(group_def)
	local res_center
	if MapVarValues["active_research_center"] == 0 or MapVarValues["active_research_center"] == nil then
		res_center = UIPlayer.research_center
	else
		res_center = UIPlayer.research_center[ MapVarValues["active_research_center"] ]
	end
	return #table.keys(res_center.tech_status) == #table.keys(res_center.researched_techs)
end

function ResearchCenter:Group_has_tech_left(group_def)
	local group_id = group_def.id
	for _,v in ipairs(table.keys(self.tech_status)) do
		if Techs[v].group == group_id and not self.researched_techs[v] then
			return true
		end
	end
	return false
end

function AllTechTrees()
	local to_return = {}
	to_return[#to_return+1] = "Base Game"
	local trees = PresetArray("TechTree")
	for _, v in ipairs(trees) do
		to_return[#to_return+1] = v.id
	end
	return to_return
end

function IsTechResearchedDeep(tech_id)
	if not Techs[tech_id] then return end
	local tech_def = Techs[tech_id]
	local group = tech_def.group
	if Get_unclaimed_research_groups(true)[group] then
		return UIPlayer.research_center:IsTechResearched(tech_id)
	else
		for _,v in ipairs(UIPlayer.special_research_centers) do
			if v.TechTree then
				for _,g in ipairs(v.TechTree.linked_groups) do
					if g == group then return v:IsTechResearched(tech_id) end
				end
			end
		end
	end
	return false
end

AppendClass.ResearchTerminalBase = {
	properties = {
		{ category = "Research", id = "linked_tree", editor = "choice", default = "Base Game", items = function() return AllTechTrees() end , template = true, help = "What tech tree this bench will contribute too.",},
	}
}

function TFormat.DisplayTechTree(context_obj,obj)
	if not context_obj.id or not Techs[context_obj.id] then return T{8746512303456,"Unable to determine the Tech Tree you can research this in..."} end
	local group = context_obj.group
	if Get_unclaimed_research_groups(true)[group] then
		return T{87465123034345234,"This can be researched in the base tech tree!"}
	else
		for _,v in ipairs(UIPlayer.special_research_centers) do
			if v.TechTree then
				for _,g in ipairs(v.TechTree.linked_groups) do
					if g == group then
						return T{8746512303434534564,"This can researched in the "}..v.TechTree.title
					end
				end
			end
		end
	end
	return FormatInt(return_int)
end


------------ OVERRIDES ------------------------
function TFormat.ResearchPoints(context, tech_id)
	local center = Get_center_from_tech_id(tech_id)--UIPlayer.research_center
	if not center then
		return 0
	end
	return center:GetUITechResearchPoints(tech_id)
end

function CloseResearchDialog()
	CloseDialog("CustomResearchDialog")
	CloseDialog("AllResearchDialog")
	return CloseDialog("ResearchDialog")
end

-- Do not need to override disconnect, as it uses the self references and not UIPlayer.research_center
function ResearchTerminalBase:ConnectToResearchCenter()
	if not self.research_center then
		if self.linked_tree == "Base Game" then
			self.research_center = self.player.research_center
			self.research_center:AddResearchTerminal(self)
		elseif Presets.TechTree.Default[self.linked_tree] then
			self.research_center = TechTree_to_exact_center(self.linked_tree)
			self.research_center:AddResearchTerminal(self)
		end
	end
	self:TryStartActiveTech()
	ObjModified(self)
end

local og_enque = ResearchCenter.rfnEnqueueTech

-- wrapper to avoid queueing techs in another center
function ResearchCenter:rfnEnqueueTech(tech_id, idx)
	if not self.tech_status[tech_id] then return true end
	return og_enque(self,tech_id,idx)
end

function ResearchCenter:GetOrInitTechStatusEntry(tech_id)
	if not tech_id then return end
	local tech_def = Techs[tech_id]
	local entry = self.tech_status[tech_id] or (tech_def and {})
	--print(#table.keys(self.tech_status))
	if not entry then return end
	if not self:IsTechWithThisCenter(tech_id) then return end
	if not entry.started then
		local cost, points = self.player:GetTechCostAndPoints(tech_id, tech_def)
		entry.cost = cost
		entry.initial_points = points
		entry.points_remaining = points
	end
	--print("Adding this entry to the tech_status: ")
	--print(tech_id)
	self.tech_status[tech_id] = entry
	return entry
end

function UnitResearch:OnObjUpdate(game_time, update_interval)
	local tech_id = self.current_research
	if not tech_id then return end
	local research_center = Get_center_from_tech_id(tech_id)--self.player.research_center
	if not research_center:IsTechResearched(tech_id) then
		local previous_time = self.previous_research_time or self.start_research_time
		local elapsed_time = game_time - previous_time

		-- duration was previously calculated as -  MulDivRound(reserved_points, const.Gameplay.ResearchPointGenerationTime, 1000) * 100 / efficiency
		-- efficiency is between 0 and 100
		local points_gained = MulDivRound(elapsed_time, self.current_research_efficiency * 10, const.Gameplay.ResearchPointGenerationTime)
		local reserved = research_center:ReserveTechResearchPoints(tech_id, points_gained)
		if reserved > 0 then
			research_center:ReserveTechResearchPoints(tech_id, -reserved)
			research_center:AddTechResearchPoints(tech_id, reserved)
			if research_center:IsTechResearched(tech_id) and self.current_activity == "FieldResearch" then
				self:TrySetCommand("CmdInterrupt")
			end
			self.current_research_points_gained = (self.current_research_points_gained or 0) + reserved
			local xp_buffer = 200
			while self.current_research_points_gained >= xp_buffer do -- buffer for rewarding xp as there could be rounding errors with such small numbers
				self:AddActivityExperience(self.current_research_activity or "Research", xp_buffer / 50)
				self.current_research_points_gained = self.current_research_points_gained - xp_buffer
			end

			self.previous_research_time = game_time
		end
	end
end

function CompleteResearch(tech_id, player, unit)
	player = player or unit and unit.player or UIPlayer
	local tech = Techs[tech_id]
	if IsTechFieldResearch(tech_id) then
		return player.research_center:ResearchTech(tech_id)
	end
	UnlockResearch(tech_id, player, unit)
	Get_center_from_tech_id(tech_id):ResearchTech(tech_id, unit)
	if IsValid(unit) then
		Msg("SurvivorKnowsTech", tech, unit, player)
	end
end

function CheatResearchAllTechs()
	local player = UIPlayer
	player.research_center:ClearQueue()
	for i=1, #player.special_research_trees do
		player.special_research_trees[i]:ClearQueue()
	end
	ForEachPreset("Tech", function(preset, group, player)
		CompleteResearch(preset.id, player)
	end, player)
end